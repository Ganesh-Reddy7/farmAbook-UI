import 'dart:io';

import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProviderContainer> start() async {
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider
          .overrideWithValue(await SharedPreferences.getInstance()),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  test('settings are still there after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await start();
    expect(first.read(appSettingsProvider).theme, AppThemeChoice.dark);
    first.read(appSettingsProvider.notifier)
      ..setTheme(AppThemeChoice.light)
      ..setStartTab(StartTab.tractor)
      ..setHideAmounts(true);

    final settings = (await start()).read(appSettingsProvider);
    expect(settings.theme, AppThemeChoice.light);
    expect(settings.startTab, StartTab.tractor);
    expect(settings.hideAmounts, isTrue);
  });

  test('unknown stored values fall back to the defaults', () async {
    SharedPreferences.setMockInitialValues(
        {'app_theme': 'purple', 'start_tab': 'gone'});
    final settings = (await start()).read(appSettingsProvider);
    expect(settings.theme, AppThemeChoice.dark);
    expect(settings.startTab, StartTab.dashboard);
  });

  test('the light mode shows the dark palette and the other way round', () {
    ThemeMode mode(AppThemeChoice choice, Brightness phone) =>
        choice.mode(phone);
    expect(mode(AppThemeChoice.dark, Brightness.light), ThemeMode.light);
    expect(mode(AppThemeChoice.light, Brightness.dark), ThemeMode.dark);
    expect(mode(AppThemeChoice.system, Brightness.dark), ThemeMode.light);
    expect(mode(AppThemeChoice.system, Brightness.light), ThemeMode.dark);
  });

  test('the version shown is the one in pubspec.yaml', () {
    expect(File('pubspec.yaml').readAsStringSync(),
        contains('version: $appVersion+'));
  });
}
