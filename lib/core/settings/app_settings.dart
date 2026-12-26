import 'dart:ui';

import 'package:farmabook/core/l10n/app_language.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeChoice {
  dark(Icons.dark_mode_outlined),
  light(Icons.light_mode_outlined),
  system(Icons.phone_android_outlined);

  const AppThemeChoice(this.icon);
  final IconData icon;

  String label(AppTexts texts) => switch (this) {
        dark => texts.themeDark,
        light => texts.themeLight,
        system => texts.themeAuto,
      };

  /// The app maps its light mode to the dark palette, see `appColorsOf`, so
  /// the two are swapped here.
  ThemeMode mode(Brightness phone) => switch (this) {
        dark => ThemeMode.light,
        light => ThemeMode.dark,
        system =>
          phone == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
      };
}

/// The tab the app opens with. In the order of the bottom bar.
enum StartTab {
  dashboard,
  loans,
  tractor,
  market,
  mandi,
  inspections;

  String label(AppTexts texts) => switch (this) {
        dashboard => texts.tabDashboard,
        loans => texts.tabLoans,
        tractor => texts.tabTractor,
        market => texts.tabMarket,
        mandi => texts.tabMandi,
        inspections => texts.inspectorTab,
      };

  /// For the bottom bar.
  String shortLabel(AppTexts texts) =>
      this == loans ? texts.tabLoansShort : label(texts);

  /// The first three are about the user's own farm.
  static List<StartTab> forUser(
          {required bool farmer, bool onlyInspector = false}) =>
      onlyInspector
          ? const [inspections]
          : [
              if (farmer) ...[dashboard, loans, tractor],
              market,
              mandi,
            ];
}

/// Choices kept on this phone.
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.english,
    this.theme = AppThemeChoice.dark,
    this.startTab = StartTab.dashboard,
    this.hideAmounts = false,
    this.appLock = false,
    this.loanReminders = false,
    this.jobReminders = false,
  });

  final AppLanguage language;
  final AppThemeChoice theme;
  final StartTab startTab;

  /// Hides the amounts on the profile screen.
  final bool hideAmounts;

  /// Asks for the fingerprint or phone PIN before showing the app.
  final bool appLock;
  final bool loanReminders;
  final bool jobReminders;

  AppSettings copyWith({
    AppLanguage? language,
    AppThemeChoice? theme,
    StartTab? startTab,
    bool? hideAmounts,
    bool? appLock,
    bool? loanReminders,
    bool? jobReminders,
  }) =>
      AppSettings(
        language: language ?? this.language,
        theme: theme ?? this.theme,
        startTab: startTab ?? this.startTab,
        hideAmounts: hideAmounts ?? this.hideAmounts,
        appLock: appLock ?? this.appLock,
        loanReminders: loanReminders ?? this.loanReminders,
        jobReminders: jobReminders ?? this.jobReminders,
      );
}

/// Set in `main` before the app starts, so the first screen already has the
/// chosen theme. Without it, settings last until the app is closed.
final sharedPreferencesProvider = Provider<SharedPreferences?>((_) => null);

/// Used until the user chooses a language.
final phoneLanguagesProvider =
    Provider<List<Locale>>((_) => PlatformDispatcher.instance.locales);

/// Watched by whatever loads data whose names depend on the language.
final languageProvider = Provider(
    (ref) => ref.watch(appSettingsProvider.select((s) => s.language)));

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

class AppSettingsNotifier extends Notifier<AppSettings> {
  static const _language = 'app_language';
  static const _theme = 'app_theme';
  static const _startTab = 'start_tab';
  static const _hideAmounts = 'hide_amounts';
  static const _appLock = 'app_lock';
  static const _loanReminders = 'loan_reminders';
  static const _jobReminders = 'job_reminders';

  SharedPreferences? get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final language = AppLanguage.fromCode(prefs?.getString(_language)) ??
        AppLanguage.ofPhone(ref.watch(phoneLanguagesProvider));
    useLanguage(language);
    // Unknown names, for example from a newer version, fall back to the default
    return AppSettings(
      language: language,
      theme: AppThemeChoice.values.asNameMap()[prefs?.getString(_theme)] ??
          AppThemeChoice.dark,
      startTab: StartTab.values.asNameMap()[prefs?.getString(_startTab)] ??
          StartTab.dashboard,
      hideAmounts: prefs?.getBool(_hideAmounts) ?? false,
      appLock: prefs?.getBool(_appLock) ?? false,
      loanReminders: prefs?.getBool(_loanReminders) ?? false,
      jobReminders: prefs?.getBool(_jobReminders) ?? false,
    );
  }

  void setLanguage(AppLanguage language) {
    useLanguage(language);
    state = state.copyWith(language: language);
    _prefs?.setString(_language, language.code);
  }

  void setTheme(AppThemeChoice theme) {
    state = state.copyWith(theme: theme);
    _prefs?.setString(_theme, theme.name);
  }

  void setStartTab(StartTab tab) {
    state = state.copyWith(startTab: tab);
    _prefs?.setString(_startTab, tab.name);
  }

  void setHideAmounts(bool hide) {
    state = state.copyWith(hideAmounts: hide);
    _prefs?.setBool(_hideAmounts, hide);
  }

  void setAppLock(bool on) {
    state = state.copyWith(appLock: on);
    _prefs?.setBool(_appLock, on);
  }

  void setReminders({bool? loans, bool? jobs}) {
    state = state.copyWith(loanReminders: loans, jobReminders: jobs);
    _prefs?.setBool(_loanReminders, state.loanReminders);
    _prefs?.setBool(_jobReminders, state.jobReminders);
  }
}
