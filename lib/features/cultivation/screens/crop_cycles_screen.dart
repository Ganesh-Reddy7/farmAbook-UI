import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/land/providers/parcel_providers.dart';
import 'package:farmabook/features/land/screens/parcels_screen.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/crop_cycle.dart';
import '../providers/crop_cycle_providers.dart';
import 'add_crop_cycle_screen.dart';

/// The Crops tab: crops grown in one year, optionally one season.
class CropCyclesScreen extends ConsumerStatefulWidget {
  const CropCyclesScreen({super.key});

  @override
  ConsumerState<CropCyclesScreen> createState() => _CropCyclesScreenState();
}

class _CropCyclesScreenState extends ConsumerState<CropCyclesScreen>
    with AutomaticKeepAliveClientMixin {
  int _year = financialYearOf(DateTime.now());
  Season? _season;

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    ref.invalidate(parcelsProvider);
    ref.invalidate(cropCyclesProvider(_year));
    try {
      await ref.read(cropCyclesProvider(_year).future);
    } catch (_) {
      // the list shows the error
    }
  }

  Future<void> _pickYear() async {
    final colors = appColorsOf(context);
    final year = await CommonBottomSheetSelector.show<int>(
      context: context,
      title: 'Select year',
      items: cropYears(),
      displayText: financialYearLabel,
      backgroundColor: colors.card,
      textColor: colors.primaryText,
      selected: _year,
    );
    if (year != null && mounted) setState(() => _year = year);
  }

  Future<void> _add() async {
    final saved = await Navigator.of(context).push<CropCycle>(
        SlideFromRightRoute(page: AddCropCycleScreen(year: _year)));
    if (saved == null || !mounted) return;
    setState(() {
      _year = saved.year;
      if (_season != saved.season) _season = null;
    });
    showMessage(
        context,
        saved.exceedsParcel
            ? 'Crop saved. The crops on this land now add up to more than its size.'
            : 'Crop saved');
  }

  Future<void> _delete(CropCycle cycle) async {
    final agreed = await confirm(
      context,
      title: 'Remove ${cycle.cropName}?',
      message: 'It will be removed from ${cycle.season.label} '
          '${financialYearLabel(cycle.year)}.',
      confirmLabel: 'Remove',
    );
    if (!agreed) return;
    try {
      await ref.read(cropCycleServiceProvider).delete(cycle.id);
      ref.invalidate(cropCyclesProvider);
      if (mounted) showMessage(context, 'Crop removed');
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = appColorsOf(context);
    final cycles = ref.watch(cropCyclesProvider(_year));
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text('Crops',
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context)
                .push(SlideFromRightRoute(page: const ParcelsScreen())),
            icon: Icon(Icons.landscape, color: colors.accent),
            label: Text('My land', style: TextStyle(color: colors.accent)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        heroTag: 'add-crop-cycle',
        tooltip: 'Add crop',
        backgroundColor: colors.accent,
        onPressed: _add,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          children: [
            _filters(),
            ...cycles.when(
              loading: () => const [
                Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (error, _) => [
                StateMessage(
                  icon: Icons.cloud_off,
                  message: apiErrorText(error),
                  actionLabel: 'Try again',
                  onAction: _refresh,
                ),
              ],
              data: _cycleList,
            ),
          ],
        ),
      ),
    );
  }

  Widget _filters() {
    final colors = appColorsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _pickYear,
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          icon: Icon(Icons.date_range, size: 18, color: colors.primaryText),
          label: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(financialYearLabel(_year),
                style: TextStyle(fontSize: 16, color: colors.primaryText)),
            Icon(Icons.arrow_drop_down, color: colors.primaryText),
          ]),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final season in [null, ...Season.values])
              ChoiceChip(
                label: Text(season?.label ?? 'All'),
                selected: _season == season,
                showCheckmark: false,
                backgroundColor: colors.card,
                selectedColor: colors.accent,
                side: BorderSide(color: colors.border),
                labelStyle: TextStyle(
                    color:
                        _season == season ? Colors.black87 : colors.primaryText),
                onSelected: (_) => setState(() => _season = season),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  List<Widget> _cycleList(List<CropCycle> all) {
    final colors = appColorsOf(context);
    final shown = _season == null
        ? all
        : all.where((cycle) => cycle.season == _season).toList();
    if (shown.isEmpty) {
      return [
        StateMessage(
          icon: Icons.grass,
          message: 'No ${_season == null ? '' : '${_season!.label} '}crops '
              'recorded for ${financialYearLabel(_year)}.',
          actionLabel: 'Add crop',
          onAction: _add,
        ),
      ];
    }

    // Land names are extra: show the crops even if they cannot be loaded
    final parcels = ref.watch(parcelsProvider).valueOrNull;
    final names = {for (final p in parcels ?? const []) p.id: p.title};
    final area = shown.fold<double>(0, (sum, cycle) => sum + (cycle.area ?? 0));
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          '${shown.length} ${shown.length == 1 ? 'crop' : 'crops'} · '
          '${formatNumber(area)} acres',
          style: TextStyle(fontSize: 14, color: colors.secondaryText),
        ),
      ),
      for (final cycle in shown)
        _CycleCard(
          cycle: cycle,
          landName: parcels == null
              ? null
              : names[cycle.parcelId] ?? 'Land no longer in your list',
          onDelete: () => _delete(cycle),
        ),
    ];
  }
}

class _CycleCard extends StatelessWidget {
  const _CycleCard({
    required this.cycle,
    required this.landName,
    required this.onDelete,
  });

  static final _money = NumberFormat('#,##,##0');

  final CropCycle cycle;
  final String? landName;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final details = [
      cycle.season.label,
      if (cycle.area != null) '${formatNumber(cycle.area!)} acres',
      if (cycle.sowingDate != null)
        'Sown ${DateFormat('d MMM yyyy').format(cycle.sowingDate!)}',
    ];
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.only(left: 14, top: 8, bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  cycle.localName == null
                      ? cycle.cropName
                      : '${cycle.cropName} · ${cycle.localName}',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.primaryText),
                ),
              ),
              IconButton(
                tooltip: 'Remove crop',
                icon: Icon(Icons.delete_outline, color: colors.secondaryText),
                onPressed: onDelete,
              ),
            ],
          ),
          Text(details.join(' · '), style: small),
          if (landName != null) ...[
            const SizedBox(height: 2),
            Text(landName!, style: small),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            children: [
              Text('Invested ₹${_money.format(cycle.totalInvestment)}',
                  style: const TextStyle(fontSize: 13, color: Colors.orange)),
              Text('Returns ₹${_money.format(cycle.totalReturns)}',
                  style: const TextStyle(fontSize: 13, color: Colors.green)),
            ],
          ),
        ],
      ),
    );
  }
}
