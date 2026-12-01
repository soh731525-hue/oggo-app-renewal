import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/constants.dart';
import '../../core/models.dart';
import '../../core/tokens.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen_shell.dart';
import '../games/bingle_screen.dart';
import '../games/pang_screen.dart';
import '../../widgets/art.dart';

/// 마이랜드 — 출석 · 이번주 미션 · 미니게임 입구
class MylandScreen extends StatelessWidget {
  const MylandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    return ScreenShell(
      title: '마이랜드',
      actions: [
        IconBtn(icon: Icons.notifications_rounded, onTap: () {}, badge: 3),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverList.list(
            children: [
              const _WalletCard(),
              const SizedBox(height: 14),
              const _AttendCard(),
              const SizedBox(height: 18),
              const SectionTitle('이번주 미션'),
              const _MissionCard(),
              const SizedBox(height: 18),
              const SectionTitle('미니게임'),
              _GameCard(
                kind: GameKind.bingle,
                title: '오지빙글',
                desc: '룰렛을 돌려 마일리지를 받아요',
                art: 'assets/art/art_bingle.png',
                top: T.orangeL,
                bottom: T.orange,
                side: T.orangeD,
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BingleScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _GameCard(
                kind: GameKind.pangpang,
                title: '오지팡팡',
                desc: '60초 안에 과일을 맞춰 단계를 올려요',
                art: 'assets/art/art_pang.png',
                top: T.blueL,
                bottom: T.blue,
                side: const Color(0xFF3F86DB),
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PangScreen()),
                ),
              ),
              const SizedBox(height: 14),
              _LimitNote(state: s),
            ],
          ),
        ),
      ],
    );
  }
}

/// 마일리지 · 티켓
class _WalletCard extends StatelessWidget {
  const _WalletCard();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return CardNavy(
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '내 마일리지',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xCCFFFFFF),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    _comma(s.mileage),
                    style: T.numBig.copyWith(color: T.white),
                  ),
                  const SizedBox(width: 3),
                  const Text(
                    'M',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xE6FFFFFF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                '5,000원 단위로 현금처럼 쓸 수 있어요',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xB3FFFFFF),
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: [
                const Icon(Icons.confirmation_num_rounded,
                    size: 19, color: T.white),
                const SizedBox(height: 3),
                Text(
                  '${s.tickets}장',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: T.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 출석 — 7일마다 티켓 보너스 1장 (기획서 6.2)
class _AttendCard extends StatelessWidget {
  const _AttendCard();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final toNext = 7 - (s.streak % 7);

    return Card3D(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('출석 체크', style: T.h2),
              const Spacer(),
              Text(
                '${s.streak}일 연속',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: T.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            s.attendedToday
                ? '오늘 출석을 마쳤어요. 내일 또 오세요.'
                : '$toNext일 더 오시면 티켓을 한 장 더 드려요',
            style: T.body,
          ),
          const SizedBox(height: 11),
          // 7일 점 표시
          Row(
            children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < s.streak % 7 || (s.streak % 7 == 0 && s.streak > 0)
                          ? T.navy
                          : T.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 13),
          Btn3D(
            label: s.attendedToday ? '출석 완료' : '출석하고 티켓 받기',
            kind: s.attendedToday ? BtnKind.gray : BtnKind.indigo,
            onTap: s.attendedToday
                ? null
                : () async {
                    final r = await s.attend();
                    if (!context.mounted) return;
                    final msg = r.bonus > 0
                        ? '7일 연속! 티켓 ${r.tickets}장을 받았어요'
                        : '티켓 ${r.tickets}장을 받았어요';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(msg)),
                    );
                  },
          ),
        ],
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final done = s.missionsDone;
    final total = s.missions.length;

    return Card3D(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$done / $total 완료',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: T.deep,
                ),
              ),
              const Spacer(),
              const Text('매주 월요일 초기화', style: T.small),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              backgroundColor: T.line,
              valueColor: const AlwaysStoppedAnimation(T.mbar),
            ),
          ),
          const SizedBox(height: 6),
          for (final m in s.missions) _MissionRow(m: m),
        ],
      ),
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({required this.m});

  final Mission m;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Row(
        children: [
          Icon(
            m.done ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 19,
            color: m.done ? T.green : T.ink3,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: m.done ? T.ink3 : T.ink,
                    decoration: m.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (m.sub.isNotEmpty) Text(m.sub, style: T.small),
              ],
            ),
          ),
          if (m.m > 0)
            Text(
              '+${m.m}M',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: T.navy,
              ),
            ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.kind,
    required this.title,
    required this.desc,
    required this.art,
    required this.top,
    required this.bottom,
    required this.side,
    required this.onOpen,
  });

  final GameKind kind;
  final String title;
  final String desc;
  final String art;
  final Color top;
  final Color bottom;
  final Color side;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final check = s.canPlay(kind);
    final used = kind == GameKind.bingle ? s.bingleUse : s.pangUse;
    final cap = s.dailyCap(kind);

    return CardGrad(
      top: top,
      bottom: bottom,
      sideColor: side,
      onTap: onOpen,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: T.h2.copyWith(color: T.white),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xF2FFFFFF),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    check.ok
                        ? '오늘 ${used.todayUsed}/$cap회 · 남은 한도 ${s.remainM(kind)}M'
                        : check.why,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: check.ok ? T.deep : T.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Art(art, width: 74, fallback: Icons.casino_rounded),
        ],
      ),
    );
  }
}

class _LimitNote extends StatelessWidget {
  const _LimitNote({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Card3D(
      color: T.bg2,
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 16, color: T.ink3),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '미니게임은 하루 ${Limit.bingleDaily + Limit.pangDaily}회, '
              '게임별로 한 달 ${Limit.monthCapEach}M까지 받을 수 있어요.',
              style: T.small.copyWith(color: T.ink2, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

String _comma(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
