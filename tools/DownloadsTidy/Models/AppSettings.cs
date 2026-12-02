using System.IO;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace DownloadsTidy.Models;

/// <summary>분류 규칙 한 줄. 확장자 목록이 한 폴더로 간다.</summary>
public sealed class Rule
{
    /// <summary>옮겨 갈 폴더 이름 (감시 폴더 아래)</summary>
    public string Folder { get; set; } = "";

    /// <summary>쉼표로 구분한 확장자. 점은 있어도 없어도 된다.</summary>
    public string Extensions { get; set; } = "";

    public bool Enabled { get; set; } = true;

    [JsonIgnore]
    public IEnumerable<string> ExtensionList =>
        Extensions.Split([',', ' ', ';'], StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
                  .Select(e => e.StartsWith('.') ? e.ToLowerInvariant() : "." + e.ToLowerInvariant());
}

public sealed class AppSettings
{
    /// <summary>감시할 폴더. 비어 있으면 사용자 다운로드 폴더.</summary>
    public string WatchFolder { get; set; } = "";

    /// <summary>파일이 생기면 자동으로 정리할지</summary>
    public bool AutoOrganize { get; set; }

    /// <summary>분류 폴더 안에 연-월 하위 폴더를 둘지 (문서/2026-12)</summary>
    public bool UseMonthSubfolder { get; set; }

    /// <summary>규칙에 없는 확장자를 모아 둘 폴더. 비우면 건드리지 않는다.</summary>
    public string OtherFolder { get; set; } = "기타";

    /// <summary>폴더도 옮길지. 기본은 파일만.</summary>
    public bool MoveFolders { get; set; }

    /// <summary>이 분 수보다 최근에 받은 파일은 건드리지 않는다.</summary>
    public int MinAgeMinutes { get; set; } = 1;

    /// <summary>창을 닫으면 트레이로 내려가 계속 감시할지</summary>
    public bool MinimizeToTray { get; set; } = true;

    public List<Rule> Rules { get; set; } = [];

    // ── 저장 위치 ─────────────────────────────────────────────
    private static string Dir => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
        "DownloadsTidy");

    private static string FilePath => Path.Combine(Dir, "settings.json");

    private static readonly JsonSerializerOptions JsonOpts = new()
    {
        WriteIndented = true,
        Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
    };

    public static AppSettings Load()
    {
        try
        {
            if (File.Exists(FilePath))
            {
                var s = JsonSerializer.Deserialize<AppSettings>(File.ReadAllText(FilePath), JsonOpts);
                if (s is not null)
                {
                    if (s.Rules.Count == 0) s.Rules = DefaultRules();
                    return s;
                }
            }
        }
        catch
        {
            // 설정이 깨졌으면 기본값으로 시작한다. 사용자 파일은 건드리지 않는다.
        }
        return new AppSettings { Rules = DefaultRules() };
    }

    public void Save()
    {
        try
        {
            Directory.CreateDirectory(Dir);
            File.WriteAllText(FilePath, JsonSerializer.Serialize(this, JsonOpts));
        }
        catch
        {
            // 저장 실패는 조용히 넘어간다 — 정리 기능 자체는 계속 동작해야 한다
        }
    }

    public string ResolvedWatchFolder =>
        string.IsNullOrWhiteSpace(WatchFolder) ? DefaultDownloads() : WatchFolder;

    public static string DefaultDownloads()
    {
        // KNOWNFOLDERID 없이 가장 무난한 경로
        var profile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        var dl = Path.Combine(profile, "Downloads");
        return Directory.Exists(dl) ? dl : profile;
    }

    /// <summary>처음 실행할 때 깔리는 규칙. 한국에서 흔한 확장자 위주로.</summary>
    public static List<Rule> DefaultRules() =>
    [
        new() { Folder = "이미지",   Extensions = "jpg, jpeg, png, gif, webp, bmp, heic, svg, ico, tif, tiff" },
        new() { Folder = "문서",     Extensions = "pdf, doc, docx, hwp, hwpx, txt, rtf, md, odt" },
        new() { Folder = "표·데이터", Extensions = "xls, xlsx, csv, tsv, ods, json, xml" },
        new() { Folder = "발표자료", Extensions = "ppt, pptx, key, odp" },
        new() { Folder = "압축",     Extensions = "zip, 7z, rar, tar, gz, bz2, alz, egg" },
        new() { Folder = "설치파일", Extensions = "exe, msi, apk, dmg, pkg, deb, rpm, appx" },
        new() { Folder = "영상",     Extensions = "mp4, mov, avi, mkv, wmv, webm, flv, m4v" },
        new() { Folder = "음악",     Extensions = "mp3, wav, flac, m4a, aac, ogg, wma" },
        new() { Folder = "글꼴",     Extensions = "ttf, otf, woff, woff2, eot" },
        new() { Folder = "디자인",   Extensions = "psd, ai, sketch, fig, xd, indd, eps" },
        new() { Folder = "코드",     Extensions = "cs, js, ts, py, java, cpp, c, h, sql, sh, ps1, html, css, dart, razor, cshtml" },
    ];
}
