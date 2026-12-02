using System.IO;
using System.Text.Json;
using DownloadsTidy.Models;

namespace DownloadsTidy.Services;

/// <summary>옮길 계획 한 건.</summary>
public sealed record MovePlan(string From, string To, string Category, bool IsFolder);

/// <summary>실제로 옮긴 기록 한 건 — 되돌리기에 쓴다.</summary>
public sealed class MoveRecord
{
    public string From { get; set; } = "";
    public string To { get; set; } = "";
    public bool IsFolder { get; set; }
}

public sealed class MoveBatch
{
    public DateTime At { get; set; }
    public List<MoveRecord> Moves { get; set; } = [];
}

/// <summary>
/// 파일 분류와 이동. 지우는 기능은 없다 — 옮기기만 한다.
/// </summary>
public sealed class Tidier(AppSettings settings)
{
    private readonly AppSettings _s = settings;

    /// <summary>받는 중인 파일들. 건드리면 다운로드가 깨진다.</summary>
    private static readonly HashSet<string> InProgress = new(StringComparer.OrdinalIgnoreCase)
    {
        ".crdownload", ".part", ".partial", ".download", ".tmp", ".temp", ".!ut", ".opdownload", ".aria2",
    };

    // ── 계획 세우기 ───────────────────────────────────────────
    /// <summary>지금 폴더를 보고 무엇을 어디로 옮길지 목록을 만든다. 파일은 건드리지 않는다.</summary>
    public List<MovePlan> Plan(out List<string> skipped)
    {
        var plans = new List<MovePlan>();
        skipped = [];

        var root = _s.ResolvedWatchFolder;
        if (!Directory.Exists(root))
        {
            skipped.Add($"감시 폴더가 없습니다: {root}");
            return plans;
        }

        // 분류 폴더 이름들 — 이것들은 옮기지 않는다
        var categoryNames = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach (var r in _s.Rules.Where(r => r.Enabled && !string.IsNullOrWhiteSpace(r.Folder)))
            categoryNames.Add(r.Folder.Trim());
        if (!string.IsNullOrWhiteSpace(_s.OtherFolder))
            categoryNames.Add(_s.OtherFolder.Trim());

        var cutoff = DateTime.Now.AddMinutes(-Math.Max(0, _s.MinAgeMinutes));

        foreach (var path in Directory.EnumerateFileSystemEntries(root))
        {
            var name = Path.GetFileName(path);
            if (string.IsNullOrEmpty(name)) continue;

            var isDir = Directory.Exists(path);

            if (isDir)
            {
                if (categoryNames.Contains(name)) continue;          // 우리가 만든 분류 폴더
                if (!_s.MoveFolders) continue;                        // 기본은 파일만
            }

            FileSystemInfo info = isDir ? new DirectoryInfo(path) : new FileInfo(path);

            if (info.Attributes.HasFlag(FileAttributes.Hidden) ||
                info.Attributes.HasFlag(FileAttributes.System))
            {
                skipped.Add($"{name} — 숨김·시스템 항목");
                continue;
            }

            if (!isDir)
            {
                var ext = Path.GetExtension(name);
                if (InProgress.Contains(ext))
                {
                    skipped.Add($"{name} — 받는 중");
                    continue;
                }

                if (info.LastWriteTime > cutoff)
                {
                    skipped.Add($"{name} — 방금 받음 ({_s.MinAgeMinutes}분 대기)");
                    continue;
                }

                if (IsLocked(path))
                {
                    skipped.Add($"{name} — 다른 프로그램이 쓰는 중");
                    continue;
                }
            }

            var category = CategoryFor(name, isDir);
            if (category is null)
            {
                skipped.Add($"{name} — 해당하는 규칙 없음");
                continue;
            }

            var destDir = Path.Combine(root, category);
            if (_s.UseMonthSubfolder)
                destDir = Path.Combine(destDir, info.LastWriteTime.ToString("yyyy-MM"));

            var dest = UniquePath(Path.Combine(destDir, name));
            plans.Add(new MovePlan(path, dest, category, isDir));
        }

        return plans;
    }

    /// <summary>이 이름이 어느 분류로 가는지. 없으면 null.</summary>
    public string? CategoryFor(string name, bool isFolder)
    {
        if (isFolder)
            return string.IsNullOrWhiteSpace(_s.OtherFolder) ? null : _s.OtherFolder.Trim();

        var ext = Path.GetExtension(name).ToLowerInvariant();
        if (string.IsNullOrEmpty(ext))
            return string.IsNullOrWhiteSpace(_s.OtherFolder) ? null : _s.OtherFolder.Trim();

        foreach (var r in _s.Rules)
        {
            if (!r.Enabled || string.IsNullOrWhiteSpace(r.Folder)) continue;
            if (r.ExtensionList.Contains(ext)) return r.Folder.Trim();
        }

        return string.IsNullOrWhiteSpace(_s.OtherFolder) ? null : _s.OtherFolder.Trim();
    }

