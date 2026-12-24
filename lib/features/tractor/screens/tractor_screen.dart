import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:flutter/material.dart';
import 'package:farmabook/core/widgets/figure_cards.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/models/tractor_yearly_stats.dart';
import 'package:farmabook/features/tractor/screens/tractor_summary_screen.dart';
import 'package:farmabook/features/tractor/screens/tractor_expenses_screen.dart';
import 'package:farmabook/features/tractor/screens/tractor_returns_screen.dart';
import 'package:farmabook/features/tractor/screens/tractor_details_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';

class TractorScreen extends ConsumerStatefulWidget {
  const TractorScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<TractorScreen> createState() => _TractorScreenState();
}

class _TractorScreenState extends ConsumerState<TractorScreen>
    with TickerProviderStateMixin {
  static const _expenses = 1;
  static const _returns = 2;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final totals =
        ref.watch(tractorStatsProvider(financialYearOf(DateTime.now())));
    return ColoredBox(
      color: colors.card,
      child: Column(
        children: [
          if (totals.hasError && !totals.isLoading)
            TextButton(
              onPressed: () => refreshTractor(ref),
              child: Text('Could not load the totals. Tap to try again.',
                  style: TextStyle(color: colors.secondaryText)),
            )
          else
            _cards(totals.valueOrNull),
          TabBar(
            controller: _tabController,
            labelColor: colors.accent,
            unselectedLabelColor: colors.secondaryText,
            indicatorColor: colors.accent,
            dividerColor: colors.border,
            labelPadding: EdgeInsets.zero,
            tabs: const [
              Tab(text: 'Summary'),
              Tab(text: 'Expenses'),
              Tab(text: 'Returns'),
              Tab(text: 'Tractor'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                TractorSummaryScreen(),
                TractorExpensesScreen(),
                TractorReturnsScreen(),
                TractorDetailsScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// This year's totals, with dashes until they are loaded.
  Widget _cards(TractorYearlyStats? stats) {
    String show(String Function(TractorYearlyStats) text) =>
        stats == null ? '–' : text(stats);
    double profit(TractorYearlyStats s) => s.totalReturns - s.totalExpenses;
    final profitColor = stats != null && profit(stats) < 0
        ? Colors.redAccent
        : Colors.green;
    return FigureCards(figures: [
      (
        title: 'Total Expenses',
        value: show((s) => formatMoney(s.totalExpenses.round())),
        icon: Icons.money_off,
        color: Colors.redAccent,
        onTap: () => _tabController.animateTo(_expenses),
      ),
      (
        title: 'Total Returns',
        value: show((s) => formatMoney(s.totalReturns.round())),
        icon: Icons.attach_money,
        color: Colors.green,
        onTap: () => _tabController.animateTo(_returns),
      ),
      (
        title: 'Profit',
        value: show((s) => formatMoney(profit(s).round())),
        icon: Icons.trending_up,
        color: profitColor,
        onTap: null,
      ),
      (
        title: 'Profit %',
        value: show((s) => s.totalExpenses > 0
            ? '${(profit(s) / s.totalExpenses * 100).toStringAsFixed(1)}%'
            : '0.0%'),
        icon: Icons.percent,
        color: profitColor,
        onTap: null,
      ),
      (
        title: 'Fuel Used',
        value: show((s) => '${formatNumber(s.fuelLitres)} L'),
        icon: Icons.local_gas_station,
        color: Colors.orange,
        onTap: null,
      ),
      (
        title: 'Acres Worked',
        value: show((s) => '${formatNumber(s.acresWorked)} acres'),
        icon: Icons.landscape,
        color: Colors.blue,
        onTap: null,
      ),
    ]);
  }
}
