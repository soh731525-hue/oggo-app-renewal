import 'package:material_ui/material_ui.dart';

/// 오지고랜드 디자인 토큰
///
/// 값은 12월 시안 픽셀에서 직접 샘플링한 것이다. 임의로 바꾸지 않는다.
/// 웹 프로토타입(app.html)의 CSS 변수와 1:1로 대응한다.
class T {
  T._();

  // ── 브랜드 보라 ────────────────────────────────────────────────
  /// 출석 버튼 · 메인 보라
  static const navy = Color(0xFF827EEF);

  /// 3D 두께(아래 그림자 면)
  static const navyD = Color(0xFF5B55D8);

  /// 3D 윗면(그라데이션 상단)
  static const navyL = Color(0xFF9A96F5);

  /// 관심 업종 카드
  static const navyCard = Color(0xFF5351E3);

  /// 헤드라인
  static const deep = Color(0xFF1E2245);

  // ── 포인트 ────────────────────────────────────────────────────
  static const yellow = Color(0xFFFFD84D);

  /// 빙글 카드 하단
  static const orange = Color(0xFFFF9B33);

  /// 빙글 카드 상단
  static const orangeL = Color(0xFFFFCA82);
  static const orangeD = Color(0xFFE07C00);

  /// 팡팡 카드 상단
  static const blueL = Color(0xFFA9D6FD);

  /// 팡팡 카드 하단
  static const blue = Color(0xFF63A8F5);

  /// 미션 진행바
  static const mbar = Color(0xFFFFD281);

  static const green = Color(0xFF3FCB6B);

  /// 강조 — 핵심 수치
  static const red = Color(0xFFE8332A);

  /// 좋아요 (기획서 지정)
  static const heart = Color(0xFFFB4501);

  // ── 글자 ──────────────────────────────────────────────────────
  static const ink = Color(0xFF1E2245);
  static const ink2 = Color(0xFF6A72A0);
  static const ink3 = Color(0xFF9AA1C4);

  // ── 면 ────────────────────────────────────────────────────────
  static const line = Color(0xFFE6E8F7);

  /// 계절 바탕 (겨울)
  static const bg = Color(0xFFEDEAFF);
  static const bg2 = Color(0xFFF7F8FE);
  static const white = Color(0xFFFFFFFF);

  /// 비활성 버튼
  static const grayBtn = Color(0xFFC9CFDC);
  static const grayBtnD = Color(0xFFAEB6C7);
  static const grayInk = Color(0xFF8A92A6);

  /// 흰 버튼 두께
  static const whiteD = Color(0xFFD4D9E6);

  /// 탭 바탕
  static const tabBg = Color(0xFFE7EEF9);

  // ── 치수 ──────────────────────────────────────────────────────
  static const r = 20.0;
  static const rBtn = 16.0;
  static const rBtnSm = 10.0;

  /// 폰 기준 폭 — 시안 기준
  static const designWidth = 390.0;

  // ── 배경 그라데이션 ────────────────────────────────────────────
  /// 시안: 위 분홍기 도는 연보라 하늘 → 아래 흰 눈밭
  static const phoneBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFE8DCF4),
      Color(0xFFE4E0F8),
      bg,
      Color(0xFFF2F0FF),
      Color(0xFFFBFAFF),
    ],
    stops: [0.0, 0.22, 0.46, 0.72, 1.0],
  );

  // ── 3D 그림자 ─────────────────────────────────────────────────
  /// 흰 카드 (.c)
  static const cardShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x126C5CE7),
      offset: Offset(0, 3),
    ),
    BoxShadow(
      color: Color(0x1C5050A0),
      offset: Offset(0, 8),
      blurRadius: 20,
    ),
  ];

  /// 보라 카드 (.c-navy)
  static const cardNavyShadow = <BoxShadow>[
    BoxShadow(
      color: navyD,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x524A3BC4),
      offset: Offset(0, 12),
      blurRadius: 26,
    ),
  ];

  /// 보라 카드 그라데이션
  static const cardNavyGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7B6BEE), Color(0xFF5B4FD6), Color(0xFF5143CC)],
    stops: [0.0, 0.55, 1.0],
  );

  // ── 글자 스타일 ───────────────────────────────────────────────
  static const h1 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.7,
    color: deep,
    height: 1.2,
  );

  static const h2 = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.4,
    color: deep,
    height: 1.25,
  );

  static const body = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    color: ink2,
    height: 1.5,
  );

  static const bodyStrong = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: ink,
    height: 1.45,
  );

  static const small = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    color: ink3,
    height: 1.35,
  );

  static const btn = TextStyle(
    fontSize: 15.5,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.1,
  );

  static const btnSm = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.1,
  );

  /// 마일리지 숫자 — 시안은 숫자를 굵게 크게 쓴다
  /// (이름을 num 으로 두면 내장 타입과 겹치므로 numBig)
  static const numBig = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w900,
    letterSpacing: -1,
    height: 1.1,
  );
}
