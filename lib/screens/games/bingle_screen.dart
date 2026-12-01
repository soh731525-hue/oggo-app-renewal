import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/app_state.dart';
import '../../core/constants.dart';
import '../../core/models.dart';
import '../../core/tokens.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen_shell.dart';
import '../../widgets/art.dart';

/// 오지빙글 — 룰렛
///
/// 중요: 멈출 칸은 서버가 먼저 정한다. 앱은 그 칸에 맞춰 멈추는 연출만 한다.
/// 회전은 항상 앞으로만 돈다(되돌아가지 않는다).
class BingleScreen extends StatefulWidget {
  const BingleScreen({super.key});

  @override
  State<BingleScreen> createState() => _BingleScreenState();
}

class _BingleScreenState extends State<BingleScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  /// 누적 회전 각도(도). 계속 커진다.
  double _angle = 0;
  double _from = 0;
  double _to = 0;

  bool _spinning = false;
  SpinResult? _result;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      setState(() {
        _angle = _from + (_to - _from) * Curves.easeOutQuart.transform(_c.value);
      });
    });
    _c.addStatusListener((st) {
      if (st == AnimationStatus.completed) _finish();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    final s = AppScope.of(context);
    final check = s.canPlay(GameKind.bingle);
    if (!check.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(check.why)),
      );
      return;
    }
    if (_spinning) return;

    // 서버가 칸을 먼저 정한다
    final r = await Api.bingleSpin(s.remainM(GameKind.bingle));
    if (!mounted) return;

    // 그 칸이 바늘(위쪽) 아래로 오게 하는 목표 각도
    final want = -(r.slot * 60.0);
    final delta = ((want - _angle) % 360 + 360) % 360;

    setState(() {
      _spinning = true;
      _result = r;
      _from = _angle;
      _to = _angle + 360 * 5 + delta; // 다섯 바퀴 돌고 멈춘다
    });
    _c
      ..reset()
      ..forward();
  }

  void _finish() {
    final r = _result;
    if (r == null) return;
    final s = AppScope.read(context);
    s.applyGameResult(GameKind.bingle, r.paid);
    setState(() => _spinning = false);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (_) => _ResultSheet(result: r),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final check = s.canPlay(GameKind.bingle);

    return ScreenShell(
      title: '오지빙글',
      onBack: () => Navigator.of(context).maybePop(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverList.list(
            children: [
              Card3D(
                padding: const EdgeInsets.symmetric(vertical: 22),
                child: Column(
                  children: [
                    SizedBox(
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.rotate(
                            angle: _angle * math.pi / 180,
                            child: SizedBox(
                              width: 240,
                              height: 240,
                              child: CustomPaint(painter: _WheelPainter()),
                            ),
                          ),
                          // 바늘 — 위쪽 고정
                          const Positioned(
                            top: 2,
                            child: Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 46,
                              color: T.deep,
                            ),
                          ),
                          // 가운데 축
                          Container(
                            width: 46,
                            height: 46,
                            decoration: const BoxDecoration(
                              color: T.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x2E10266B),
                                  offset: Offset(0, 3),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.star_rounded,
                              color: T.yellow,
                              size: 25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Btn3D(
                        label: _spinning
                            ? '돌아가는 중…'
                            : check.ok
                                ? '티켓 1장으로 돌리기'
                                : check.why,
                        kind: (_spinning || !check.ok)
                            ? BtnKind.gray
                            : BtnKind.yellow,
                        onTap: (_spinning || !check.ok) ? null : _spin,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _StatusRow(state: s),
              const SizedBox(height: 18),
              const SectionTitle('칸별 당첨 확률'),
              Card3D(
                child: Column(
                  children: [
                    for (var i = 0; i < bingle.length; i++)
                      Padding(
                        padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _slotColors[i],
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${bingle[i].m}M',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: T.deep,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${bingle[i].p.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: T.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 22, color: T.line),
                    Row(
                      children: [
                        const Text('한 판 평균', style: T.body),
                        const Spacer(),
                        Text(
                          '${_expected.toStringAsFixed(2)}M',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: T.navy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

double get _expected =>
    bingle.fold<double>(0, (a, b) => a + b.m * b.p / 100);

const _slotColors = <Color>[
  Color(0xFFFFE9B8),
  Color(0xFFFFD281),
  Color(0xFFFFB85C),
  Color(0xFFFF9B33),
  Color(0xFFF07A1E),
  Color(0xFFE8332A),
];

/// 6칸 룰렛. -30°에서 시작해 1M 칸이 위쪽에 오게 한다.
class _WheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final center = rect.center;
    final radius = size.width / 2;

    // 테두리
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = T.white,
    );

    const startDeg = -120.0; // -90(위) - 30(칸 절반)
    for (var i = 0; i < bingle.length; i++) {
      final paint = Paint()..color = _slotColors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 7),
        (startDeg + i * 60) * math.pi / 180,
        60 * math.pi / 180,
        true,
        paint,
      );
    }

    // 칸 사이 흰 선
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 6; i++) {
      final a = (startDeg + i * 60) * math.pi / 180;
      canvas.drawLine(
        center,
        center + Offset(math.cos(a), math.sin(a)) * (radius - 7),
        line,
      );
    }

    // 숫자
    for (var i = 0; i < bingle.length; i++) {
      final a = (startDeg + i * 60 + 30) * math.pi / 180;
      final pos = center + Offset(math.cos(a), math.sin(a)) * (radius * 0.62);
      final tp = TextPainter(
        text: TextSpan(
          text: '${bingle[i].m}M',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: i >= 4 ? Colors.white : T.deep,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) => false;
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final used = state.bingleUse;
    return Row(
      children: [
        Expanded(
          child: Card3D(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Column(
              children: [
                const Text('오늘 남은 횟수', style: T.small),
                const SizedBox(height: 3),
                Text(
                  '${Limit.bingleDaily - used.todayUsed}회',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: T.deep,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Card3D(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Column(
              children: [
                const Text('이번 달 남은 한도', style: T.small),
                const SizedBox(height: 3),
                Text(
                  '${state.remainM(GameKind.bingle)}M',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: T.deep,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultSheet extends StatelessWidget {
  const _ResultSheet({required this.result});

  final SpinResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: T.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Art('coin.png', width: 72, fallback: Icons.monetization_on_rounded),
          const SizedBox(height: 12),
          Text(
            '${result.paid}M 받았어요',
            style: T.numBig.copyWith(color: T.deep, fontSize: 24),
          ),
          if (result.wasCut) ...[
            const SizedBox(height: 7),
            Text(
              '이번 달 한도가 ${result.paid}M 남아 있어서\n'
              '${result.face}M 중 남은 만큼만 들어갔어요',
              textAlign: TextAlign.center,
              style: T.body,
            ),
          ],
          const SizedBox(height: 18),
          Btn3D(
            label: '확인',
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
