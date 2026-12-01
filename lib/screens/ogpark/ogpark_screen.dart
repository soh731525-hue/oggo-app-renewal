import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/constants.dart';
import '../../core/models.dart';
import '../../core/tokens.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/screen_shell.dart';

/// 오지파크 — 이벤트 · 공모전 · 커뮤니티
class OgparkScreen extends StatefulWidget {
  const OgparkScreen({super.key});

  @override
  State<OgparkScreen> createState() => _OgparkScreenState();
}

class _OgparkScreenState extends State<OgparkScreen> {
  int _tab = 0;
  String _commCat = '전체';

  @override
  Widget build(BuildContext context) {
    return ScreenShell(
      title: '오지파크',
      actions: [IconBtn(icon: Icons.search_rounded, onTap: () {})],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
          sliver: SliverToBoxAdapter(
            child: Segmented(
              items: const ['이벤트', '공모전', '커뮤니티'],
              index: _tab,
              onChange: (i) => setState(() => _tab = i),
            ),
          ),
        ),
        if (_tab == 0) const _EventList(),
        if (_tab == 1) const _ContestList(),
        if (_tab == 2) ...[
          SliverToBoxAdapter(
            child: ChipRow(
              items: const ['전체', ...cats],
              selected: _commCat,
              onSelect: (c) => setState(() => _commCat = c),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          _PostList(cat: _commCat),
        ],
      ],
    );
  }
}

// ── 이벤트 ───────────────────────────────────────────────────────
class _EventList extends StatelessWidget {
  const _EventList();

  @override
  Widget build(BuildContext context) {
    return _AsyncSliver<EventItem>(
      load: Api.getEvents,
      itemBuilder: (context, e) => Card3D(
        onTap: () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Badge(text: e.kindLabel, color: _eventColor(e.type)),
                const SizedBox(width: 6),
                _Badge(
                  text: e.state,
                  color: e.isOpen ? T.green : T.ink3,
                  soft: true,
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(e.title, style: T.h2),
            const SizedBox(height: 3),
            Text(e.period, style: T.small),
            const SizedBox(height: 7),
            Text(e.desc, style: T.body),
            const SizedBox(height: 11),
            Row(
              children: [
                const Icon(Icons.card_giftcard_rounded,
                    size: 15, color: T.navy),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    e.reward,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: T.navy,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Color _eventColor(EventType t) => switch (t) {
      EventType.accrue => T.navy,
      EventType.apply => T.orange,
      EventType.visit => T.blue,
    };

// ── 공모전 ───────────────────────────────────────────────────────
class _ContestList extends StatelessWidget {
  const _ContestList();

  @override
  Widget build(BuildContext context) {
    return _AsyncSliver<ContestItem>(
      load: Api.getContests,
      itemBuilder: (context, c) => Card3D(
        onTap: () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Badge(
              text: c.state,
              color: c.state == '진행 중'
                  ? T.green
                  : c.state == '심사 중'
                      ? T.orange
                      : T.ink3,
              soft: c.state == '종료',
            ),
            const SizedBox(height: 9),
            Text(c.title, style: T.h2),
            const SizedBox(height: 3),
            Text(c.period, style: T.small),
            const SizedBox(height: 8),
            Text(c.prize, style: T.body),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '출품 ${c.entries}건',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: T.ink2,
                  ),
                ),
                const Spacer(),
                Btn3D(
                  label: '출품작 보기',
                  kind: BtnKind.white,
                  small: true,
                  expand: false,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── 커뮤니티 ─────────────────────────────────────────────────────
class _PostList extends StatelessWidget {
  const _PostList({required this.cat});

  final String cat;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return _AsyncSliver<PostItem>(
      key: ValueKey(cat),
      load: () => Api.getPosts(cat),
      empty: '아직 이 업종에 올라온 글이 없어요',
      itemBuilder: (context, p) => Card3D(
        onTap: () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Badge(text: p.cat, color: T.navy, soft: true),
                const Spacer(),
                Text('${p.nick} · ${p.time}', style: T.small),
              ],
            ),
            const SizedBox(height: 8),
            Text(p.title, style: T.h2),
            const SizedBox(height: 4),
            Text(
              p.body,
              style: T.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (p.store.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.store_rounded, size: 14, color: T.ink3),
                  const SizedBox(width: 5),
                  Text(
                    p.store,
                    style: T.small.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                GestureDetector(
                  onTap: () => s.toggleLike(p.id),
                  child: Row(
                    children: [
                      Icon(
                        s.liked.contains(p.id)
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 16,
                        color: s.liked.contains(p.id) ? T.heart : T.ink3,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${p.likes + (s.liked.contains(p.id) ? 1 : 0)}',
                        style: T.small.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                const Icon(Icons.chat_bubble_outline_rounded,
                    size: 15, color: T.ink3),
                const SizedBox(width: 4),
                Text(
                  '${p.comments}',
                  style: T.small.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── 공통 ─────────────────────────────────────────────────────────
class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color, this.soft = false});

  final String text;
  final Color color;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: soft ? color.withValues(alpha: 0.12) : color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          color: soft ? color : T.white,
          height: 1.3,
        ),
      ),
    );
  }
}

/// 비동기 목록을 슬리버로 — 로딩·빈 상태를 한 곳에서 처리
class _AsyncSliver<E> extends StatelessWidget {
  const _AsyncSliver({
    super.key,
    required this.load,
    required this.itemBuilder,
    this.empty = '아직 등록된 항목이 없어요',
  });

  final Future<List<E>> Function() load;
  final Widget Function(BuildContext, E) itemBuilder;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<E>>(
      future: load(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 50),
              child: Center(
                child: CircularProgressIndicator(color: T.navy, strokeWidth: 2.5),
              ),
            ),
          );
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 50),
              child: Center(child: Text(empty, style: T.body)),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => itemBuilder(context, items[i]),
          ),
        );
      },
    );
  }
}
