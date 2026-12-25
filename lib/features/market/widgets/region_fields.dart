import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/location/models/location_option.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/region.dart';
import '../providers/market_providers.dart';
import 'market_actions.dart';

/// State and district selectors.
class RegionFields extends ConsumerWidget {
  const RegionFields({
    super.key,
    required this.region,
    required this.onChanged,
    this.canClear = true,
  });

  final Region region;
  final ValueChanged<Region> onChanged;

  /// Allows all of India and all districts.
  final bool canClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = region.state;
    return Column(children: [
      _field(
        ref,
        label: context.texts.state,
        icon: Icons.map_outlined,
        options: ref.watch(statesProvider),
        retry: () => ref.invalidate(statesProvider),
        value: state,
        onChanged: (picked) => onChanged(Region(state: picked)),
        onClear: canClear ? () => onChanged(const Region()) : null,
        loading: context.texts.loading,
        failed: context.texts.couldNotLoadRetry,
      ),
      if (state != null) ...[
        const SizedBox(height: 14),
        _field(
          ref,
          label: context.texts.district,
          icon: Icons.location_city_outlined,
          options: ref.watch(districtsProvider(state.id)),
          retry: () => ref.invalidate(districtsProvider(state.id)),
          value: region.district,
          onChanged: (picked) =>
              onChanged(Region(state: state, district: picked)),
          onClear: canClear ? () => onChanged(Region(state: state)) : null,
          loading: context.texts.loading,
          failed: context.texts.couldNotLoadRetry,
        ),
      ],
    ]);
  }

  Widget _field(
    WidgetRef ref, {
    required String label,
    required IconData icon,
    required AsyncValue<List<LocationOption>> options,
    required VoidCallback retry,
    required LocationOption? value,
    required ValueChanged<LocationOption> onChanged,
    required VoidCallback? onClear,
    required String loading,
    required String failed,
  }) =>
      options.hasValue
          ? AppSelectField<LocationOption>(
              label: label,
              icon: icon,
              items: options.requireValue,
              itemLabel: (option) => option.name,
              value: value,
              onChanged: onChanged,
              onClear: onClear)
          : AppTapField(
              label: label,
              icon: icon,
              value: value?.name ?? (options.hasError ? failed : loading),
              trailingIcon:
                  options.hasError ? Icons.refresh : Icons.hourglass_empty,
              onTap: options.hasError ? retry : () {});
}

/// "Guntur, Andhra Pradesh" or "All India"
String regionLabel(AppTexts texts, Region region) => region.state == null
    ? texts.marketAllIndia
    : region.district == null
        ? region.state!.name
        : '${region.district!.name}, ${region.state!.name}';

/// Asks for a region in a sheet. Null when the user closes it.
Future<Region?> chooseRegion(BuildContext context, Region current) {
  var region = current;
  return showMarketSheet<Region>(
    context,
    context.texts.marketChooseRegion,
    (sheet) => StatefulBuilder(
      builder: (context, setSheet) => Column(children: [
        RegionFields(
            region: region,
            onChanged: (value) => setSheet(() => region = value)),
        const SizedBox(height: 18),
        AppSaveButton(
            label: regionLabel(context.texts, region),
            saving: false,
            onPressed: () => Navigator.pop(sheet, region)),
      ]),
    ),
  );
}
