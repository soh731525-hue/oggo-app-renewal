import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// 흰 3D 카드 (.c) — 화면 안 모든 박스의 기본형
class Card3D extends StatelessWidget {
  const Card3D({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = T.r,
    this.color = T.white,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: T.cardShadow,
        // inset 윗줄은 Flutter에 없으므로 위쪽 밝은 테두리로 대체
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.95), width: 1.5),
        ),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

/// 보라 3D 카드 (.c-navy)
class CardNavy extends StatelessWidget {
  const CardNavy({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = T.r,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: T.cardNavyGrad,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: T.cardNavyShadow,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.26), width: 1.5),
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: T.white),
        child: child,
      ),
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

/// 두 색 그라데이션 카드 — 빙글(주황) · 팡팡(파랑) 입구
class CardGrad extends StatelessWidget {
  const CardGrad({
    super.key,
    required this.child,
    required this.top,
    required this.bottom,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.sideColor,
  });

  final Widget child;
  final Color top;
  final Color bottom;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? sideColor;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
        borderRadius: BorderRadius.circular(T.r),
        boxShadow: [
          BoxShadow(color: sideColor ?? bottom, offset: const Offset(0, 4)),
          const BoxShadow(
            color: Color(0x2E5050A0),
            offset: Offset(0, 11),
            blurRadius: 24,
          ),
        ],
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
        ),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

/// 화면 제목 줄
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9, top: 4),
      child: Row(
        children: [
          Text(text, style: T.h2),
          if (trailing != null) ...[const Spacer(), trailing!],
        ],
      ),
    );
  }
}
