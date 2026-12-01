import 'package:material_ui/material_ui.dart';

/// 확정 상수 — 개발 기획서 v8 기준.
///
/// 운영자가 관리자에서 바꿀 수 있어야 하는 값이므로(기획서 11장),
/// 실제 연동 시에는 서버에서 내려받아 이 값들을 덮어쓰는 구조로 바꾼다.

// ── 오지빙글 확률표 ──────────────────────────────────────────────
class BingleSlot {
  final int m; // 지급 마일리지
  final double p; // 확률 %
  const BingleSlot(this.m, this.p);
}

/// 합 100.0% · 이론 기댓값 2.65M
/// 10만 회 시뮬레이션 실측: 70.04 / 14.98 / 8.00 / 4.54 / 1.96 / 0.49%
const bingle = <BingleSlot>[
  BingleSlot(1, 70.0),
  BingleSlot(3, 15.0),
  BingleSlot(5, 8.0),
  BingleSlot(10, 4.5),
  BingleSlot(20, 2.0),
  BingleSlot(50, 0.5),
];

// ── 오지팡팡 단계 ────────────────────────────────────────────────
class PangTier {
  final int lv;
  final String name;
  final int m; // 지급 마일리지
  final Color tint;
  final String note;
  final int need; // 도달 점수
  const PangTier({
    required this.lv,
    required this.name,
    required this.m,
    required this.tint,
    required this.note,
    required this.need,
  });
}

/// 점수 기준 2안.
///
/// spec  — 개발 기획서 8.2 제안값
/// calib — 4,000판 시뮬레이션으로 목표 도달 비율(20/30/25/15/7/3%)에 맞춘 보정값
///
/// 제안값으로는 1단계 도달이 0.2%, 6단계가 28.3%로 쏠려 한 판 평균이
/// 23.48M까지 올라간다(목표 6.75M). 보정값은 평균 6.70M으로 맞는다.
///
/// 운영자 결정(2026-12-01): **보정값 적용 확정.**
/// 제안값은 비교용으로 남겨 두고, 관리자에서 전환할 수 있게 한다.
const pangNeedSpec = <int>[0, 600, 1200, 2200, 3400, 4800];
const pangNeedCalib = <int>[0, 2500, 3800, 5000, 6300, 7700];

const _pangBase = <List<Object>>[
  [1, '기본 과일', 1, Color(0xFFFFFFFF), '참여만 해도 도달'],
  [2, '얼음 과일', 3, Color(0xFFE6F4FF), '8칸이 얼음 — 두 번 맞춰야 터짐'],
  [3, '꿀 과일', 5, Color(0xFFFFF7DC), '7칸은 옮길 수 없음'],
  [4, '초코 블록', 10, Color(0xFFF0E2D6), '6칸이 길을 막음'],
  [5, '밤하늘 과일', 20, Color(0xFFDCE2F5), '연쇄 설계가 필요한 숙련자'],
  [6, '황금 과일', 50, Color(0xFFFFF3C4), '황금 5칸 맞추면 점수 2배 · MAX'],
];

/// 점수 기준표를 만든다. [useCalib] false면 기획서 제안값.
List<PangTier> buildPangTiers({bool useCalib = true}) {
  final need = useCalib ? pangNeedCalib : pangNeedSpec;
  return [
    for (var i = 0; i < _pangBase.length; i++)
      PangTier(
        lv: _pangBase[i][0] as int,
        name: _pangBase[i][1] as String,
        m: _pangBase[i][2] as int,
        tint: _pangBase[i][3] as Color,
        note: _pangBase[i][4] as String,
        need: need[i],
      ),
  ];
}

// ── 한도 ─────────────────────────────────────────────────────────
class Limit {
  Limit._();

  /// 기획서 7.2 — 하루 3회 = 빙글 2 + 팡팡 1
  static const bingleDaily = 2;
  static const pangDaily = 1;

  /// 게임별 월 150M · 합계 300M
  static const monthCapEach = 150;

  static const interestsMax = 3;

  /// 기획서 4.2 — 공모전 출품
  static const contestTitle = 30;
  static const contestBody = 500;
  static const contestPhotos = 3;

  /// 기획서 5.3 — 커뮤니티 글
  static const postBody = 1000;
  static const postPhotos = 5;

  /// 기획서 3.3 제안값 — 방문 인증 반경
  static const visitRadiusM = 100;

  /// 초과 시 REJECTED (기획서 8.2 원안 8,000점)
  ///
  /// 4,000판 시뮬레이션에서 정상 플레이의 2.1%가 8,000점을 넘고
  /// 최고 11,250점이 나왔다. 원안대로면 잘한 유저가 보상을 못 받는다.
  /// 운영자 결정(2026-12-01): **12,000점으로 상향.**
  static const pangScoreCeil = 12000;
}

// ── 오지팡팡 보드 ────────────────────────────────────────────────
/// 보드 크기.
///
/// 시안은 6×7, 개발 기획서 본문은 7×7로 서로 달랐다.
/// 운영자 결정(2026-12-01): **시안 기준 6×7.**
/// 시안과 기획서가 어긋나면 시안을 따른다.
class Board {
  Board._();

  static const cols = 6;
  static const rows = 7;
  static const cells = cols * rows;

  /// 과일 종류 수
  static const fruitKinds = 4;

  /// 한 판 제한 시간(초)
  static const seconds = 60;

  // 점수 규칙 — 웹 프로토타입에서 검증한 값
  /// 3개 매칭
  static const score3 = 30;

  /// 4개 매칭
  static const score4 = 60;

  /// 5개 이상 매칭
  static const score5 = 100;

  /// 연쇄 단계마다 더해지는 점수
  static const comboStep = 30;

  /// 황금 과일 배수
  static const goldMultiplier = 2;

  /// 얼음은 두 번 맞춰야 터진다
  static const iceHits = 2;

  // 단계별 방해 요소 개수 (기획서 8.1)
  static const iceCount = 8;
  static const honeyCount = 7;
  static const chocoCount = 6;
  static const goldCount = 5;
}

// ── 캐릭터 ───────────────────────────────────────────────────────
class CharInfo {
  final String id;
  final String name;
  final String desc;
  const CharInfo(this.id, this.name, this.desc);
}

/// 기획서 2.1 — 베리=곰 · 피노=펭귄 · 너구=너구리
/// 마스코트는 원본 이미지만 사용한다. 표정·포즈를 임의로 만들지 않는다.
const chars = <CharInfo>[
  CharInfo('BERRY', '베리', '곰 · 하와이안 셔츠'),
  CharInfo('PINO', '피노', '펭귄 · 노랑 후디'),
  CharInfo('NEOGU', '너구', '너구리 · 탐험 베스트'),
];

// ── 회원점 카테고리 ──────────────────────────────────────────────
/// 회원점 카테고리 25개 항목 업데이트본 중 일부. 전체 목록 [확인 필요]
const cats = <String>[
  '한식', '카페/베이커리', '분식', '양식', '중식',
  '일식', '주점', '치킨', '피자', '패스트푸드',
  '미용', '생활', '문화', '교육', '건강',
];

const catIcons = <String>[
  '🍚', '☕', '🍢', '🍝', '🥟',
  '🍣', '🍻', '🍗', '🍕', '🍔',
  '💈', '🧺', '🎬', '📚', '💪',
];
