/// 서버와 주고받는 자료형.
///
/// 지금은 더미를 담지만, 필드 구성은 실제 API 응답과 맞춰 둔다.
/// JSON 연동 시 fromJson만 붙이면 된다.

class Me {
  final String nickname;
  final int mileage;
  final int tickets;
  final String character;
  final int sharers;
  final int totalAttend;

  const Me({
    required this.nickname,
    required this.mileage,
    required this.tickets,
    required this.character,
    required this.sharers,
    required this.totalAttend,
  });

  factory Me.fromJson(Map<String, dynamic> j) => Me(
        nickname: j['nickname'] as String,
        mileage: j['mileage'] as int,
        tickets: j['tickets'] as int,
        character: j['character'] as String,
        sharers: j['sharers'] as int,
        totalAttend: j['totalAttend'] as int,
      );
}

class GameUse {
  final int todayUsed;
  final int monthM;
  const GameUse({required this.todayUsed, required this.monthM});

  GameUse copyWith({int? todayUsed, int? monthM}) => GameUse(
        todayUsed: todayUsed ?? this.todayUsed,
        monthM: monthM ?? this.monthM,
      );

  factory GameUse.fromJson(Map<String, dynamic> j) => GameUse(
        todayUsed: j['todayUsed'] as int,
        monthM: j['monthM'] as int,
      );
}

class MylandState {
  final bool attendedToday;
  final int streak;
  final GameUse bingle;
  final GameUse pangpang;

  const MylandState({
    required this.attendedToday,
    required this.streak,
    required this.bingle,
    required this.pangpang,
  });
}

class AttendResult {
  final bool ok;
  final int tickets;
  final int bonus;
  const AttendResult({
    required this.ok,
    required this.tickets,
    required this.bonus,
  });
}

/// 오지빙글 추첨 결과.
///
/// 중요 — 멈출 칸은 서버가 먼저 결정한다(기획서 명시).
/// 앱은 [slot]에 맞춰 멈추는 연출만 하고, 확률 계산을 하지 않는다.
class SpinResult {
  /// 멈출 칸 번호 (0~5)
  final int slot;

  /// 그 칸의 액면 마일리지
  final int face;

  /// 실제 지급액 — 월 남은 한도만큼만 잘린다
  final int paid;

  const SpinResult({
    required this.slot,
    required this.face,
    required this.paid,
  });

  /// 한도에 걸려 깎였는지
  bool get wasCut => paid < face;
}

class PangResult {
  final int paid;
  final int face;
  final int stage;
  final int score;
  const PangResult({
    required this.paid,
    required this.face,
    required this.stage,
    required this.score,
  });

  bool get wasCut => paid < face;
}

/// 이벤트 유형 — 기획서 3.3
enum EventType {
  /// 적립형 — 기간 중 적립하면 자동 참여
  accrue,

  /// 응모형 — 응모하기 1회
  apply,

  /// 방문형 — 매장 반경 안에서 인증
  visit,
}

class EventItem {
  final String id;
  final EventType type;
  final String title;
  final String period;
  final String state;
  final String reward;
  final String desc;

  const EventItem({
    required this.id,
    required this.type,
    required this.title,
    required this.period,
    required this.state,
    required this.reward,
    required this.desc,
  });

  String get kindLabel => switch (type) {
        EventType.accrue => '적립형',
        EventType.apply => '응모형',
        EventType.visit => '방문형',
      };

  bool get isOpen => state != '종료';
}

class ContestItem {
  final String id;
  final String title;
  final String period;
  final String state;
  final String prize;
  final int entries;

  const ContestItem({
    required this.id,
    required this.title,
    required this.period,
    required this.state,
    required this.prize,
    required this.entries,
  });
}

class EntryItem {
  final String id;
  final String nick;
  final String title;
  final int likes;
  const EntryItem({
    required this.id,
    required this.nick,
    required this.title,
    required this.likes,
  });
}

class PostItem {
  final String id;
  final String cat;
  final String title;
  final String body;
  final String store;
  final String nick;
  final String time;
  final int likes;
  final int comments;
  final bool mine;

  const PostItem({
    required this.id,
    required this.cat,
    required this.title,
    required this.body,
    required this.store,
    required this.nick,
    required this.time,
    required this.likes,
    required this.comments,
    required this.mine,
  });
}

class NotiItem {
  final String text;
  final String time;
  const NotiItem(this.text, this.time);
}

class Mission {
  final String title;
  final String sub;
  final int m;
  final String cta;
  final bool done;
  const Mission({
    required this.title,
    required this.sub,
    required this.m,
    required this.cta,
    required this.done,
  });
}
