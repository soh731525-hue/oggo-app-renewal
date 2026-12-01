import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// 시안에서 추출한 일러스트를 띄운다.
///
/// 에셋이 없을 때 예외가 나지 않도록 항상 대체 아이콘을 둔다.
/// (테스트 환경과 에셋 누락 배포에서 화면이 깨지지 않게 하기 위함)
class Art extends StatelessWidget {
  const Art(
    this.name, {
    super.key,
    required this.width,
    this.fallback = Icons.image_rounded,
    this.fit = BoxFit.contain,
  });

  /// assets/art/ 안의 파일 이름 (예: 'coin.png')
  final String name;
  final double width;
  final IconData fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/art/$name',
      width: width,
      fit: fit,
      errorBuilder: (_, __, ___) => Icon(
        fallback,
        size: width * 0.7,
        color: T.ink3,
      ),
    );
  }
}
