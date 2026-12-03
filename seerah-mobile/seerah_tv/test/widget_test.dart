import 'package:flutter_test/flutter_test.dart';

import 'package:seerah_tv/main.dart';

void main() {
  testWidgets('TV home screen shows the course grid', (WidgetTester tester) async {
    await tester.pumpWidget(const SeerahTvApp());
    await tester.pumpAndSettle();

    expect(find.text('The Seerah Course'), findsOneWidget);
    expect(find.textContaining('PART 1'), findsOneWidget);
  });
}
