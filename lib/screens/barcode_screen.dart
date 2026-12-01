import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import '../widgets/app_scope.dart';
import '../widgets/cards.dart';
import '../widgets/screen_shell.dart';

/// 내 바코드 — 회원점에서 적립할 때 보여주는 화면.
/// 실제 바코드는 서버가 내려주는 회원 식별값으로 생성한다 — [확인 필요]
class BarcodeScreen extends StatelessWidget {
  const BarcodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    return ScreenShell(
      title: '내 바코드',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverList.list(
            children: [
              Card3D(
                padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
                child: Column(
                  children: [
                    Text(s.nickname, style: T.h2),
                    const SizedBox(height: 3),
                    const Text('사장님께 이 화면을 보여주세요', style: T.body),
                    const SizedBox(height: 18),
                    // 바코드 자리 — 실제 생성기는 연동 시 붙인다
                    Container(
                      height: 92,
                      decoration: BoxDecoration(
                        color: T.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: T.line),
                      ),
                      child: const Center(
                        child: Icon(Icons.barcode_reader, size: 46, color: T.deep),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '0000 0000 0000',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        color: T.deep,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card3D(
                color: T.bg2,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 16, color: T.ink3),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '결제 금액의 3%가 바로 적립돼요. '
                        '모인 마일리지는 5,000원 단위로 현금처럼 쓸 수 있어요.',
                        style: T.small.copyWith(
                          color: T.ink2,
                          fontWeight: FontWeight.w600,
                        ),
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
