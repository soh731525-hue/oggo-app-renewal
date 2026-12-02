using System.Globalization;
using System.IO;
using System.Text;
using OggoPromo.Models;
using OggoPromo.Services;

namespace OggoPromo.Templates;

/// <summary>
/// 테이블 POP — 100×150mm.
///
/// SVG 를 mm 단위로 짠다. viewBox 가 곧 mm 라서 일러스트레이터에서 열면
/// 실치수 그대로 들어온다. PNG·PDF 는 이 SVG 에서 뽑으므로 어긋날 일이 없다.
///
/// 보는 사람은 매장에 앉은 고객이다. 주문하고 기다리는 몇 초 안에 읽혀야 해서
/// 적립률 하나를 가장 큰 요소로 두고 나머지가 받치는 구성으로 간다.
///
/// 아래 좌표는 실제로 렌더해서 맞춘 값이다. 한글은 라틴 문자보다 글자 폭이
/// 두 배라 크기를 눈대중으로 잡으면 반드시 넘친다. Fit() 으로 폭을 재서 줄인다.
/// </summary>
public static class TablePopTemplate
{
    private const double W = 100;   // 재단 후 가로
    private const double H = 150;   // 재단 후 세로

    private static double Bleed => Brand.BleedMm;
    private static double Safe => Brand.SafeMm;
    private static double Content => W - Safe * 2;   // 글자가 들어갈 수 있는 폭

    public static double CanvasW(bool bleed) => bleed ? W + Bleed * 2 : W;
    public static double CanvasH(bool bleed) => bleed ? H + Bleed * 2 : H;

    public static string BuildSvg(StoreInfo store, PromoSettings settings)
    {
        var bleed = settings.IncludeBleed;
        var ox = bleed ? Bleed : 0;
        var oy = bleed ? Bleed : 0;
        var cw = CanvasW(bleed);
        var ch = CanvasH(bleed);
        var cx = ox + W / 2;

        var sb = new StringBuilder();
        sb.Append($"""
            <?xml version="1.0" encoding="UTF-8"?>
            <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{N(cw)}mm" height="{N(ch)}mm" viewBox="0 0 {N(cw)} {N(ch)}">
              <title>오지고랜드 테이블 POP — {X(store.Name)}</title>

            """);

        sb.Append(Rect(0, 0, cw, ch, Brand.White));

        // ── 상단 띠 ───────────────────────────────────────────
        // 재단여백 위쪽까지 덮어서 잘려도 흰 줄이 생기지 않게 한다
        sb.Append(Rect(0, 0, cw, oy + 26, Brand.Sky));

        var logo = EmbedLogo(settings.LogoPath, ox + Safe, oy + 8, 10);
        if (logo is not null) sb.Append(logo);
        else sb.Append(Text(Brand.Wordmark, ox + Safe, oy + 17.5, 9, Brand.Navy, "800"));

        const double badgeW = 26;
        var badgeX = ox + W - Safe - badgeW;
        sb.Append($"""  <rect x="{N(badgeX)}" y="{N(oy + 9.5)}" width="{N(badgeW)}" height="8.5" rx="4.25" fill="{Brand.Navy}"/>{"\n"}""");
        sb.Append(Text(Brand.StoreBadge, badgeX + badgeW / 2, oy + 15.4,
            Fit(Brand.StoreBadge, badgeW - 5, 4.6), Brand.White, "700", "middle"));

        // ── 적립률 — 이 페이지에서 가장 큰 요소 ────────────────
        sb.Append(Text(Brand.AccrualRate, cx, oy + 66, 34, Brand.Red, "900", "middle", -1.5));
        sb.Append(Text("적립됩니다", cx, oy + 80, 10.5, Brand.Navy, "800", "middle"));
        sb.Append(Text("결제하신 금액에서", cx, oy + 88,
            Fit("결제하신 금액에서", Content, 6.2), Brand.Ink2, "500", "middle"));

        // ── QR 과 가입 혜택 ───────────────────────────────────
        const double qs = 26;                       // 실인쇄 26mm — 최소 20mm 를 넘긴다
        var qx = ox + Safe;
        var qy = oy + 95;
        sb.Append(QrBlock(settings.QrUrlFor(store), qx, qy, qs));

        var boxX = qx + qs + 5;
        var boxW = ox + W - Safe - boxX;
        var boxInner = boxW - 8;                    // 좌우 4mm 씩 비운다
        sb.Append($"""  <rect x="{N(boxX)}" y="{N(qy)}" width="{N(boxW)}" height="{N(qs)}" rx="4" fill="{Brand.Yellow}"/>{"\n"}""");

        var bcx = boxX + boxW / 2;
        sb.Append(Text("가입하면", bcx, qy + 8, Fit("가입하면", boxInner, 6.2), Brand.Ink, "700", "middle"));
        var bonus = $"{Brand.JoinBonus} 마일리지";
        sb.Append(Text(bonus, bcx, qy + 16.2, Fit(bonus, boxInner, 7.6), Brand.Red, "900", "middle"));
        sb.Append(Text("바로 드려요", bcx, qy + 22.8, Fit("바로 드려요", boxInner, 6.2), Brand.Ink, "700", "middle"));

        const string cap = "휴대폰으로 QR을 찍어주세요";
        sb.Append(Text(cap, cx, qy + qs + 5, Fit(cap, Content, 5), Brand.Ink2, "500", "middle"));

        // ── 바닥 띠 ───────────────────────────────────────────
        var footTop = oy + H - 17;
        sb.Append(Rect(0, footTop, cw, ch - footTop, Brand.Navy));

        var line1 = $"{Brand.UseUnit}부터 현금처럼 쓸 수 있어요";
        sb.Append(Text(line1, cx, footTop + 7.5, Fit(line1, Content, 6.4), Brand.White, "700", "middle"));

        var line2 = store.Name;
        if (!string.IsNullOrWhiteSpace(store.Phone)) line2 += $"  ·  {store.Phone}";
        sb.Append(Text(line2, cx, footTop + 13.5, Fit(line2, Content, 4.8), "#AFC3E8", "500", "middle"));

        if (bleed) sb.Append(CropMarks(ox, oy));

        sb.Append("</svg>\n");
        return sb.ToString();
    }

