import 'dart:math';

import '../../core/constants.dart';

/// 오지팡팡 보드 엔진.
///
/// 화면과 완전히 분리된 순수 로직이다. 애니메이션 대기는 화면이 맡고,
/// 여기서는 한 걸음씩 상태를 바꾸는 함수만 제공한다. 덕분에 단위 테스트가 된다.
///
/// 웹 프로토타입(app.html)의 pgFind / pgRuns / pgResolve 를 그대로 옮긴 것이다.

/// 칸 하나.
class Cell {
  Cell({
    required this.t,
    this.ice = 0,
    this.honey = false,
    this.choco = false,
    this.gold = false,
  });

  /// 과일 종류 0 이상. -1 은 초코 블록, -2 는 비어 있음(제거됨).
  int t;

  /// 남은 얼음 두께. 0 이면 다음 매치에서 터진다.
  int ice;

  /// 꿀 — 옮길 수 없고 떨어지지도 않는다.
  bool honey;

  /// 초코 — 길을 막는다. 옆에서 매치가 일어나면 깨진다.
  bool choco;

  /// 황금 — 포함된 묶음은 점수 2배.
  bool gold;

  bool get isFruit => t >= 0;
  bool get isEmpty => t == -2;

  /// 옮길 수 없는 칸
  bool get fixed => honey || choco;

  Cell copy() =>
      Cell(t: t, ice: ice, honey: honey, choco: choco, gold: gold);

  static Cell empty() => Cell(t: -2);
}

/// 한 번의 제거 단계. 화면은 hit 를 반짝이게 한 뒤 applyClear 를 부른다.
class ClearStep {
  const ClearStep({
    required this.hit,
    required this.gain,
    required this.combo,
  });

  /// 이번에 터지는 칸들
  final List<int> hit;

  /// 이번 단계에서 얻은 점수 (연쇄 보너스 포함)
  final int gain;

  /// 몇 번째 연쇄인지. 0 이면 첫 매치.
  final int combo;
}

class PangBoard {
  PangBoard({
    this.cols = Board.cols,
    this.rows = Board.rows,
    Random? random,
  })  : _rnd = random ?? Random(),
        g = <Cell>[];

  final int cols;
  final int rows;
  final Random _rnd;

  final List<Cell> g;

  int score = 0;
  int stage = 1;

  /// 지금 진행 중인 연쇄 횟수
  int _combo = 0;

  int get cells => rows * cols;

  int idx(int r, int c) => r * cols + c;

  Cell? at(int r, int c) =>
      (r < 0 || c < 0 || r >= rows || c >= cols) ? null : g[idx(r, c)];

  int _randFruit() => _rnd.nextInt(Board.fruitKinds);

  // ── 판 만들기 ──────────────────────────────────────────────────
  /// 새 판을 깐다. 시작부터 매치가 있으면 안 되므로 섞어서 없앤다.
  /// 단계별 방해 요소는 기획서 8.1 을 따른다.
  void newBoard({int? forStage}) {
    final st = forStage ?? stage;
    g
      ..clear()
      ..addAll(List.generate(cells, (_) => Cell(t: _randFruit())));

    // 시작부터 터질 자리가 없게 만든다
    var guard = 0;
    while (guard++ < 300) {
      final hit = find();
      if (hit.isEmpty) break;
      for (final i in hit) {
        g[i].t = _randFruit();
      }
    }

    List<int> pick(int n) {
      final all = List<int>.generate(cells, (i) => i)..shuffle(_rnd);
      return all.take(n).toList();
    }

    switch (st) {
      case 2:
        // 얼음은 두 번 맞춰야 터진다 → 남은 두께 1 로 시작
        for (final i in pick(Board.iceCount)) {
          g[i].ice = Board.iceHits - 1;
        }
      case 3:
        for (final i in pick(Board.honeyCount)) {
          g[i].honey = true;
        }
      case 4:
        for (final i in pick(Board.chocoCount)) {
          g[i]
            ..choco = true
            ..t = -1;
        }
      case 6:
        for (final i in pick(Board.goldCount)) {
          if (g[i].isFruit) g[i].gold = true;
        }
    }
  }

  // ── 매치 찾기 ──────────────────────────────────────────────────
  /// 가로·세로 3개 이상으로 이어진 칸들. 초코 블록(t = -1)은 제외.
  List<int> find() {
    final hit = <int>{};

    for (var r = 0; r < rows; r++) {
      var run = 1;
      for (var c = 1; c <= cols; c++) {
        final a = at(r, c - 1);
        final b = at(r, c);
        if (b != null && a != null && a.isFruit && a.t == b.t) {
          run++;
        } else {
          if (run >= 3) {
            for (var k = c - run; k < c; k++) {
              hit.add(idx(r, k));
            }
          }
          run = 1;
        }
      }
    }

    for (var c = 0; c < cols; c++) {
      var run = 1;
      for (var r = 1; r <= rows; r++) {
        final a = at(r - 1, c);
        final b = at(r, c);
        if (b != null && a != null && a.isFruit && a.t == b.t) {
          run++;
        } else {
          if (run >= 3) {
            for (var k = r - run; k < r; k++) {
              hit.add(idx(k, c));
            }
          }
          run = 1;
        }
      }
    }

    return hit.toList();
  }

