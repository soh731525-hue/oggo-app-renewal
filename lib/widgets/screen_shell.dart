import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import 'buttons.dart';

/// 화면 공통 껍데기 — 계절 바탕 + 아래 눈밭 + 헤더 + 스크롤 영역
///
/// 폰 프레임은 두지 않는다. 실제 기기에서는 화면 전체를 쓴다.
class ScreenShell extends StatelessWidget {
  const ScreenShell({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.onBack,
    this.bottomPad = 18,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final double bottomPad;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: T.phoneBg),
      child: Stack(
        children: [
          const Positioned(left: 0, right: 0, bottom: 0, child: _SnowBand()),
          Column(
            children: [
              _Header(title: title, actions: actions, onBack: onBack),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    ...slivers,
                    SliverToBoxAdapter(child: SizedBox(height: bottomPad)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.actions, this.onBack});

  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 6,
        left: 18,
        right: 18,
        bottom: 10,
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            IconBtn(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: T.h1,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          for (final a in actions) ...[const SizedBox(width: 8), a],
        ],
      ),
    );
  }
}

/// 하단 눈밭 띠 — 시안의 흰 언덕
class _SnowBand extends StatelessWidget {
  const _SnowBand();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.9,
        child: SizedBox(
          height: 250,
          child: CustomPaint(painter: _SnowPainter()),
        ),
      ),
    );
  }
}

class _SnowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 바탕 그라데이션
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00F3F1FF), Color(0xFFF3F1FF), Color(0xFFFAF9FF)],
        stops: [0.0, 0.48, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    // 흰 언덕 세 덩이
    final hill = Paint()..color = Colors.white;
    void mound(double cx, double cy, double rx, double ry) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * cx, size.height * cy),
          width: rx * 2,
          height: ry * 2,
        ),
        hill,
      );
    }

    mound(0.14, 0.92, 130, 56);
    mound(0.78, 0.97, 170, 70);
    mound(0.44, 1.08, 220, 96);
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) => false;
}
