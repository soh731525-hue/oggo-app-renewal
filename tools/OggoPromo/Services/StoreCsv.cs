using System.IO;
using System.Text;
using OggoPromo.Models;

namespace OggoPromo.Services;

/// <summary>
/// 매장 목록 CSV 를 읽는다.
///
/// 머리글 이름으로 열을 찾으므로 열 순서가 달라도 된다.
/// 오지스토어 리스트에서 내려받은 파일을 그대로 넣을 수 있게 흔한 이름을 모두 본다.
/// </summary>
public static class StoreCsv
{
    private static readonly string[] NameKeys = ["매장명", "상호", "상호명", "점포명", "name", "store"];
    private static readonly string[] CodeKeys = ["매장코드", "코드", "가맹점코드", "회원점코드", "code", "storecode"];
    private static readonly string[] PhoneKeys = ["전화", "전화번호", "연락처", "phone", "tel"];
    private static readonly string[] AddrKeys = ["주소", "소재지", "address", "addr"];
    private static readonly string[] CatKeys = ["업종", "카테고리", "분류", "category"];

    public static List<StoreInfo> Read(string path, out List<string> problems)
    {
        problems = [];
        var stores = new List<StoreInfo>();

        var lines = ReadAllLines(path);
        if (lines.Count < 2)
        {
            problems.Add("내용이 없습니다. 첫 줄은 머리글, 둘째 줄부터 매장이어야 합니다.");
            return stores;
        }

        var header = SplitCsvLine(lines[0]).Select(h => h.Trim().ToLowerInvariant().Replace(" ", "")).ToList();

        int Find(string[] keys)
        {
            for (var i = 0; i < header.Count; i++)
                if (keys.Any(k => header[i] == k.ToLowerInvariant())) return i;
            // 정확히 맞는 게 없으면 포함되는 것으로
            for (var i = 0; i < header.Count; i++)
                if (keys.Any(k => header[i].Contains(k.ToLowerInvariant()))) return i;
            return -1;
        }

        var iName = Find(NameKeys);
        if (iName < 0)
        {
            problems.Add($"매장명 열을 찾지 못했습니다. 머리글에 {string.Join(" 또는 ", NameKeys.Take(3))} 중 하나가 있어야 합니다.");
            return stores;
        }

        var iCode = Find(CodeKeys);
        var iPhone = Find(PhoneKeys);
        var iAddr = Find(AddrKeys);
        var iCat = Find(CatKeys);

        for (var r = 1; r < lines.Count; r++)
        {
            if (string.IsNullOrWhiteSpace(lines[r])) continue;
            var cells = SplitCsvLine(lines[r]);

            string Cell(int i) => i >= 0 && i < cells.Count ? cells[i].Trim() : "";

            var s = new StoreInfo
            {
                Name = Cell(iName),
                Code = Cell(iCode),
                Phone = Cell(iPhone),
                Address = Cell(iAddr),
                Category = Cell(iCat),
            };

            if (!s.IsValid) { problems.Add($"{r + 1}번째 줄 — 매장명이 비어 있어 건너뜁니다."); continue; }
            stores.Add(s);
        }

        return stores;
    }

    /// <summary>엑셀에서 저장한 한글 CSV 는 보통 CP949 라 UTF-8 로 읽으면 깨진다.</summary>
    private static List<string> ReadAllLines(string path)
    {
        var bytes = File.ReadAllBytes(path);

        // BOM 이 있으면 UTF-8
        if (bytes.Length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF)
            return [.. Encoding.UTF8.GetString(bytes, 3, bytes.Length - 3).Split('\n').Select(l => l.TrimEnd('\r'))];

        var utf8 = new UTF8Encoding(false, throwOnInvalidBytes: true);
        try
        {
            return [.. utf8.GetString(bytes).Split('\n').Select(l => l.TrimEnd('\r'))];
        }
        catch (DecoderFallbackException)
        {
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
            var cp949 = Encoding.GetEncoding(949);
            return [.. cp949.GetString(bytes).Split('\n').Select(l => l.TrimEnd('\r'))];
        }
    }

    /// <summary>따옴표 안의 쉼표를 지킨다.</summary>
    private static List<string> SplitCsvLine(string line)
    {
        var cells = new List<string>();
        var cur = new StringBuilder();
        var quoted = false;

        for (var i = 0; i < line.Length; i++)
        {
            var c = line[i];
            if (quoted)
            {
                if (c == '"')
                {
                    if (i + 1 < line.Length && line[i + 1] == '"') { cur.Append('"'); i++; }
                    else quoted = false;
                }
                else cur.Append(c);
            }
            else
            {
                if (c == '"') quoted = true;
                else if (c == ',') { cells.Add(cur.ToString()); cur.Clear(); }
                else cur.Append(c);
            }
        }
        cells.Add(cur.ToString());
        return cells;
    }
}
