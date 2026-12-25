import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping_price_per_unit/main.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('compares prices after converting package units', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ComparisonHomePage(
          accessToken: 'test-token',
          email: 'test@example.com',
        ),
      ),
    );
    await _fillPackage(tester, 'PACKAGE A', price: '4', quantity: '500');
    await _fillPackage(tester, 'PACKAGE B', price: '6', quantity: '1');

    await tester.tap(find.byKey(const Key('PACKAGE B-unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('kg').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compare unit prices'));
    await tester.pumpAndSettle();

    expect(find.text('Package B is better value'), findsOneWidget);
    expect(find.text('Package A: \$0.80 per 100 g'), findsOneWidget);
    expect(find.text('Package B: \$0.60 per 100 g'), findsOneWidget);
  });

  testWidgets('rejects invalid values and incompatible unit types', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ComparisonHomePage(
          accessToken: 'test-token',
          email: 'test@example.com',
        ),
      ),
    );
    await tester.tap(find.text('Compare unit prices'));
    await tester.pumpAndSettle();
    expect(find.textContaining('greater than zero'), findsOneWidget);

    await _fillPackage(tester, 'PACKAGE A', price: '4', quantity: '500');
    await _fillPackage(tester, 'PACKAGE B', price: '6', quantity: '1');

    await tester.tap(find.byKey(const Key('PACKAGE B-unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ml').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compare unit prices'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Choose matching unit types'), findsOneWidget);
    expect(find.byKey(const Key('comparison-result')), findsNothing);
  });
}

Future<void> _fillPackage(
  WidgetTester tester,
  String label, {
  required String price,
  required String quantity,
}) async {
  await tester.enterText(find.byKey(Key('$label-price')), price);
  await tester.enterText(find.byKey(Key('$label-quantity')), quantity);
}
