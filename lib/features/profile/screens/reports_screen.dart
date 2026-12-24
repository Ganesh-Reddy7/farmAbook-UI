import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/money_figures.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/cultivation/models/profit_report.dart';
import 'package:farmabook/features/cultivation/providers/report_providers.dart';
import 'package:farmabook/features/cultivation/widgets/total_cards.dart';
import 'package:farmabook/features/cultivation/widgets/yearly_chart.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/statement_pdf.dart';
import '../models/year_statement.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_tiles.dart';

/// Statement of one year: crops, tractor and loans together.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _year = currentFinancialYear();

  Future<T?> _choose<T>(
      String title, List<T> items, String Function(T) label, T? selected) {
    final colors = appColorsOf(context);
    return CommonBottomSheetSelector.show<T>(
      context: context,
      title: title,
      items: items,
      displayText: label,
      backgroundColor: colors.card,
      textColor: colors.primaryText,
      selected: selected,
    );
  }

  Future<void> _pickYear() async {
    final current = currentFinancialYear();
    final picked = await _choose('Select year',
        [for (var i = 0; i < 5; i++) current - i], financialYearLabel, _year);
    if (picked != null && mounted) setState(() => _year = picked);
  }

  static const _pdf = 'Share as PDF';

  Future<void> _sharePdf(YearStatement statement) async {
    final user = ref.read(currentUserProvider).valueOrNull;
    try {
      final file = await buildStatementPdf(
        statement,
        name: user?.username ?? '',
        phone: user?.phone ?? '',
        crops: _cropsOf(statement.year),
        today: DateTime.now(),
      );
      await ref.read(sharePdfProvider)(
          file, 'FarmAbook ${financialYearLabel(statement.year)}.pdf');
    } catch (_) {
      if (mounted) showMessage(context, 'Could not make the PDF');
    }
  }

  /// Most profitable first. Empty until loaded.
  List<CropProfit> _cropsOf(int year) {
    final crops = ref.read(cropProfitsProvider(year)).valueOrNull;
    return [...?crops?.best, ...?crops?.lowest.reversed];
  }

  Future<void> _share(YearStatement statement) async {
    final how = await _choose<String>('Share statement',
        const [_pdf, 'Send on WhatsApp', 'Copy text'], (label) => label, null);
    if (how == null || !mounted) return;
    if (how == _pdf) return _sharePdf(statement);
    final text = statement.toText(
        name: ref.read(currentUserProvider).valueOrNull?.username ?? '',
        today: DateTime.now());
    if (how == 'Copy text') {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) showMessage(context, 'Statement copied');
      return;
    }
    var opened = false;
    try {
      opened = await launchUrl(
          Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'),
          mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false;
    }
    if (!opened && mounted) showMessage(context, 'Could not open WhatsApp');
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the name ready for sharing
    ref.watch(currentUserProvider);
    final colors = appColorsOf(context);
    final value = ref.watch(yearStatementProvider(_year));
    final statement = value.valueOrNull;
    return ProfilePage(
      title: 'Reports',
      actions: [
        TextButton.icon(
          onPressed: _pickYear,
          iconAlignment: IconAlignment.end,
          icon: Icon(Icons.arrow_drop_down, color: colors.secondaryText),
          label: Text(financialYearLabel(_year),
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
        ),
        const SizedBox(width: 4),
      ],
      child: value.isLoading && statement == null
          ? const Center(child: CircularProgressIndicator())
          : value.hasError || statement == null
              ? Center(
                  child: StateMessage(
                    icon: Icons.cloud_off_outlined,
                    message: apiErrorText(value.error ?? ''),
                    actionLabel: 'Try again',
                    onAction: () => refreshStatements(ref),
                  ),
                )
              : _body(statement),
    );
  }

  Widget _body(YearStatement s) {
    final colors = appColorsOf(context);
    String money(double value) => formatMoney(value.round());
    return Column(children: [
      Expanded(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshStatements(ref);
            await ref
                .read(yearStatementProvider(_year).future)
                .then<void>((_) {}, onError: (_) {});
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              SurfaceCard(
                tint: profitColor(s.profit),
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.profit < 0 ? 'Total loss' : 'Total profit',
                          style: TextStyle(
                              fontSize: 14, color: colors.secondaryText)),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(money(s.profit.abs()),
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: profitColor(s.profit))),
                      ),
                      const SizedBox(height: 6),
                      Text(
                          s.empty
                              ? 'Nothing recorded in ${financialYearLabel(_year)}'
                              : '${money(s.income)} income, '
                                  '${money(s.spending)} spending',
                          style: TextStyle(
                              fontSize: 14, color: colors.secondaryText)),
                    ]),
              ),
              const SectionTitle('Crops'),
              MoneyFigures(figures: [
                ('Returns', money(s.cropReturns), Colors.green),
                ('Investment', money(s.cropInvestment), Colors.orange),
                ('Profit', money(s.cropProfit), profitColor(s.cropProfit)),
              ]),
              ..._crops(),
              const SectionTitle('Tractor'),
              MoneyFigures(figures: [
                ('Returns', money(s.tractor.totalReturns), Colors.green),
                ('Expenses', money(s.tractor.totalExpenses), Colors.orange),
                (
                  'Profit',
                  money(s.tractorProfit),
                  profitColor(s.tractorProfit)
                ),
              ]),
              const SectionTitle('Open loans today'),
              MoneyFigures(figures: [
                ('You lent', money(s.lent), Colors.green),
                ('You owe', money(s.owed), Colors.redAccent),
              ]),
              Text('With interest up to today, whichever year is selected.',
                  style: TextStyle(fontSize: 13, color: colors.secondaryText)),
              const SectionTitle('Crops in the last five years'),
              const YearlyChart(),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: AppSaveButton(
            label: 'Share statement',
            saving: false,
            onPressed: () => _share(s)),
      ),
    ]);
  }

  /// Profit of each crop. Extra information, so left out when it cannot load.
  List<Widget> _crops() {
    final colors = appColorsOf(context);
    ref.watch(cropProfitsProvider(_year));
    final crops = _cropsOf(_year);
    if (crops.isEmpty) return const [];
    return [
      SurfaceCard(
        child: Column(children: [
          for (final (index, crop)
              in crops.indexed)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
              child: Row(children: [
                Expanded(
                  child: Text(crop.cropName,
                      style:
                          TextStyle(fontSize: 14, color: colors.primaryText)),
                ),
                const SizedBox(width: 12),
                Text(formatMoney(crop.profit.round()),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: profitColor(crop.profit))),
              ]),
            ),
        ]),
      ),
    ];
  }
}
