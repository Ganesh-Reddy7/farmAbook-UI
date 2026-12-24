import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';

import 'form_widgets.dart';

/// Centred message for empty and error states, with an optional action.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          Icon(icon, size: 44, color: colors.secondaryText),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: colors.primaryText)),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!, style: TextStyle(color: colors.accent)),
            ),
          ],
        ],
      ),
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Returns true only when the user taps [confirmLabel].
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
}) async {
  final colors = appColorsOf(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      backgroundColor: colors.background,
      title: Text(title, style: TextStyle(color: colors.primaryText)),
      content: Text(message, style: TextStyle(color: colors.secondaryText)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(cancelLabel ?? context.texts.cancel, style: TextStyle(color: colors.secondaryText)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(confirmLabel, style: TextStyle(color: colors.accent)),
        ),
      ],
    ),
  );
  return answer ?? false;
}
