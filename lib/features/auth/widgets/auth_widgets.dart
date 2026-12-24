import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sign-in and registration always use the dark brand colours, whatever theme
/// the user picked inside the app.
abstract final class AuthColors {
  static const background = Color(0xFF081712);
  static const field = Color(0xFF0F211A);
  static const border = Color(0xFF2C4437);
  static const accent = Color(0xFF7CB950);
  static const onAccent = Color(0xFF0C1914);
  static const text = Color(0xFFEAF3DC);
  static const secondaryText = Color(0xFF9DB58A);
  static const error = Color(0xFFFF8A80);
}

/// Page frame shared by both screens: scrolls when the keyboard is open and
/// keeps a readable width on tablets.
class AuthPage extends StatelessWidget {
  const AuthPage({super.key, this.header, this.appBar, required this.child});

  final Widget? header;
  final PreferredSizeWidget? appBar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: AuthColors.background,
        appBar: appBar,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) header!,
              SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title,
              style: const TextStyle(
                  fontSize: 28,
                  height: 1.2,
                  letterSpacing: -0.4,
                  fontWeight: FontWeight.w700,
                  color: AuthColors.text)),
        ),
        const SizedBox(height: 8),
        Text(subtitle,
            style: const TextStyle(
                fontSize: 15, height: 1.4, color: AuthColors.secondaryText)),
      ],
    );
  }
}

InputDecoration authInputDecoration(
  String label, {
  IconData? icon,
  Widget? prefix,
  Widget? suffix,
  String? errorText,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AuthColors.secondaryText, fontSize: 15),
    floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) => TextStyle(
        color: states.contains(WidgetState.error)
            ? AuthColors.error
            : states.contains(WidgetState.focused)
                ? AuthColors.accent
                : AuthColors.secondaryText)),
    filled: true,
    fillColor: AuthColors.field,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    prefixIcon:
        prefix ?? Icon(icon, size: 21, color: AuthColors.secondaryText),
    suffixIcon: suffix,
    errorText: errorText,
    errorStyle: const TextStyle(color: AuthColors.error, fontSize: 13),
    errorMaxLines: 2,
    enabledBorder: border(AuthColors.border),
    focusedBorder: border(AuthColors.accent, 1.6),
    errorBorder: border(AuthColors.error),
    focusedErrorBorder: border(AuthColors.error, 1.6),
  );
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.icon,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.onDone,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final IconData? icon;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;

  /// Set on the last field: the keyboard then shows "done" and calls this.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      obscureText: obscureText,
      autocorrect: false,
      enableSuggestions: !obscureText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      textCapitalization: textCapitalization,
      textInputAction:
          onDone == null ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: onDone == null ? null : (_) => onDone!(),
      style: const TextStyle(fontSize: 16, color: AuthColors.text),
      cursorColor: AuthColors.accent,
      decoration: authInputDecoration(label,
          icon: icon, prefix: prefix, suffix: suffix),
    );
  }
}

class AuthPhoneField extends StatelessWidget {
  const AuthPhoneField({super.key, required this.controller});

  final TextEditingController controller;

  static String? validate(String? value) {
    final phone = value ?? '';
    if (phone.isEmpty) return appTexts.enterMobile;
    if (phone.length != 10) return appTexts.enterTenDigits;
    if (!RegExp(r'^[6-9]').hasMatch(phone)) {
      return appTexts.enterIndianMobile;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: context.texts.mobileNumber,
      controller: controller,
      validator: validate,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      prefix: const Padding(
        padding: EdgeInsets.only(left: 16, right: 12),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text('+91',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AuthColors.text)),
        ),
      ),
    );
  }
}

class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.isNew = false,
    this.onDone,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;

  /// Lets password managers offer to create a password.
  final bool isNew;
  final VoidCallback? onDone;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: widget.label,
      controller: widget.controller,
      validator: widget.validator,
      icon: Icons.lock_outline_rounded,
      obscureText: !_visible,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password
      ],
      onDone: widget.onDone,
      suffix: IconButton(
        tooltip: _visible ? context.texts.hidePassword : context.texts.showPassword,
        icon: Icon(
            _visible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 21,
            color: AuthColors.secondaryText),
        onPressed: () => setState(() => _visible = !_visible),
      ),
    );
  }
}

class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: AuthColors.accent,
        foregroundColor: AuthColors.onAccent,
        disabledBackgroundColor: AuthColors.accent.withValues(alpha: 0.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: loading
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AuthColors.onAccent,
                  semanticsLabel: context.texts.pleaseWait),
            )
          : Text(label,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    );
  }
}

/// Result of the last request. It stays in the form until the next attempt.
class AuthNotice extends StatelessWidget {
  const AuthNotice(this.message, {super.key, this.isError = true});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AuthColors.error : AuthColors.accent;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                size: 20,
                color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message,
                  style: const TextStyle(
                      fontSize: 14, height: 1.4, color: AuthColors.text)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "New here? Create account" line under a form.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question,
            style: const TextStyle(
                fontSize: 14, color: AuthColors.secondaryText)),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AuthColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(action,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
