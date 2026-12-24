import 'dart:typed_data';

import 'package:farmabook/core/widgets/app_header.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// Page with the plain title bar all profile screens share.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text(title,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: colors.primaryText)),
        actions: actions,
      ),
      body: SafeArea(child: child),
    );
  }
}

/// Titled box around related rows.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Semantics(
              header: true,
              child: Text(title!,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.secondaryText)),
            ),
          ),
        Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Column(children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0)
                  Divider(
                      height: 1, indent: 60, endIndent: 16, color: colors.border),
                child,
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

/// One row: icon, title, and what is behind it.
class ProfileTile extends StatelessWidget {
  const ProfileTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.color,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Current choice, shown before the arrow.
  final String? value;
  final VoidCallback? onTap;

  /// For rows that stand out, such as logging out.
  final Color? color;

  /// Takes the place of the arrow, for example a switch.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final tint = color ?? colors.accent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: tint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: color ?? colors.primaryText)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!,
                    style:
                        TextStyle(fontSize: 13, color: colors.secondaryText)),
              ],
            ]),
          ),
          if (value != null) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(value!,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: colors.secondaryText)),
            ),
          ],
          if (trailing != null)
            trailing!
          else if (onTap != null && color == null) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 20, color: colors.secondaryText),
          ],
        ]),
      ),
    );
  }
}

/// Row with a switch.
class SwitchTile extends StatelessWidget {
  const SwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return MergeSemantics(
        child: ProfileTile(
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: () => onChanged(!value),
          trailing: Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: Colors.green,
            activeThumbColor: Colors.white,
            // The defaults follow the opposite palette, see appColorsOf
            inactiveTrackColor: colors.card,
            inactiveThumbColor: colors.secondaryText,
            trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.selected)
                    ? Colors.transparent
                    : colors.secondaryText),
          ),
        ),
      );
  }
}

/// The user's photo, or the initials without one.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(
      {super.key, required this.name, this.radius = 30, this.photo});

  final String name;
  final double radius;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.accent.withValues(alpha: 0.16),
      foregroundImage: photo == null ? null : MemoryImage(photo!),
      child: name.trim().isEmpty
          ? Icon(Icons.person_outline, size: radius, color: colors.accent)
          : Text(AppHeader.initialsOf(name),
              style: TextStyle(
                  fontSize: radius * 0.7,
                  fontWeight: FontWeight.w600,
                  color: colors.accent)),
    );
  }
}
