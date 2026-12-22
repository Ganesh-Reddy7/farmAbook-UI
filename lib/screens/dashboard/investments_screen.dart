import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../models/investment.dart';
import '../../services/investment_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/slide_route.dart';
import '../../widgets/barChart.dart';
import '../../widgets/commonLineChart.dart';
import '../../widgets/common_bottom_sheet_selector.dart';
import '../../widgets/sectionTitle.dart';
import 'add_entities/add_investment_screen.dart' hide Worker;
import 'worker_list_screen.dart';

class InvestmentsScreen extends StatefulWidget {
  final VoidCallback? onDataChanged;
  const InvestmentsScreen({this.onDataChanged, Key? key}) : super(key: key);

  @override
  _InvestmentsScreenState createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int _selectedYear = DateTime.now().year;
  bool _isLineChart = false;

  Map<int, List<Investment>> investmentsByYear = {};
  Map<int, double> yearlyInvestments = {};
  List<double> chartInvestments = [];
  List<String> chartYears = [];

  @override
  void initState() {
    super.initState();
    _fetchYearlySummary();
    _fetchInvestmentsForYear(_selectedYear, true);
  }

  Future<void> _fetchYearlySummary() async {
    final fetched = await InvestmentService().getYearlySummaryForFarmer(
      startYear: DateTime.now().year - 4,
      endYear: DateTime.now().year,
    );
    setState(() {
      chartYears        = fetched.map<String>((y) => y.year.toString()).toList();
      chartInvestments  = fetched.map<double>((y) => y.totalAmount.toDouble()).toList();
      yearlyInvestments = {for (var e in fetched) e.year: e.totalAmount};
    });
  }

  Future<void> _fetchInvestmentsForYear(int year, bool includeWorkers) async {
    final fetched = await InvestmentService().getInvestmentsByFinancialYear(
      year: year,
      includeWorkers: includeWorkers,
    );
    setState(() => investmentsByYear[year] = fetched);
  }

  Future<void> _refresh() async {
    await _fetchInvestmentsForYear(_selectedYear, true);
    widget.onDataChanged?.call();
  }

  String _fmt(num v) {
    final a = v.abs();
    if (a >= 10000000) return "${(a / 10000000).toStringAsFixed(1)}Cr";
    if (a >= 100000)   return "${(a / 100000).toStringAsFixed(1)}L";
    if (a >= 1000)     return "${(a / 1000).toStringAsFixed(1)}K";
    return a.toStringAsFixed(0);
  }

  String _formatDate(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')} ${_monthName(d.month)} ${d.year}";

  String _monthName(int m) {
    const months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];
    return months[m - 1];
  }

  static const _pieColors = [
    Color(0xFFFF9800), Color(0xFF2196F3), Color(0xFF4CAF50),
    Color(0xFF9C27B0), Color(0xFFE91E63), Color(0xFF00BCD4),
    Color(0xFFFF5722), Color(0xFF8BC34A), Color(0xFF3F51B5),
    Color(0xFF009688),
  ];

  Color _pieColor(int i) => _pieColors[i % _pieColors.length];

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark       = Theme.of(context).brightness != Brightness.dark;
    final colors       = AppColors.fromTheme(isDark);
    final investments  = investmentsByYear[_selectedYear] ?? [];
    final total        = investments.fold<double>(0, (s, i) => s + i.amount);
    final pending      = investments.fold<double>(0, (s, i) => s + (i.remainingAmount ?? 0));
    final paid         = total - pending;
    final years        = List.generate(5, (i) => DateTime.now().year - i)
        .reversed.toList();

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
              RepaintBoundary(child: _buildChart(isDark, colors)),
              const SizedBox(height: 20),

              // 2. Year selector
              _buildYearRow(colors, years),
              const SizedBox(height: 12),

              // 3. KPI cards  — Total + Pending + Paid
              _buildKpiCards(total, pending, paid, colors),
              const SizedBox(height: 24),

              // 4. Pie
              _buildPieSection(isDark, colors, investments, total),
              const SizedBox(height: 24),

              // 5. List
              _buildListSection(isDark, colors, investments, total),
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
      title: SectionTitle(title: "Investments", isDark: isDark, fontSize: 18),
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
      heroTag: "add-investment",
      onPressed: () async {
        final result = await Navigator.of(context).push(
          SlideFromRightRoute(
            page: AddInvestmentScreen(year: _selectedYear),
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
        values: chartInvestments,
        legend1: "Total Investment",
        lineColor1: Colors.orange,
      )
          : CommonBarChart(
        key: const ValueKey('bar'),
        isDark: isDark,
        chartBg: colors.card,
        labels: chartYears,
        values: chartInvestments,
        legend1: "Total Investment",
        barColor: Colors.orange,
        barWidth: 18,
      ),
    );
  }

  // ─── Year Row ──────────────────────────────────────────────────────────────

