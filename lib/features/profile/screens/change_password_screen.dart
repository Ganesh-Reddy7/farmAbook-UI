import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/auth/widgets/password_strength.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/profile_providers.dart';
import '../widgets/profile_tiles.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _visible = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_current, _next, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileServiceProvider)
          .changePassword(_current.text, _next.text);
      if (!mounted) return;
      showMessage(context, context.texts.passwordChanged);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, apiErrorText(e));
    }
  }

  Widget _field(String label, TextEditingController controller,
      String? Function(String) check) {
    final colors = appColorsOf(context);
    return TextFormField(
      controller: controller,
      obscureText: !_visible,
      autocorrect: false,
      enableSuggestions: false,
      validator: (text) => check(text ?? ''),
      style: TextStyle(color: colors.primaryText, fontSize: 15),
      cursorColor: colors.accent,
      decoration: appInputDecoration(colors, label, Icons.lock_outline),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return ProfilePage(
      title: context.texts.changePassword,
      child: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          _field(context.texts.currentPassword, _current,
              (text) => text.isEmpty ? context.texts.enterCurrentPassword : null),
          const SizedBox(height: 14),
          _field(context.texts.newPassword, _next, (text) {
            if (text.length < 8) return context.texts.useAtLeast8;
            if (text.length > 72) return context.texts.useAtMost72;
            return text == _current.text
                ? context.texts.passwordNotNew
                : null;
          }),
          PasswordStrength(controller: _next),
          const SizedBox(height: 14),
          _field(context.texts.repeatPassword, _repeat,
              (text) => text == _next.text ? null : context.texts.passwordsDiffer),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: colors.accent,
            checkColor: Colors.black87,
            side: BorderSide(color: colors.secondaryText, width: 1.5),
            title: Text(context.texts.showPasswords,
                style: TextStyle(fontSize: 14, color: colors.primaryText)),
            value: _visible,
            onChanged: (value) => setState(() => _visible = value ?? false),
          ),
          const SizedBox(height: 12),
          AppSaveButton(
              label: context.texts.changePassword, saving: _saving, onPressed: _save),
        ]),
      ),
    );
  }
}
