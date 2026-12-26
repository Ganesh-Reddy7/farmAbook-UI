import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/pdf/page_pdf.dart';
import 'package:farmabook/core/l10n/texts.dart';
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

enum _ShareWay { pdf, whatsApp, copy }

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
    final picked = await _choose(context.texts.selectYear,
        [for (var i = 0; i < 5; i++) current - i], financialYearLabel, _year);
    if (picked != null && mounted) setState(() => _year = picked);
  }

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
          file, '$appName ${financialYearLabel(statement.year)}.pdf');
    } catch (_) {
      if (mounted) showMessage(context, context.texts.pdfFailed);
    }
  }

  /// Most profitable first. Empty until loaded.
  List<CropProfit> _cropsOf(int year) {
    final crops = ref.read(cropProfitsProvider(year)).valueOrNull;
    return [...?crops?.best, ...?crops?.lowest.reversed];
  }

  Future<void> _share(YearStatement statement) async {
    final texts = context.texts;
    final how = await _choose<_ShareWay>(
        texts.shareStatement,
        _ShareWay.values,
        (way) => switch (way) {
              _ShareWay.pdf => texts.shareAsPdf,
              _ShareWay.whatsApp => texts.sendOnWhatsApp,
              _ShareWay.copy => texts.copyText,
            },
        null);
    if (how == null || !mounted) return;
    if (how == _ShareWay.pdf) return _sharePdf(statement);
    final text = statement.toText(
        name: ref.read(currentUserProvider).valueOrNull?.username ?? '',
        today: DateTime.now());
    if (how == _ShareWay.copy) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) showMessage(context, context.texts.statementCopied);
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
    if (!opened && mounted) showMessage(context, context.texts.whatsAppFailed);
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the name ready for sharing
    ref.watch(currentUserProvider);
    final colors = appColorsOf(context);
    final value = ref.watch(yearStatementProvider(_year));
    final statement = value.valueOrNull;
    return ProfilePage(
      title: context.texts.reports,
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
                    actionLabel: context.texts.tryAgain,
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
                      Text(s.profit < 0 ? context.texts.totalLoss : context.texts.totalProfit,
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
                              ? context.texts
                                  .nothingRecorded(financialYearLabel(_year))
                              : context.texts.incomeAndSpending(
                                  money(s.income), money(s.spending)),
                          style: TextStyle(
                              fontSize: 14, color: colors.secondaryText)),
                    ]),
              ),
              SectionTitle(context.texts.crops),
              MoneyFigures(figures: [
                (context.texts.returns, money(s.cropReturns), Colors.green),
                (context.texts.investment, money(s.cropInvestment), Colors.orange),
                (context.texts.profit, money(s.cropProfit), profitColor(s.cropProfit)),
              ]),
              ..._crops(),
              SectionTitle(context.texts.tabTractor),
              MoneyFigures(figures: [
                (context.texts.returns, money(s.tractor.totalReturns), Colors.green),
                (context.texts.expenses, money(s.tractor.totalExpenses), Colors.orange),
                (
                  context.texts.profit,
                  money(s.tractorProfit),
                  profitColor(s.tractorProfit)
                ),
              ]),
              SectionTitle(context.texts.openLoansToday),
              MoneyFigures(figures: [
                (context.texts.youLent, money(s.lent), Colors.green),
                (context.texts.youOwe, money(s.owed), Colors.redAccent),
              ]),
              Text(context.texts.openLoansNote,
                  style: TextStyle(fontSize: 13, color: colors.secondaryText)),
              SectionTitle(context.texts.lastFiveYears),
              const YearlyChart(),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: AppSaveButton(
            label: context.texts.shareStatement,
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
