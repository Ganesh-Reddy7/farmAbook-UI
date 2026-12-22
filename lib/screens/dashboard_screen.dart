import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/providers/report_providers.dart';
import 'package:farmabook/features/cultivation/screens/crop_cycles_screen.dart';
import 'package:farmabook/features/cultivation/screens/crop_returns_screen.dart';
import 'package:farmabook/features/cultivation/screens/investments_screen.dart';
import 'package:farmabook/features/cultivation/screens/summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../widgets/frosted_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    // This year's totals; a dash until they are loaded
    final report = ref
        .watch(yearReportsProvider)
        .valueOrNull?[financialYearOf(DateTime.now())];
    String money(double? value) => value == null ? '–' : formatMoney(value);
    final profitLossColor = profitColor(report?.profit ?? 0);

    final cardData = [
      {
        'title': 'Profit/Loss',
        'value': money(report?.profit),
        'color': profitLossColor,
        'icon': Icons.trending_up,
      },
      {
        'title': 'Investments',
        'value': money(report?.investment),
        'color': Colors.orange,
        'icon': Icons.account_balance_wallet,
      },
      {
        'title': 'Returns',
        'value': money(report?.returns),
        'color': Colors.blue,
        'icon': Icons.attach_money,
      },
      {
        'title': 'Profit/Loss %',
        'value': report == null
            ? '–'
            : '${report.profitPercentage.toStringAsFixed(1)}%',
        'color': profitLossColor,
        'icon': Icons.percent,
      },
    ];

    return Column(
      children: [
        // const SizedBox(height: 8),
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cardData.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final item = cardData[index];
              final Color shadeColor = (item['color'] as Color).withOpacity(isDark ? 0.15 : 0.10);
              return SizedBox(
                width: 190,
                child: FrostedCardResponsive(
                  title: item['title'] as String,
                  value: item['value'] as String,
                  primaryText: item['color'] as Color,
                  secondaryText: colors.secondaryText,
                  gradientStart: shadeColor,
                  gradientEnd: shadeColor.withOpacity(0.03),
                  borderColor: colors.border,
                  leadingIcon: item['icon'] as IconData,
                ),
              );
            },
          ),
        ),
        // const SizedBox(height: 12),
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: colors.accent,
          unselectedLabelColor: colors.secondaryText,
          indicatorColor: colors.accent,
          labelPadding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 0),

          tabs: const [
            Tab(text: "Summary"),
            Tab(text: "Investments"),
            Tab(text: "Returns"),
            Tab(text: "Crops"),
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
