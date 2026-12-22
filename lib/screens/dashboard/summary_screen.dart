import 'package:flutter/material.dart';
import '../../models/SummaryData.dart';
import '../../models/CropData.dart';
import '../../services/reports_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/CommonRoiDonutChart.dart';
import '../../widgets/barChart.dart';
import '../../widgets/commonLineChart.dart';
import '../../widgets/common_bottom_sheet_selector.dart';
import '../../widgets/sectionTitle.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({Key? key}) : super(key: key);

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<SummaryData> summaryList = [];
  int _selectedYear = 0;
  bool _showBarChart = true;
  bool _isLoading = true;

  List<CropData> allTimeTopCrops = [];
  List<CropData> allTimeLowCrops = [];
  List<CropData> selectedYearTopCrops = [];
  List<CropData> selectedYearLowCrops = [];

  List<double> chartInvestments = [];
  List<double> chartReturns = [];
  List<String> chartYears = [];

  SummaryData? _selectedSummary;

  @override
  void initState() {
    super.initState();
    fetchSummaryAndCrops();
  }

  Future<void> fetchSummaryAndCrops() async {
    setState(() => _isLoading = true);
    try {
      final fetchedSummary = await ReportsService().getYearlyReports(year: 5);
      if (fetchedSummary != null && fetchedSummary.isNotEmpty) {
        summaryList   = fetchedSummary;
        _selectedYear = fetchedSummary.last.year;

        chartYears       = summaryList.map((y) => y.year.toString()).toList();
        chartInvestments = summaryList.map((y) => y.totalInvestment.toDouble()).toList();
        chartReturns     = summaryList.map((y) => y.totalReturns.toDouble()).toList();

        _selectedSummary = summaryList.firstWhere((e) => e.year == _selectedYear);

        final allTimeCrops = await ReportsService().getCropsDistributionData(year: 0);
        allTimeTopCrops = allTimeCrops['topCrops'] ?? [];
        allTimeLowCrops = allTimeCrops['lowCrops'] ?? [];

        final yearCrops = await ReportsService().getCropsDistributionData(year: _selectedYear);
        selectedYearTopCrops = yearCrops['topCrops'] ?? [];
        selectedYearLowCrops = yearCrops['lowCrops'] ?? [];
      } else {
        summaryList      = [];
        _selectedSummary = null;
      }
    } catch (_) {
      summaryList      = [];
      _selectedSummary = null;
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _onYearChanged(int year) async {
    setState(() {
      _selectedYear    = year;
      _selectedSummary = summaryList.firstWhere((e) => e.year == _selectedYear);
    });
    final yearCrops = await ReportsService().getCropsDistributionData(year: _selectedYear);
    if (!mounted) return;
    setState(() {
      selectedYearTopCrops = yearCrops['topCrops'] ?? [];
      selectedYearLowCrops = yearCrops['lowCrops'] ?? [];
    });
  }

  // ─── Decorations ──────────────────────────────────────────────────────────

  BoxDecoration _cardDecoration(AppColors colors) => BoxDecoration(
    color: colors.cardGradientStart.withOpacity(0.07),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: colors.border.withOpacity(0.25)),
  );

  BoxDecoration _sectionDecoration(AppColors colors) => BoxDecoration(
    color: colors.cardGradientStart.withOpacity(0.05),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: colors.border.withOpacity(0.18)),
  );

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors      = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.card,
      appBar: _buildAppBar(isDark, colors),
      body: RefreshIndicator(
        onRefresh: fetchSummaryAndCrops,
        child: _isLoading
            ? _buildLoading()
            : summaryList.isEmpty
            ? _buildEmpty(colors)
            : _buildBody(isDark, colors),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark, AppColors colors) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: colors.primaryText),
      titleSpacing: 0,
      title: SectionTitle(title: "Summary", isDark: isDark, fontSize: 18),
      actions: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: IconButton(
            key: ValueKey(_showBarChart),
            icon: Icon(
              _showBarChart
                  ? Icons.show_chart_rounded
                  : Icons.bar_chart_rounded,
              color: colors.accent,
            ),
            onPressed: () => setState(() => _showBarChart = !_showBarChart),
          ),
        ),
      ],
    );
  }

  Widget _buildLoading() =>
      const Center(child: CircularProgressIndicator());

  Widget _buildEmpty(AppColors colors) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      const SizedBox(height: 200),
      Center(
        child: Column(children: [
          Icon(Icons.bar_chart_outlined,
              size: 48, color: colors.secondaryText),
          const SizedBox(height: 12),
          Text("No summary data available",
              style: TextStyle(
                  color: colors.secondaryText, fontSize: 15)),
        ]),
      ),
    ],
  );

  // ─── Body ──────────────────────────────────────────────────────────────────

  Widget _buildBody(bool isDark, AppColors colors) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Chart
          RepaintBoundary(child: _buildChartSection(isDark, colors)),
          const SizedBox(height: 20),

          // 2. Year selector
          _buildYearSelector(isDark, colors),
          const SizedBox(height: 14),

          // 3. KPI cards
          if (_selectedSummary != null)
            _buildKpiCards(_selectedSummary!, colors),
          const SizedBox(height: 20),

          // 4. Donut
          _buildDonutSection(colors, isDark),
          const SizedBox(height: 24),

          // 5. Crop sections
          _buildCropSection(
            title: "All-Time Top Performing Crops",
            crops: allTimeTopCrops,
            isTop: true,
            isDark: isDark,
            colors: colors,
          ),
          const SizedBox(height: 16),
          _buildCropSection(
            title: "All-Time Low Performing Crops",
            crops: allTimeLowCrops,
            isTop: false,
            isDark: isDark,
            colors: colors,
          ),
          const SizedBox(height: 24),
          _buildCropSection(
            title: "Top Crops in $_selectedYear",
            crops: selectedYearTopCrops,
            isTop: true,
            isDark: isDark,
            colors: colors,
          ),
          const SizedBox(height: 16),
          _buildCropSection(
            title: "Low Crops in $_selectedYear",
            crops: selectedYearLowCrops,
            isTop: false,
            isDark: isDark,
            colors: colors,
          ),
        ],
      ),
    );
  }

  // ─── Chart ─────────────────────────────────────────────────────────────────

  Widget _buildChartSection(bool isDark, AppColors colors) {
    if (chartYears.isEmpty) {
      return Center(
        child: Text("No chart data",
            style: TextStyle(color: colors.secondaryText)),
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.easeOut,
      child: _showBarChart
          ? CommonBarChart(
        key: const ValueKey('bar'),
        isDark: isDark,
        chartBg: colors.card,
        labels: chartYears,
        values: chartInvestments,
        values2: chartReturns,
        legend1: "Investment",
        legend2: "Returns",
        barColor: Colors.orange,
        barColor2: Colors.green,
        barWidth: 16,
        isLoading: _isLoading,
      )
          : CommonLineChart(
        key: const ValueKey('line'),
        isDark: isDark,
        labels: chartYears,
        values: chartInvestments,
        values2: chartReturns,
        legend1: "Investment",
        legend2: "Returns",
        lineColor1: Colors.orange,
        lineColor2: Colors.green,
      ),
    );
  }

  // ─── Year Selector ─────────────────────────────────────────────────────────

  Widget _buildYearSelector(bool isDark, AppColors colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Year Overview",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: colors.primaryText,
          ),
        ),
        GestureDetector(
          onTap: () async {
            final selected = await CommonBottomSheetSelector.show<int>(
              context: context,
              title: "Select Year",
              items: summaryList.map((e) => e.year).toList(),
              displayText: (year) => year.toString(),
              backgroundColor: colors.card,
              textColor: colors.primaryText,
              selected: _selectedYear,
            );
            if (selected != null && selected != _selectedYear) {
              _onYearChanged(selected);
            }
          },
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: colors.cardGradientStart.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border.withOpacity(0.35)),
            ),
            child: Row(
              children: [
                Text(
                  _selectedYear.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down_rounded,
                    size: 18, color: colors.primaryText),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── KPI Cards ─────────────────────────────────────────────────────────────
  //
  //  Layout:
  //  ┌──────────────┬──────────────┐
  //  │  Investment  │   Returns    │
  //  └──────────────┴──────────────┘
  //  ┌─────────────────────────────┐
  //  │  Net Profit / Loss  (wide)  │
  //  └─────────────────────────────┘

  Widget _buildKpiCards(SummaryData summary, AppColors colors) {
    final double investment = summary.totalInvestment.toDouble();
    final double returns    = summary.totalReturns.toDouble();
    final double profit     = returns - investment;
    final bool   isProfit   = profit >= 0;
    final double roi        = investment > 0 ? (profit / investment * 100) : 0;

    // Compare with previous year if available
    String? vsLabel;
    final currentIndex =
    summaryList.indexWhere((e) => e.year == _selectedYear);
    if (currentIndex > 0) {
      final prev       = summaryList[currentIndex - 1];
      final prevProfit = prev.totalReturns - prev.totalInvestment;
      if (prevProfit != 0) {
        final change =
        ((profit - prevProfit) / prevProfit.abs() * 100);
        vsLabel =
        "${change >= 0 ? '↑' : '↓'} ${change.abs().toStringAsFixed(1)}% vs ${prev.year}";
      }
    }

    return Column(
      children: [
        // ── Row 1: Investment + Returns ────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                label: "Total Investment",
                badge: "Spent",
                value: _fmt(investment),
                sub: "This year",
                icon: Icons.account_balance_wallet_outlined,
                iconBg: Colors.orange.withOpacity(0.14),
                iconColor: Colors.orange,
                badgeBg: Colors.orange.withOpacity(0.12),
                badgeColor: Colors.orange.shade800,
                colors: colors,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                label: "Total Returns",
                badge: "Earned",
                value: _fmt(returns),
                sub: "This year",
                icon: Icons.currency_rupee_outlined,
                iconBg: Colors.green.withOpacity(0.14),
                iconColor: Colors.green,
                badgeBg: Colors.green.withOpacity(0.12),
                badgeColor: Colors.green.shade800,
                colors: colors,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // ── Row 2: Wide Profit card ────────────────────────────────────
        _ProfitCard(
          profit: profit,
          roi: roi,
          isProfit: isProfit,
          vsLabel: vsLabel,
          colors: colors,
          topCropName: selectedYearTopCrops.isNotEmpty
              ? selectedYearTopCrops.first.cropName
              : null,
          cropCount: selectedYearTopCrops.length +
              selectedYearLowCrops.length,
        ),
      ],
    );
  }

  // ─── Donut ─────────────────────────────────────────────────────────────────

  Widget _buildDonutSection(AppColors colors, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _sectionDecoration(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Investment vs Returns",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: RepaintBoundary(
              child: LogRoiDonut(
                investment: _selectedSummary!.totalInvestment.toDouble(),
                returns: _selectedSummary!.totalReturns.toDouble(),
                isDark: isDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Crop Section ──────────────────────────────────────────────────────────

  Widget _buildCropSection({
    required String title,
    required List<CropData> crops,
    required bool isTop,
    required bool isDark,
    required AppColors colors,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 18,
              decoration: BoxDecoration(
                color: isTop ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText,
                ),
              ),
            ),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (isTop ? Colors.green : Colors.red)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "${crops.length} crops",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color:
                  isTop ? Colors.green[700] : Colors.red[700],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        RepaintBoundary(
          child: crops.isEmpty
              ? _buildEmptyCrops(colors)
              : Column(
            children: crops
                .map((c) => _buildCropCard(c, colors))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCrops(AppColors colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: _sectionDecoration(colors),
      child: Column(children: [
        Icon(Icons.grass_outlined, size: 36, color: colors.secondaryText),
        const SizedBox(height: 10),
        Text("No crops data available",
            style: TextStyle(fontSize: 14, color: colors.secondaryText)),
      ]),
    );
  }

  Widget _buildCropCard(CropData crop, AppColors colors) {
    final isPositive = crop.profit >= 0;
    final profitColor = isPositive ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: _cardDecoration(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  crop.cropName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: profitColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: profitColor.withOpacity(0.25), width: 0.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 12,
                      color: isPositive
                          ? Colors.green[700]
                          : Colors.red[700],
                    ),
                    const SizedBox(width: 3),
                    Text(
                      "₹${_fmt(crop.profit.abs())}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isPositive
                            ? Colors.green[700]
                            : Colors.red[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _cropStat(
                  icon: Icons.account_balance_wallet_outlined,
                  label: "Invested",
                  value: "₹${_fmt(crop.totalInvestment)}",
                  colors: colors,
                ),
              ),
              Expanded(
                child: _cropStat(
                  icon: Icons.currency_rupee_outlined,
                  label: "Returns",
                  value: "₹${_fmt(crop.totalReturns)}",
                  colors: colors,
                ),
              ),
              Expanded(
                child: _cropStat(
                  icon: Icons.trending_up_rounded,
                  label: "Yield",
                  value: crop.yieldValue.toStringAsFixed(2),
                  colors: colors,
                  iconColor: Colors.green[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cropStat({
    required IconData icon,
    required String label,
    required String value,
    required AppColors colors,
    Color? iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: iconColor ?? colors.secondaryText),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 10, color: colors.secondaryText)),
              const SizedBox(height: 1),
              Text(value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  )),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Helper ────────────────────────────────────────────────────────────────

  String _fmt(num v) {
    final a = v.abs();
    if (a >= 10000000) return "${(a / 10000000).toStringAsFixed(1)}Cr";
    if (a >= 100000)   return "${(a / 100000).toStringAsFixed(1)}L";
    if (a >= 1000)     return "${(a / 1000).toStringAsFixed(1)}K";
    return a.toStringAsFixed(0);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  KPI Card  — Investment / Returns
// ═══════════════════════════════════════════════════════════════════════════

class _KpiCard extends StatelessWidget {
  final String  label;
  final String  badge;
  final String  value;
  final String  sub;
  final IconData icon;
  final Color   iconBg;
  final Color   iconColor;
  final Color   badgeBg;
  final Color   badgeColor;
  final AppColors colors;

  const _KpiCard({
    required this.label,
    required this.badge,
    required this.value,
    required this.sub,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badgeBg,
    required this.badgeColor,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withOpacity(0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + Badge row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Label
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: colors.secondaryText,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),

          // Value
          Text(
            "₹$value",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colors.primaryText,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),

          // Sub
          Text(
            sub,
            style: TextStyle(
              fontSize: 11,
              color: colors.secondaryText.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Profit Card  — full-width, shows profit/loss + ROI + meta row
// ═══════════════════════════════════════════════════════════════════════════

class _ProfitCard extends StatelessWidget {
  final double    profit;
  final double    roi;
  final bool      isProfit;
  final String?   vsLabel;
  final String?   topCropName;
  final int       cropCount;
  final AppColors colors;

  const _ProfitCard({
    required this.profit,
    required this.roi,
    required this.isProfit,
    required this.colors,
    required this.cropCount,
    this.vsLabel,
    this.topCropName,
  });

  String _fmt(num v) {
    final a = v.abs();
    if (a >= 10000000) return "${(a / 10000000).toStringAsFixed(1)}Cr";
    if (a >= 100000)   return "${(a / 100000).toStringAsFixed(1)}L";
    if (a >= 1000)     return "${(a / 1000).toStringAsFixed(1)}K";
    return a.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final Color accent     = isProfit ? Colors.green : Colors.red;
    final Color accentDark = isProfit ? Colors.green.shade700 : Colors.red.shade700;
    final Color accentBg   = accent.withOpacity(0.07);
    final Color borderClr  = accent.withOpacity(0.2);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderClr, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Top: icon label + ROI ───────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: icon + label + value
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            isProfit
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 16,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isProfit ? "Net Profit" : "Net Loss",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "₹${_fmt(profit)}",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: accentDark,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),

              // Right: ROI block
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${roi.toStringAsFixed(1)}%",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: accentDark,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "ROI",
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ── Divider ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
                color: accent.withOpacity(0.15), thickness: 0.8, height: 0),
          ),

          // ── Meta row ────────────────────────────────────────────────
          Row(
            children: [
              if (topCropName != null) ...[
                _metaItem(
                  icon: Icons.grass_outlined,
                  label: "Best Crop",
                  value: topCropName!,
                  colors: colors,
                  accent: accentDark,
                ),
                _metaDivider(accent),
              ],
              _metaItem(
                icon: Icons.grid_view_rounded,
                label: "Crops",
                value: "$cropCount tracked",
                colors: colors,
                accent: accentDark,
              ),
              if (vsLabel != null) ...[
                _metaDivider(accent),
                _metaItem(
                  icon: Icons.compare_arrows_rounded,
                  label: "vs Last Year",
                  value: vsLabel!,
                  colors: colors,
                  accent: accentDark,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaItem({
    required IconData  icon,
    required String    label,
    required String    value,
    required AppColors colors,
    required Color     accent,
  }) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: colors.secondaryText),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 10, color: colors.secondaryText)),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaDivider(Color accent) {
    return Container(
      width: 0.5,
      height: 28,
      color: accent.withOpacity(0.2),
      margin: const EdgeInsets.symmetric(horizontal: 10),
    );
  }
}