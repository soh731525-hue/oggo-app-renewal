import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// 칩 — 평면. 3D로 만들지 않는다(기획서).
class Chip1 extends StatelessWidget {
  const Chip1({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? T.navy : T.white,
            border: Border.all(color: selected ? T.navy : T.line, width: 1.3),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? T.white : T.ink2,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

/// 가로 스크롤 칩 줄
class ChipRow extends StatelessWidget {
  const ChipRow({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    this.wrap = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
  });

  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelect;

  /// 선택지를 모두 보여줘야 하는 곳은 줄바꿈 (글쓰기 업종 등)
  final bool wrap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final it in items)
        Chip1(label: it, selected: it == selected, onTap: () => onSelect(it)),
    ];

    if (wrap) {
      return Padding(
        padding: padding,
        child: Wrap(spacing: 7, runSpacing: 7, children: chips),
      );
    }

    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 7),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

/// 세그먼트 탭 — 평면
class Segmented extends StatelessWidget {
  const Segmented({
    super.key,
    required this.items,
    required this.index,
    required this.onChange,
  });

  final List<String> items;
  final int index;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: T.tabBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChange(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: i == index ? T.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: i == index
                        ? const [
                            BoxShadow(
                              color: Color(0x14102A6B),
                              offset: Offset(0, 2),
                              blurRadius: 5,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    items[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: i == index ? T.deep : T.ink2,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
