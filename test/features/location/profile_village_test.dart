import 'package:farmabook/features/location/widgets/village_picker.dart';
import 'package:farmabook/models/user.dart';
import 'package:farmabook/screens/userProfile/complete_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_farm_api.dart';

void main() {
  testWidgets('the profile form still picks a village, and can retry',
      (tester) async {
    FakeFarmApi.signIn();
    final api = FakeFarmApi();
    api.failures['/locations/states'] = (500, 'down');
    final user = User(
        id: 'u', username: 'Test', phone: '9', email: '', roles: [],
        userRoles: [], isPhoneVerified: true, isEmailVerified: true);
    Future<void> choose(String hint, String option) async {
      await tester.tap(find.text(hint));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await api.run(() async {
      await api.open(
          tester, CompleteProfileScreen(user: user, toggleTheme: () {}),
          size: const Size(600, 2000));
      expect(find.text('Select sub-district first'), findsOneWidget);
      api.failures.clear();
      await tester.tap(find.text('Could not load · Tap to retry'));
      await tester.pumpAndSettle();
      await choose('Select state', 'Telangana');
      await choose('Select district', 'District s1');
      await choose('Select sub-district', 'Shamshabad');
      await choose('Select village', 'Kothur');
    });
    expect(
        find.descendant(
            of: find.byType(VillagePicker), matching: find.text('Kothur')),
        findsOneWidget);
  });
}
