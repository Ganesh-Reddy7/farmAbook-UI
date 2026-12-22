import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/land/providers/parcel_providers.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/crop_cycle.dart';
import '../providers/crop_cycle_providers.dart';
import '../screens/add_crop_cycle_screen.dart';
import 'year_button.dart';

/// Form fields to choose a year and one of its crops. Offers to add a crop
/// when the year has none.
class CropCycleField extends ConsumerStatefulWidget {
  const CropCycleField({
    super.key,
    required this.initialYear,
    required this.onChanged,
  });

  final int initialYear;

  /// Gets null when changing the year clears the crop.
  final ValueChanged<CropCycle?> onChanged;

  @override
  ConsumerState<CropCycleField> createState() => _CropCycleFieldState();
}

class _CropCycleFieldState extends ConsumerState<CropCycleField> {
  late int _year = widget.initialYear;
  String? _cycleId;

  void _select(int year, CropCycle? cycle) {
    setState(() {
      _year = year;
      _cycleId = cycle?.id;
    });
    widget.onChanged(cycle);
  }

  Future<void> _addCrop() async {
    final cycle = await Navigator.of(context).push<CropCycle>(
        SlideFromRightRoute(page: AddCropCycleScreen(year: _year)));
    if (cycle != null && mounted) _select(cycle.year, cycle);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDropdown<int>(
          // A new key shows the year of a crop added from here
          key: ValueKey('year $_year'),
          label: 'Crop year',
          icon: Icons.date_range,
          items: cropYears(),
          itemLabel: financialYearLabel,
          value: _year,
          onChanged: (year) => _select(year ?? _year, null),
        ),
        const SizedBox(height: 16),
        ref.watch(cropCyclesProvider(_year)).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => TextButton(
                onPressed: () => ref.invalidate(cropCyclesProvider(_year)),
                child: Text('${apiErrorText(error)} · Tap to retry',
                    style: const TextStyle(color: Colors.redAccent)),
              ),
              data: (cycles) => cycles.isEmpty ? _noCrops() : _crops(cycles),
            ),
      ],
    );
  }

  Widget _noCrops() {
    final colors = appColorsOf(context);
    return Row(children: [
      Expanded(
        child: Text('No crops recorded for ${financialYearLabel(_year)}.',
            style: TextStyle(color: colors.secondaryText)),
      ),
      TextButton(
        onPressed: _addCrop,
        child: Text('Add crop', style: TextStyle(color: colors.accent)),
      ),
    ]);
  }

  Widget _crops(List<CropCycle> cycles) {
    // The land tells apart the same crop grown in two places
    final lands = {
      for (final parcel in ref.watch(parcelsProvider).valueOrNull ?? const [])
        parcel.id: parcel.title,
    };
    final selected = cycles.where((cycle) => cycle.id == _cycleId).firstOrNull;
    return AppDropdown<CropCycle>(
      key: ValueKey('crop $_year ${selected?.id}'),
      label: 'Crop',
      icon: Icons.grass,
      items: cycles,
      itemLabel: (cycle) => [
        cycle.cropName,
        cycle.season.label,
        if (lands[cycle.parcelId] != null) lands[cycle.parcelId]!,
      ].join(' · '),
      value: selected,
      onChanged: (cycle) => _select(_year, cycle),
    );
  }
}
