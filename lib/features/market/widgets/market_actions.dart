import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/market_providers.dart';
import '../screens/market_profile_screen.dart';

/// Sends something to the market, then updates every open screen. Shows [done]
/// or the error. Returns whether it worked.
Future<bool> runMarketAction(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action, {
  String? done,
}) async {
  final sending = ref.read(marketSendingProvider.notifier);
  sending.state++;
  try {
    await action();
    if (!context.mounted) return true;
    refreshMarket(ref);
    if (done != null) showMessage(context, done);
    return true;
  } catch (e) {
    if (!context.mounted) return false;
    // Someone else was faster, so what is on the screen is out of date
    if (e is ApiException && e.statusCode == 409) refreshMarket(ref);
    showMessage(context, apiErrorText(e));
    return false;
  } finally {
    sending.state--;
  }
}

Future<T?> openMarketPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(SlideFromRightRoute(page: page));

/// Buying needs a verified account. Offers to go there when it is not.
Future<bool> ensureCanBuy(BuildContext context, WidgetRef ref) async {
  try {
    final profile = await ref.read(marketProfileProvider.future);
    if (profile.verified) return true;
  } catch (e) {
    if (context.mounted) showMessage(context, apiErrorText(e));
    return false;
  }
  if (!context.mounted) return false;
  final go = await confirm(context,
      title: context.texts.marketVerifyFirstQ,
      message: context.texts.marketVerifyFirstText,
      confirmLabel: context.texts.marketProfile);
  if (go && context.mounted) {
    await openMarketPage(context, const MarketProfileScreen());
  }
  return false;
}

Future<void> callPhone(BuildContext context, String phone) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri(scheme: 'tel', path: phone),
        mode: LaunchMode.externalApplication);
  } catch (_) {
    // reported below
  }
  if (!opened && context.mounted) {
    showMessage(context, context.texts.callFailed);
  }
}

/// A bottom sheet that stays above the keyboard.
Future<T?> showMarketSheet<T>(
    BuildContext context, String title, WidgetBuilder builder) {
  final colors = appColorsOf(context);
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: colors.card,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheet) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.viewInsetsOf(sheet).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
          const SizedBox(height: 16),
          builder(sheet),
        ],
      ),
    ),
  );
}

/// Asks for one line of text. Null when the user closes the sheet.
Future<String?> askMarketText(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
  required String? Function(String text) check,
  bool decimal = false,
}) =>
    showMarketSheet<String>(
        context,
        title,
        (_) => _TextForm(
            label: label,
            confirmLabel: confirmLabel,
            check: check,
            decimal: decimal));

class _TextForm extends StatefulWidget {
  const _TextForm(
      {required this.label,
      required this.confirmLabel,
      required this.check,
      required this.decimal});

  final String label;
  final String confirmLabel;
  final String? Function(String) check;
  final bool decimal;

  @override
  State<_TextForm> createState() => _TextFormState();
}

class _TextFormState extends State<_TextForm> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(children: [
        AppTextField(
          label: widget.label,
          icon: widget.decimal ? Icons.currency_rupee : Icons.edit_outlined,
          controller: _text,
          decimal: widget.decimal,
          maxLength: 300,
          maxLines: widget.decimal ? 1 : 4,
          validator: (text) => widget.check((text ?? '').trim()),
        ),
        const SizedBox(height: 16),
        AppSaveButton(
          label: widget.confirmLabel,
          saving: false,
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(context, _text.text.trim());
            }
          },
        ),
      ]),
    );
  }
}
