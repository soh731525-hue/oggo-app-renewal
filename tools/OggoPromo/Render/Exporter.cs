using System.IO;
using SkiaSharp;
using Svg.Skia;

namespace OggoPromo.Render;

/// <summary>
/// SVG 하나에서 세 가지를 뽑는다.
///   .svg  일러스트레이터 편집용 (벡터·텍스트 그대로)
///   .pdf  인쇄소 입고용 (벡터)
///   .png  미리보기·사내 공유용 (300dpi)
///
/// SVG 의 좌표 단위가 mm 라서 배율만 맞추면 실치수가 그대로 나온다.
/// </summary>
public static class Exporter
{
    private const float MmPerInch = 25.4f;

    /// <summary>SVG 문자열을 그림으로 읽는다. 실패하면 null.</summary>
    public static SKPicture? Load(string svgText)
    {
        var svg = new SKSvg();
        return svg.FromSvg(svgText);
    }

    public static void WriteSvg(string svgText, string path)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        File.WriteAllText(path, svgText, new System.Text.UTF8Encoding(false));
    }

    /// <summary>PNG 로 내보낸다. widthMm·heightMm 는 SVG 의 실치수.</summary>
    public static void WritePng(SKPicture picture, double widthMm, double heightMm, string path, int dpi)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);

        var scale = dpi / MmPerInch;
        var w = (int)Math.Ceiling(widthMm * scale);
        var h = (int)Math.Ceiling(heightMm * scale);

        using var surface = SKSurface.Create(new SKImageInfo(w, h, SKColorType.Rgba8888, SKAlphaType.Premul));
        var canvas = surface.Canvas;
        canvas.Clear(SKColors.White);
        canvas.Scale(scale);
        canvas.DrawPicture(picture);
        canvas.Flush();

        using var image = surface.Snapshot();
        using var data = image.Encode(SKEncodedImageFormat.Png, 100);
        using var fs = File.Create(path);
        data.SaveTo(fs);
    }

    /// <summary>PDF 로 내보낸다. 벡터가 유지돼 인쇄소에서 그대로 쓸 수 있다.</summary>
    public static void WritePdf(SKPicture picture, double widthMm, double heightMm, string path)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);

        // PDF 는 포인트(1/72인치) 단위를 쓴다
        const float ptPerMm = 72f / MmPerInch;
        var w = (float)(widthMm * ptPerMm);
        var h = (float)(heightMm * ptPerMm);

        using var stream = new SKFileWStream(path);
        using var doc = SKDocument.CreatePdf(stream, 72f);
        var canvas = doc.BeginPage(w, h);
        canvas.Scale(ptPerMm);
        canvas.DrawPicture(picture);
        doc.EndPage();
        doc.Close();
    }
}
