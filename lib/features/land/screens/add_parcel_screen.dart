import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/location/models/location_option.dart';
import 'package:farmabook/features/location/widgets/village_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/parcel.dart';
import '../providers/parcel_providers.dart';

/// Closes with the new [Parcel] once it is saved.
class AddParcelScreen extends ConsumerStatefulWidget {
  const AddParcelScreen({super.key});

  @override
  ConsumerState<AddParcelScreen> createState() => _AddParcelScreenState();
}

class _AddParcelScreenState extends ConsumerState<AddParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _area = TextEditingController();
  final _surveyNumber = TextEditingController();

  LocationOption? _state;
  LocationOption? _village;
  List<AreaUnit> _units = AreaUnit.everywhere;
  AreaUnit _unit = AreaUnit.acre;
  OwnershipType? _ownership;
  bool _saving = false;

  @override
  void dispose() {
    _area.dispose();
    _surveyNumber.dispose();
    super.dispose();
  }

  Future<void> _onStateChanged(LocationOption? state) async {
    _state = state;
    var units = AreaUnit.everywhere;
    if (state?.code != null) {
      try {
        units = await ref.read(parcelServiceProvider).getAreaUnits(state!.code!);
      } catch (_) {
        // the units that work everywhere are still offered
      }
    }
    if (!mounted || _state != state) return;
    setState(() {
      _units = units.isEmpty ? AreaUnit.everywhere : units;
      if (!_units.contains(_unit)) _unit = AreaUnit.acre;
    });
  }

  String? _validateArea(String? text) {
    final area = double.tryParse(text?.trim() ?? '');
    if (area == null || area < 0.01) return 'Enter the area, at least 0.01';
    if (area >= 100000000) return 'This area is too large';
    return null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_village == null) {
      showMessage(context, 'Please select the village');
      return;
    }

    setState(() => _saving = true);
    try {
      final parcel = await ref.read(parcelServiceProvider).addParcel(
            villageId: _village!.id,
            area: double.parse(_area.text.trim()),
            unit: _unit,
            surveyNumber: _surveyNumber.text.trim(),
            ownership: _ownership,
          );
      ref.invalidate(parcelsProvider);
      if (mounted) Navigator.pop(context, parcel);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text('Add land',
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VillagePicker(
                  labelBuilder: (text) => Text(text,
                      style:
                          TextStyle(fontSize: 13, color: colors.secondaryText)),
                  colors: VillagePickerColors(
                    fill: colors.card,
                    border: colors.border,
                    hint: colors.secondaryText,
                    secondaryText: colors.secondaryText,
                    text: colors.primaryText,
                    accent: colors.accent,
                  ),
                  onStateChanged: _onStateChanged,
                  onChanged: (village) => _village = village,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Area',
                  icon: Icons.square_foot,
                  controller: _area,
                  decimal: true,
                  validator: _validateArea,
                ),
                const SizedBox(height: 16),
                AppDropdown<AreaUnit>(
                  // A new list rebuilds the field with the units of that state
                  key: ObjectKey(_units),
                  label: 'Unit',
                  icon: Icons.straighten,
                  items: _units,
                  itemLabel: (unit) => unit.label,
                  value: _unit,
                  onChanged: (unit) => _unit = unit ?? _unit,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Survey number (optional)',
                  icon: Icons.tag,
                  controller: _surveyNumber,
                ),
                const SizedBox(height: 16),
                AppDropdown<OwnershipType>(
                  label: 'Ownership (optional)',
                  icon: Icons.person_outline,
                  items: OwnershipType.values,
                  itemLabel: (type) => type.label,
                  value: _ownership,
                  onChanged: (type) => _ownership = type,
                ),
                const SizedBox(height: 24),
                AppSaveButton(
                    label: 'Save land', saving: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
