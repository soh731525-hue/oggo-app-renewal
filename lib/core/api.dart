import 'dart:math';

import 'constants.dart';
import 'models.dart';

/// ════════════════════════════════════════════════════════════════
/// API 연동 지점
/// ────────────────────────────────────────────────────────────────
/// 이 파일의 함수 본문만 실제 서버 호출로 교체하면 된다.
/// 화면 코드는 건드릴 필요가 없다.
///
/// 교체 순서
///   1. http 패키지를 pubspec에 추가
///   2. _base 를 실제 API 주소로
///   3. 각 함수의 return 문을 http 호출 + fromJson 으로 교체
/// ════════════════════════════════════════════════════════════════
abstract class Api {
  // ignore: unused_field
  static const _base = 'https://api.ogplatform.kr'; // [확인 필요]

  /// GET /me — 프로필 · 마일리지 · 티켓
  static Future<Me> getMe() async => const Me(
        nickname: '오지러',
        mileage: 12400,
        tickets: 7,
        character: 'BERRY',
        sharers: 3,
        totalAttend: 41,
      );

  /// GET /myland — 출석 · 연속일 · 게임 사용량
  static Future<MylandState> getMyland() async => const MylandState(
        attendedToday: false,
        streak: 6,
        bingle: GameUse(todayUsed: 0, monthM: 0),
        pangpang: GameUse(todayUsed: 0, monthM: 0),
      );

  /// POST /attend — 출석. 지급 티켓 수는 서버가 결정한다.
  /// 7일마다 보너스 1장 (기획서 6.2)
  static Future<AttendResult> attend(int streak) async {
    final bonus = (streak + 1) % 7 == 0 ? 1 : 0;
    return AttendResult(ok: true, tickets: 1 + bonus, bonus: bonus);
  }

  /// POST /games/bingle/spin
  ///
  /// 서버가 멈출 칸을 먼저 결정해서 내려준다(기획서 명시).
  /// 앱은 그 칸에 맞춰 멈추는 연출만 한다.
  /// 아래 추첨 로직은 서버로 옮겨야 하는 부분이다.
  static Future<SpinResult> bingleSpin(int remainM) async {
    final r = _rnd.nextDouble() * 100;
    var acc = 0.0;
    var idx = 0;
    for (var i = 0; i < bingle.length; i++) {
      acc += bingle[i].p;
      if (r < acc) {
        idx = i;
        break;
      }
    }
    final face = bingle[idx].m;
    return SpinResult(
      slot: idx,
      face: face,
      paid: min(face, remainM), // 남은 한도만큼만 지급
    );
  }

  /// POST /games/pangpang/finish — 점수와 도달 단계를 올리고 보상 확정
  static Future<PangResult> pangFinish(
    int score,
    int stage,
    int remainM, {
    required List<PangTier> tiers,
  }) async {
    final face = stage >= 1 ? tiers[stage - 1].m : 0;
    return PangResult(
      paid: min(face, remainM),
      face: face,
      stage: stage,
      score: score,
    );
  }

  // ── 오지파크 ───────────────────────────────────────────────────
  /// GET /ogpark/events — 실제로는 페이지네이션 필요
  static Future<List<EventItem>> getEvents() async => _dummyEvents;

  /// GET /ogpark/contests
  static Future<List<ContestItem>> getContests() async => _dummyContests;

  /// GET /ogpark/posts?cat=
  static Future<List<PostItem>> getPosts(String cat) async =>
      cat == '전체' ? _dummyPosts : _dummyPosts.where((p) => p.cat == cat).toList();

  /// GET /ogpark/contests/:id/entries
  static Future<List<EntryItem>> getEntries(String contestId) async =>
      _dummyEntries;

  /// GET /notifications
  static Future<List<NotiItem>> getNotis() async => _dummyNotis;

  /// POST /ogpark/events/:id/enter
  static Future<bool> enterEvent(String id) async => true;

  /// POST /ogpark/contests/:id/submit — 공모전마다 1인 1회
  static Future<bool> submitContest(String id, String body) async => true;

  /// POST /reviews — 포토리뷰 등록 시 티켓 1장
  static Future<int> postReview({
    required String store,
    required String body,
    required int photos,
  }) async =>
      1;

  /// PUT /me/character
  static Future<bool> setCharacter(String id) async => true;

  /// PUT /me/interests — 최대 3개
  static Future<bool> setInterests(List<String> list) async => true;

  static final _rnd = Random();
}

