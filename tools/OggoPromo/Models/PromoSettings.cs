using System.IO;
using System.Text.Json;

namespace OggoPromo.Models;

public sealed class PromoSettings
{
    /// <summary>
    /// QR 이 가리킬 주소. {code} 자리에 매장 코드가 들어간다.
    /// 매장별 전용 QR 이 아니면 {code} 없이 공통 주소를 쓰면 된다. [확인 필요]
    /// </summary>
    public string QrUrlTemplate { get; set; } = "https://ogplatform.kr/join?store={code}";

    /// <summary>로고 파일 경로 (SVG 또는 PNG). 비우면 글자 워드마크로 대신 찍는다.</summary>
    public string LogoPath { get; set; } = "";

    /// <summary>산출물을 저장할 폴더</summary>
    public string OutputFolder { get; set; } = "";

    /// <summary>쓸 레이아웃</summary>
    public string Layout { get; set; } = "A";

    public bool ExportSvg { get; set; } = true;
    public bool ExportPng { get; set; } = true;
    public bool ExportPdf { get; set; } = true;

    /// <summary>재단여백과 재단선 표시를 넣을지. 인쇄소 입고용이면 켠다.</summary>
    public bool IncludeBleed { get; set; } = true;

    private static string Dir => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "OggoPromo");

    private static string FilePath => Path.Combine(Dir, "settings.json");

    private static readonly JsonSerializerOptions Opts = new()
    {
        WriteIndented = true,
        Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
    };

    public static PromoSettings Load()
    {
        try
        {
            if (File.Exists(FilePath))
                return JsonSerializer.Deserialize<PromoSettings>(File.ReadAllText(FilePath), Opts) ?? new();
        }
        catch { }
        return new PromoSettings();
    }

    public void Save()
    {
        try
        {
            Directory.CreateDirectory(Dir);
            File.WriteAllText(FilePath, JsonSerializer.Serialize(this, Opts));
        }
        catch { }
    }

    public string ResolvedOutput =>
        string.IsNullOrWhiteSpace(OutputFolder)
            ? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), "오지고랜드 판촉물")
            : OutputFolder;

    public string QrUrlFor(StoreInfo s) =>
        QrUrlTemplate.Replace("{code}", Uri.EscapeDataString(s.Code ?? ""));
}
