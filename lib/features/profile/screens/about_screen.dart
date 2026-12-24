import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/widgets/app_logo.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

import '../widgets/profile_tiles.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return ProfilePage(
      title: context.texts.about,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const SizedBox(height: 16),
        const Center(child: AppLogo(size: 72)),
        const SizedBox(height: 14),
        Text('FarmAbook',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.primaryText)),
        const SizedBox(height: 4),
        Text(context.texts.versionLabel(appVersion),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: colors.secondaryText)),
        const SizedBox(height: 16),
        Text(context.texts.aboutText,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: colors.primaryText)),
        const SizedBox(height: 28),
        TileGroup(children: [
          ProfileTile(
            icon: Icons.description_outlined,
            title: context.texts.licences,
            onTap: () => showLicensePage(
                context: context,
                applicationName: 'FarmAbook',
                applicationVersion: appVersion),
          ),
        ]),
      ]),
    );
  }
}