    // ── 글자 폭 맞추기 ────────────────────────────────────────
    /// <summary>
    /// 글자 폭의 합을 em 단위로 어림한다.
    /// 한글은 글자 하나가 1em 을 꽉 채우고, 라틴·숫자는 그 절반쯤이다.
    /// </summary>
    private static double Em(string s)
    {
        var total = 0.0;
        foreach (var c in s)
        {
            if ((c >= 0xAC00 && c <= 0xD7A3) || (c >= 0x3130 && c <= 0x318F)) total += 1.0;
            else if (c == ' ') total += 0.3;
            else if (c is '·' or ',' or '.' or '%') total += 0.35;
            else total += 0.58;
        }
        return total;
    }

    /// <summary>maxWidth(mm) 안에 들어가는 가장 큰 크기. want 보다 크게 키우지는 않는다.</summary>
    private static double Fit(string s, double maxWidth, double want, double floor = 3.0)
    {
        var em = Em(s);
        if (em <= 0) return want;
        var needed = em * want;
        if (needed <= maxWidth) return want;
        return Math.Max(floor, Math.Round(maxWidth / em, 2));
    }

    // ── 부품 ──────────────────────────────────────────────────
    private static string Rect(double x, double y, double w, double h, string fill) =>
        $"""  <rect x="{N(x)}" y="{N(y)}" width="{N(w)}" height="{N(h)}" fill="{fill}"/>{"\n"}""";

    private static string Text(string content, double x, double y, double size,
                               string fill, string weight = "400", string anchor = "start",
                               double letterSpacing = 0)
    {
        var ls = Math.Abs(letterSpacing) > 0.001 ? $""" letter-spacing="{N(letterSpacing)}" """ : " ";
        return $"""  <text x="{N(x)}" y="{N(y)}" font-family="{Brand.BodyFont}" font-size="{N(size)}" font-weight="{weight}" fill="{fill}" text-anchor="{anchor}"{ls}xml:space="preserve">{X(content)}</text>{"\n"}""";
    }