    // ── 실행 ──────────────────────────────────────────────────
    /// <summary>계획대로 옮긴다. 옮긴 건수와 실패 목록을 돌려준다.</summary>
    public (int moved, List<string> errors) Execute(IEnumerable<MovePlan> plans)
    {
        var batch = new MoveBatch { At = DateTime.Now };
        var errors = new List<string>();

        foreach (var p in plans)
        {
            try
            {
                var dir = Path.GetDirectoryName(p.To);
                if (!string.IsNullOrEmpty(dir)) Directory.CreateDirectory(dir);

                // 계획을 세운 뒤에 같은 이름이 생겼을 수 있으니 한 번 더 확인
                var to = UniquePath(p.To);

                if (p.IsFolder) Directory.Move(p.From, to);
                else File.Move(p.From, to);

                batch.Moves.Add(new MoveRecord { From = p.From, To = to, IsFolder = p.IsFolder });
            }
            catch (Exception ex)
            {
                errors.Add($"{Path.GetFileName(p.From)} — {ex.Message}");
            }
        }

        if (batch.Moves.Count > 0) AppendLog(batch);
        return (batch.Moves.Count, errors);
    }

    // ── 되돌리기 ──────────────────────────────────────────────
    /// <summary>가장 최근에 옮긴 묶음을 제자리로 되돌린다.</summary>
    public (int restored, List<string> errors) UndoLast()
    {
        var errors = new List<string>();
        var batches = ReadLog();
        if (batches.Count == 0)
        {
            errors.Add("되돌릴 기록이 없습니다.");
            return (0, errors);
        }

        var last = batches[^1];
        var restored = 0;

        // 나중에 옮긴 것부터 되돌린다
        for (var i = last.Moves.Count - 1; i >= 0; i--)
        {
            var m = last.Moves[i];
            try
            {
                if (m.IsFolder ? !Directory.Exists(m.To) : !File.Exists(m.To))
                {
                    errors.Add($"{Path.GetFileName(m.To)} — 그 자리에 없습니다 (이미 옮기셨거나 지우셨습니다)");
                    continue;
                }

                var back = UniquePath(m.From);
                var dir = Path.GetDirectoryName(back);
                if (!string.IsNullOrEmpty(dir)) Directory.CreateDirectory(dir);

                if (m.IsFolder) Directory.Move(m.To, back);
                else File.Move(m.To, back);
                restored++;
            }
            catch (Exception ex)
            {
                errors.Add($"{Path.GetFileName(m.To)} — {ex.Message}");
            }
        }

        batches.RemoveAt(batches.Count - 1);
        WriteLog(batches);
        return (restored, errors);
    }

    public DateTime? LastBatchTime()
    {
        var b = ReadLog();
        return b.Count == 0 ? null : b[^1].At;
    }

    // ── 거들기 ────────────────────────────────────────────────
    /// <summary>같은 이름이 있으면 " (2)", " (3)" 을 붙여 비어 있는 이름을 찾는다.</summary>
    public static string UniquePath(string path)
    {
        if (!File.Exists(path) && !Directory.Exists(path)) return path;

        var dir = Path.GetDirectoryName(path) ?? "";
        var stem = Path.GetFileNameWithoutExtension(path);
        var ext = Path.GetExtension(path);

        for (var n = 2; n < 10000; n++)
        {
            var candidate = Path.Combine(dir, $"{stem} ({n}){ext}");
            if (!File.Exists(candidate) && !Directory.Exists(candidate)) return candidate;
        }
        return Path.Combine(dir, $"{stem} ({Guid.NewGuid():N}){ext}");
    }

    /// <summary>다른 프로그램이 쓰고 있는지. 열어 보고 바로 닫는다.</summary>
    private static bool IsLocked(string path)
    {
        try
        {
            using var fs = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, FileShare.None);
            return false;
        }
        catch (IOException) { return true; }
        catch (UnauthorizedAccessException) { return true; }
        catch { return false; }
    }

    // ── 기록 파일 ─────────────────────────────────────────────
    private static string LogDir => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "DownloadsTidy");

    private static string LogPath => Path.Combine(LogDir, "moves.json");

    /// <summary>되돌리기용 기록은 최근 20묶음만 둔다.</summary>
    private const int KeepBatches = 20;

    private static List<MoveBatch> ReadLog()
    {
        try
        {
            if (!File.Exists(LogPath)) return [];
            return JsonSerializer.Deserialize<List<MoveBatch>>(File.ReadAllText(LogPath)) ?? [];
        }
        catch { return []; }
    }

    private static void WriteLog(List<MoveBatch> batches)
    {
        try
        {
            Directory.CreateDirectory(LogDir);
            if (batches.Count > KeepBatches)
                batches = batches.Skip(batches.Count - KeepBatches).ToList();
            File.WriteAllText(LogPath, JsonSerializer.Serialize(batches));
        }
        catch { }
    }

    private static void AppendLog(MoveBatch batch)
    {
        var all = ReadLog();
        all.Add(batch);
        WriteLog(all);
    }
}
