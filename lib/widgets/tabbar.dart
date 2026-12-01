import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// 하단 탭 5개 — 가운데는 내 바코드(돌출형)
enum AppTab { home, myland, barcode, ogpark, me }

const _labels = {
  AppTab.home: '홈',
  AppTab.myland: '마이랜드',
  AppTab.barcode: '내 바코드',
  AppTab.ogpark: '오지파크',
  AppTab.me: '내 정보',
};

const _icons = {
  AppTab.home: Icons.home_rounded,
  AppTab.myland: Icons.landscape_rounded,
  AppTab.barcode: Icons.qr_code_2_rounded,
  AppTab.ogpark: Icons.park_rounded,
  AppTab.me: Icons.person_rounded,
};

class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.current, required this.onTap});

  final AppTab current;
  final ValueChanged<AppTab> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: T.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A10266B),
            offset: Offset(0, -4),
            blurRadius: 18,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        top: 8,
        bottom: 8 + MediaQuery.paddingOf(context).bottom * 0.4,
        left: 6,
        right: 6,
      ),
      child: Row(
        children: [
          for (final t in AppTab.values)
            Expanded(
              child: t == AppTab.barcode
                  ? _MidButton(
                      selected: current == t,
                      onTap: () => onTap(t),
                    )
                  : _TabItem(
                      tab: t,
                      selected: current == t,
                      onTap: () => onTap(t),
                    ),
            ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? T.navy : T.ink3;
    return Semantics(
      button: true,
      selected: selected,
      label: _labels[tab],
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icons[tab], size: 23, color: color),
            const SizedBox(height: 3),
            Text(
              _labels[tab]!,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                color: color,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 가운데 바코드 — 3D 돌출 버튼
class _MidButton extends StatefulWidget {
  const _MidButton({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  State<_MidButton> createState() => _MidButtonState();
}

class _MidButtonState extends State<_MidButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '내 바코드',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              transform: Matrix4.translationValues(0, _down ? 4 : 0, 0),
              width: 52,
              height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [T.navyL, T.navy],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: _down
                    ? const []
                    : const [
                        BoxShadow(color: T.navyD, offset: Offset(0, 4)),
                        BoxShadow(
                          color: Color(0x4710266B),
                          offset: Offset(0, 7),
                          blurRadius: 12,
                        ),
                      ],
              ),
              child: const Icon(
                Icons.qr_code_2_rounded,
                size: 25,
                color: T.white,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              '내 바코드',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: T.navy,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
