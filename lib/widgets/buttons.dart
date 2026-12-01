import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// 기획서 지정 3D 버튼 4종.
///
/// 평면 버튼·테두리 버튼은 쓰지 않는다.
/// 누르면 버튼이 두께만큼 내려앉고 아래 그림자 면이 사라진다.
enum BtnKind { indigo, yellow, white, gray }

class Btn3D extends StatefulWidget {
  const Btn3D({
    super.key,
    required this.label,
    this.onTap,
    this.kind = BtnKind.indigo,
    this.small = false,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final bool small;
  final IconData? icon;

  /// 가로를 꽉 채울지. 작은 버튼은 보통 false.
  final bool expand;

  @override
  State<Btn3D> createState() => _Btn3DState();
}

class _Btn3DState extends State<Btn3D> {
  bool _down = false;

  bool get _disabled => widget.kind == BtnKind.gray || widget.onTap == null;

  /// 두께 — 시안 기준 큰 버튼 5px, 작은 버튼 3px
  double get _depth => widget.kind == BtnKind.gray
      ? 2
      : widget.small
          ? 3
          : 5;

  Gradient? get _grad => switch (widget.kind) {
        BtnKind.indigo => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [T.navyL, T.navy],
          ),
        BtnKind.yellow => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [T.yellow, T.orange],
          ),
        _ => null,
      };

  Color get _flat => switch (widget.kind) {
        BtnKind.white => T.white,
        BtnKind.gray => T.grayBtn,
        _ => T.navy,
      };

  Color get _side => switch (widget.kind) {
        BtnKind.indigo => T.navyD,
        BtnKind.yellow => T.orangeD,
        BtnKind.white => T.whiteD,
        BtnKind.gray => T.grayBtnD,
      };

  Color get _ink => switch (widget.kind) {
        BtnKind.indigo => T.white,
        BtnKind.yellow => T.ink,
        BtnKind.white => T.navy,
        BtnKind.gray => T.grayInk,
      };

  List<BoxShadow> get _glow {
    if (_disabled || _down) return const [];
    return switch (widget.kind) {
      BtnKind.indigo => const [
          BoxShadow(
            color: Color(0x47102A6B),
            offset: Offset(0, 8),
            blurRadius: 14,
          ),
        ],
      BtnKind.yellow => const [
          BoxShadow(
            color: Color(0x4CD97A00),
            offset: Offset(0, 8),
            blurRadius: 14,
          ),
        ],
      BtnKind.white => const [
          BoxShadow(
            color: Color(0x1F102A6B),
            offset: Offset(0, 8),
            blurRadius: 14,
          ),
        ],
      BtnKind.gray => const [],
    };
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.small ? T.rBtnSm : T.rBtn);
    final pad = widget.small
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 15);
    final style = (widget.small ? T.btnSm : T.btn).copyWith(color: _ink);
    final sink = _down && !_disabled ? _depth : 0.0;

    final face = Container(
      width: widget.expand ? double.infinity : null,
      padding: pad,
      decoration: BoxDecoration(
        color: _grad == null ? _flat : null,
        gradient: _grad,
        borderRadius: radius,
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: widget.small ? 14 : 17, color: _ink),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              widget.label,
              style: style,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _disabled ? null : (_) => setState(() => _down = true),
        onTapUp: _disabled ? null : (_) => setState(() => _down = false),
        onTapCancel: _disabled ? null : () => setState(() => _down = false),
        onTap: _disabled ? null : widget.onTap,
        child: SizedBox(
          width: widget.expand ? double.infinity : null,
          child: Stack(
            children: [
              // 아래 두께 면
              Padding(
                padding: EdgeInsets.only(top: _depth),
                child: Container(
                  width: widget.expand ? double.infinity : null,
                  padding: pad,
                  decoration: BoxDecoration(
                    color: _side,
                    borderRadius: radius,
                    boxShadow: _glow,
                  ),
                  // 면 높이를 맞추기 위한 투명 글자
                  child: Row(
                    mainAxisSize:
                        widget.expand ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        SizedBox(width: widget.small ? 14 : 17),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          style: style.copyWith(color: Colors.transparent),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 윗면
              AnimatedPadding(
                duration: const Duration(milliseconds: 90),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(top: sink),
                child: Stack(
                  children: [
                    face,
                    // 윗쪽 밝은 줄
                    if (widget.kind != BtnKind.gray)
                      Positioned(
                        left: widget.small ? 7 : 10,
                        right: widget.small ? 7 : 10,
                        top: widget.small ? 1.5 : 2,
                        child: Container(
                          height: 1.5,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 버튼 두 개를 나란히
class BtnRow extends StatelessWidget {
  const BtnRow({super.key, required this.children, this.gap = 9});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final out = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) out.add(SizedBox(width: gap));
      out.add(Expanded(child: children[i]));
    }
    return Row(children: out);
  }
}

/// 헤더의 둥근 아이콘 버튼
class IconBtn extends StatelessWidget {
  const IconBtn({super.key, required this.icon, this.onTap, this.badge = 0});

  final IconData icon;
  final VoidCallback? onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: T.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Color(0x1F1B3F94), offset: Offset(0, 2)),
                BoxShadow(
                  color: Color(0x1A10266B),
                  offset: Offset(0, 4),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Icon(icon, size: 16, color: T.deep),
          ),
          if (badge > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                constraints: const BoxConstraints(minWidth: 15),
                decoration: BoxDecoration(
                  color: T.red,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge > 9 ? '9+' : '$badge',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: T.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
