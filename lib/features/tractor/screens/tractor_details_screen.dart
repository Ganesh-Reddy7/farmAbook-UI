import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/widgets/monthly_tractor_charts.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:farmabook/theme/app_colors.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/features/tractor/screens/add_tractor.dart';
import 'package:farmabook/features/tractor/screens/tractor_details_page.dart';

class TractorDetailsScreen extends ConsumerStatefulWidget {
  const TractorDetailsScreen({super.key});

  @override
  ConsumerState<TractorDetailsScreen> createState() =>
      _TractorDetailsScreenState();
}

class _TractorDetailsScreenState extends ConsumerState<TractorDetailsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      body: TractorRefresh(
        waitFor: [
          tractorMonthlyStatsProvider(null).future,
          tractorListProvider.future,
        ],
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 90),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const MonthlyTractorCharts(),
            const SizedBox(height: 24),
            TractorAsync(
              value: ref.watch(tractorListProvider),
              builder: (tractors) =>
                  _TractorListSection(tractors: tractors, colors: colors),
            ),
          ]),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "add-tractor",
        tooltip: context.texts.addTractor,
        backgroundColor: Colors.green.shade700,
        onPressed: () => Navigator.of(context)
            .push(SlideFromRightRoute(page: const AddTractorPage())),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _TractorListSection extends StatelessWidget {
  final List<Map<String, dynamic>> tractors;
  final AppColors colors;

  const _TractorListSection({required this.tractors, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.texts.yourTractors,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 12),
        if (tractors.isEmpty)
          Center(
            child: Text(
              context.texts.noTractorsAdded,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          )
        else
          ...tractors.map((tractor) => _TractorTile(
            tractor: tractor,
            colors: colors,
            onTap: () => _navigateToTractorDetails(context, tractor),
          )),
      ],
    );
  }

  void _navigateToTractorDetails(BuildContext context, Map<String, dynamic> tractor,) {
    Navigator.of(context).push(
      SlideFromRightRoute(
        page: TractorDetailPage(tractor: tractor),
      ),
    );
  }
}

class _TractorTile extends StatelessWidget {
  final Map<String, dynamic> tractor;
  final AppColors colors;
  final VoidCallback onTap;

  const _TractorTile({
    required this.tractor,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit = (tractor['netProfit'] ?? 0) >= 0;
    final profitColor = isProfit ? Colors.green : Colors.red;
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              Colors.transparent,
            ], // ✅ No solid background
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.black.withOpacity(0.06),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.green.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.agriculture, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${tractor['model'] ?? context.texts.unknown} (${tractor['serialNumber'] ?? '-'})",
                    style: TextStyle(
                      color: colors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    context.texts.expensesAndReturns(
                        formatMoney(tractor['totalExpenses'] ?? 0),
                        formatMoney(tractor['totalReturns'] ?? 0)),
                    style: TextStyle(color: colors.secondaryText, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.texts.fuelAndArea(
                        formatNumber(tractor['totalFuelLitres'] ?? 0),
                        formatNumber(tractor['totalAreaWorked'] ?? 0)),
                    style: TextStyle(color: colors.secondaryText, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.texts.netAmount(formatMoney(tractor['netProfit'] ?? 0)),
                    style: TextStyle(
                      color: profitColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

