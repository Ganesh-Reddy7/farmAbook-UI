import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/location_option.dart';
import '../../models/user.dart';
import '../../services/location_service.dart';
import '../../services/profile_service.dart';
import 'package:farmabook/core/network/api_exception.dart';
import '../main_dashboard_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  final User user;
  final VoidCallback toggleTheme;

  const CompleteProfileScreen({
    super.key,
    required this.user,
    required this.toggleTheme,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  // ─── Theme (matches AuthScreen) ─────────────────────────────────────────────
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

  final _locationService = LocationService();
  final _profileService  = ProfileService();

  List<LocationOption> _states = [];
  List<LocationOption> _districts = [];
  List<LocationOption> _subDistricts = [];
  List<LocationOption> _villages = [];

  LocationOption? _selectedState;
  LocationOption? _selectedDistrict;
  LocationOption? _selectedSubDistrict;
  LocationOption? _selectedVillage;

  bool _statesLoading = false, _statesError = false;
  bool _districtsLoading = false, _districtsError = false;
  bool _subDistrictsLoading = false, _subDistrictsError = false;
  bool _villagesLoading = false, _villagesError = false;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadStates();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _aadhaarCtrl.dispose();
    _farmSizeCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  // ─── Data loading ────────────────────────────────────────────────────────
  Future<void> _loadStates() async {
    setState(() { _statesLoading = true; _statesError = false; });
    try {
      final data = await _locationService.fetchStates();
      if (!mounted) return;
      setState(() { _states = data; _statesLoading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _statesLoading = false; _statesError = true; });
    }
  }

  Future<void> _onStateChanged(LocationOption? state) async {
    setState(() {
      _selectedState = state;
      _selectedDistrict = null;
      _selectedSubDistrict = null;
      _selectedVillage = null;
      _districts = []; _subDistricts = []; _villages = [];
      _districtsError = false; _subDistrictsError = false; _villagesError = false;
    });
    if (state == null) return;
    setState(() => _districtsLoading = true);
    try {
      final data = await _locationService.fetchDistricts(state.id);
      if (!mounted) return;
      setState(() { _districts = data; _districtsLoading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _districtsLoading = false; _districtsError = true; });
    }
  }

  Future<void> _onDistrictChanged(LocationOption? district) async {
    setState(() {
      _selectedDistrict = district;
      _selectedSubDistrict = null;
      _selectedVillage = null;
      _subDistricts = []; _villages = [];
      _subDistrictsError = false; _villagesError = false;
    });
    if (district == null) return;
    setState(() => _subDistrictsLoading = true);
    try {
      final data = await _locationService.fetchSubDistricts(district.id);
      if (!mounted) return;
      setState(() { _subDistricts = data; _subDistrictsLoading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _subDistrictsLoading = false; _subDistrictsError = true; });
    }
  }

  Future<void> _onSubDistrictChanged(LocationOption? subDistrict) async {
    setState(() {
      _selectedSubDistrict = subDistrict;
      _selectedVillage = null;
      _villages = [];
      _villagesError = false;
    });
    if (subDistrict == null) return;
    setState(() => _villagesLoading = true);
    try {
      final data = await _locationService.fetchVillages(subDistrict.id);
      if (!mounted) return;
      setState(() { _villages = data; _villagesLoading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _villagesLoading = false; _villagesError = true; });
    }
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
    if (_dob == null) extraError = 'Please select your date of birth';
    else if (_gender == null) extraError = 'Please select your gender';
    else if (_selectedVillage == null) extraError = 'Please select your village';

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
              MainDashboardScreen(onToggleTheme: widget.toggleTheme),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } on ApiException catch (e) {
      _toast(e.message, error: true);
    } catch (_) {
      _toast('Something went wrong. Please try again.', error: true);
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
                          Text('Hi ${widget.user.username.split(' ').first},',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _textPrimary)),
                          const SizedBox(height: 2),
                          const Text('Let\'s finish setting up your profile',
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
                          const Text('Farmer details',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _textPrimary)),
                          const SizedBox(height: 6),
                          const Text('These details help us tailor recommendations for your farm.',
                              style: TextStyle(fontSize: 13, color: _textSub)),
                          const SizedBox(height: 28),

                          _label('Full Name'),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _nameCtrl,
                            hint: 'e.g. Ramesh Kumar',
                            icon: Icons.person_outline_rounded,
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
                          ),
                          const SizedBox(height: 20),

                          _label('Date of Birth'),
                          const SizedBox(height: 8),
                          _dobField(),
                          const SizedBox(height: 20),

                          _label('Gender'),
                          const SizedBox(height: 8),
                          _genderField(),
                          const SizedBox(height: 20),

                          _label('Aadhaar Number'),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _aadhaarCtrl,
                            hint: '12-digit Aadhaar number',
                            icon: Icons.badge_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(12),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Please enter your Aadhaar number';
                              if (v.trim().length != 12) return 'Aadhaar number must be 12 digits';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          _label('Farm Size (in acres)'),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _farmSizeCtrl,
                            hint: 'e.g. 2.5',
                            icon: Icons.landscape_outlined,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Please enter your farm size';
                              final n = double.tryParse(v.trim());
                              if (n == null || n <= 0) return 'Enter a valid farm size';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          _label('Pincode'),
                          const SizedBox(height: 8),
                          _textField(
                            controller: _pincodeCtrl,
                            hint: '6-digit pincode',
                            icon: Icons.local_post_office_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Please enter your pincode';
                              if (v.trim().length != 6) return 'Pincode must be 6 digits';
                              return null;
                            },
                          ),
                          const SizedBox(height: 28),

                          const Text('Location',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textPrimary)),
                          const SizedBox(height: 16),

                          _label('State'),
                          const SizedBox(height: 8),
                          _LocationDropdown(
                            options: _states,
                            value: _selectedState,
                            loading: _statesLoading,
                            error: _statesError,
                            enabled: true,
                            hint: 'Select state',
                            onRetry: _loadStates,
                            onChanged: _onStateChanged,
                          ),
                          const SizedBox(height: 20),

                          _label('District'),
                          const SizedBox(height: 8),
                          _LocationDropdown(
                            options: _districts,
                            value: _selectedDistrict,
                            loading: _districtsLoading,
                            error: _districtsError,
                            enabled: _selectedState != null,
                            hint: _selectedState == null ? 'Select state first' : 'Select district',
                            onRetry: () => _onStateChanged(_selectedState),
                            onChanged: _onDistrictChanged,
                          ),
                          const SizedBox(height: 20),

                          _label('Sub-District'),
                          const SizedBox(height: 8),
                          _LocationDropdown(
                            options: _subDistricts,
                            value: _selectedSubDistrict,
                            loading: _subDistrictsLoading,
                            error: _subDistrictsError,
                            enabled: _selectedDistrict != null,
                            hint: _selectedDistrict == null ? 'Select district first' : 'Select sub-district',
                            onRetry: () => _onDistrictChanged(_selectedDistrict),
                            onChanged: _onSubDistrictChanged,
                          ),
                          const SizedBox(height: 20),

                          _label('Village'),
                          const SizedBox(height: 8),
                          _LocationDropdown(
                            options: _villages,
                            value: _selectedVillage,
                            loading: _villagesLoading,
                            error: _villagesError,
                            enabled: _selectedSubDistrict != null,
                            hint: _selectedSubDistrict == null ? 'Select sub-district first' : 'Select village',
                            onRetry: () => _onSubDistrictChanged(_selectedSubDistrict),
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
              _dob == null ? 'Select date of birth' : _formatDob(_dob!),
              style: TextStyle(fontSize: 15, color: _dob == null ? _textDim : _textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderField() {
    return Container(
      decoration: BoxDecoration(
        color: _inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _inputBorder, width: 0.8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _gender,
          isExpanded: true,
          hint: const Text('Select gender', style: TextStyle(fontSize: 14, color: _textDim)),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _textDim),
          dropdownColor: const Color(0xFF111E0E),
          borderRadius: BorderRadius.circular(12),
          style: const TextStyle(fontSize: 15, color: _textPrimary),
          items: _genders.map((g) {
            final label = g[0] + g.substring(1).toLowerCase();
            return DropdownMenuItem(value: g, child: Text(label));
          }).toList(),
          onChanged: (v) => setState(() => _gender = v),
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
                : const Text('Save & Continue',
                style: TextStyle(color: _onGreen, fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
          ),
        ),
      ),
    );
  }
}

