import 'package:farmabook/core/widgets/app_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String>> open(WidgetTester tester, String? name) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final taps = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppHeader(
          userName: name,
          onToggleTheme: () => taps.add('theme'),
          onOpenProfile: () => taps.add('profile'),
          actions: const [Text('extra')],
        ),
      ),
    ));
    return taps;
  }

  test('initials', () {
    expect(['Ramesh Kumar', ' ravi ', 'A B C', 'వరి'].map(AppHeader.initialsOf),
        ['RK', 'R', 'AC', 'వ']);
  });

  testWidgets('shows the user and opens the theme and profile',
      (tester) async {
    final taps = await open(
        tester, 'Venkata Satyanarayana Subrahmanyam Ramesh Kumar');
    expect(tester.takeException(), isNull);
    expect(find.text('VK'), findsOneWidget);
    expect(find.text('extra'), findsOneWidget);
    await tester.tap(find.byTooltip('Use light theme'));
    await tester.tap(find.byTooltip('Profile'));
    expect(taps, ['theme', 'profile']);
  });

  testWidgets('works before the user is loaded', (tester) async {
    await open(tester, null);
    expect(find.text('FarmAbook'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });
}
