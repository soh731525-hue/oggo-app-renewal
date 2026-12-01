import 'package:flutter/foundation.dart';

import 'api.dart';
import 'constants.dart';
import 'models.dart';

/// 앱 전역 상태. 웹 프로토타입의 S 객체에 대응한다.
///
/// 외부 패키지를 쓰지 않고 ChangeNotifier 로만 구성했다.
/// 화면에서는 AppScope.of(context) 로 읽는다.
class AppState extends ChangeNotifier {
  // ── 프로필 ─────────────────────────────────────────────────────
  String nickname = '오지러';
  int mileage = 12400;
  int tickets = 7;
  String character = 'BERRY';
  int sharers = 3;
  int totalAttend = 41;

  // ── 출석 ───────────────────────────────────────────────────────
  bool attendedToday = false;
  int streak = 6;

  // ── 게임 사용량 ────────────────────────────────────────────────
  GameUse bingleUse = const GameUse(todayUsed: 0, monthM: 0);
  GameUse pangUse = const GameUse(todayUsed: 0, monthM: 0);

  // ── 팡팡 점수 기준 ─────────────────────────────────────────────
  /// true면 시뮬레이션 보정값, false면 기획서 제안값
  bool useCalibratedTiers = true;
  List<PangTier> get pangTiers => buildPangTiers(useCalib: useCalibratedTiers);

  void togglePangTiers() {
    useCalibratedTiers = !useCalibratedTiers;
    notifyListeners();
  }

  // ── 관심 업종 ──────────────────────────────────────────────────
  final List<String> interests = [];

  bool toggleInterest(String cat) {
    if (interests.contains(cat)) {
      interests.remove(cat);
      notifyListeners();
      return true;
    }
    if (interests.length >= Limit.interestsMax) return false;
    interests.add(cat);
    notifyListeners();
    return true;
  }

  // ── 참여 기록 ──────────────────────────────────────────────────
  final Set<String> liked = {};
  final Set<String> entered = {};
  final Set<String> submitted = {};

  void toggleLike(String id) {
    liked.contains(id) ? liked.remove(id) : liked.add(id);
    notifyListeners();
  }

  // ── 이번주 미션 — 관리자가 주 단위로 등록 (기획서 6.3) ──────────
  List<Mission> missions = const [
    Mission(title: '마이랜드 방문하기', sub: '', m: 10, cta: '방문하기', done: true),
    Mission(title: '오지빙글 2회 돌리기', sub: '0/2', m: 10, cta: '방문하기', done: false),
    Mission(title: '회원점 1곳에서 적립하기', sub: '3티켓', m: 0, cta: '방문하기', done: false),
    Mission(title: '공유인 1명 초대하기', sub: '', m: 0, cta: '공유하기', done: false),
  ];

  int get missionsDone => missions.where((m) => m.done).length;

  // ── 한도 계산 ──────────────────────────────────────────────────
  GameUse _use(GameKind k) => k == GameKind.bingle ? bingleUse : pangUse;

  int remainM(GameKind k) =>
      (Limit.monthCapEach - _use(k).monthM).clamp(0, Limit.monthCapEach);

  int dailyCap(GameKind k) =>
      k == GameKind.bingle ? Limit.bingleDaily : Limit.pangDaily;

  /// 지금 이 게임을 할 수 있는지. 못 하면 이유를 담아 돌려준다.
  PlayCheck canPlay(GameKind k) {
    if (tickets < 1) return const PlayCheck(false, '티켓이 없어요');
    final cap = dailyCap(k);
    if (_use(k).todayUsed >= cap) {
      return PlayCheck(false, '오늘 $cap회를 다 썼어요');
    }
    if (remainM(k) <= 0) return const PlayCheck(false, '이번 달 한도를 다 받았어요');
    return const PlayCheck(true, '');
  }

  // ── 행동 ───────────────────────────────────────────────────────
  Future<AttendResult> attend() async {
    final r = await Api.attend(streak);
    if (r.ok) {
      attendedToday = true;
      streak += 1;
      totalAttend += 1;
      tickets += r.tickets;
      notifyListeners();
    }
    return r;
  }

  /// 티켓 1장을 쓰고 게임 결과를 반영한다.
  void applyGameResult(GameKind k, int paid) {
    tickets = (tickets - 1).clamp(0, 1 << 30);
    mileage += paid;
    if (k == GameKind.bingle) {
      bingleUse = GameUse(
        todayUsed: bingleUse.todayUsed + 1,
        monthM: bingleUse.monthM + paid,
      );
    } else {
      pangUse = GameUse(
        todayUsed: pangUse.todayUsed + 1,
        monthM: pangUse.monthM + paid,
      );
    }
    notifyListeners();
  }

  void setCharacter(String id) {
    character = id;
    Api.setCharacter(id);
    notifyListeners();
  }

  void addTickets(int n) {
    tickets += n;
    notifyListeners();
  }

  CharInfo get myChar =>
      chars.firstWhere((c) => c.id == character, orElse: () => chars.first);
}

enum GameKind { bingle, pangpang }

class PlayCheck {
  final bool ok;
  final String why;
  const PlayCheck(this.ok, this.why);
}