    /// <summary>QR 을 흰 바탕 위에 그린다. 바깥 여백(quiet zone) 4모듈을 확보한다.</summary>
    private static string QrBlock(string url, double x, double y, double size)
    {
        var sb = new StringBuilder();
        sb.Append(Rect(x, y, size, size, Brand.White));

        bool[,] m;
        try { m = QrMaker.Matrix(url); }
        catch
        {
            // QR 이 실패해도 판은 나와야 한다 — 눈에 띄게 표시만 남긴다
            sb.Append(Text("QR 생성 실패", x + size / 2, y + size / 2, 4, Brand.Red, "700", "middle"));
            return sb.ToString();
        }

        var n = m.GetLength(0);
        const int quiet = 4;
        var unit = size / (n + quiet * 2);
        var gx = x + unit * quiet;
        var gy = y + unit * quiet;

        sb.Append($"""  <g fill="{Brand.Ink}" shape-rendering="crispEdges">{"\n"}""");
        for (var r = 0; r < n; r++)
        {
            var c = 0;
            while (c < n)
            {
                if (!m[r, c]) { c++; continue; }
                var start = c;
                while (c < n && m[r, c]) c++;
                // 이어진 모듈은 사각형 하나로 합친다 — 파일이 가벼워진다
                sb.Append($"""    <rect x="{N(gx + start * unit)}" y="{N(gy + r * unit)}" width="{N((c - start) * unit)}" height="{N(unit)}"/>{"\n"}""");
            }
        }
        sb.Append("  </g>\n");
        return sb.ToString();
    }

    private static string CropMarks(double ox, double oy)
    {
        var sb = new StringBuilder();
        sb.Append($"""  <g stroke="{Brand.Ink}" stroke-width="0.2" fill="none">{"\n"}""");
        const double len = 2.2;
        (double X, double Y)[] corners = [(ox, oy), (ox + W, oy), (ox, oy + H), (ox + W, oy + H)];
        foreach (var (px, py) in corners)
        {
            var dx = px <= ox + 0.01 ? -1 : 1;
            var dy = py <= oy + 0.01 ? -1 : 1;
            sb.Append($"""    <path d="M {N(px + dx * 0.6)} {N(py)} L {N(px + dx * (0.6 + len))} {N(py)}"/>{"\n"}""");
            sb.Append($"""    <path d="M {N(px)} {N(py + dy * 0.6)} L {N(px)} {N(py + dy * (0.6 + len))}"/>{"\n"}""");
        }
        sb.Append("  </g>\n");
        return sb.ToString();
    }

    /// <summary>로고 파일을 data URI 로 끼워 넣는다. 비율은 건드리지 않는다.</summary>
    private static string? EmbedLogo(string path, double x, double y, double height)
    {
        if (string.IsNullOrWhiteSpace(path) || !File.Exists(path)) return null;

        var mime = Path.GetExtension(path).ToLowerInvariant() switch
        {
            ".png" => "image/png",
            ".jpg" or ".jpeg" => "image/jpeg",
            _ => null,                       // SVG 로고는 아직 — 글자 워드마크로 대신한다
        };
        if (mime is null) return null;

        try
        {
            var b64 = Convert.ToBase64String(File.ReadAllBytes(path));
            // 로고 왜곡 금지 규정 때문에 높이만 지정하고 가로는 비율에 맡긴다
            return $"""  <image x="{N(x)}" y="{N(y)}" height="{N(height)}" xlink:href="data:{mime};base64,{b64}" preserveAspectRatio="xMinYMid meet"/>{"\n"}""";
        }
        catch { return null; }
    }

    private static string N(double v) => v.ToString("0.###", CultureInfo.InvariantCulture);

    private static string X(string s) => s
        .Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
        .Replace("\"", "&quot;").Replace("'", "&apos;");
}
