import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../models/return_model.dart';
import '../../services/return_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/slide_route.dart';
import '../../widgets/barChart.dart';
import '../../widgets/commonLineChart.dart';
import '../../widgets/common_bottom_sheet_selector.dart';
import '../../widgets/sectionTitle.dart';
import 'add_entities/add_returns_screen.dart';
import 'detail_screens/return_details_screen.dart';

class ReturnsScreen extends StatefulWidget {
  final VoidCallback? onDataChanged;
  const ReturnsScreen({this.onDataChanged, Key? key}) : super(key: key);

  @override
  _ReturnsScreenState createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int _selectedYear = DateTime.now().year;
  bool _isLineChart = false;

  Map<int, List<ReturnsList>> returnsByYear = {};
  Map<int, double> yearlyReturns = {};
  List<double> chartReturns = [];
  List<String> chartYears = [];

  @override
  void initState() {
    super.initState();
    _fetchYearlySummary();
    _fetchReturnsForYear(_selectedYear);
  }

  Future<void> _fetchYearlySummary() async {
    final fetched = await ReturnService().getYearlySummary(years: 5);
    setState(() {
      chartYears   = fetched.map<String>((y) => y.year.toString()).toList();
      chartReturns = fetched.map<double>((y) => y.totalAmount.toDouble()).toList();
      yearlyReturns = {for (var e in fetched) e.year: e.totalAmount};
    });
  }

  Future<void> _fetchReturnsForYear(int year) async {
    final fetched = await ReturnService().getReturnsByYear(year: year);
    setState(() => returnsByYear[year] = fetched);
  }

  Future<void> _refresh() async {
    await _fetchReturnsForYear(_selectedYear);
    widget.onDataChanged?.call();
  }

  String _fmt(num v) {
    final a = v.abs();
    if (a >= 10000000) return "${(a / 10000000).toStringAsFixed(1)}Cr";
    if (a >= 100000)   return "${(a / 100000).toStringAsFixed(1)}L";
    if (a >= 1000)     return "${(a / 1000).toStringAsFixed(1)}K";
    return a.toStringAsFixed(0);
  }

  // ─── Pie palette ───────────────────────────────────────────────────────────
  static const _pieColors = [
    Color(0xFF4CAF50), Color(0xFF2196F3), Color(0xFFFF9800),
    Color(0xFF9C27B0), Color(0xFF00BCD4), Color(0xFFE91E63),
    Color(0xFF8BC34A), Color(0xFFFF5722), Color(0xFF3F51B5),
    Color(0xFF009688),
  ];

  Color _pieColor(int i) => _pieColors[i % _pieColors.length];

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark  = Theme.of(context).brightness != Brightness.dark;
    final colors  = AppColors.fromTheme(isDark);
    final returns = returnsByYear[_selectedYear] ?? [];
    final total   = returns.fold<double>(0, (s, r) => s + r.totalReturns);
    final years   = List.generate(5, (i) => DateTime.now().year - i)
        .reversed
        .toList();

