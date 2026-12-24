import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/profile_providers.dart';
import '../providers/sign_out.dart';
import '../widgets/profile_tiles.dart';

class CloseAccountScreen extends ConsumerStatefulWidget {
  const CloseAccountScreen({super.key});

  @override
  ConsumerState<CloseAccountScreen> createState() => _CloseAccountScreenState();
}

class _CloseAccountScreenState extends ConsumerState<CloseAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _closing = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (!_form.currentState!.validate()) return;
    final sure = await confirm(
      context,
      title: context.texts.closeAccountTitle,
      message: context.texts.closeAccountText,
      confirmLabel: context.texts.closeAccount,
    );
    if (!sure || !mounted) return;
    setState(() => _closing = true);
    try {
      await ref.read(profileServiceProvider).closeAccount(_password.text);
      await signOut(ref);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _closing = false);
      showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return ProfilePage(
      title: context.texts.closeAccount,
      child: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(context.texts.whatHappens,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
          const SizedBox(height: 10),
          for (final text in [
            context.texts.closeNoLogin,
            context.texts.closeRecordsKept,
            context.texts.closeNumberKept,
            context.texts.closeNoReopen,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('•  ', style: TextStyle(color: colors.secondaryText)),
                Expanded(
                  child: Text(text,
                      style:
                          TextStyle(fontSize: 14, color: colors.primaryText)),
                ),
              ]),
            ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            validator: (text) =>
                text!.isEmpty ? context.texts.confirmWithPassword : null,
            style: TextStyle(color: colors.primaryText, fontSize: 15),
            cursorColor: colors.accent,
            decoration: appInputDecoration(
                colors, context.texts.yourPassword, Icons.lock_outline),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: _closing ? null : _close,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Colors.redAccent),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(_closing ? context.texts.closing : context.texts.closeAccount),
          ),
        ]),
      ),
    );
  }
}
