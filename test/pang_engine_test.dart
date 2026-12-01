import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:oggo_app/core/constants.dart';
import 'package:oggo_app/screens/games/pang_engine.dart';

/// 손으로 깐 판으로 엔진을 검증한다.
/// 숫자는 과일 종류, -1 은 초코, -2 는 빈칸.
PangBoard boardOf(List<List<int>> grid) {
  final rows = grid.length;
  final cols = grid[0].length;
  final b = PangBoard(cols: cols, rows: rows, random: Random(1));
  b.g.clear();
  for (final row in grid) {
    for (final t in row) {
      b.g.add(Cell(t: t, choco: t == -1));
    }
  }
  return b;
}

void main() {
  group('매치 찾기', () {
    test('가로 3개를 찾는다', () {
      final b = boardOf([
        [0, 0, 0, 1],
        [2, 3, 2, 3],
        [3, 2, 3, 2],
      ]);
      expect(b.find()..sort(), [0, 1, 2]);
    });

    test('세로 3개를 찾는다', () {
      final b = boardOf([
        [0, 1, 2, 3],
        [0, 3, 1, 2],
        [0, 2, 3, 1],
      ]);
      expect(b.find()..sort(), [0, 4, 8]);
    });

    test('2개는 매치가 아니다', () {
      final b = boardOf([
        [0, 0, 1, 2],
        [2, 3, 2, 3],
        [3, 2, 3, 1],
      ]);
      expect(b.find(), isEmpty);
    });

    test('초코 블록은 매치에 끼지 않는다', () {
      final b = boardOf([
        [-1, -1, -1, 1],
        [2, 3, 2, 3],
        [3, 2, 3, 2],
      ]);
      expect(b.find(), isEmpty);
    });

    test('가로·세로가 겹치면 양쪽 다 잡는다', () {
      final b = boardOf([
        [0, 0, 0, 1],
        [0, 3, 2, 3],
        [0, 2, 3, 2],
      ]);
      final hit = b.find()..sort();
      expect(hit, containsAll([0, 1, 2, 4, 8]));
    });
  });

  group('점수', () {
    test('3개 30점 · 4개 60점 · 5개 100점', () {
      final b3 = boardOf([
        [0, 0, 0, 1, 2],
        [2, 3, 2, 3, 1],
        [3, 2, 3, 2, 3],
      ]);
      expect(b3.runScore(b3.runs().first), Board.score3);

      final b4 = boardOf([
        [0, 0, 0, 0, 2],
        [2, 3, 2, 3, 1],
        [3, 2, 3, 2, 3],
      ]);
      expect(b4.runScore(b4.runs().first), Board.score4);

      final b5 = boardOf([
        [0, 0, 0, 0, 0],
        [2, 3, 2, 3, 1],
        [3, 2, 3, 2, 3],
      ]);
      expect(b5.runScore(b5.runs().first), Board.score5);
    });

    test('황금이 하나라도 끼면 2배', () {
      final b = boardOf([
        [0, 0, 0, 1, 2],
        [2, 3, 2, 3, 1],
        [3, 2, 3, 2, 3],
      ]);
      b.g[1].gold = true;
      expect(b.runScore(b.runs().first), Board.score3 * Board.goldMultiplier);
    });

    test('연쇄가 이어질수록 보너스가 붙는다', () {
      final b = boardOf([
        [0, 0, 0, 1, 2],
        [2, 3, 2, 3, 1],
        [3, 2, 3, 2, 3],
      ]);
      b.beginResolve();
      final first = b.nextClear()!;
      expect(first.combo, 0);
      expect(first.gain, Board.score3); // 첫 매치는 보너스 없음

      // 두 번째 연쇄라면 +30
      b.applyClear(first.hit);
      b.collapse();
      // 판을 다시 3개짜리로 만들어 두 번째 단계를 흉내 낸다
      b.g[0].t = 0;
      b.g[1].t = 0;
      b.g[2].t = 0;
      final second = b.nextClear()!;
      expect(second.combo, 1);
      expect(second.gain, Board.score3 + Board.comboStep);
    });
  });

  group('얼음', () {
    test('두 번 맞춰야 터진다', () {
      final b = boardOf([
        [0, 0, 0, 1],
        [2, 3, 2, 3],
        [3, 2, 3, 2],
      ]);
      b.g[1].ice = Board.iceHits - 1; // 남은 두께 1

      b.applyClear([0, 1, 2]);
      expect(b.g[1].ice, 0, reason: '첫 번째는 얼음만 깨진다');
      expect(b.g[1].isEmpty, isFalse, reason: '과일은 아직 남아 있다');

      b.applyClear([1]);
      expect(b.g[1].isEmpty, isTrue, reason: '두 번째에 터진다');
    });
  });

  group('초코', () {
    test('옆에서 매치가 나면 깨져서 과일이 된다', () {
      final b = boardOf([
        [0, 0, 0, -1],
        [2, 3, 2, 3],
        [3, 2, 3, 2],
      ]);
      expect(b.g[3].choco, isTrue);
      b.applyClear([0, 1, 2]);
      expect(b.g[3].choco, isFalse, reason: '2번 칸 옆이라 깨진다');
      expect(b.g[3].isFruit, isTrue);
    });

    test('떨어지지 않고 제자리를 지킨다', () {
      final b = boardOf([
        [0, 1, 2],
        [3, 1, 2],
        [0, 1, 2],
      ]);
      b.g[4]
        ..choco = true
        ..t = -1;
      b.g[1].t = -2; // 위 칸을 비운다
      b.collapse();
      expect(b.g[4].choco, isTrue, reason: '초코는 가운데 그대로');
    });
  });

  group('꿀', () {
    test('옮길 수 없다', () {
      final b = boardOf([
        [0, 1, 2],
        [3, 1, 2],
        [0, 1, 2],
      ]);
      b.g[0].honey = true;
      expect(b.canSwap(0, 1), isFalse);
      expect(b.canSwap(1, 2), isTrue);
    });

    test('떨어지지 않는다', () {
      final b = boardOf([
        [0, 1, 2],
        [3, 1, 2],
        [0, 1, 2],
      ]);
      b.g[3].honey = true;
      b.g[0].t = -2;
      b.collapse();
      expect(b.g[3].honey, isTrue);
    });
  });

  group('바꾸기', () {
    test('이웃끼리만 바꿀 수 있다', () {
      final b = boardOf([
        [0, 1, 2],
        [3, 1, 2],
        [0, 1, 2],
      ]);
      expect(b.canSwap(0, 1), isTrue, reason: '가로 이웃');
      expect(b.canSwap(0, 3), isTrue, reason: '세로 이웃');
      expect(b.canSwap(0, 2), isFalse, reason: '두 칸 떨어짐');
      expect(b.canSwap(0, 4), isFalse, reason: '대각선');
      expect(b.canSwap(2, 3), isFalse, reason: '줄이 넘어감');
    });

    test('매치가 생기는 수만 둘 수 있다', () {
      final b = boardOf([
        [1, 0, 0, 3],
        [0, 2, 3, 2],
        [3, 2, 1, 1],
      ]);
      // 0번(1) 과 4번(0) 을 바꾸면 세로가 아니라 가로 0,0,0 이 생긴다
      expect(b.swapMakesMatch(0, 4), isTrue);
      expect(b.swapMakesMatch(3, 7), isFalse);
      // 확인만 하고 판은 그대로여야 한다
      expect(b.g[0].t, 1);
      expect(b.g[4].t, 0);
    });
  });

  group('낙하', () {
    test('빈칸이 아래로 메워지고 위는 새로 채워진다', () {
      final b = boardOf([
        [0, 1, 2],
        [1, 2, 0],
        [2, 0, 1],
      ]);
      b.g[6].t = -2; // 맨 아래 왼쪽(0열 2행)을 비운다
      b.collapse();
      // 0열은 위에서부터 0 · 1 · 2 였고 맨 아래가 비었으니
      // 바로 위 칸(1)이 내려오고, 그 위 칸(0)이 가운데로 내려온다.
      expect(b.g[6].t, 1, reason: '바로 위 칸이 내려온다');
      expect(b.g[3].t, 0, reason: '그 위 칸이 가운데로 내려온다');
      expect(b.g.every((c) => !c.isEmpty), isTrue, reason: '빈칸이 남으면 안 된다');
    });
  });

  group('새 판', () {
    test('시작부터 터질 자리가 없다', () {
      for (var seed = 0; seed < 40; seed++) {
        final b = PangBoard(random: Random(seed))..newBoard(forStage: 1);
        expect(b.find(), isEmpty, reason: 'seed $seed');
      }
    });

    test('칸 수는 6×7 = 42', () {
      final b = PangBoard(random: Random(0))..newBoard();
      expect(b.cols, 6);
      expect(b.rows, 7);
      expect(b.g.length, 42);
    });

    test('단계별 방해 요소 개수가 기획서대로다', () {
      final ice = PangBoard(random: Random(2))..newBoard(forStage: 2);
      expect(ice.g.where((c) => c.ice > 0).length, Board.iceCount);

      final honey = PangBoard(random: Random(3))..newBoard(forStage: 3);
      expect(honey.g.where((c) => c.honey).length, Board.honeyCount);

      final choco = PangBoard(random: Random(4))..newBoard(forStage: 4);
      expect(choco.g.where((c) => c.choco).length, Board.chocoCount);

      final gold = PangBoard(random: Random(5))..newBoard(forStage: 6);
      expect(gold.g.where((c) => c.gold).length, Board.goldCount);
    });

    test('1단계 판에는 방해 요소가 없다', () {
      final b = PangBoard(random: Random(7))..newBoard(forStage: 1);
      expect(b.g.any((c) => c.ice > 0 || c.honey || c.choco || c.gold), isFalse);
    });
  });

  group('단계 판정', () {
    test('점수가 기준을 넘으면 단계가 올라간다', () {
      final tiers = buildPangTiers();
      final b = PangBoard(random: Random(0));

      b.score = 0;
      expect(b.stageFor(tiers), 1);

      b.score = tiers[1].need - 1;
      expect(b.stageFor(tiers), 1);

      b.score = tiers[1].need;
      expect(b.stageFor(tiers), 2);

      b.score = tiers[5].need;
      expect(b.stageFor(tiers), 6);

      b.score = 999999;
      expect(b.stageFor(tiers), 6, reason: '6단계가 최대');
    });
  });

  group('연쇄 한 사이클', () {
    test('터질 게 없으면 null 을 돌려준다', () {
      final b = boardOf([
        [0, 1, 2],
        [1, 2, 0],
        [2, 0, 1],
      ]);
      b.beginResolve();
      expect(b.nextClear(), isNull);
    });

    test('매치를 다 치우고 나면 멈춘다', () {
      final b = PangBoard(random: Random(11))..newBoard(forStage: 1);
      b.beginResolve();
      // 억지로 매치를 하나 만든다
      b.g[0].t = 0;
      b.g[1].t = 0;
      b.g[2].t = 0;

      var guard = 0;
      while (guard++ < 200) {
        final step = b.nextClear();
        if (step == null) break;
        b.applyClear(step.hit);
        b.collapse();
      }
      expect(guard, lessThan(200), reason: '무한 연쇄에 빠지면 안 된다');
      expect(b.score, greaterThan(0));
    });
  });
}
