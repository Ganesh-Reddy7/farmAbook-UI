import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/location/models/location_option.dart';
import 'package:farmabook/features/location/widgets/village_picker.dart';
import 'package:farmabook/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farmer_profile.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_tiles.dart';

/// Changes the account and, with [profile], the farmer details. Only what was
/// changed is sent.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, required this.user, this.profile});

  final User user;
  final FarmerProfile? profile;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.username);
  late final _email = TextEditingController(text: widget.user.email);
  late final _pincode = TextEditingController(text: widget.profile?.pincode);
  late final _farmSize = TextEditingController(text: _savedFarmSize);
  final _aadhaar = TextEditingController();
  late DateTime? _birthDate = widget.profile?.dateOfBirth;
  late Gender? _gender = widget.profile?.gender;
  late bool _choosingVillage = widget.profile?.address == null;
  LocationOption? _village;
  bool _saving = false;

  String get _savedFarmSize {
    final size = widget.profile?.farmSizeAcres;
    return size == null ? '' : formatNumber(size);
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _pincode, _farmSize, _aadhaar]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30, now.month),
      firstDate: DateTime(now.year - 110),
      lastDate: DateTime(now.year, now.month, now.day - 1),
    );
    if (date != null && mounted) setState(() => _birthDate = date);
  }

  /// The text of a field when it was filled in and differs from [saved].
  String? _changed(TextEditingController field, String? saved) {
    final text = field.text.trim();
    return text.isEmpty || text == saved ? null : text;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final service = ref.read(profileServiceProvider);
    final user = widget.user;
    final saved = widget.profile;
    final name = _name.text.trim();
    final email = _email.text.trim();
    final farmSize = _changed(_farmSize, _savedFarmSize);
    try {
      if (name != user.username || email != user.email) {
        await service.updateAccount(name: name, email: email);
        ref.invalidate(currentUserProvider);
      }
      if (saved != null) {
        await service.updateFarmerDetails(
          dateOfBirth: _birthDate == saved.dateOfBirth ? null : _birthDate,
          gender: _gender == saved.gender ? null : _gender,
          aadhaarNumber: _changed(_aadhaar, null),
          farmSizeInAcres: farmSize == null ? null : double.parse(farmSize),
          pincode: _changed(_pincode, saved.pincode),
          villageId: _choosingVillage ? _village?.id : null,
        );
        ref.invalidate(farmerProfileProvider);
      }
      if (!mounted) return;
      showMessage(context, context.texts.detailsSaved);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final profile = widget.profile;
    Widget spaced(Widget child) =>
        Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
    return ProfilePage(
      title: context.texts.editDetails,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionTitle(context.texts.account),
            spaced(AppTextField(
              label: context.texts.name,
              icon: Icons.person_outline,
              controller: _name,
              validator: (text) =>
                  text!.trim().isEmpty ? context.texts.pleaseEnterName : null,
            )),
            spaced(AppTextField(
              label: context.texts.email,
              icon: Icons.mail_outline,
              controller: _email,
              validator: (text) =>
                  RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text!.trim())
                      ? null
                      : context.texts.pleaseEnterEmail,
            )),
            Text(context.texts.mobileIsLogin(widget.user.phone),
                style: TextStyle(fontSize: 13, color: colors.secondaryText)),
            if (profile != null) ...[
              const SizedBox(height: 8),
              SectionTitle(context.texts.farmerDetails),
              spaced(AppTapField(
                label: context.texts.dateOfBirth,
                icon: Icons.cake_outlined,
                value: _birthDate == null ? null : formatDate(_birthDate!),
                onTap: _pickBirthDate,
              )),
              spaced(AppSelectField<Gender>(
                label: context.texts.gender,
                icon: Icons.wc_outlined,
                items: Gender.values,
                itemLabel: (gender) => gender.label(context.texts),
                value: _gender,
                onChanged: (gender) => setState(() => _gender = gender),
              )),
              spaced(_DigitsField(
                label: profile.maskedAadhaar == null
                    ? context.texts.aadhaarNumber
                    : context.texts.newAadhaar,
                helper: profile.maskedAadhaar == null
                    ? null
                    : context.texts.savedValue(profile.maskedAadhaar!),
                icon: Icons.badge_outlined,
                controller: _aadhaar,
                length: 12,
              )),
              spaced(AppTextField(
                label: context.texts.farmSizeInAcres,
                icon: Icons.landscape_outlined,
                controller: _farmSize,
                decimal: true,
                validator: (text) =>
                    text!.trim().isEmpty || parseAmount(text) != null
                        ? null
                        : context.texts.validFarmSize,
              )),
              spaced(Text(
                  context.texts.farmSizeNote,
                  style: TextStyle(fontSize: 13, color: colors.secondaryText))),
              spaced(_DigitsField(
                label: context.texts.pincode,
                icon: Icons.local_post_office_outlined,
                controller: _pincode,
                length: 6,
              )),
              if (_choosingVillage)
                VillagePicker(
                  onChanged: (village) => _village = village,
                  labelBuilder: (label) => Text(label,
                      style:
                          TextStyle(fontSize: 13, color: colors.secondaryText)),
                  colors: VillagePickerColors(
                    fill: colors.card,
                    border: colors.border,
                    hint: colors.secondaryText,
                    secondaryText: colors.secondaryText,
                    text: colors.primaryText,
                    accent: colors.accent,
                    error: Colors.redAccent,
                  ),
                )
              else
                AppTapField(
                  label: context.texts.address,
                  icon: Icons.location_on_outlined,
                  value: profile.address,
                  trailingIcon: Icons.edit_outlined,
                  onTap: () => setState(() => _choosingVillage = true),
                ),
            ],
            const SizedBox(height: 24),
            AppSaveButton(label: context.texts.save, saving: _saving, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}

/// Optional number with a fixed count of digits.
class _DigitsField extends StatelessWidget {
  const _DigitsField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.length,
    this.helper,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final int length;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(length),
      ],
      validator: (text) => text!.isEmpty || text.length == length
          ? null
          : context.texts.mustBeDigits('$length'),
      style: TextStyle(color: colors.primaryText, fontSize: 15),
      cursorColor: colors.accent,
      decoration: appInputDecoration(colors, label, icon).copyWith(
          helperText: helper,
          helperStyle: TextStyle(color: colors.secondaryText)),
    );
  }
}
