import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Attirra'), findsOneWidget);
    expect(find.text('Planner'), findsOneWidget);
    expect(find.text('Lookbook'), findsOneWidget);
    expect(find.text('Culture'), findsOneWidget);
  });
}
