import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/RoleType.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import 'userProfile/complete_profile_screen.dart';
import 'main_dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const AuthScreen({super.key, required this.toggleTheme});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  // ─── Theme ─────────────────────────────────────────────────────────────────
  static const _bg          = Color(0xFF081712);
  static const _surface     = Color(0xFF0D1F16);
  static const _green       = Color(0xFF7CB950);
  static const _greenDark   = Color(0xFF4A7A28);
  static const _textPrimary = Color(0xFFEAF3DC);
  static const _textSub     = Color(0xFF8FAF78);
  static const _textDim     = Color(0xFF4E6B3C);
  static const _divider     = Color(0xFF1E3020);
  static const _inputBg     = Color(0xFF111E0E);
  static const _inputBorder = Color(0xFF243820);
  static const _inputFocus  = Color(0xFF3A6028);
  static const _error       = Color(0xFFFF6B6B);
  static const _onGreen     = Color(0xFF0C1914);

  // ─── Controllers ───────────────────────────────────────────────────────────
  final _phoneCtrl   = TextEditingController();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();

  final _phoneFocus   = FocusNode();
  final _nameFocus    = FocusNode();
  final _emailFocus   = FocusNode();
  final _passFocus    = FocusNode();
  final _confirmFocus = FocusNode();

  // ─── State ─────────────────────────────────────────────────────────────────
  bool _isLogin        = true;
  bool _loading        = false;
  bool _passVisible    = false;
  bool _confirmVisible = false;
  bool _termsAccepted  = false;
  int  _passStrength   = 0;

  List<RoleType> _roleTypes = [];
  RoleType? _selectedRole;
  bool _rolesLoading = false;
  bool _rolesError   = false;

  late AnimationController _slideCtrl;
  late Animation<Offset>   _slideAnim;
  late Animation<double>   _fadeAnim;

  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _slideCtrl, curve: Curves.easeIn);
    _slideCtrl.forward();
    _passCtrl.addListener(_onPassChanged);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose(); _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose();  _confirmCtrl.dispose();
    _phoneFocus.dispose(); _nameFocus.dispose(); _emailFocus.dispose();
    _passFocus.dispose();  _confirmFocus.dispose();
    _slideCtrl.dispose();
    super.dispose();
  }

  void _onPassChanged() {
    final v = _passCtrl.text;
    int s = 0;
    if (v.length >= 6)  s++;
    if (v.length >= 10) s++;
    if (RegExp(r'[A-Z0-9]').hasMatch(v)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v)) s++;
    if (s != _passStrength) setState(() => _passStrength = s);
  }

  void _switchTab(bool toLogin) {
    _slideCtrl.reverse().then((_) {
      setState(() {
        _isLogin        = toLogin;
        _passStrength   = 0;
        _termsAccepted  = false;
        _passVisible    = false;
        _confirmVisible = false;
        for (final c in [_phoneCtrl, _nameCtrl, _emailCtrl, _passCtrl, _confirmCtrl]) {
          c.clear();
        }
      });
      _slideCtrl.forward();
      if (!toLogin) _loadRoleTypes();
    });
  }

  Future<void> _loadRoleTypes() async {
    if (_roleTypes.isNotEmpty || _rolesLoading) return;
    setState(() {
      _rolesLoading = true;
      _rolesError   = false;
    });
    try {
      final roles = await _authService.fetchRoleTypes();
      if (!mounted) return;
      setState(() {
        _roleTypes    = roles;
        _selectedRole = roles.isNotEmpty ? roles.first : null;
        _rolesLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _rolesLoading = false;
        _rolesError   = true;
      });
    }
  }

  String? _validate() {
    final phone = _phoneCtrl.text.trim();
    final pass  = _passCtrl.text;
    final email = _emailCtrl.text.trim();
    if (phone.length != 10) return 'Enter a valid 10-digit mobile number';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) return 'Enter a valid Indian mobile number';
    // Sign-in keeps the old minimum so existing accounts with short passwords still work
    final minPassLength = _isLogin ? 4 : 8;
    if (pass.length < minPassLength) {
      return 'Password must be at least $minPassLength characters';
    }
    if (!_isLogin) {
      if (_nameCtrl.text.trim().isEmpty) return 'Please enter your full name';
      if (email.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        return 'Enter a valid email address';
      }
      if (_selectedRole == null) return 'Please select a role';
      if (pass != _confirmCtrl.text) return 'Passwords do not match';
      if (!_termsAccepted) return 'Please accept the Terms of Service';
    }
    return null;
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

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final err = _validate();
    if (err != null) { _toast(err, error: true); return; }
    setState(() => _loading = true);
    try {
      if (_isLogin) {
        final user = await _authService.login(_phoneCtrl.text.trim(), _passCtrl.text);
        if (!mounted) return;
        final needsProfile = _needsProfileCompletion(user);
        Navigator.pushReplacement(context,
          PageRouteBuilder(
            pageBuilder: (_, a, __) => needsProfile
                ? CompleteProfileScreen(user: user, toggleTheme: widget.toggleTheme)
                : MainDashboardScreen(onToggleTheme: widget.toggleTheme),
            transitionsBuilder: (_, a, __, child) =>
                FadeTransition(opacity: a, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      } else {
        await _authService.register(
          username: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          password: _passCtrl.text,
          email: _emailCtrl.text.trim(),
          roleType: _selectedRole!.roleName,
        );
        if (!mounted) return;
        _toast('Account created! Please sign in.', error: false);
        _switchTab(true);
      }
    } on ApiException catch (e) {
      if (mounted) _toast(e.message, error: true);
    } catch (_) {
      if (mounted) _toast('Something went wrong. Please try again.', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toast(String msg, {bool error = true}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(
          error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
          size: 16,
          color: error ? _error : _green,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(msg,
            style: const TextStyle(fontSize: 13, color: _textPrimary))),
      ]),
      backgroundColor: const Color(0xFF162212),
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: error ? _error.withOpacity(0.25) : _green.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      duration: const Duration(seconds: 3),
    ));
  }

  // ─── Root ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    return Scaffold(
      backgroundColor: _bg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1C15), _bg],
            stops: [0.0, 0.35],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHero(),
              const SizedBox(height: 4),
              _buildSegmentedTabs(),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: SlideTransition(
                        position: _slideAnim,
                        child: _buildForm(),
                      ),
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

  // ─── Hero ──────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_green, _greenDark],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _green.withOpacity(0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: CustomPaint(
                size: const Size(26, 26),
                painter: _LeafPainter(),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FarmaBook',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                    letterSpacing: -0.3,
                  )),
              SizedBox(height: 2),
              Text('Smart Farming Platform',
                  style: TextStyle(
                    fontSize: 12,
                    color: _textSub,
                    letterSpacing: 0.2,
                  )),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Segmented Tabs ────────────────────────────────────────────────────────
  Widget _buildSegmentedTabs() {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _inputBorder, width: 0.8),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: _isLogin ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: _green.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: _segmentLabel('Sign In', _isLogin, () => _switchTab(true))),
              Expanded(child: _segmentLabel('Create Account', !_isLogin, () => _switchTab(false))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _segmentLabel(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: active ? _onGreen : _textSub,
        ),
        child: Center(child: Text(text)),
      ),
    );
  }

  // ─── Form ──────────────────────────────────────────────────────────────────
  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _isLogin ? 'Welcome back' : 'Create your account',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _isLogin
              ? 'Sign in to manage your farm'
              : 'Join 50,000+ farmers across India',
          style: const TextStyle(fontSize: 13, color: _textSub),
        ),
        const SizedBox(height: 28),

        _label('Mobile Number'),
        const SizedBox(height: 8),
        _phoneInput(),
        const SizedBox(height: 20),

        if (!_isLogin) ...[
          _label('Full Name'),
          const SizedBox(height: 8),
          _input(
            controller: _nameCtrl,
            focusNode: _nameFocus,
            nextFocus: _emailFocus,
            hint: 'e.g. Ramesh Kumar',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 20),

          _label('Email'),
          const SizedBox(height: 8),
          _input(
            controller: _emailCtrl,
            focusNode: _emailFocus,
            nextFocus: _passFocus,
            hint: 'e.g. ramesh@example.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),

          _label('Role'),
          const SizedBox(height: 8),
          _roleField(),
          const SizedBox(height: 20),
        ],

        _label('Password'),
        const SizedBox(height: 8),
        _passwordInput(
          controller: _passCtrl,
          focusNode: _passFocus,
          nextFocus: _isLogin ? null : _confirmFocus,
          visible: _passVisible,
          onToggle: () => setState(() => _passVisible = !_passVisible),
        ),

        if (!_isLogin && _passCtrl.text.isNotEmpty) ...[
          const SizedBox(height: 10),
          _strengthBar(),
        ],

        if (_isLogin) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => _toast('Reset link sent to your number', error: false),
              child: const Text('Forgot password?',
                  style: TextStyle(
                    fontSize: 12,
                    color: _textSub,
                    decoration: TextDecoration.underline,
                    decorationColor: _textDim,
                  )),
            ),
          ),
        ],

        if (!_isLogin) ...[
          const SizedBox(height: 20),
          _label('Confirm Password'),
          const SizedBox(height: 8),
          _passwordInput(
            controller: _confirmCtrl,
            focusNode: _confirmFocus,
            visible: _confirmVisible,
            onToggle: () => setState(() => _confirmVisible = !_confirmVisible),
          ),
          const SizedBox(height: 20),
          _termsRow(),
        ],

        const SizedBox(height: 28),
        _submitButton(),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isLogin ? "Don't have an account?  " : 'Already have an account?  ',
              style: const TextStyle(fontSize: 13, color: _textDim),
            ),
            GestureDetector(
              onTap: () => _switchTab(!_isLogin),
              child: Text(
                _isLogin ? 'Register' : 'Sign in',
                style: const TextStyle(
                  fontSize: 13,
                  color: _green,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: _green,
                ),
              ),
            ),
          ],
        ),

        if (_isLogin) ...[
          const SizedBox(height: 32),
          _trustBar(),
        ],
      ],
    );
  }

  // ─── Field helpers ─────────────────────────────────────────────────────────
  Widget _label(String text) => Text(text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: _textSub,
        letterSpacing: 0.3,
      ));

  Widget _phoneInput() {
    return _FocusBorderBox(
      focusNode: _phoneFocus,
      normalColor: _inputBorder,
      focusColor: _inputFocus,
      bgColor: _inputBg,
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.phone_outlined, size: 17, color: _textDim),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: _green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _green.withOpacity(0.2), width: 0.5),
            ),
            child: const Text('+91',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _textSub,
                )),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _phoneCtrl,
              focusNode: _phoneFocus,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              style: const TextStyle(
                fontSize: 15,
                color: _textPrimary,
                fontWeight: FontWeight.w400,
              ),
              cursorColor: _green,
              onSubmitted: (_) => _isLogin
                  ? _passFocus.requestFocus()
                  : _nameFocus.requestFocus(),
              decoration: const InputDecoration(
                hintText: '9876543210',
                hintStyle: TextStyle(fontSize: 14, color: _textDim),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocus,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return _FocusBorderBox(
      focusNode: focusNode,
      normalColor: _inputBorder,
      focusColor: _inputFocus,
      bgColor: _inputBg,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(icon, size: 17, color: _textDim),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              style: const TextStyle(fontSize: 15, color: _textPrimary),
              cursorColor: _green,
              onSubmitted: (_) => nextFocus?.requestFocus(),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 14, color: _textDim),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _passwordInput({
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocus,
    required bool visible,
    required VoidCallback onToggle,
  }) {
    return _FocusBorderBox(
      focusNode: focusNode,
      normalColor: _inputBorder,
      focusColor: _inputFocus,
      bgColor: _inputBg,
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.lock_outline_rounded, size: 17, color: _textDim),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              obscureText: !visible,
              style: const TextStyle(fontSize: 15, color: _textPrimary),
              cursorColor: _green,
              onSubmitted: (_) => nextFocus?.requestFocus(),
              decoration: const InputDecoration(
                hintText: 'Enter password',
                hintStyle: TextStyle(fontSize: 14, color: _textDim),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              visible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 17,
              color: _textDim,
            ),
            onPressed: onToggle,
            splashRadius: 18,
          ),
        ],
      ),
    );
  }

  Widget _roleField() {
    if (_rolesLoading) {
      return Container(
        height: 50,
        decoration: BoxDecoration(
          color: _inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _inputBorder, width: 0.8),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: const [
            SizedBox(
              width: 15, height: 15,
              child: CircularProgressIndicator(strokeWidth: 2, color: _green),
            ),
            SizedBox(width: 10),
            Text('Loading roles…', style: TextStyle(fontSize: 13, color: _textSub)),
          ],
        ),
      );
    }

    if (_rolesError || _roleTypes.isEmpty) {
      return GestureDetector(
        onTap: _loadRoleTypes,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _error.withOpacity(0.3), width: 0.8),
          ),
          child: const Row(
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: _error),
              SizedBox(width: 8),
              Expanded(
                child: Text('Could not load roles · Tap to retry',
                    style: TextStyle(fontSize: 13, color: _textSub)),
              ),
              Icon(Icons.refresh_rounded, size: 16, color: _textDim),
            ],
          ),
        ),
      );
    }

    final selected = _selectedRole;
    return GestureDetector(
      onTap: _pickRole,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: _inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _inputBorder, width: 0.8),
        ),
        child: Row(
          children: [
            const Icon(Icons.badge_outlined, size: 17, color: _textDim),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                selected == null ? 'Select role' : _roleLabel(selected),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, color: selected == null ? _textDim : _textPrimary),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _textDim),
          ],
        ),
      ),
    );
  }

  String _roleLabel(RoleType role) => role.roleName.isEmpty
      ? role.roleName
      : role.roleName[0].toUpperCase() +
          role.roleName.substring(1).toLowerCase();

  Future<void> _pickRole() async {
    FocusScope.of(context).unfocus();
    final picked = await CommonBottomSheetSelector.show<RoleType>(
      context: context,
      title: 'Select role',
      items: _roleTypes,
      displayText: _roleLabel,
      backgroundColor: _inputBg,
      textColor: _textPrimary,
      selected: _selectedRole,
    );
    if (picked != null && mounted) setState(() => _selectedRole = picked);
  }

  Widget _strengthBar() {
    final colors = [_error, const Color(0xFFE2A54A), const Color(0xFFE2D44A), _green];
    final labels = ['Weak', 'Fair', 'Good', 'Strong'];
    final c = _passStrength > 0 ? colors[_passStrength - 1] : _textDim;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (i) => Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 2.5,
              margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
              decoration: BoxDecoration(
                color: i < _passStrength ? c : _inputBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          )),
        ),
        if (_passStrength > 0) ...[
          const SizedBox(height: 5),
          Text(labels[_passStrength - 1],
              style: TextStyle(fontSize: 11, color: c)),
        ],
      ],
    );
  }

  Widget _termsRow() {
    return GestureDetector(
      onTap: () => setState(() => _termsAccepted = !_termsAccepted),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 18,
            height: 18,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              color: _termsAccepted ? _green : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: _termsAccepted ? _green : _inputFocus,
                width: 0.8,
              ),
            ),
            child: _termsAccepted
                ? const Icon(Icons.check_rounded, size: 12, color: _onGreen)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 12, color: _textDim, height: 1.5),
                children: [
                  const TextSpan(text: 'I agree to the '),
                  TextSpan(text: 'Terms of Service',
                      style: const TextStyle(
                        color: _green,
                        decoration: TextDecoration.underline,
                        decorationColor: _green,
                      )),
                  const TextSpan(text: ' and '),
                  TextSpan(text: 'Privacy Policy',
                      style: const TextStyle(
                        color: _green,
                        decoration: TextDecoration.underline,
                        decorationColor: _green,
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton() {
    return GestureDetector(
      onTap: _loading ? null : _submit,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: _loading ? 0.85 : 1,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _loading ? [_greenDark, _greenDark] : [_green, const Color(0xFF6BA845)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _green.withOpacity(0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: _loading
                ? const SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(_onGreen),
              ),
            )
                : Text(
              _isLogin ? 'Sign In' : 'Create Account',
              style: const TextStyle(
                color: _onGreen,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _trustBar() {
    return Row(
      children: [
        Expanded(child: Divider(color: _divider, thickness: 0.8)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: const [
              Icon(Icons.shield_outlined, size: 12, color: _textDim),
              SizedBox(width: 5),
              Text('Trusted by 50,000+ farmers',
                  style: TextStyle(fontSize: 11, color: _textDim)),
            ],
          ),
        ),
        Expanded(child: Divider(color: _divider, thickness: 0.8)),
      ],
    );
  }
}

// ─── Focus Border Box ───────────────────────────────────────────────────────
class _FocusBorderBox extends StatefulWidget {
  final FocusNode focusNode;
  final Color normalColor;
  final Color focusColor;
  final Color bgColor;
  final Widget child;

  const _FocusBorderBox({
    required this.focusNode,
    required this.normalColor,
    required this.focusColor,
    required this.bgColor,
    required this.child,
  });

  @override
  State<_FocusBorderBox> createState() => _FocusBorderBoxState();
}

class _FocusBorderBoxState extends State<_FocusBorderBox> {
  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = widget.focusNode.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: widget.bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: focused ? widget.focusColor : widget.normalColor,
          width: focused ? 1.2 : 0.8,
        ),
        boxShadow: focused
            ? [
          BoxShadow(
            color: widget.focusColor.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ]
            : [],
      ),
      child: widget.child,
    );
  }
}

// ─── Leaf Logo Painter ──────────────────────────────────────────────────────
class _LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..color = const Color(0xFFEAF3DC).withOpacity(0.95)
      ..style = PaintingStyle.fill;
    final p2 = Paint()
      ..color = const Color(0xFF4A9A20)
      ..style = PaintingStyle.fill;
    final stem = Paint()
      ..color = const Color(0xFFEAF3DC).withOpacity(0.95)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final outer = Path()
      ..moveTo(size.width * .5, size.height * .1)
      ..cubicTo(
        size.width * .08, size.height * .22,
        size.width * .08, size.height * .68,
        size.width * .5,  size.height * .82,
      )
      ..cubicTo(
        size.width * .92, size.height * .68,
        size.width * .92, size.height * .22,
        size.width * .5,  size.height * .1,
      );
    canvas.drawPath(outer, p1);

    final inner = Path()
      ..moveTo(size.width * .5, size.height * .26)
      ..cubicTo(
        size.width * .26, size.height * .36,
        size.width * .26, size.height * .64,
        size.width * .5,  size.height * .74,
      )
      ..cubicTo(
        size.width * .74, size.height * .64,
        size.width * .74, size.height * .36,
        size.width * .5,  size.height * .26,
      );
    canvas.drawPath(inner, p2);

    canvas.drawLine(
      Offset(size.width * .5, size.height * .82),
      Offset(size.width * .5, size.height * 1.0),
      stem,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}