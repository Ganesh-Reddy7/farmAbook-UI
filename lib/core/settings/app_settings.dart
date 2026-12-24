import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeChoice {
  dark('Dark', Icons.dark_mode_outlined),
  light('Light', Icons.light_mode_outlined),
  system('Auto', Icons.phone_android_outlined);

  const AppThemeChoice(this.label, this.icon);
  final String label;
  final IconData icon;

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
  dashboard('Dashboard'),
  loans('Loan Management'),
  tractor('Tractor');

  const StartTab(this.label);
  final String label;
}

/// Choices kept on this phone.
class AppSettings {
  const AppSettings({
    this.theme = AppThemeChoice.dark,
    this.startTab = StartTab.dashboard,
    this.hideAmounts = false,
    this.appLock = false,
    this.loanReminders = false,
    this.jobReminders = false,
  });

  final AppThemeChoice theme;
  final StartTab startTab;

  /// Hides the amounts on the profile screen.
  final bool hideAmounts;

  /// Asks for the fingerprint or phone PIN before showing the app.
  final bool appLock;
  final bool loanReminders;
  final bool jobReminders;

  AppSettings copyWith({
    AppThemeChoice? theme,
    StartTab? startTab,
    bool? hideAmounts,
    bool? appLock,
    bool? loanReminders,
    bool? jobReminders,
  }) =>
      AppSettings(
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

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

class AppSettingsNotifier extends Notifier<AppSettings> {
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
    // Unknown names, for example from a newer version, fall back to the default
    return AppSettings(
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
