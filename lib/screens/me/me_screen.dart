import 'package:flutter/material.dart';

import '../../core/api.dart';
import '../../core/constants.dart';
import '../../core/tokens.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/screen_shell.dart';
import '../../widgets/art.dart';

/// 내 정보 — 프로필 · 캐릭터 · 관심 업종 · 설정
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    return ScreenShell(
      title: '내 정보',
      actions: [IconBtn(icon: Icons.settings_rounded, onTap: () {})],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverList.list(
            children: [
              // 프로필
              Card3D(
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: T.bg,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: const Art('greet.png', width: 44, fallback: Icons.pets_rounded),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.nickname, style: T.h2),
                          const SizedBox(height: 2),
                          Text(
                            '${s.myChar.name} · ${s.myChar.desc}',
                            style: T.small,
                          ),
                        ],
                      ),
                    ),
                    Btn3D(
                      label: '수정',
                      kind: BtnKind.white,
                      small: true,
                      expand: false,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // 숫자 세 칸
              Row(
                children: [
                  _Stat(label: '보유 마일리지', value: '${s.mileage}'),
                  const SizedBox(width: 10),
                  _Stat(label: '티켓', value: '${s.tickets}장'),
                  const SizedBox(width: 10),
                  _Stat(label: '공유인', value: '${s.sharers}명'),
                ],
              ),
              const SizedBox(height: 18),
              const SectionTitle('내 캐릭터'),
              Card3D(
                child: Row(
                  children: [
                    for (final c in chars) ...[
                      Expanded(
                        child: GestureDetector(
                          onTap: () => s.setCharacter(c.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: s.character == c.id ? T.bg : T.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    s.character == c.id ? T.navy : T.line,
                                width: s.character == c.id ? 1.8 : 1.2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  c.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: s.character == c.id
                                        ? T.navy
                                        : T.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  c.desc.split(' · ').first,
                                  style: T.small,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (c != chars.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionTitle(
                '관심 업종',
                trailing: Text(
                  '${s.interests.length}/${Limit.interestsMax}',
                  style: T.small.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              CardNavy(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '고른 업종의 새 글과 이벤트를 먼저 보여드려요',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xE6FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 11),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final c in cats)
                          _PickChip(
                            label: c,
                            on: s.interests.contains(c),
                            onTap: () {
                              final ok = s.toggleInterest(c);
                              if (!ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '관심 업종은 ${Limit.interestsMax}개까지 고를 수 있어요',
                                    ),
                                  ),
                                );
                              } else {
                                Api.setInterests(s.interests);
                              }
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SectionTitle('설정'),
              Card3D(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final r in const [
                      ('적립 내역', Icons.receipt_long_rounded),
                      ('마일리지 사용 내역', Icons.payments_rounded),
                      ('알림 설정', Icons.notifications_rounded),
                      ('공지사항', Icons.campaign_rounded),
                      ('고객센터 02-6949-2587', Icons.headset_mic_rounded),
                      ('약관 및 정책', Icons.gavel_rounded),
                    ])
                      _Row(label: r.$1, icon: r.$2),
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

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card3D(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        child: Column(
          children: [
            Text(label, style: T.small, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w900,
                color: T.deep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickChip extends StatelessWidget {
  const _PickChip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: on ? T.white : Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: on ? T.white : Colors.white.withValues(alpha: 0.4),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: on ? T.navyCard : T.white,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: T.ink2),
            const SizedBox(width: 11),
            Expanded(child: Text(label, style: T.bodyStrong)),
            const Icon(Icons.chevron_right_rounded, size: 19, color: T.ink3),
          ],
        ),
      ),
    );
  }
}