  /// 점수를 매기려면 묶음 단위로 나눠야 한다 (3개 30 · 4개 60 · 5개 이상 100).
  List<List<int>> runs() {
    final out = <List<int>>[];

    for (var r = 0; r < rows; r++) {
      var run = <int>[];
      for (var c = 0; c <= cols; c++) {
        final a = at(r, c - 1);
        final b = at(r, c);
        if (b != null && a != null && a.isFruit && a.t == b.t) {
          if (run.isEmpty) run.add(idx(r, c - 1));
          run.add(idx(r, c));
        } else {
          if (run.length >= 3) out.add(run);
          run = <int>[];
        }
      }
    }

    for (var c = 0; c < cols; c++) {
      var run = <int>[];
      for (var r = 0; r <= rows; r++) {
        final a = at(r - 1, c);
        final b = at(r, c);
        if (b != null && a != null && a.isFruit && a.t == b.t) {
          if (run.isEmpty) run.add(idx(r - 1, c));
          run.add(idx(r, c));
        } else {
          if (run.length >= 3) out.add(run);
          run = <int>[];
        }
      }
    }

    return out;
  }

  int runScore(List<int> run) {
    final base = run.length >= 5
        ? Board.score5
        : run.length == 4
            ? Board.score4
            : Board.score3;
    final hasGold = run.any((i) => g[i].gold);
    return hasGold ? base * Board.goldMultiplier : base;
  }

  // ── 바꾸기 ────────────────────────────────────────────────────
  /// 두 칸이 서로 이웃이고 둘 다 옮길 수 있는지
  bool canSwap(int i, int j) {
    if (i < 0 || j < 0 || i >= cells || j >= cells) return false;
    if (g[i].fixed || g[j].fixed) return false;
    final ri = i ~/ cols, ci = i % cols;
    final rj = j ~/ cols, cj = j % cols;
    return (ri == rj && (ci - cj).abs() == 1) ||
        (ci == cj && (ri - rj).abs() == 1);
  }

  void swap(int i, int j) {
    final tmp = g[i];
    g[i] = g[j];
    g[j] = tmp;
  }

  /// 바꿨을 때 매치가 생기는지 — 실제로 바꾸지는 않는다.
  bool swapMakesMatch(int i, int j) {
    if (!canSwap(i, j)) return false;
    swap(i, j);
    final ok = find().isNotEmpty;
    swap(i, j);
    return ok;
  }

  /// 지금 판에 둘 수 있는 수가 하나라도 있는지
  bool hasAnyMove() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final i = idx(r, c);
        if (c + 1 < cols && swapMakesMatch(i, idx(r, c + 1))) return true;
        if (r + 1 < rows && swapMakesMatch(i, idx(r + 1, c))) return true;
      }
    }
    return false;
  }

  // ── 한 사이클 ─────────────────────────────────────────────────
  /// 연쇄를 새로 시작한다. 사용자가 칸을 바꾼 직후에 부른다.
  void beginResolve() => _combo = 0;

  /// 다음에 터질 묶음을 찾아 점수를 올린다.
  /// 더 터질 게 없으면 null. 판은 아직 바뀌지 않는다 — 화면이 반짝인 뒤
  /// [applyClear] 와 [collapse] 를 차례로 부른다.
  ClearStep? nextClear() {
    final rs = runs();
    if (rs.isEmpty) return null;

    var gain = 0;
    for (final r in rs) {
      gain += runScore(r);
    }
    gain += _combo * Board.comboStep;
    score += gain;

    final hit = <int>{};
    for (final r in rs) {
      hit.addAll(r);
    }

    final step = ClearStep(hit: hit.toList(), gain: gain, combo: _combo);
    _combo++;
    return step;
  }

  /// 터진 칸을 처리한다.
  /// 얼음은 두께가 한 겹 줄고, 옆에 붙은 초코는 깨져서 과일이 된다.
  void applyClear(List<int> hit) {
    for (final i in hit) {
      final cell = g[i];

      // 옆 칸의 초코를 깬다
      final r = i ~/ cols, c = i % cols;
      for (final n in [at(r, c - 1), at(r, c + 1), at(r - 1, c), at(r + 1, c)]) {
        if (n != null && n.choco) {
          n
            ..choco = false
            ..t = _randFruit();
        }
      }

      if (cell.ice > 0) {
        cell.ice -= 1; // 얼음이 한 겹 깨질 뿐 과일은 남는다
      } else {
        cell.t = -2; // 제거
      }
    }
  }

  /// 빈칸을 메운다 — 위에서 떨어뜨리고 모자란 만큼 새로 채운다.
  /// 꿀과 초코는 고정이라 움직이지 않고, 그 위쪽만 따로 채워진다.
  void collapse() {
    for (var c = 0; c < cols; c++) {
      var w = rows - 1;
      for (var r = rows - 1; r >= 0; r--) {
        final cell = g[idx(r, c)];
        if (cell.isEmpty) continue;
        if (cell.fixed) {
          w = min(w, r - 1);
          continue;
        }
        if (w != r) {
          g[idx(w, c)] = cell;
          g[idx(r, c)] = Cell.empty();
        }
        w--;
      }
      for (var r = w; r >= 0; r--) {
        if (g[idx(r, c)].fixed) continue;
        g[idx(r, c)] = Cell(t: _randFruit());
      }
    }
  }

  /// 지금 점수로 올라갈 수 있는 단계. 1~6.
  int stageFor(List<PangTier> tiers) {
    var st = 1;
    for (var i = 1; i < tiers.length; i++) {
      if (score >= tiers[i].need) st = i + 1;
    }
    return st;
  }

  /// 보드 상태를 사람이 읽을 수 있게 — 테스트용
  String dump() {
    final b = StringBuffer();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cell = g[idx(r, c)];
        if (cell.choco) {
          b.write(' # ');
        } else if (cell.isEmpty) {
          b.write(' . ');
        } else {
          b.write('${cell.honey ? 'h' : cell.ice > 0 ? 'i' : cell.gold ? 'G' : ' '}'
              '${cell.t}'
              ' ');
        }
      }
      b.writeln();
    }
    return b.toString();
  }
}
