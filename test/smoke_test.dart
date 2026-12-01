import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oggo_app/main.dart';

/// 화면이 예외 없이 그려지는지, 탭 이동이 되는지 확인한다.
void main() {
  // 시안 기준 폰 크기로 고정
  setUp(() {
    // ignore: deprecated_member_use
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(390 * 3, 844 * 3)
      ..devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const OggoApp());
    await tester.pumpAndSettle();
  }

  testWidgets('앱이 뜨고 마이랜드가 첫 화면', (tester) async {
    await pumpApp(tester);
    expect(find.text('마이랜드'), findsWidgets);
    expect(find.text('출석 체크'), findsOneWidget);
    expect(find.text('이번주 미션'), findsOneWidget);
    expect(find.text('미니게임'), findsOneWidget);
  });

  testWidgets('탭 5개가 모두 예외 없이 그려진다', (tester) async {
    await pumpApp(tester);
    for (final label in ['오지파크', '내 정보', '홈', '내 바코드', '마이랜드']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$label 탭에서 예외');
    }
  });

  testWidgets('출석하면 티켓이 늘고 버튼이 완료로 바뀐다', (tester) async {
    await pumpApp(tester);
    expect(find.text('7장'), findsOneWidget); // 초기 티켓
    await tester.tap(find.text('출석하고 티켓 받기'));
    await tester.pumpAndSettle();
    // streak 6 → 7 이므로 보너스 1장 포함해 2장 증가
    expect(find.text('9장'), findsOneWidget);
    expect(find.text('출석 완료'), findsOneWidget);
  });

  testWidgets('오지파크 세그먼트 탭 세 개가 동작한다', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('오지파크').last);
    await tester.pumpAndSettle();

    expect(find.text('12월 겨울 적립 이벤트'), findsOneWidget);

    await tester.tap(find.text('공모전'));
    await tester.pumpAndSettle();
    expect(find.text('내 동네 맛집 사진 공모전'), findsOneWidget);

    await tester.tap(find.text('커뮤니티'));
    await tester.pumpAndSettle();
    expect(find.text('성수동 백반집 찾았어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('관심 업종은 3개까지만 선택된다', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('내 정보').last);
    await tester.pumpAndSettle();

    expect(find.text('0/3'), findsOneWidget);
    for (final c in ['한식', '분식', '주점']) {
      await tester.tap(find.text(c).last);
      await tester.pumpAndSettle();
    }
    expect(find.text('3/3'), findsOneWidget);

    // 4번째는 거절되고 안내가 뜬다
    await tester.tap(find.text('치킨').last);
    await tester.pumpAndSettle();
    expect(find.text('3/3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('오지빙글 화면이 열리고 룰렛이 그려진다', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('오지빙글'));
    await tester.pumpAndSettle();
    expect(find.text('칸별 당첨 확률'), findsOneWidget);
    expect(find.text('티켓 1장으로 돌리기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('오지팡팡 단계표가 6단계 모두 나온다', (tester) async {
    await pumpApp(tester);
    // 오지팡팡 카드는 첫 화면 아래에 있어 스크롤해야 보인다
    await tester.scrollUntilVisible(
      find.text('오지팡팡'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('오지팡팡'));
    await tester.pumpAndSettle();
    for (final name in [
      '기본 과일',
      '얼음 과일',
      '꿀 과일',
      '초코 블록',
      '밤하늘 과일',
      '황금 과일',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(tester.takeException(), isNull);
  });
}
