import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_price_per_unit/main.dart';

void main() {
  testWidgets('shows the static package comparison design', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ShoppingPricePerUnitApp());

    expect(find.text('Shopping Price Per Unit'), findsOneWidget);
    expect(
      find.text(
        'Different package sizes make prices difficult to compare. '
        'See the value clearly, side by side.',
      ),
      findsOneWidget,
    );
    expect(find.text('PACKAGE A'), findsOneWidget);
    expect(find.text('PACKAGE B'), findsOneWidget);
    expect(find.text('Compare unit prices'), findsOneWidget);
  });
}
