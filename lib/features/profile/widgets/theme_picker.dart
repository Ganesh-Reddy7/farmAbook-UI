import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The only place to change the theme.
class ThemePicker extends ConsumerWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final current = ref.watch(appSettingsProvider).theme;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.texts.theme,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: colors.primaryText)),
        const SizedBox(height: 10),
        Row(children: [
          for (final choice in AppThemeChoice.values) ...[
            if (choice.index > 0) const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                button: true,
                selected: choice == current,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () =>
                      ref.read(appSettingsProvider.notifier).setTheme(choice),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: choice == current
                          ? colors.accent.withValues(alpha: 0.12)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: choice == current
                              ? colors.accent
                              : colors.border),
                    ),
                    child: Column(children: [
                      Icon(choice.icon,
                          size: 20,
                          color: choice == current
                              ? colors.accent
                              : colors.secondaryText),
                      const SizedBox(height: 4),
                      Text(choice.label(context.texts),
                          style: TextStyle(
                              fontSize: 13, color: colors.primaryText)),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ]),
        if (current == AppThemeChoice.system) ...[
          const SizedBox(height: 8),
          Text(context.texts.themeAutoHint,
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        ],
      ]),
    );
  }
}
