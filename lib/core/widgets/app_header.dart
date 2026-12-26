import 'dart:typed_data';

import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';

import 'app_logo.dart';
import 'form_widgets.dart';

/// Top bar shared by the main tabs: logo, app and user name, and profile.
/// The theme is chosen in the profile.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.userName,
    required this.onOpenProfile,
    this.photo,
    this.actions = const [],
  });

  /// Null until the stored login is loaded.
  final String? userName;
  final VoidCallback onOpenProfile;

  /// Shown instead of the initials.
  final Uint8List? photo;

  /// Extra buttons of the open tab, shown before the profile.
  final List<Widget> actions;

  /// "Ramesh Kumar" -> "RK"
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    return [words.first, if (words.length > 1) words.last]
        .map((word) => word.characters.take(1).toString())
        .join()
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    // The app maps its light mode to the dark palette, see appColorsOf
    final looksDark = Theme.of(context).brightness != Brightness.dark;
    final name = userName?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 12),
      child: Row(children: [
        const AppLogo(size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(appName,
                    style: TextStyle(
                        fontSize: 18,
                        height: 1.2,
                        letterSpacing: -0.2,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText)),
              ),
              if (name.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 13, color: colors.secondaryText)),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        ...actions,
        IconButton(
          tooltip: context.texts.profile,
          padding: EdgeInsets.zero,
          icon: CircleAvatar(
            radius: 18,
            backgroundColor: colors.accent.withValues(alpha: 0.16),
            foregroundImage: photo == null ? null : MemoryImage(photo!),
            child: name.isEmpty
                ? Icon(Icons.person_outline, size: 20, color: colors.accent)
                : Text(initialsOf(name),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: looksDark
                            ? colors.accent
                            : Colors.green.shade800)),
          ),
          onPressed: onOpenProfile,
        ),
      ]),
    );
  }
}