    return Scaffold(
      backgroundColor: colors.card,
      appBar: _buildAppBar(isDark, colors),
      floatingActionButton: _buildFab(colors),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Chart
              RepaintBoundary(
                child: _buildChart(isDark, colors),
              ),
              const SizedBox(height: 20),

              // 2. Year selector + total card
              _buildYearRow(isDark, colors, years, total),
              const SizedBox(height: 12),

              // 3. Total returns KPI
              _buildTotalCard(total, returns.length, colors),
              const SizedBox(height: 24),

              // 4. Pie chart
              _buildPieSection(isDark, colors, returns, total),
              const SizedBox(height: 24),

              // 5. Returns list
              _buildListSection(isDark, colors, returns),
            ],
          ),
        ),
      ),
    );
  }

  // ─── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(bool isDark, AppColors colors) {
    return AppBar(
      backgroundColor: colors.card,
      elevation: 0,
      iconTheme: IconThemeData(color: colors.primaryText),
      titleSpacing: 0,
      title: SectionTitle(title: "Returns", isDark: isDark, fontSize: 18),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Divider(
            height: 0.5,
            thickness: 0.5,
            color: colors.border.withOpacity(0.3)),
      ),
      actions: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: IconButton(
            key: ValueKey(_isLineChart),
            icon: Icon(
              _isLineChart ? Icons.bar_chart_rounded : Icons.show_chart_rounded,
              color: colors.accent,
            ),
            onPressed: () => setState(() => _isLineChart = !_isLineChart),
          ),
        ),
      ],
    );
  }

  // ─── FAB ───────────────────────────────────────────────────────────────────

  Widget _buildFab(AppColors colors) {
    return FloatingActionButton(
      backgroundColor: colors.accent,
      heroTag: "add-returns",
      onPressed: () async {
        final result = await Navigator.of(context).push(
          SlideFromRightRoute(
            page: AddReturnScreen(year: _selectedYear),
          ),
        );
        if (result == true) _refresh();
      },
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  // ─── Chart ─────────────────────────────────────────────────────────────────

  Widget _buildChart(bool isDark, AppColors colors) {
    if (chartYears.isEmpty) {
      return SizedBox(
        height: 80,
        child: Center(
          child: Text("No chart data",
              style: TextStyle(color: colors.secondaryText)),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.easeOut,
      child: _isLineChart
          ? CommonLineChart(
        key: const ValueKey('line'),
        isDark: isDark,
        labels: chartYears,
        values: chartReturns,
        legend1: "Total Returns",
        lineColor1: Colors.green,
      )
          : CommonBarChart(
        key: const ValueKey('bar'),
        isDark: isDark,
        chartBg: colors.card,
        labels: chartYears,
        values: chartReturns,
        legend1: "Total Returns",
        barColor: Colors.green,
        barWidth: 18,
      ),
    );
  }

  // ─── Year Row ──────────────────────────────────────────────────────────────

  Widget _buildYearRow(
      bool isDark, AppColors colors, List<int> years, double total) {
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
            final sel = await CommonBottomSheetSelector.show<int>(
              context: context,
              title: "Select Year",
              items: years,
              displayText: (y) => y.toString(),
              backgroundColor: colors.card,
              textColor: colors.primaryText,
              selected: _selectedYear,
            );
            if (sel != null && sel != _selectedYear) {
              setState(() => _selectedYear = sel);
              _fetchReturnsForYear(sel);
            }
          },
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: colors.cardGradientStart.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border:
              Border.all(color: colors.border.withOpacity(0.35)),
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

  // ─── Total Card ────────────────────────────────────────────────────────────
  //
  //  ┌──────────────────────────────────────────┐
  //  │  🟢 Total Returns   ₹3.1L                │
  //  │  Crops: 6  ·  Highest: Wheat ₹80K        │  ← meta row
  //  └──────────────────────────────────────────┘

  Widget _buildTotalCard(
      double total, int cropCount, AppColors colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: Colors.green.withOpacity(0.22), width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.savings_outlined,
                size: 22, color: Colors.green),
          ),
          const SizedBox(width: 14),
          // Label + value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Total Returns",
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.secondaryText,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "₹${_fmt(total)}",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.green.shade700,
                    height: 1.1,
                  ),
                ),
                if (cropCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    "$cropCount crop${cropCount > 1 ? 's' : ''} tracked  ·  $_selectedYear",
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Year badge
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _selectedYear.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.green.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Pie Section ───────────────────────────────────────────────────────────

  Widget _buildPieSection(bool isDark, AppColors colors,
      List<ReturnsList> returns, double total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 3,
              height: 18,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "Crop Distribution",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.primaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.cardGradientStart.withOpacity(0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border.withOpacity(0.2)),
          ),
          child: returns.isEmpty
              ? _buildEmptyState(
            icon: Icons.pie_chart_outline_rounded,
            message: "No crop data for $_selectedYear",
            colors: colors,
          )
              : Row(
            children: [
              // Pie
              SizedBox(
                width: 160,
                height: 160,
                child: PieChart(
                  PieChartData(
                    sections: returns.asMap().entries.map((e) {
                      final pct = total > 0
                          ? (e.value.totalReturns / total * 100)
                          : 0.0;
                      return PieChartSectionData(
                        value: e.value.totalReturns,
                        color: _pieColor(e.key),
                        title: "${pct.toStringAsFixed(0)}%",
                        radius: 52,
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      );
                    }).toList(),
                    centerSpaceRadius: 32,
                    sectionsSpace: 2,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Legend
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: returns.asMap().entries.map((e) {
                    final pct = total > 0
                        ? (e.value.totalReturns / total * 100)
                        : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _pieColor(e.key),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.value.cropName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: colors.primaryText,
                                  ),
                                ),
                                Text(
                                  "₹${_fmt(e.value.totalReturns)}  ·  ${pct.toStringAsFixed(1)}%",
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: colors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Returns List Section ──────────────────────────────────────────────────

  Widget _buildListSection(bool isDark, AppColors colors,
      List<ReturnsList> returns) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "Returns in $_selectedYear",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
              ],
            ),
            if (returns.isNotEmpty)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${returns.length} crops",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.green.shade700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        returns.isEmpty
            ? _buildEmptyState(
          icon: Icons.grass_outlined,
          message: "No returns for $_selectedYear",
          subMessage: "Tap + to add returns",
          colors: colors,
        )
            : Column(
          children: returns
              .map((r) => _buildReturnCard(r, colors))
              .toList(),
        ),
      ],
    );
  }

  // ─── Return Card ───────────────────────────────────────────────────────────

  Widget _buildReturnCard(ReturnsList ret, AppColors colors) {
    final total = returnsByYear[_selectedYear]
        ?.fold<double>(0, (s, r) => s + r.totalReturns) ??
        0;
    final pct =
    total > 0 ? (ret.totalReturns / total * 100) : 0.0;
    final barWidth = total > 0 ? (ret.totalReturns / total) : 0.0;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          SlideFromRightRoute(
            page: ReturnDetailsScreen(crop: ret, year: _selectedYear),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.cardGradientStart.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border.withOpacity(0.22)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row: crop name + amount ─────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Crop icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.eco_outlined,
                      size: 20, color: Colors.green.shade600),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ret.cropName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "Production: ${ret.totalProduction}",
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "₹${_fmt(ret.totalReturns)}",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.green.shade700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "${pct.toStringAsFixed(1)}% of total",
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Progress bar ─────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: barWidth.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: colors.border.withOpacity(0.25),
                valueColor:
                AlwaysStoppedAnimation(Colors.green.shade500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmptyState({
    required IconData  icon,
    required String    message,
    String?            subMessage,
    required AppColors colors,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: colors.secondaryText),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: colors.secondaryText,
            ),
          ),
          if (subMessage != null) ...[
            const SizedBox(height: 4),
            Text(
              subMessage,
              style: TextStyle(
                fontSize: 12,
                color: colors.secondaryText.withOpacity(0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}