  Widget _buildYearRow(AppColors colors, List<int> years) {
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
              _fetchInvestmentsForYear(sel, true);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
  //  Row 1 (full width):
  //  ┌──────────────────────────────────────────────┐
  //  │  💼 Total Investment   ₹2.4L     2024        │
  //  └──────────────────────────────────────────────┘
  //
  //  Row 2 (half + half):
  //  ┌──────────────────────┬───────────────────────┐
  //  │  ✅ Paid             │  ⏳ Pending           │
  //  │  ₹1.8L               │  ₹60K                 │
  //  └──────────────────────┴───────────────────────┘

  Widget _buildKpiCards(
      double total, double pending, double paid, AppColors colors) {
    return Column(
      children: [
        // ── Row 1: Total wide card ───────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: Colors.orange.withOpacity(0.22), width: 0.8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 22,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Investment",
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
                        color: Colors.orange.shade800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "${investmentsByYear[_selectedYear]?.length ?? 0} entries  ·  $_selectedYear",
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _selectedYear.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // ── Row 2: Paid + Pending ────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _kpiSmallCard(
                label: "Amount Paid",
                value: "₹${_fmt(paid)}",
                icon: Icons.check_circle_outline_rounded,
                iconColor: Colors.green,
                iconBg: Colors.green.withOpacity(0.12),
                valueColor: Colors.green.shade700,
                colors: colors,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _kpiSmallCard(
                label: "Pending Amount",
                value: "₹${_fmt(pending)}",
                icon: Icons.pending_actions_outlined,
                iconColor: Colors.orange.shade700,
                iconBg: Colors.orange.withOpacity(0.12),
                valueColor: Colors.orange.shade800,
                colors: colors,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kpiSmallCard({
    required String    label,
    required String    value,
    required IconData  icon,
    required Color     iconColor,
    required Color     iconBg,
    required Color     valueColor,
    required AppColors colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.secondaryText,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Pie Section ───────────────────────────────────────────────────────────

  Widget _buildPieSection(bool isDark, AppColors colors,
      List<Investment> investments, double total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "Expense Breakdown",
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
          child: investments.isEmpty
              ? _buildEmptyState(
            icon: Icons.pie_chart_outline_rounded,
            message: "No expense data for $_selectedYear",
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
                    sections: investments.asMap().entries.map((e) {
                      final pct = total > 0
                          ? (e.value.amount / total * 100)
                          : 0.0;
                      return PieChartSectionData(
                        value: e.value.amount,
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
                  children: investments.asMap().entries.map((e) {
                    final pct = total > 0
                        ? (e.value.amount / total * 100)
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
                                  e.value.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: colors.primaryText,
                                  ),
                                ),
                                Text(
                                  "₹${_fmt(e.value.amount)}  ·  ${pct.toStringAsFixed(1)}%",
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

  // ─── List Section ──────────────────────────────────────────────────────────

  Widget _buildListSection(bool isDark, AppColors colors,
      List<Investment> investments, double total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "Investments in $_selectedYear",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
              ],
            ),
            if (investments.isNotEmpty)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${investments.length} entries",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        investments.isEmpty
            ? _buildEmptyState(
          icon: Icons.account_balance_wallet_outlined,
          message: "No investments for $_selectedYear",
          subMessage: "Tap + to add an investment",
          colors: colors,
        )
            : Column(
          children: investments
              .map((inv) => _buildInvestmentCard(inv, total, colors))
              .toList(),
        ),
      ],
    );
  }

  // ─── Investment Card ───────────────────────────────────────────────────────

  Widget _buildInvestmentCard(
      Investment inv, double total, AppColors colors) {
    final hasWorkers  = inv.workers != null && inv.workers!.isNotEmpty;
    final isPaid      = (inv.remainingAmount ?? 0) == 0;
    final remaining   = inv.remainingAmount ?? 0;
    final barWidth    = total > 0 ? (inv.amount / total) : 0.0;

    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          if (hasWorkers) {
            Navigator.of(context).push(
              SlideFromRightRoute(
                page: WorkerListScreen(investment: inv),
              ),
            );
          }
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
              // ── Top row ──────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.work_outline_rounded,
                        size: 20, color: Colors.orange.shade700),
                  ),
                  const SizedBox(width: 12),

                  // Description + date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inv.description,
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
                          _formatDate(inv.date),
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Amount + workers badge
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "₹${_fmt(inv.amount)}",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.orange.shade800,
                        ),
                      ),
                      if (hasWorkers) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: colors.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.people_outline_rounded,
                                  size: 12, color: colors.accent),
                              const SizedBox(width: 3),
                              Text(
                                "${inv.workers!.length}",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: colors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                  valueColor: AlwaysStoppedAnimation(Colors.orange.shade400),
                ),
              ),

              const SizedBox(height: 8),

              // ── Status row ───────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Payment status
                  Row(
                    children: [
                      Icon(
                        isPaid
                            ? Icons.check_circle_outline_rounded
                            : Icons.pending_actions_outlined,
                        size: 13,
                        color: isPaid
                            ? Colors.green.shade600
                            : Colors.orange.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isPaid
                            ? "Fully Paid"
                            : "Pending: ₹${_fmt(remaining)}",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isPaid
                              ? Colors.green.shade600
                              : Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                  // Share of total
                  Text(
                    "${(barWidth * 100).toStringAsFixed(1)}% of total",
                    style: TextStyle(
                      fontSize: 10,
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ),
            ],
          ),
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