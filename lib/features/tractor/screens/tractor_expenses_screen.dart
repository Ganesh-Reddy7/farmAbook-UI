import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/models/expense.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/screens/add_expense.dart';
import 'package:farmabook/features/tractor/widgets/month_groups.dart';
import 'package:farmabook/features/tractor/widgets/period_filter_sheet.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:farmabook/features/tractor/widgets/tractor_info_card.dart';
import 'package:farmabook/utils/formatIndianNumber.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/barChart.dart';
import 'package:farmabook/widgets/no_data_widget.dart';
import 'package:farmabook/widgets/sectionTitle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tractor_labels.dart';

class TractorExpensesScreen extends ConsumerStatefulWidget {
  const TractorExpensesScreen({super.key});

  @override
  ConsumerState<TractorExpensesScreen> createState() =>
      _TractorExpensesScreenState();
}

class _TractorExpensesScreenState extends ConsumerState<TractorExpensesScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  TractorPeriod _period = currentTractorYear();

  bool get _isDark => Theme.of(context).brightness != Brightness.dark;

  Future<void> _filter() async {
    final period = await showPeriodFilterSheet(context,
        title: context.texts.filterExpenses, period: _period);
    if (period != null && mounted) setState(() => _period = period);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      body: TractorRefresh(
        waitFor: [
          tractorYearlyExpensesProvider.future,
          tractorExpenseSummaryProvider.future,
          tractorExpensesProvider(_period).future,
        ],
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TractorAsync(
              value: ref.watch(tractorYearlyExpensesProvider),
              builder: _charts,
            ),
            const SizedBox(height: 24),
            Divider(color: colors.divider),
            const SizedBox(height: 12),
            SectionTitle(title: context.texts.allTimeExpenses, isDark: _isDark),
            TractorAsync(
              value: ref.watch(tractorExpenseSummaryProvider),
              builder: _totals,
            ),
            Divider(color: colors.divider),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: SectionTitle(
                    title: periodTitle(context.texts.expenses, _period), isDark: _isDark),
              ),
              IconButton(
                onPressed: _filter,
                icon: const Icon(Icons.filter_list),
                color: colors.text,
                tooltip: context.texts.filter,
              ),
            ]),
            TractorAsync(
              value: ref.watch(tractorExpensesProvider(_period)),
              builder: (expenses) => expenses.isEmpty
                  ? NoDataWidget(
                      message: context.texts.noExpensesForFilter,
                      isDark: _isDark)
                  : MonthGroups(
                      items: [...expenses]..sort(
                          (a, b) => b.expenseDate.compareTo(a.expenseDate)),
                      dateOf: (e) => e.expenseDate,
                      itemBuilder: (e) => _ExpenseListItem(expense: e),
                    ),
            ),
          ]),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'addExpense',
        tooltip: context.texts.addExpense,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.of(context)
            .push(SlideFromRightRoute(page: const AddExpensePage())),
      ),
    );
  }

  Widget _charts(List<JsonRow> rows) {
    final colors = appColorsOf(context);
    final List months = rows.isEmpty ? [] : rows.last['monthlyExpenses'];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(title: context.texts.yearlyInvestment, isDark: _isDark),
      const SizedBox(height: 12),
      CommonBarChart(
        isDark: _isDark,
        chartBg: colors.card,
        labels: [for (final r in rows) shortYearLabel(r['year'])],
        values: [for (final r in rows) r['totalYearExpense'] as double],
        legend1: context.texts.totalYearlyInvestment,
        barColor: Colors.blueAccent,
        barWidth: 20,
      ),
      const SizedBox(height: 24),
      Divider(color: colors.divider),
      const SizedBox(height: 12),
      SectionTitle(title: context.texts.monthlyInvestment, isDark: _isDark),
      const SizedBox(height: 12),
      CommonBarChart(
        isDark: _isDark,
        chartBg: colors.card,
        labels: [for (final m in months) monthLabel('${m['month']}')],
        values: [for (final m in months) (m['total'] as num).toDouble()],
        legend1: context.texts.totalMonthlyInvestment,
        barColor: Colors.redAccent,
        barWidth: 14,
      ),
    ]);
  }

  Widget _totals(Map<String, int> totals) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(spacing: 12, children: [
        for (final (label, key, icon, color) in [
          (
            context.texts.investment,
            'totalExpense',
            Icons.account_balance_wallet_outlined,
            Colors.blueAccent
          ),
          (context.texts.fuel, 'fuelExpense', Icons.local_gas_station, Colors.orange),
          (context.texts.expenseRepair, 'repairExpense', Icons.build, Colors.redAccent),
          (context.texts.expenseOther, 'otherExpense', Icons.more_horiz, Colors.green),
        ])
          Expanded(
            child: InfoCard(
              icon: icon,
              iconColor: color,
              backgroundColor: color.withValues(alpha: 0.2),
              label: label,
              value: '₹${NumberUtils.formatIndianNumber(totals[key] ?? 0)}',
              textColor: appColorsOf(context).text,
            ),
          ),
      ]),
    );
  }
}

class _ExpenseListItem extends StatelessWidget {
  const _ExpenseListItem({required this.expense});

  final Expense expense;

  Color get _typeColor => switch (expense.type.toLowerCase()) {
        'fuel' => Colors.orange.shade600,
        'repair' => Colors.red.shade600,
        'maintenance' => Colors.blue.shade600,
        _ => Colors.green.shade600,
      };

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(children: [
        Container(
          width: 4,
          height: 55,
          decoration: BoxDecoration(
            color: _typeColor,
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(14)),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: '${expenseTypeLabel(expense.type)}  ',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: _typeColor)),
                  TextSpan(
                      text: expense.notes.isEmpty ? context.texts.noNotes : expense.notes),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: colors.text),
              ),
              const SizedBox(height: 4),
              Text(
                expense.litres > 0
                    ? '${formatDate(expense.expenseDate)} • '
                              '${context.texts.litresValue(formatNumber(expense.litres))}'
                    : formatDate(expense.expenseDate),
                style: TextStyle(
                    fontSize: 11, color: colors.text.withValues(alpha: 0.6)),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Text(formatMoney(expense.cost),
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: colors.text)),
        ),
      ]),
    );
  }
}
