import 'package:flutter_test/flutter_test.dart';
import 'package:oggo_app/core/api.dart';
import 'package:oggo_app/core/app_state.dart';
import 'package:oggo_app/core/constants.dart';
import 'package:oggo_app/core/models.dart';

void main() {
  group('오지빙글 확률표', () {
    test('확률 합이 100%', () {
      final sum = bingle.fold<double>(0, (a, b) => a + b.p);
      expect(sum, closeTo(100.0, 0.0001));
    });

    test('이론 기댓값이 2.65M', () {
      final ev = bingle.fold<double>(0, (a, b) => a + b.m * b.p / 100);
      expect(ev, closeTo(2.65, 0.0001));
    });

    test('칸은 6개, 최대 50M', () {
      expect(bingle.length, 6);
      expect(bingle.map((e) => e.m).toList(), [1, 3, 5, 10, 20, 50]);
    });

    test('5만 회 추첨이 확률표에 수렴한다', () async {
      const n = 50000;
      final cnt = List<int>.filled(bingle.length, 0);
      var paidSum = 0;
      for (var i = 0; i < n; i++) {
        final r = await Api.bingleSpin(9999); // 한도 넉넉히
        cnt[r.slot]++;
        paidSum += r.paid;
      }
      for (var i = 0; i < bingle.length; i++) {
        final pct = cnt[i] / n * 100;
        expect(
          pct,
          closeTo(bingle[i].p, 0.8),
          reason: '${bingle[i].m}M 칸 — 목표 ${bingle[i].p}%, 실측 $pct%',
        );
      }
      expect(paidSum / n, closeTo(2.65, 0.1));
    });
  });

  group('월 한도 절삭', () {
    test('남은 한도보다 큰 칸이 나오면 남은 만큼만 지급', () async {
      for (final remain in [0, 3, 7]) {
        for (var i = 0; i < 2000; i++) {
          final r = await Api.bingleSpin(remain);
          expect(r.paid, lessThanOrEqualTo(remain));
          expect(r.paid, lessThanOrEqualTo(r.face));
        }
      }
    });

    test('남은 한도가 0이면 지급 0', () async {
      for (var i = 0; i < 500; i++) {
        final r = await Api.bingleSpin(0);
        expect(r.paid, 0);
      }
    });
  });

  group('오지팡팡 단계표', () {
    test('보정값·제안값 모두 점수가 단조 증가', () {
      for (final calib in [true, false]) {
        final tiers = buildPangTiers(useCalib: calib);
        expect(tiers.length, 6);
        for (var i = 1; i < tiers.length; i++) {
          expect(
            tiers[i].need,
            greaterThan(tiers[i - 1].need),
            reason: 'calib=$calib · ${i + 1}단계',
          );
        }
      }
    });

    test('보상은 빙글과 같은 1·3·5·10·20·50M', () {
      final tiers = buildPangTiers();
      expect(tiers.map((t) => t.m).toList(), [1, 3, 5, 10, 20, 50]);
    });

    test('1단계는 참여만 해도 도달(0점)', () {
      expect(buildPangTiers().first.need, 0);
    });
  });

  group('참여 가능 여부', () {
    test('티켓이 없으면 막는다', () {
      final s = AppState()..tickets = 0;
      expect(s.canPlay(GameKind.bingle).ok, isFalse);
      expect(s.canPlay(GameKind.bingle).why, '티켓이 없어요');
    });

    test('빙글 하루 2회를 다 쓰면 막는다', () {
      final s = AppState()
        ..tickets = 9
        ..bingleUse = const GameUse(todayUsed: Limit.bingleDaily, monthM: 0);
      expect(s.canPlay(GameKind.bingle).ok, isFalse);
    });

    test('팡팡 하루 한도는 1회 (기획서 7.2)', () {
      expect(Limit.pangDaily, 1);
      final s = AppState()
        ..tickets = 9
        ..pangUse = const GameUse(todayUsed: 1, monthM: 0);
      expect(s.canPlay(GameKind.pangpang).ok, isFalse);
    });

    test('월 150M을 받으면 막는다', () {
      final s = AppState()
        ..tickets = 9
        ..bingleUse = const GameUse(todayUsed: 0, monthM: Limit.monthCapEach);
      expect(s.remainM(GameKind.bingle), 0);
      expect(s.canPlay(GameKind.bingle).ok, isFalse);
    });

    test('정상 상태면 통과', () {
      final s = AppState()..tickets = 5;
      expect(s.canPlay(GameKind.bingle).ok, isTrue);
      expect(s.canPlay(GameKind.pangpang).ok, isTrue);
    });
  });

  group('게임 결과 반영', () {
    test('티켓 1장 차감 · 마일리지 가산 · 사용량 누적', () {
      final s = AppState()
        ..tickets = 3
        ..mileage = 100;
      s.applyGameResult(GameKind.bingle, 20);
      expect(s.tickets, 2);
      expect(s.mileage, 120);
      expect(s.bingleUse.todayUsed, 1);
      expect(s.bingleUse.monthM, 20);
    });

    test('티켓은 0 아래로 내려가지 않는다', () {
      final s = AppState()..tickets = 0;
      s.applyGameResult(GameKind.bingle, 1);
      expect(s.tickets, 0);
    });
  });

  group('관심 업종', () {
    test('최대 3개까지만 고를 수 있다', () {
      final s = AppState();
      expect(s.toggleInterest('한식'), isTrue);
      expect(s.toggleInterest('분식'), isTrue);
      expect(s.toggleInterest('주점'), isTrue);
      expect(s.toggleInterest('치킨'), isFalse); // 4번째는 거절
      expect(s.interests.length, Limit.interestsMax);
    });

    test('다시 누르면 해제된다', () {
      final s = AppState();
      s.toggleInterest('한식');
      expect(s.interests, contains('한식'));
      s.toggleInterest('한식');
      expect(s.interests, isEmpty);
    });
  });

  group('출석', () {
    test('7일째에 티켓 보너스 1장', () async {
      final s = AppState()
        ..streak = 6
        ..attendedToday = false
        ..tickets = 0;
      final r = await s.attend();
      expect(r.bonus, 1);
      expect(r.tickets, 2);
      expect(s.tickets, 2);
      expect(s.streak, 7);
      expect(s.attendedToday, isTrue);
    });

    test('평일에는 티켓 1장', () async {
      final s = AppState()
        ..streak = 2
        ..tickets = 0;
      final r = await s.attend();
      expect(r.bonus, 0);
      expect(r.tickets, 1);
    });
  });
}