/// Reusable cascading dropdown with loading / error-retry / populated states.
class _LocationDropdown extends StatelessWidget {
  static const _inputBg     = Color(0xFF111E0E);
  static const _inputBorder = Color(0xFF243820);
  static const _textDim     = Color(0xFF4E6B3C);
  static const _textSub     = Color(0xFF8FAF78);
  static const _textPrimary = Color(0xFFEAF3DC);
  static const _green       = Color(0xFF7CB950);
  static const _error       = Color(0xFFFF6B6B);

  final List<LocationOption> options;
  final LocationOption? value;
  final bool loading;
  final bool error;
  final bool enabled;
  final String hint;
  final VoidCallback onRetry;
  final ValueChanged<LocationOption?> onChanged;

  const _LocationDropdown({
    required this.options,
    required this.value,
    required this.loading,
    required this.error,
    required this.enabled,
    required this.hint,
    required this.onRetry,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: _inputBg.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _inputBorder, width: 0.8),
        ),
        child: Text(hint, style: const TextStyle(fontSize: 13, color: _textDim)),
      );
    }

    if (loading) {
      return Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: _inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _inputBorder, width: 0.8),
        ),
        child: Row(
          children: const [
            SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: _green)),
            SizedBox(width: 10),
            Text('Loading…', style: TextStyle(fontSize: 13, color: _textSub)),
          ],
        ),
      );
    }

    if (error || options.isEmpty) {
      return GestureDetector(
        onTap: onRetry,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _error.withOpacity(0.3), width: 0.8),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded, size: 16, color: _error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  options.isEmpty && !error ? 'No options available' : 'Could not load · Tap to retry',
                  style: const TextStyle(fontSize: 13, color: _textSub),
                ),
              ),
              const Icon(Icons.refresh_rounded, size: 16, color: _textDim),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: _inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _inputBorder, width: 0.8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<LocationOption>(
          value: value,
          isExpanded: true,
          hint: Text(hint, style: const TextStyle(fontSize: 14, color: _textDim)),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _textDim),
          dropdownColor: const Color(0xFF111E0E),
          borderRadius: BorderRadius.circular(12),
          style: const TextStyle(fontSize: 15, color: _textPrimary),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o.name)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}