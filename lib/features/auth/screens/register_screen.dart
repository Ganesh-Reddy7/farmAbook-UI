import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/auth_service.dart';
import '../models/role_type.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/password_strength.dart';

/// Registration in two steps: who you are, then a password. Closes with the
/// registered mobile number so the login screen can fill it in.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _detailsForm = GlobalKey<FormState>();
  final _passwordForm = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _authService = AuthService();

  bool _onPasswordStep = false;
  bool _detailsSubmitted = false;
  bool _passwordSubmitted = false;
  bool _termsAccepted = false;
  bool _loading = false;
  String? _error;

  List<RoleType> _roles = [];
  RoleType? _role;
  bool _rolesLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  @override
  void dispose() {
    for (final controller in [_name, _phone, _email, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadRoles() async {
    setState(() => _rolesLoading = true);
    try {
      final roles = await _authService.fetchRoleTypes();
      if (!mounted) return;
      setState(() {
        _roles = roles;
        _role = roles.firstOrNull;
      });
    } catch (_) {
      // The role field shows that nothing loaded and offers a retry
    } finally {
      if (mounted) setState(() => _rolesLoading = false);
    }
  }

  /// Roles the app does not know yet keep the name of the backend.
  String _roleLabel(RoleType role) => switch (role.roleName) {
        'FARMER' => context.texts.roleFarmer,
        'BUYER' => context.texts.roleBuyer,
        '' => '',
        final name => name[0].toUpperCase() + name.substring(1).toLowerCase(),
      };

  Future<void> _pickRole() async {
    FocusScope.of(context).unfocus();
    final picked = await CommonBottomSheetSelector.show<RoleType>(
      context: context,
      title: context.texts.selectRole,
      items: _roles,
      displayText: _roleLabel,
      backgroundColor: AuthColors.field,
      textColor: AuthColors.text,
      selected: _role,
    );
    if (picked != null && mounted) setState(() => _role = picked);
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    setState(() => _detailsSubmitted = true);
    if (!_detailsForm.currentState!.validate() || _role == null) return;
    setState(() {
      _onPasswordStep = true;
      _error = null;
    });
  }

  void _backToDetails() => setState(() {
        _onPasswordStep = false;
        _error = null;
      });

  Future<void> _createAccount() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _passwordSubmitted = true;
      _error = null;
    });
    if (!_passwordForm.currentState!.validate() || !_termsAccepted) return;

    setState(() => _loading = true);
    try {
      await _authService.register(
        username: _name.text.trim(),
        phone: _phone.text,
        password: _password.text,
        email: _email.text.trim(),
        roleType: _role!.roleName,
      );
      if (!mounted) return;
      TextInput.finishAutofillContext();
      Navigator.of(context).pop(_phone.text);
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

  @override
  Widget build(BuildContext context) {
    return PopScope<String>(
      canPop: !_onPasswordStep && !_loading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_loading) _backToDetails();
      },
      child: AuthPage(
        appBar: AppBar(
          backgroundColor: AuthColors.background,
          foregroundColor: AuthColors.text,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 0,
          title: _StepProgress(step: _onPasswordStep ? 2 : 1),
        ),
        // The controllers live in this state, so going back loses nothing
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _onPasswordStep ? _passwordStep() : _detailsStep(),
        ),
      ),
    );
  }

  AutovalidateMode _validateMode(bool submitted) => submitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  Widget _detailsStep() {
    return Form(
      key: _detailsForm,
      autovalidateMode: _validateMode(_detailsSubmitted),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeading(
              title: context.texts.createYourAccount,
              subtitle: context.texts.registerSubtitle,
            ),
            const SizedBox(height: 28),
            AuthTextField(
              label: context.texts.fullName,
              controller: _name,
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.texts.enterFullName
                  : null,
            ),
            const SizedBox(height: 16),
            AuthPhoneField(controller: _phone),
            const SizedBox(height: 16),
            AuthTextField(
              label: context.texts.email,
              controller: _email,
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: (value) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch((value ?? '').trim())
                  ? null
                  : context.texts.enterEmail,
              onDone: _continue,
            ),
            const SizedBox(height: 16),
            _roleField(),
            const SizedBox(height: 28),
            AuthButton(label: context.texts.continueLabel, onPressed: _continue),
            const SizedBox(height: 16),
            AuthSwitchLink(
              question: context.texts.haveAccount,
              action: context.texts.signIn,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleField() {
    final role = _role;
    final failed = !_rolesLoading && _roles.isEmpty;
    final String text;
    if (_rolesLoading) {
      text = context.texts.loadingRoles;
    } else if (failed) {
      text = context.texts.tapToTryAgain;
    } else {
      text = role == null ? context.texts.selectRole : _roleLabel(role);
    }
    return Semantics(
      button: true,
      child: InkWell(
        onTap: _rolesLoading ? null : (failed ? _loadRoles : _pickRole),
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: authInputDecoration(
            context.texts.role,
            icon: Icons.badge_outlined,
            errorText: failed ? context.texts.rolesFailed : null,
            suffix: Icon(
                failed
                    ? Icons.refresh_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: AuthColors.secondaryText),
          ),
          child: Text(text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, color: AuthColors.text)),
        ),
      ),
    );
  }

  Widget _passwordStep() {
    return Form(
      key: _passwordForm,
      autovalidateMode: _validateMode(_passwordSubmitted),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeading(
              title: context.texts.setPassword,
              subtitle: context.texts.setPasswordFor(_phone.text),
            ),
            const SizedBox(height: 28),
            if (_error != null) ...[
              AuthNotice(_error!),
              const SizedBox(height: 20),
            ],
            AuthPasswordField(
              label: context.texts.password,
              controller: _password,
              isNew: true,
              validator: (value) => (value ?? '').length < 8
                  ? context.texts.passwordMin
                  : null,
            ),
            PasswordStrength(controller: _password),
            const SizedBox(height: 16),
            AuthPasswordField(
              label: context.texts.confirmPassword,
              controller: _confirm,
              isNew: true,
              validator: (value) =>
                  value != _password.text ? context.texts.passwordsDoNotMatch : null,
              onDone: _createAccount,
            ),
            const SizedBox(height: 12),
            _terms(),
            const SizedBox(height: 20),
            AuthButton(
                label: context.texts.createAccount,
                loading: _loading,
                onPressed: _createAccount),
          ],
        ),
      ),
    );
  }

  Widget _terms() {
    final missing = _passwordSubmitted && !_termsAccepted;
    return CheckboxListTile(
      value: _termsAccepted,
      onChanged: (value) => setState(() => _termsAccepted = value ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      activeColor: AuthColors.accent,
      checkColor: AuthColors.onAccent,
      side: BorderSide(
          color: missing ? AuthColors.error : AuthColors.secondaryText,
          width: 1.5),
      title: Text(context.texts.acceptTerms,
          style: TextStyle(
              fontSize: 14, height: 1.4, color: AuthColors.secondaryText)),
      subtitle: missing
          ? Text(context.texts.acceptTermsFirst,
              style: TextStyle(fontSize: 13, color: AuthColors.error))
          : null,
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step});

  static const _steps = 2;
  final int step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 24),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: step / _steps),
                duration: const Duration(milliseconds: 220),
                builder: (_, value, __) => ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 4,
                    color: AuthColors.accent,
                    backgroundColor: AuthColors.border,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(context.texts.stepOf(step, _steps),
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AuthColors.secondaryText)),
        ],
      ),
    );
  }
}