// ════════════════════════════════════════════════════════════════
// 더미 데이터 — 서버 연동 시 지운다
// ════════════════════════════════════════════════════════════════

const _dummyEvents = <EventItem>[
  EventItem(
    id: 'e1',
    type: EventType.accrue,
    title: '12월 겨울 적립 이벤트',
    period: '12.01 ~ 12.31',
    state: '진행 중',
    reward: '기간 중 적립하면 자동 참여',
    desc: '겨울 동안 회원점에서 적립하시면 따로 하실 것 없이 자동으로 참여돼요.',
  ),
  EventItem(
    id: 'e2',
    type: EventType.visit,
    title: '새로 생긴 회원점 방문 인증',
    period: '12.05 ~ 12.20',
    state: '진행 중',
    reward: '방문 1곳당 500M',
    desc: '매장 가까이에서 인증하면 바로 마일리지를 받아요.',
  ),
  EventItem(
    id: 'e3',
    type: EventType.apply,
    title: '연말 커피 기프티콘 응모',
    period: '12.01 ~ 12.08',
    state: '마감 임박',
    reward: '커피 기프티콘 100명',
    desc: '응모하기를 한 번 누르면 끝이에요. 결과는 이벤트 안내에서 확인하실 수 있어요.',
  ),
  EventItem(
    id: 'e4',
    type: EventType.apply,
    title: '11월 가을 응모 이벤트',
    period: '11.01 ~ 11.30',
    state: '종료',
    reward: '당첨 발표 완료',
    desc: '종료된 이벤트예요.',
  ),
];

const _dummyContests = <ContestItem>[
  ContestItem(
    id: 'c1',
    title: '내 동네 맛집 사진 공모전',
    period: '12.01 ~ 12.20',
    state: '진행 중',
    prize: '1등 50,000M · 2등 20,000M · 3등 5,000M',
    entries: 48,
  ),
  ContestItem(
    id: 'c2',
    title: '오지고랜드 캐릭터 그리기',
    period: '11.10 ~ 11.30',
    state: '심사 중',
    prize: '1등 50,000M',
    entries: 132,
  ),
  ContestItem(
    id: 'c3',
    title: '가을 풍경 사진 공모전',
    period: '10.01 ~ 10.31',
    state: '종료',
    prize: '발표 완료',
    entries: 201,
  ),
];

const _dummyPosts = <PostItem>[
  PostItem(
    id: 'p1',
    cat: '한식',
    title: '성수동 백반집 찾았어요',
    body: '6,500원에 반찬이 일곱 가지 나옵니다. 사장님도 친절하시고 적립도 바로 됐어요.',
    store: '할매백반 성수점',
    nick: '성수주민',
    time: '12분 전',
    likes: 25,
    comments: 8,
    mine: false,
  ),
  PostItem(
    id: 'p2',
    cat: '카페/베이커리',
    title: '소금빵 맛있는 집',
    body: '오전에 가야 갓 나온 거 먹을 수 있어요. 오후엔 거의 다 팔립니다.',
    store: '미등록 매장',
    nick: '빵순이',
    time: '1시간 전',
    likes: 41,
    comments: 12,
    mine: false,
  ),
  PostItem(
    id: 'p3',
    cat: '분식',
    title: '떡볶이 적립 꿀팁',
    body: '포장할 때도 적립 되는지 물어봤는데 된다고 하셨어요.',
    store: '엄마손떡볶이',
    nick: '매운맛',
    time: '3시간 전',
    likes: 12,
    comments: 3,
    mine: true,
  ),
  PostItem(
    id: 'p4',
    cat: '주점',
    title: '회식 장소 추천받아요',
    body: '10명 정도 들어갈 수 있고 적립되는 곳 있을까요?',
    store: '',
    nick: '회사원A',
    time: '5시간 전',
    likes: 7,
    comments: 15,
    mine: false,
  ),
];

const _dummyEntries = <EntryItem>[
  EntryItem(id: 's1', nick: '사진조아', title: '골목 끝 국수집', likes: 34),
  EntryItem(id: 's2', nick: '동네탐험', title: '시장 안 호떡', likes: 28),
  EntryItem(id: 's3', nick: '맛집헌터', title: '노포 중식당', likes: 19),
];

const _dummyNotis = <NotiItem>[
  NotiItem('출석 7일 연속 달성! 티켓 2장을 받았어요', '오늘'),
  NotiItem('이벤트 당첨 — 커피 기프티콘이 발급됐어요', '어제'),
  NotiItem('회원점 적립 3,000M', '3일 전'),
];
