namespace OggoPromo.Models;

/// <summary>
/// 브랜드 고정값.
///
/// 핵심 수치와 색은 프로그램에 박아 둔다. 담당자가 화면에서 바꿀 수 없다.
/// 매장이 늘어날수록 수치가 제각각이 되는 게 제일 큰 사고라서 그렇다.
/// 바꿔야 할 일이 생기면 코드를 고치고 다시 배포한다.
/// </summary>
public static class Brand
{
    // ── 핵심 수치 (변경 금지) ─────────────────────────────────
    /// <summary>고객 적립률</summary>
    public const string AccrualRate = "3%";

    /// <summary>마일리지 사용 단위</summary>
    public const string UseUnit = "5,000원";

    /// <summary>신규 가입 시 고객이 받는 마일리지</summary>
    public const string JoinBonus = "2,000";

    // ── 색 (CMYK 인쇄를 고려한 값) ────────────────────────────
    /// <summary>브랜드 네이비블루 — 헤드라인·본문</summary>
    public const string Navy = "#1B3F94";

    /// <summary>강조 빨강 — 핵심 수치. (주황은 쓰지 않는다)</summary>
    public const string Red = "#E8332A";

    /// <summary>배경 스카이블루</summary>
    public const string Sky = "#CFE8F7";

    /// <summary>포인트 옐로우 — 혜택 박스</summary>
    public const string Yellow = "#FFE800";

    public const string Ink = "#1B2440";
    public const string Ink2 = "#5A6A8C";
    public const string White = "#FFFFFF";

    // ── 글꼴 ──────────────────────────────────────────────────
    /// <summary>
    /// 헤드라인용. 에스코어드림 Black 이 있으면 그걸 쓰고, 없으면 차례로 내려간다.
    /// 윈도우에는 맑은 고딕이 항상 있으므로 최소한 깨지지는 않는다.
    /// </summary>
    public const string HeadlineFont =
        "'S-Core Dream 9Black','에스코어드림 9Black','Pretendard SemiBold','Noto Sans KR','Malgun Gothic',sans-serif";

    public const string BodyFont =
        "'Pretendard','Noto Sans KR','Malgun Gothic',sans-serif";

    // ── 인쇄 규격 ─────────────────────────────────────────────
    /// <summary>재단여백 (mm)</summary>
    public const double BleedMm = 3.0;

    /// <summary>텍스트는 재단선에서 이만큼 안쪽에 (mm)</summary>
    public const double SafeMm = 5.0;

    /// <summary>QR 실인쇄 최소 크기 (mm)</summary>
    public const double QrMinMm = 20.0;

    /// <summary>내보낼 PNG 해상도</summary>
    public const int Dpi = 300;

    // ── 문구 ──────────────────────────────────────────────────
    public const string StoreBadge = "오지고 스토어";
    public const string Wordmark = "오지고랜드";
    public const string CustomerCenter = "고객센터 02-6949-2587";
}
