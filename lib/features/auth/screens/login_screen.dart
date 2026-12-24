import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/models/user.dart';
import 'package:farmabook/screens/main_dashboard_screen.dart';
import 'package:farmabook/screens/userProfile/complete_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/auth_service.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _authService = AuthService();

  bool _loading = false;
  bool _submitted = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Currently only FARMER has a profile-completion flow. Roles without a
  /// matching profileStatus entry, or with no profileStatus at all, are
  /// treated as complete so they aren't blocked from the dashboard.
  bool _needsProfileCompletion(User user) {
    final role = user.primaryRole;
    if (role == null || user.profileStatus.isEmpty) return false;
    for (final status in user.profileStatus) {
      if (status.roleType == role) return !status.profileComplete;
    }
    return false;
  }

  Future<void> _signIn() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _error = null;
      _success = null;
    });
    if (!_form.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final user = await _authService.login(_phone.text, _password.text);
      if (!mounted) return;
      TextInput.finishAutofillContext();
      final next = _needsProfileCompletion(user)
          ? CompleteProfileScreen(user: user)
          : const MainDashboardScreen();
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => next,
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = apiErrorText(e));
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.texts.errorUnknown);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    final phone = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const RegisterScreen()));
    if (phone == null || !mounted) return;
    setState(() {
      _phone.text = phone;
      _password.clear();
      _submitted = false;
      _error = null;
      _success = context.texts.accountCreated;
    });
  }

  // The backend has no password reset yet
  void _forgotPassword() {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AuthColors.field,
        title: Text(context.texts.forgotPasswordTitle,
            style: TextStyle(fontSize: 20, color: AuthColors.text)),
        content: Text(
            context.texts.forgotPasswordText,
            style: TextStyle(
                fontSize: 15, height: 1.4, color: AuthColors.secondaryText)),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AuthColors.accent),
            onPressed: () => Navigator.pop(dialog),
            child: Text(context.texts.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notice = _error ?? _success;
    return AuthPage(
      header: const AuthHeader(),
      child: Form(
        key: _form,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeading(
                title: context.texts.welcomeBack,
                subtitle: context.texts.signInSubtitle,
              ),
              const SizedBox(height: 28),
              if (notice != null) ...[
                AuthNotice(notice, isError: _error != null),
                const SizedBox(height: 20),
              ],
              AuthPhoneField(controller: _phone),
              const SizedBox(height: 16),
              AuthPasswordField(
                label: context.texts.password,
                controller: _password,
                validator: (value) => value == null || value.isEmpty
                    ? context.texts.enterPassword
                    : null,
                onDone: _signIn,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _forgotPassword,
                  style: TextButton.styleFrom(
                      foregroundColor: AuthColors.secondaryText,
                      padding: const EdgeInsets.symmetric(horizontal: 4)),
                  child: Text(context.texts.forgotPassword),
                ),
              ),
              const SizedBox(height: 12),
              AuthButton(
                  label: context.texts.signIn, loading: _loading, onPressed: _signIn),
              const SizedBox(height: 16),
              AuthSwitchLink(
                question: context.texts.newToApp,
                action: context.texts.createAccount,
                onPressed: _loading ? null : _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
