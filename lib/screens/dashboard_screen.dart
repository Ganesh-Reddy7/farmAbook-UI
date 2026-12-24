import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/cultivation/providers/dashboard_year_provider.dart';
import 'package:farmabook/features/cultivation/providers/report_providers.dart';
import 'package:farmabook/features/cultivation/screens/crop_cycles_screen.dart';
import 'package:farmabook/features/cultivation/screens/crop_returns_screen.dart';
import 'package:farmabook/features/cultivation/screens/investments_screen.dart';
import 'package:farmabook/features/cultivation/screens/summary_screen.dart';
import 'package:farmabook/features/cultivation/widgets/total_cards.dart';
import 'package:farmabook/features/cultivation/widgets/year_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Dashboard tab: one year of farming, split into four tabs.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  static const _investments = 1;
  static const _returns = 2;

  late final TabController _tabController =
      TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final year = ref.watch(dashboardYearProvider);
    return Column(
      children: [
        Row(children: [
          const SizedBox(width: 16),
          // Stays in place while the cards of that year scroll
          const DashboardYearButton(),
          Expanded(
            child: TotalCards(
              report: ref.watch(yearReportsProvider).valueOrNull?[year],
              onOpenInvestments: () => _tabController.animateTo(_investments),
              onOpenReturns: () => _tabController.animateTo(_returns),
            ),
          ),
        ]),
        TabBar(
          controller: _tabController,
          labelColor: colors.accent,
          unselectedLabelColor: colors.secondaryText,
          indicatorColor: colors.accent,
          dividerColor: colors.border,
          labelPadding: EdgeInsets.zero,
          tabs: [
            Tab(text: context.texts.summary),
            Tab(text: context.texts.investments),
            Tab(text: context.texts.returns),
            Tab(text: context.texts.crops),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: const [
              SummaryScreen(),
              InvestmentsScreen(),
              CropReturnsScreen(),
              CropCyclesScreen(),
            ],
          ),
        ),
      ],
    );
  }
}
