import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/crop_return.dart';
import '../providers/crop_return_providers.dart';
import '../providers/report_providers.dart';
import '../widgets/crop_shares.dart';
import '../widgets/money_figures.dart';
import '../widgets/year_button.dart';
import '../widgets/yearly_chart.dart';
import 'add_crop_return_screen.dart';

/// The Returns tab: what the crops earned in one year.
class CropReturnsScreen extends ConsumerStatefulWidget {
  const CropReturnsScreen({super.key});

  @override
  ConsumerState<CropReturnsScreen> createState() => _CropReturnsScreenState();
}

class _CropReturnsScreenState extends ConsumerState<CropReturnsScreen>
    with AutomaticKeepAliveClientMixin {
  int _year = financialYearOf(DateTime.now());

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    refreshMoney(ref);
    try {
      await ref.read(cropReturnsProvider(_year).future);
    } catch (_) {
      // the list shows the error
    }
  }

  Future<void> _add() async {
    final date = await Navigator.of(context).push<DateTime>(
        SlideFromRightRoute(page: AddCropReturnScreen(year: _year)));
    if (date == null || !mounted) return;
    setState(() => _year = financialYearOf(date));
    showMessage(context, 'Return saved');
  }

  Future<void> _delete(CropReturn entry) async {
    final agreed = await confirm(
      context,
      title: 'Remove this return?',
      message: '${entry.cropName}, ${formatMoney(entry.amount)} on '
          '${formatDate(entry.date)}, will be removed from your records.',
      confirmLabel: 'Remove',
    );
    if (!agreed) return;
    try {
      await ref.read(cropReturnServiceProvider).delete(entry.id);
      refreshMoney(ref);
      if (mounted) showMessage(context, 'Return removed');
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text('Returns',
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        heroTag: 'add-crop-return',
        tooltip: 'Add return',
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
            const YearlyChart(showInvestment: false),
            Align(
              alignment: Alignment.centerLeft,
              child: YearButton(
                year: _year,
                onChanged: (year) => setState(() => _year = year),
              ),
            ),
            ...ref.watch(cropReturnsProvider(_year)).when(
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
                  data: _content,
                ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(List<CropReturn> returns) {
    if (returns.isEmpty) {
      return [
        StateMessage(
          icon: Icons.payments_outlined,
          message: 'No returns recorded for ${financialYearLabel(_year)}.',
          actionLabel: 'Add return',
          onAction: _add,
        ),
      ];
    }
    final amount = returns.fold<double>(0, (sum, r) => sum + r.amount);
    final quantity = returns.fold<double>(0, (sum, r) => sum + r.quantity);
    return [
      MoneyFigures(figures: [
        ('Received', formatMoney(amount), Colors.green),
        ('Quantity', formatNumber(quantity), appColorsOf(context).primaryText),
      ]),
      CropShares(
        title: 'Returns by crop',
        color: Colors.green,
        amounts: [for (final entry in returns) (entry.cropName, entry.amount)],
      ),
      for (final entry in [...returns]..sort((a, b) => b.date.compareTo(a.date)))
        _ReturnCard(entry: entry, onDelete: () => _delete(entry)),
    ];
  }
}

class _ReturnCard extends StatelessWidget {
  const _ReturnCard({required this.entry, required this.onDelete});

  final CropReturn entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final note = entry.description;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.cropName,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.primaryText)),
              const SizedBox(height: 4),
              Text(
                  [
                    entry.season.label,
                    formatDate(entry.date),
                    if (entry.quantity > 0)
                      'Quantity ${formatNumber(entry.quantity)}',
                  ].join(' · '),
                  style: small),
              if (note != null && note.isNotEmpty) Text(note, style: small),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(formatMoney(entry.amount),
              textAlign: TextAlign.end,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.green)),
        ),
        IconButton(
          tooltip: 'Remove return',
          icon: Icon(Icons.delete_outline, color: colors.secondaryText),
          onPressed: onDelete,
        ),
      ]),
    );
  }
}
