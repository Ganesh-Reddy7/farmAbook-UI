import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';

import 'auth_widgets.dart';

/// Bar and word under a new password. Hidden while the field is empty.
class PasswordStrength extends StatelessWidget {
  const PasswordStrength({super.key, required this.controller});

  final TextEditingController controller;

  static const _colors = [
    AuthColors.error,
    Color(0xFFE2A54A),
    Color(0xFFD9CF5A),
    AuthColors.accent,
  ];

  /// 0 (shorter than the 8 characters the backend needs) to 3 (strong).
  static int score(String password) {
    if (password.length < 8) return 0;
    var score = 1;
    if (password.length >= 12) score++;
    final kinds = [r'[a-z]', r'[A-Z]', r'\d', r'[^A-Za-z0-9]']
        .where((kind) => RegExp(kind).hasMatch(password))
        .length;
    if (kinds >= 3) score++;
    return score;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, __) {
        if (value.text.isEmpty) return const SizedBox.shrink();
        final level = score(value.text);
        final texts = context.texts;
        final label = [
          texts.strengthTooShort,
          texts.strengthWeak,
          texts.strengthGood,
          texts.strengthStrong,
        ][level];
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            children: [
              for (var i = 0; i < _colors.length; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: i <= level ? _colors[level] : AuthColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              SizedBox(
                width: 64,
                child: Text(label,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 13, color: _colors[level])),
              ),
            ],
          ),
        );
      },
    );
  }
}
