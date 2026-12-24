import 'package:farmabook/main.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the app opens on login when nobody is signed in',
      (tester) async {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({});
    await http.runWithClient(() async {
      await tester.pumpWidget(const ProviderScope(child: FarmAbookApp()));
      expect(find.text('Smart farming.\nSmarter profits.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3)); // splash screen
      await tester.pumpAndSettle();
    }, () => MockClient((_) async => http.Response('[]', 200)));
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
