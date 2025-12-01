import 'package:flutter_test/flutter_test.dart';

import 'package:coffee_game/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MiniGameApp());

    // Verify that the home screen title appears
    expect(find.text('오늘의 내기'), findsOneWidget);
    expect(find.text('게임을 선택하세요'), findsOneWidget);

    // Verify that game cards are displayed
    expect(find.text('썩은 원두 찾기'), findsOneWidget);
    expect(find.text('탭탭 승부'), findsOneWidget);
  });
}
