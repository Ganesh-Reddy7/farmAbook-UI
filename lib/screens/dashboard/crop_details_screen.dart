import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../models/crop.dart';
import '../../models/investment.dart';
import '../../models/return_model.dart';
import '../../services/crop_service.dart';
import '../../services/return_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/barChart.dart';
import '../../widgets/frosted_button.dart';
import '../../widgets/sectionTitle.dart';

enum CropTab { investments, returns }

class CropDetailScreen extends StatefulWidget {
  final Crop crop;
  final VoidCallback? onUpdate;

  const CropDetailScreen({
    Key? key,
    required this.crop,
    this.onUpdate,
  }) : super(key: key);

  @override
  State<CropDetailScreen> createState() => _CropDetailScreenState();
}

class _CropDetailScreenState extends State<CropDetailScreen>
    with SingleTickerProviderStateMixin {
  late Crop crop;
  CropTab selectedTab = CropTab.investments;
  List<Investment> investments = [];
  List<ReturnDetailModel> returnsData = [];
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    crop = widget.crop;
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          selectedTab =
          _tabController.index == 0 ? CropTab.investments : CropTab.returns;
        });
      }
    });
    _fetchCropDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchCropDetails() async {
    try {
      final inv = await CropService()
          .getCropInvestmentByYear(date: crop.plantedDate, cropId: crop.id);
      final ret = await ReturnService().getReturnsByCropAndYear(
          cropId: crop.id, year: crop.plantedDate!.year);
      setState(() {
        investments = inv;
        returnsData = ret;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _updateCropValue(double newValue) async {
    try {
      final updated = await CropService().updateCropValue(crop.id, newValue);
      setState(() => crop = updated!);
      widget.onUpdate?.call();
    } catch (_) {}
  }

  void _updateCropArea(double newArea) async {}

  void _showUpdateDialog({required bool isArea}) {
    final controller = TextEditingController(
      text: isArea
          ? crop.area.toStringAsFixed(1)
          : crop.value?.toStringAsFixed(0),
    );
    final isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isArea ? "Update Area" : "Update Quantity",
          style: TextStyle(
              color: colors.primaryText, fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: colors.primaryText),
          decoration: InputDecoration(
            labelText: isArea ? "Area (acres)" : "Quantity (kg)",
            labelStyle: TextStyle(color: colors.secondaryText),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.accent, width: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel",
                style: TextStyle(color: colors.secondaryText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final v = double.tryParse(controller.text);
              if (v != null) {
                Navigator.pop(context);
                isArea ? _updateCropArea(v) : _updateCropValue(v);
              }
            },
            child: const Text("Update",
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  String _fmt(num v) {
    final a = v.abs();
    if (a >= 10000000) return "${(a / 10000000).toStringAsFixed(1)}Cr";
    if (a >= 100000) return "${(a / 100000).toStringAsFixed(1)}L";
    if (a >= 1000) return "${(a / 1000).toStringAsFixed(1)}K";
    return a.toStringAsFixed(0);
  }

  String _formatDate(DateTime? d) {
    if (d == null) return "—";
    return "${d.day.toString().padLeft(2, '0')} ${_monthName(d.month)} ${d.year}";
  }

  String _monthName(int m) {
    const months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];
    return months[m - 1];
  }

  Map<String, List<T>> _groupByMonth<T>(
      List<T> items, DateTime? Function(T) getDate) {
    final Map<String, List<T>> grouped = {};
    for (var item in items) {
      final date = getDate(item);
      if (date == null) continue;
      final key = "${_monthName(date.month)} ${date.year}";
      grouped.putIfAbsent(key, () => []).add(item);
    }
    return grouped;
  }

  // ─── Financials ────────────────────────────────────────────────────────────

  double get _invested => (crop.totalInvested ?? 0).toDouble();
  double get _returns  => (crop.totalReturns ?? 0).toDouble();
  double get _profit   => _returns - _invested;
  bool   get _isProfit => _profit >= 0;

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: colors.card,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        titleSpacing: 0,
        title: Text(
          crop.name,
          style: TextStyle(
            color: colors.primaryText,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Divider(
              height: 0.5,
              thickness: 0.5,
              color: colors.border.withOpacity(0.3)),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. KPI — Profit wide on top, Invested + Returns below
            _buildKpiCards(colors),
            const SizedBox(height: 20),

            // 2. Info grid (planted date, crop, area, quantity)
            _buildInfoGrid(colors),
            const SizedBox(height: 24),

            // 3. Pie chart
            SectionTitle(
                title: "Investment vs Returns",
                isDark: isDark,
                fontSize: 15),
            const SizedBox(height: 12),
            _buildPieSection(colors),
            const SizedBox(height: 24),

            // 4. Area vs Quantity bar
            SectionTitle(
                title: "Area vs Quantity",
                isDark: isDark,
                fontSize: 15),
            const SizedBox(height: 12),
            CommonBarChart(
              isDark: isDark,
              chartBg: colors.card,
              labels: ["Area", "Quantity"],
              values: [crop.area, crop.value ?? 0],
              barColor: colors.accent,
              barWidth: 28,
            ),
            const SizedBox(height: 28),

            // 5. Tab selector
            _buildTabBar(colors),
            const SizedBox(height: 16),

            // 6. Tab content
            if (selectedTab == CropTab.investments)
              _buildInvestmentList(colors: colors)
            else
              _buildReturnsList(colors: colors),
          ],
        ),
      ),
    );
  }

  // ─── KPI Cards ─────────────────────────────────────────────────────────────
  //
  //  Row 1 (full width):
  //  ┌─────────────────────────────────────────────┐
  //  │  Profit / Loss          ROI %               │
  //  └─────────────────────────────────────────────┘
  //
  //  Row 2 (half + half):
  //  ┌──────────────────────┬──────────────────────┐
  //  │     Invested         │      Returns         │
  //  └──────────────────────┴──────────────────────┘

  Widget _buildKpiCards(AppColors colors) {
    final roiPct      = _invested > 0 ? (_profit / _invested * 100) : 0.0;
    final profitColor = _isProfit ? Colors.green : Colors.redAccent;
    final profitDark  = _isProfit ? Colors.green.shade700 : Colors.red.shade700;

    return Column(
      children: [
        // ── Row 1: Profit wide card ──────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: profitColor.withOpacity(0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: profitColor.withOpacity(0.22), width: 0.8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: profitColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  _isProfit
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  size: 20,
                  color: profitColor,
                ),
              ),
              const SizedBox(width: 14),
              // Label + Value
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isProfit ? "Net Profit" : "Net Loss",
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.secondaryText,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "₹${_fmt(_profit.abs())}",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: profitDark,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              // ROI block
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${roiPct.toStringAsFixed(1)}%",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: profitDark,
                      height: 1.0,
                    ),
                  ),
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
        ),

        const SizedBox(height: 10),

        // ── Row 2: Invested + Returns side by side ───────────────────────
        Row(
          children: [
            Expanded(
              child: _kpiSmallCard(
                label: "Total Invested",
                value: "₹${_fmt(_invested)}",
                icon: Icons.account_balance_wallet_outlined,
                iconColor: Colors.orange,
                iconBg: Colors.orange.withOpacity(0.13),
                colors: colors,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _kpiSmallCard(
                label: "Total Returns",
                value: "₹${_fmt(_returns)}",
                icon: Icons.currency_rupee_outlined,
                iconColor: Colors.green,
                iconBg: Colors.green.withOpacity(0.13),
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
                    color: colors.primaryText,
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

  // ─── Info Grid ─────────────────────────────────────────────────────────────
  //
  //  ┌──────────────┬──────────────┐
  //  │  Planted     │   Status     │
  //  ├──────────────┼──────────────┤
  //  │  Area   ✏   │  Quantity ✏ │
  //  └──────────────┴──────────────┘

  Widget _buildInfoGrid(AppColors colors) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _infoTile(
                icon: Icons.calendar_today_outlined,
                label: "Planted Date",
                value: _formatDate(crop.plantedDate),
                valueColor: colors.primaryText,
                colors: colors,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _infoTile(
                icon: Icons.eco_outlined,
                label: "Crop",
                value: crop.name,
                valueColor: colors.accent,
                colors: colors,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _infoTile(
                icon: Icons.square_foot_outlined,
                label: "Area (acres)",
                value: crop.area.toStringAsFixed(1),
                valueColor: colors.primaryText,
                colors: colors,
                onTap: () => _showUpdateDialog(isArea: true),
                isEditable: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _infoTile(
                icon: Icons.inventory_2_outlined,
                label: "Quantity (kg)",
                value: crop.value?.toStringAsFixed(0) ?? "0",
                valueColor: colors.primaryText,
                colors: colors,
                onTap: () => _showUpdateDialog(isArea: false),
                isEditable: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoTile({
    required IconData  icon,
    required String    label,
    required String    value,
    required Color     valueColor,
    required AppColors colors,
    VoidCallback?      onTap,
    bool               isEditable = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.cardGradientStart.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border.withOpacity(0.22)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: colors.secondaryText),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.secondaryText,
                    ),
                  ),
                ),
                if (isEditable)
                  Icon(Icons.edit_outlined,
                      size: 12, color: colors.accent.withOpacity(0.7)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Pie Chart Section ─────────────────────────────────────────────────────

  Widget _buildPieSection(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Pie
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 180,
              child: _buildPieChart(colors: colors),
            ),
          ),
          const SizedBox(width: 16),
          // Legend + summary
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendItem(
                  color: Colors.redAccent,
                  label: "Invested",
                  value: "₹${_fmt(_invested)}",
                  colors: colors,
                ),
                const SizedBox(height: 12),
                _legendItem(
                  color: Colors.green,
                  label: "Returns",
                  value: "₹${_fmt(_returns)}",
                  colors: colors,
                ),
                const SizedBox(height: 16),
                Container(
                  height: 0.5,
                  color: colors.border.withOpacity(0.3),
                ),
                const SizedBox(height: 12),
                _legendItem(
                  color: _isProfit ? Colors.green : Colors.redAccent,
                  label: _isProfit ? "Profit" : "Loss",
                  value: "₹${_fmt(_profit.abs())}",
                  colors: colors,
                  isBold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem({
    required Color     color,
    required String    label,
    required String    value,
    required AppColors colors,
    bool               isBold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3,
          height: 28,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: colors.secondaryText)),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: isBold ? 15 : 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPieChart({required AppColors colors}) {
    if (_invested + _returns == 0) {
      return Center(
        child: Text("No data",
            style: TextStyle(color: colors.secondaryText)),
      );
    }
    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: _invested,
            color: Colors.redAccent,
            title: "",
            radius: 52,
          ),
          PieChartSectionData(
            value: _returns,
            color: Colors.green,
            title: "",
            radius: 52,
          ),
        ],
        centerSpaceRadius: 38,
        sectionsSpace: 3,
      ),
    );
  }

  // ─── Tab Bar ───────────────────────────────────────────────────────────────

  Widget _buildTabBar(AppColors colors) {
    return Container(
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _tabButton(
            label: "Investments",
            icon: Icons.account_balance_wallet_outlined,
            isActive: selectedTab == CropTab.investments,
            activeColor: Colors.redAccent,
            colors: colors,
            onTap: () {
              setState(() => selectedTab = CropTab.investments);
              _tabController.animateTo(0);
            },
          ),
          const SizedBox(width: 6),
          _tabButton(
            label: "Returns",
            icon: Icons.trending_up_rounded,
            isActive: selectedTab == CropTab.returns,
            activeColor: Colors.green,
            colors: colors,
            onTap: () {
              setState(() => selectedTab = CropTab.returns);
              _tabController.animateTo(1);
            },
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String    label,
    required IconData  icon,
    required bool      isActive,
    required Color     activeColor,
    required AppColors colors,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isActive ? activeColor.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: isActive
                ? Border.all(color: activeColor.withOpacity(0.3), width: 0.8)
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? activeColor : colors.secondaryText,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive ? activeColor : colors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Investment List ───────────────────────────────────────────────────────

  Widget _buildInvestmentList({required AppColors colors}) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (investments.isEmpty) {
      return _buildEmptyState(
        icon: Icons.account_balance_wallet_outlined,
        message: "No investments recorded yet",
        colors: colors,
      );
    }

    final grouped = _groupByMonth<Investment>(investments, (inv) => inv.date);
    final children = <Widget>[];

    grouped.forEach((month, items) {
      final monthTotal = items.fold<double>(
          0, (sum, inv) => sum + (inv.amount ?? 0));

      children.add(_monthHeader(
        month: month,
        total: "₹${_fmt(monthTotal)}",
        totalColor: Colors.redAccent,
        colors: colors,
      ));

      for (final inv in items) {
        children.add(_buildInvestmentCard(inv, colors));
      }
      children.add(const SizedBox(height: 8));
    });

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }

  Widget _buildInvestmentCard(Investment inv, AppColors colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.account_balance_wallet_outlined,
                size: 18, color: Colors.redAccent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inv.description ?? "No description",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDate(inv.date),
                  style: TextStyle(
                      fontSize: 11, color: colors.secondaryText),
                ),
              ],
            ),
          ),
          Text(
            "₹${_fmt(inv.amount ?? 0)}",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Returns List ──────────────────────────────────────────────────────────

  Widget _buildReturnsList({required AppColors colors}) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (returnsData.isEmpty) {
      return _buildEmptyState(
        icon: Icons.trending_up_rounded,
        message: "No returns recorded yet",
        colors: colors,
      );
    }

    final grouped =
    _groupByMonth<ReturnDetailModel>(returnsData, (r) => r.date);
    final children = <Widget>[];

    grouped.forEach((month, items) {
      final monthTotal = items.fold<double>(
          0, (sum, r) => sum + (r.amount ?? 0));

      children.add(_monthHeader(
        month: month,
        total: "₹${_fmt(monthTotal)}",
        totalColor: Colors.green,
        colors: colors,
      ));

      for (final ret in items) {
        children.add(_buildReturnCard(ret, colors));
      }
      children.add(const SizedBox(height: 8));
    });

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }

  Widget _buildReturnCard(ReturnDetailModel ret, AppColors colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.trending_up_rounded,
                size: 18, color: Colors.green.shade600),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ret.description ?? "No description",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      _formatDate(ret.date),
                      style: TextStyle(
                          fontSize: 11, color: colors.secondaryText),
                    ),
                    if (ret.quantity != null) ...[
                      Text("  ·  ",
                          style:
                          TextStyle(color: colors.secondaryText)),
                      Icon(Icons.scale_outlined,
                          size: 11, color: colors.secondaryText),
                      const SizedBox(width: 2),
                      Text(
                        "${ret.quantity} kg",
                        style: TextStyle(
                            fontSize: 11, color: colors.secondaryText),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Text(
            "₹${_fmt(ret.amount ?? 0)}",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.green.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Shared Widgets ────────────────────────────────────────────────────────

  Widget _monthHeader({
    required String    month,
    required String    total,
    required Color     totalColor,
    required AppColors colors,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            month,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.secondaryText,
              letterSpacing: 0.3,
            ),
          ),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: totalColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              total,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: totalColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData  icon,
    required String    message,
    required AppColors colors,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: colors.secondaryText),
          const SizedBox(height: 12),
          Text(message,
              style: TextStyle(
                  fontSize: 14, color: colors.secondaryText)),
        ],
      ),
    );
  }
}