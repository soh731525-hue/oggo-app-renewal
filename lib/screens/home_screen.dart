import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/screen_shell.dart';
import '../widgets/art.dart';

/// 홈 — 지도와 주변 회원점.
/// 이번 리뉴얼 범위(오지파크·마이랜드·내 정보) 밖이므로 자리만 잡아 둔다.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenShell(
      title: '오지고랜드',
      actions: [IconBtn(icon: Icons.notifications_rounded, onTap: () {})],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverList.list(
            children: [
              Card3D(
                padding: const EdgeInsets.all(26),
                child: Column(
                  children: [
                    const Art('house.png', width: 96, fallback: Icons.map_rounded),
                    const SizedBox(height: 14),
                    const Text('내 주변 회원점', style: T.h2),
                    const SizedBox(height: 5),
                    Text(
                      '이번 리뉴얼 범위가 아니라 기존 홈 화면을 그대로 씁니다.',
                      textAlign: TextAlign.center,
                      style: T.body,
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
