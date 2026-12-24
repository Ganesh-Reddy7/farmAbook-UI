import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/profile_tiles.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen(
      {super.key, this.phone = supportPhone, this.email = supportEmail});

  /// Rows without a contact are left out.
  final String phone;
  final String email;

  Future<void> _open(BuildContext context, String address) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(address),
          mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) showMessage(context, context.texts.couldNotOpen);
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final answers = [
      (texts.helpYearQ, texts.helpYearA),
      (texts.helpProfitQ, texts.helpProfitA),
      (texts.helpCropQ, texts.helpCropA),
      (texts.helpClientQ, texts.helpClientA),
      (texts.helpJobQ, texts.helpJobA),
      (texts.helpShareQ, texts.helpShareA),
    ];
    return ProfilePage(
      title: context.texts.howAppWorks,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (phone.isNotEmpty || email.isNotEmpty)
            TileGroup(title: context.texts.contactUs, children: [
              if (phone.isNotEmpty) ...[
                ProfileTile(
                  icon: Icons.call_outlined,
                  title: context.texts.call,
                  value: phone,
                  onTap: () => _open(context, 'tel:+91$phone'),
                ),
                ProfileTile(
                  icon: Icons.chat_outlined,
                  title: 'WhatsApp',
                  onTap: () => _open(context, 'https://wa.me/91$phone'),
                ),
              ],
              if (email.isNotEmpty)
                ProfileTile(
                  icon: Icons.mail_outline,
                  title: context.texts.email,
                  subtitle: email,
                  onTap: () => _open(context, 'mailto:$email'),
                ),
            ]),
          TileGroup(title: context.texts.questions, children: [
            for (final (question, answer) in answers)
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  iconColor: colors.accent,
                  collapsedIconColor: colors.secondaryText,
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  title: Text(question,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: colors.primaryText)),
                  children: [
                    Text(answer,
                        style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: colors.secondaryText)),
                  ],
                ),
              ),
          ]),
        ],
      ),
    );
  }
}
