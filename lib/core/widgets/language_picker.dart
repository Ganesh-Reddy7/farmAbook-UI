import 'package:farmabook/core/l10n/app_language.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Used before login and in the profile. Changes the app at once.
Future<void> chooseLanguage(
  BuildContext context,
  WidgetRef ref, {
  required Color backgroundColor,
  required Color textColor,
}) async {
  final picked = await CommonBottomSheetSelector.show<AppLanguage>(
    context: context,
    title: context.texts.chooseLanguage,
    items: AppLanguage.values,
    displayText: (language) => language.nativeName,
    backgroundColor: backgroundColor,
    textColor: textColor,
    selected: ref.read(appSettingsProvider).language,
  );
  if (picked != null && context.mounted) {
    ref.read(appSettingsProvider.notifier).setLanguage(picked);
  }
}
