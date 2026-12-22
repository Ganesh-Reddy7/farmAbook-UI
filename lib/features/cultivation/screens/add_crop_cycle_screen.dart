import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/land/models/parcel.dart';
import 'package:farmabook/features/land/providers/parcel_providers.dart';
import 'package:farmabook/features/land/screens/add_parcel_screen.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/crop_cycle.dart';
import '../models/crop_option.dart';
import '../providers/crop_cycle_providers.dart';
import 'select_crop_screen.dart';

/// Next year and the last five, newest first.
List<int> cropYears() {
  final current = financialYearOf(DateTime.now());
  return [for (var year = current + 1; year >= current - 4; year--) year];
}

/// Closes with the saved [CropCycle].
class AddCropCycleScreen extends ConsumerStatefulWidget {
  const AddCropCycleScreen({super.key, required this.year});

  final int year;

  @override
  ConsumerState<AddCropCycleScreen> createState() => _AddCropCycleScreenState();
}

class _AddCropCycleScreenState extends ConsumerState<AddCropCycleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _area = TextEditingController();

  late int _year = widget.year;
  Season _season = Season.around(DateTime.now());
  Parcel? _parcel;
  CropOption? _crop;
  DateTime? _sowing;
  DateTime? _harvest;
  bool _saving = false;

  /// Free land and existing crops for the chosen parcel, year and season.
  /// Null while loading or when they could not be loaded.
  AreaAvailability? _availability;
  List<CropCycle> _existing = [];
  bool _availabilityFailed = false;

  @override
  void dispose() {
    _area.dispose();
    super.dispose();
  }

  Future<void> _loadAvailability() async {
    final parcel = _parcel, year = _year, season = _season;
    setState(() {
      _availability = null;
      _existing = [];
      _availabilityFailed = false;
    });
    if (parcel == null) return;

    bool stillWanted() =>
        mounted &&
        _parcel?.id == parcel.id &&
        _year == year &&
        _season == season;
    try {
      final service = ref.read(cropCycleServiceProvider);
      final (availability, cycles) = await (
        service.getAvailability(parcel.id, year, season),
        service.getForParcel(parcel.id),
      ).wait;
      if (!stillWanted()) return;
      setState(() {
        _availability = availability;
        _existing = cycles
            .where((c) => c.year == year && c.season == season)
            .toList();
      });
    } catch (_) {
      if (stillWanted()) setState(() => _availabilityFailed = true);
    }
  }

  /// The same crop already recorded in this slot; saving would replace it.
  CropCycle? get _duplicate {
    for (final cycle in _existing) {
      if (cycle.cropId == _crop?.id) return cycle;
    }
    return null;
  }

  String? _validateArea(String? text) {
    final area = double.tryParse(text?.trim() ?? '');
    if (area == null || area < 0.01) return 'Enter the area, at least 0.01';
    if (area >= 1000000) return 'This area is too large';
    return null;
  }

  Future<void> _pickDate({required bool sowing}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (sowing ? _sowing : _harvest ?? _sowing) ??
          DateTime(_year, DateTime.now().month),
      firstDate: DateTime(_year - 1),
      lastDate: DateTime(_year + 3),
    );
    if (picked == null || !mounted) return;
    setState(() => sowing ? _sowing = picked : _harvest = picked);
  }

  /// Asks before replacing a crop or using more land than is free.
  Future<bool> _confirmIfNeeded(double area) async {
    final duplicate = _duplicate;
    final availability = _availability;
    final warnings = <String>[];
    if (duplicate != null) {
      warnings.add('${duplicate.cropName} is already recorded here for '
          '${_season.label} ${financialYearLabel(_year)}. '
          'Saving replaces its area and dates.');
    }
    if (availability != null && availability.total > 0) {
      final free = availability.available + (duplicate?.area ?? 0);
      // Ignore differences too small to matter, such as rounding
      if (area > free + 0.0001) {
        warnings.add('Only ${formatNumber(free < 0 ? 0 : free)} acres are '
            'free on this land. Continue if you grow crops together.');
      }
    }
    if (warnings.isEmpty) return true;
    return confirm(
      context,
      title: duplicate != null ? 'Replace this crop?' : 'Not enough free land',
      message: warnings.join('\n\n'),
      confirmLabel: duplicate != null ? 'Replace' : 'Save anyway',
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final parcel = _parcel, crop = _crop, sowing = _sowing, harvest = _harvest;
    if (parcel == null || crop == null) {
      showMessage(context,
          parcel == null ? 'Please select the land' : 'Please choose a crop');
      return;
    }
    if (sowing != null && harvest != null && harvest.isBefore(sowing)) {
      showMessage(context, 'Harvest date must be after the sowing date');
      return;
    }

    final area = double.parse(_area.text.trim());
    if (!await _confirmIfNeeded(area) || !mounted) return;

    setState(() => _saving = true);
    try {
      final cycle = await ref.read(cropCycleServiceProvider).save(
            parcelId: parcel.id,
            cropId: crop.id,
            year: _year,
            season: _season,
            area: area,
            sowingDate: sowing,
            expectedHarvestDate: harvest,
          );
      ref.invalidate(cropCyclesProvider);
      if (mounted) Navigator.pop(context, cycle);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, apiErrorText(e));
    }
  }

  Future<void> _addLand() async {
    final parcel = await Navigator.of(context).push<Parcel>(
        SlideFromRightRoute(page: const AddParcelScreen()));
    if (parcel == null || !mounted) return;
    _parcel = parcel;
    _loadAvailability();
  }

  Future<void> _chooseCrop() async {
    final crop = await Navigator.of(context).push<CropOption>(
        SlideFromRightRoute(page: const SelectCropScreen()));
    if (crop != null && mounted) setState(() => _crop = crop);
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final parcels = ref.watch(parcelsProvider);
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text('Add crop',
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: SafeArea(
        child: parcels.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => SingleChildScrollView(
            child: StateMessage(
              icon: Icons.cloud_off,
              message: apiErrorText(error),
              actionLabel: 'Try again',
              onAction: () => ref.invalidate(parcelsProvider),
            ),
          ),
          data: (list) => list.isEmpty
              ? SingleChildScrollView(
                  child: StateMessage(
                    icon: Icons.landscape_outlined,
                    message: 'Add your land first, then record crops on it.',
                    actionLabel: 'Add land',
                    onAction: _addLand,
                  ),
                )
              : _form(list),
        ),
      ),
    );
  }

  Widget _form(List<Parcel> parcels) {
    const gap = SizedBox(height: 16);
    // Match by id: the list may have been reloaded since the choice was made
    final selected = parcels.where((p) => p.id == _parcel?.id).firstOrNull;
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppDropdown<Parcel>(
              // A new key makes the field pick up land added from this screen
              key: ValueKey(selected?.id),
              label: 'Land',
              icon: Icons.landscape_outlined,
              items: parcels,
              itemLabel: (parcel) => parcel.title,
              value: selected,
              onChanged: (parcel) {
                _parcel = parcel;
                _loadAvailability();
              },
            ),
            gap,
            AppTapField(
              label: 'Crop',
              icon: Icons.grass,
              value: _crop?.name,
              onTap: _chooseCrop,
            ),
            gap,
            Row(
              children: [
                Expanded(
                  child: AppDropdown<int>(
                    label: 'Year',
                    icon: Icons.date_range,
                    items: cropYears(),
                    itemLabel: financialYearLabel,
                    value: _year,
                    onChanged: (year) {
                      _year = year ?? _year;
                      _loadAvailability();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppDropdown<Season>(
                    label: 'Season',
                    icon: Icons.wb_sunny_outlined,
                    items: Season.values,
                    itemLabel: (season) => season.label,
                    value: _season,
                    onChanged: (season) {
                      _season = season ?? _season;
                      _loadAvailability();
                    },
                  ),
                ),
              ],
            ),
            gap,
            AppTextField(
              label: 'Area in acres',
              icon: Icons.square_foot,
              controller: _area,
              decimal: true,
              validator: _validateArea,
            ),
            _freeLand(),
            gap,
            AppTapField(
              label: 'Sowing date (optional)',
              icon: Icons.calendar_today,
              value: _sowing == null ? null : apiDate(_sowing!),
              onTap: () => _pickDate(sowing: true),
              onClear: () => setState(() => _sowing = null),
            ),
            gap,
            AppTapField(
              label: 'Expected harvest (optional)',
              icon: Icons.event_available,
              value: _harvest == null ? null : apiDate(_harvest!),
              onTap: () => _pickDate(sowing: false),
              onClear: () => setState(() => _harvest = null),
            ),
            const SizedBox(height: 24),
            AppSaveButton(
                label: 'Save crop', saving: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }

  Widget _freeLand() {
    final availability = _availability;
    final String text;
    if (_parcel == null) return const SizedBox.shrink();
    if (_availabilityFailed) {
      text = 'Could not check how much land is free';
    } else if (availability == null) {
      text = 'Checking free land…';
    } else if (availability.total <= 0) {
      text = 'The size of this land in acres is unknown';
    } else {
      final free = availability.available < 0 ? 0 : availability.available;
      text = '${formatNumber(free)} of ${formatNumber(availability.total)} '
          'acres free this season';
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 12),
      child: Text(text,
          style:
              TextStyle(fontSize: 13, color: appColorsOf(context).secondaryText)),
    );
  }
}
