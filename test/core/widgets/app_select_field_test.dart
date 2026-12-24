import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, List<String> items,
      {String? initial, Size size = const Size(400, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? value = initial;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (_, setState) => AppSelectField<String>(
            label: 'Fruit',
            icon: Icons.eco,
            items: items,
            itemLabel: (item) => item,
            value: value,
            onChanged: (item) => setState(() => value = item),
            onClear: () => setState(() => value = null),
          ),
        ),
      ),
    ));
    await tester.tap(find.byType(AppSelectField<String>));
    await tester.pumpAndSettle();
  }

  testWidgets('a short list opens a sheet and marks the choice',
      (tester) async {
    await open(tester, ['Apple', 'Mango'], initial: 'Apple');
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(
        find.descendant(
            of: find.widgetWithText(ListTile, 'Apple'),
            matching: find.byIcon(Icons.check_circle)),
        findsOneWidget);
    await tester.tap(find.text('Mango'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Mango'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('closing the sheet keeps the value', (tester) async {
    await open(tester, ['Apple', 'Mango'], initial: 'Apple');
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('a long list can be searched above the keyboard',
      (tester) async {
    await open(tester, [for (var i = 1; i <= 40; i++) 'Village $i'],
        size: const Size(320, 568));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' village 37 ');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Village 37'));
    await tester.pumpAndSettle();
    expect(find.text('Village 37'), findsOneWidget);
  });
}
