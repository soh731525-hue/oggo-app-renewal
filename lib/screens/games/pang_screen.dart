import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/constants.dart';
import '../../core/tokens.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/screen_shell.dart';
import '../../widgets/art.dart';

/// 오지팡팡 — 시작 화면과 단계표.
///
/// 보드 엔진(매칭·연쇄·낙하)은 다음 단계에서 이식한다.
/// 보드 크기는 시안 기준 6×7로 확정 (Board.cols × Board.rows)
class PangScreen extends StatelessWidget {
  const PangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final check = s.canPlay(GameKind.pangpang);
    final tiers = s.pangTiers;

    return ScreenShell(
      title: '오지팡팡',
      onBack: () => Navigator.of(context).maybePop(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverList.list(
            children: [
              CardGrad(
                top: T.blueL,
                bottom: T.blue,
                sideColor: const Color(0xFF3F86DB),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Art('art_pang.png', width: 120, fallback: Icons.apps_rounded),
                    const SizedBox(height: 10),
                    Text(
                      '60초 안에 같은 과일 3개 이상을\n맞춰 점수를 올려요',
                      textAlign: TextAlign.center,
                      style: T.bodyStrong.copyWith(color: T.white, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Btn3D(
                label: check.ok ? '티켓 1장으로 시작하기' : check.why,
                kind: check.ok ? BtnKind.indigo : BtnKind.gray,
                onTap: check.ok
                    ? () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('보드 엔진 이식 중입니다'),
                          ),
                        )
                    : null,
              ),
              const SizedBox(height: 18),
              SectionTitle(
                '단계별 보상',
                trailing: Btn3D(
                  label: s.useCalibratedTiers ? '보정값' : '제안값',
                  kind: BtnKind.white,
                  small: true,
                  expand: false,
                  onTap: s.togglePangTiers,
                ),
              ),
              Card3D(
                child: Column(
                  children: [
                    for (var i = 0; i < tiers.length; i++) ...[
                      if (i > 0) const Divider(height: 18, color: T.line),
                      Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: tiers[i].tint,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: T.line),
                            ),
                            child: Center(
                              child: Text(
                                '${tiers[i].lv}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: T.deep,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tiers[i].name,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: T.ink,
                                  ),
                                ),
                                Text(tiers[i].note, style: T.small),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${tiers[i].m}M',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: T.navy,
                                ),
                              ),
                              Text(
                                tiers[i].need == 0
                                    ? '참여'
                                    : '${tiers[i].need}점',
                                style: T.small,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card3D(
                color: T.bg2,
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 16, color: T.ink3),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '점수 ${Limit.pangScoreCeil}점을 넘으면 비정상 기록으로 보고 '
                        '보상이 보류돼요.',
                        style: T.small
                            .copyWith(color: T.ink2, fontWeight: FontWeight.w600),
                      ),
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
