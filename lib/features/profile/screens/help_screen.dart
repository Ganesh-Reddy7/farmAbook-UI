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
    if (!opened && context.mounted) showMessage(context, 'Could not open this');
  }


  static const _answers = [
    (
      'Which months does a year cover?',
      'A year runs from April to March. 2026-27 means April 2026 to March '
          '2027. Crops, tractor and reports all use the same year.'
    ),
    (
      'How is my profit worked out?',
      'Crop returns and tractor returns, minus crop investments and tractor '
          'expenses. Loans are not part of the profit and are shown '
          'separately.'
    ),
    (
      'How do I record a crop?',
      'Add your land under Profile, My land. Then open Dashboard, Crops and '
          'add the crop on that land. Investments and returns are added to '
          'the crop.'
    ),
    (
      "How do I count tractor work in a client's balance?",
      'Choose the saved client when you add a return. A return with only a '
          'typed name appears in your returns, but not in a client’s balance.'
    ),
    (
      'What is a tractor job?',
      'Work planned for later. Open the clock button on the Tractor tab to '
          'add, start and end jobs. Add a return as well to record the money '
          'you earned.'
    ),
    (
      'How do I share my accounts?',
      'Open Profile, Reports, choose the year and tap Share statement. You '
          'can share a PDF, send it on WhatsApp or copy the text.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return ProfilePage(
      title: 'How FarmAbook works',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (phone.isNotEmpty || email.isNotEmpty)
            TileGroup(title: 'Contact us', children: [
              if (phone.isNotEmpty) ...[
                ProfileTile(
                  icon: Icons.call_outlined,
                  title: 'Call',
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
                  title: 'Email',
                  subtitle: email,
                  onTap: () => _open(context, 'mailto:$email'),
                ),
            ]),
          TileGroup(title: 'Questions', children: [
            for (final (question, answer) in _answers)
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
