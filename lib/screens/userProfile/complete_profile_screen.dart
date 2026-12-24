import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/user.dart';
import '../../services/profile_service.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/features/location/models/location_option.dart';
import 'package:farmabook/features/location/widgets/village_picker.dart';
import 'package:farmabook/features/profile/models/farmer_profile.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import '../main_dashboard_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  final User user;

  const CompleteProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  // ─── Theme (matches AuthColors) ─────────────────────────────────────────────
  static const _bg          = Color(0xFF081712);
  static const _surface     = Color(0xFF0D1F16);
  static const _green       = Color(0xFF7CB950);
  static const _greenDark   = Color(0xFF4A7A28);
  static const _textPrimary = Color(0xFFEAF3DC);
  static const _textSub     = Color(0xFF8FAF78);
  static const _textDim     = Color(0xFF4E6B3C);
  static const _inputBg     = Color(0xFF111E0E);
  static const _inputBorder = Color(0xFF243820);
  static const _error       = Color(0xFFFF6B6B);
  static const _onGreen     = Color(0xFF0C1914);

  static const _genders = ['MALE', 'FEMALE', 'OTHER'];

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _aadhaarCtrl  = TextEditingController();
  final _farmSizeCtrl = TextEditingController();
  final _pincodeCtrl  = TextEditingController();

  DateTime? _dob;
  String? _gender;

  final _profileService  = ProfileService();

  LocationOption? _selectedVillage;

  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _aadhaarCtrl.dispose();
    _farmSizeCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _green,
            onPrimary: _onGreen,
            surface: _surface,
            onSurface: _textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  String _formatDob(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ─── Submit ──────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;

    String? extraError;
    if (_dob == null) extraError = context.texts.needDateOfBirth;
    else if (_gender == null) extraError = context.texts.needGender;
    else if (_selectedVillage == null) extraError = context.texts.needVillage;

    if (!formOk || extraError != null) {
      if (extraError != null) _toast(extraError, error: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      await _profileService.submitFarmerProfile(
        name: _nameCtrl.text.trim(),
        dateOfBirth: _formatDob(_dob!),
        gender: _gender!,
        aadhaarNumber: _aadhaarCtrl.text.trim(),
        farmSizeInAcres: double.parse(_farmSizeCtrl.text.trim()),
        pincode: _pincodeCtrl.text.trim(),
        villageId: _selectedVillage!.id,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, a, __) =>
              const MainDashboardScreen(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } on ApiException catch (e) {
      _toast(apiErrorText(e), error: true);
    } catch (_) {
      _toast(context.texts.errorUnknown, error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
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
        Expanded(child: Text(msg, style: const TextStyle(fontSize: 13, color: _textPrimary))),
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

  // ─── UI ──────────────────────────────────────────────────────────────────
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
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_green, _greenDark],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.agriculture_rounded, color: _onGreen, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.texts.hiName(widget.user.username.split(' ').first),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _textPrimary)),
                          const SizedBox(height: 2),
                          Text(context.texts.finishProfile,
                              style: TextStyle(fontSize: 12, color: _textSub)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(context.texts.farmerDetails,
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _textPrimary)),
                          const SizedBox(height: 6),
                          Text(context.texts.farmerDetailsHint,
                              style: TextStyle(fontSize: 13, color: _textSub)),
                          const SizedBox(height: 28),

                          _label(context.texts.fullNameTitle),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _nameCtrl,
                            hint: context.texts.exampleName,
                            icon: Icons.person_outline_rounded,
                            validator: (v) => (v == null || v.trim().isEmpty) ? context.texts.pleaseEnterName : null,
                          ),
                          const SizedBox(height: 20),

                          _label(context.texts.dateOfBirthTitle),
                          const SizedBox(height: 8),
                          _dobField(),
                          const SizedBox(height: 20),

                          _label(context.texts.gender),
                          const SizedBox(height: 8),
                          _genderField(),
                          const SizedBox(height: 20),

                          _label(context.texts.aadhaarTitle),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _aadhaarCtrl,
                            hint: context.texts.aadhaarHint,
                            icon: Icons.badge_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(12),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return context.texts.pleaseEnterAadhaar;
                              if (v.trim().length != 12) return context.texts.aadhaarDigits;
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          _label(context.texts.farmSizeTitle),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _farmSizeCtrl,
                            hint: context.texts.exampleFarmSize,
                            icon: Icons.landscape_outlined,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return context.texts.pleaseEnterFarmSize;
                              final n = double.tryParse(v.trim());
                              if (n == null || n <= 0) return context.texts.validFarmSize;
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          _label(context.texts.pincode),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _pincodeCtrl,
                            hint: context.texts.pincodeHint,
                            icon: Icons.local_post_office_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return context.texts.pleaseEnterPincode;
                              if (v.trim().length != 6) return context.texts.pincodeDigits;
                              return null;
                            },
                          ),
                          const SizedBox(height: 28),

                          Text(context.texts.location,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textPrimary)),
                          const SizedBox(height: 16),

                          VillagePicker(
                            labelBuilder: _label,
                            onChanged: (v) => setState(() => _selectedVillage = v),
                          ),

                          const SizedBox(height: 32),
                          _submitButton(),
                        ],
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

  Widget _label(String text) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textSub, letterSpacing: 0.3));

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _inputBorder, width: 0.8),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        style: const TextStyle(fontSize: 15, color: _textPrimary),
        cursorColor: _green,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 17, color: _textDim),
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: _textDim),
          border: InputBorder.none,
          errorStyle: const TextStyle(fontSize: 11, color: _error),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
        ),
      ),
    );
  }

  Widget _dobField() {
    return GestureDetector(
      onTap: _pickDob,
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
            const Icon(Icons.calendar_today_outlined, size: 16, color: _textDim),
            const SizedBox(width: 10),
            Text(
              _dob == null ? context.texts.selectDateOfBirth : _formatDob(_dob!),
              style: TextStyle(fontSize: 15, color: _dob == null ? _textDim : _textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  String _genderLabel(String gender) =>
      Gender.fromCode(gender)!.label(context.texts);

  Future<void> _pickGender() async {
    FocusScope.of(context).unfocus();
    final picked = await CommonBottomSheetSelector.show<String>(
      context: context,
      title: context.texts.selectGender,
      items: _genders,
      displayText: _genderLabel,
      backgroundColor: _inputBg,
      textColor: _textPrimary,
      selected: _gender,
    );
    if (picked != null && mounted) setState(() => _gender = picked);
  }

  Widget _genderField() {
    return GestureDetector(
      onTap: _pickGender,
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
            Expanded(
              child: Text(
                _gender == null ? context.texts.selectGender : _genderLabel(_gender!),
                style: TextStyle(fontSize: 15, color: _gender == null ? _textDim : _textPrimary),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _textDim),
          ],
        ),
      ),
    );
  }

  Widget _submitButton() {
    return GestureDetector(
      onTap: _submitting ? null : _submit,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: _submitting ? 0.85 : 1,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _submitting ? [_greenDark, _greenDark] : [_green, const Color(0xFF6BA845)],
              begin: Alignment.centerLeft, end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: _green.withOpacity(0.28), blurRadius: 16, offset: const Offset(0, 6)),
            ],
          ),
          child: Center(
            child: _submitting
                ? const SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(_onGreen)),
            )
                : Text(context.texts.saveAndContinue,
                style: TextStyle(color: _onGreen, fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
          ),
        ),
      ),
    );
  }
}
