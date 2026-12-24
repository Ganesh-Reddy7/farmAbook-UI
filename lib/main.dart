import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'splash_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive/hive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox("farmAbook_cache");
  await dotenv.load(fileName: ".env");

  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const FarmAbookApp(),
    ),
  );
}

class FarmAbookApp extends ConsumerWidget {
  const FarmAbookApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FarmAbook',

      // -------------------------------
      // 🔒 LOCK SYSTEM FONT SCALING
      // -------------------------------
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);

        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaleFactor: 1.0, // 🔥 Prevent system font scaling
          ),
          child: child!,
        );
      },

      // -------------------------------
      // 🌞 LIGHT THEME
      // -------------------------------
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.green,
        fontFamily: "Roboto", // Optional global font
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black87, fontSize: 13),
          titleMedium: TextStyle(color: Colors.black, fontSize: 18),
        ),
      ),

      // -------------------------------
      // 🌚 DARK THEME
      // -------------------------------
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.green,
        fontFamily: "Roboto",
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.grey, fontSize: 13),
          titleMedium: TextStyle(color: Colors.white, fontSize: 18),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.green.shade900,
        ),
      ),

      themeMode: ref
          .watch(appSettingsProvider)
          .theme
          .mode(MediaQuery.platformBrightnessOf(context)),

      // -------------------------------
      // 🚀 SPLASH SCREEN
      // -------------------------------
      home: const SplashScreen(),
    );
  }
}
