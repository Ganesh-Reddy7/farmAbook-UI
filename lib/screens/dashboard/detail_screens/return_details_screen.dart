import 'package:flutter/material.dart';
import '../../../models/return_model.dart';
import '../../../services/return_service.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/IndianCurrencyFormatter.dart';
import '../widgets/shimmerBox.dart';

class ReturnDetailsScreen extends StatefulWidget {
  final ReturnsList crop;
  final int year;

  const ReturnDetailsScreen({
    Key? key,
    required this.crop,
    required this.year,
  }) : super(key: key);

  @override
  State<ReturnDetailsScreen> createState() => _ReturnDetailsScreenState();
}

class _ReturnDetailsScreenState extends State<ReturnDetailsScreen> {
  List<ReturnDetailModel> _returns = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReturns();
  }

  Future<void> _fetchReturns() async {
    try {
      final fetched = await ReturnService().getReturnsByCropAndYear(
        cropId: widget.crop.cropId,
        year: widget.year,
      );
      setState(() => _returns = fetched);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to fetch returns")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  String _monthName(int m) {
    const months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];
    return months[m - 1];
  }

  String _formatDate(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')} ${_monthName(d.month)} ${d.year}";

  Map<String, List<ReturnDetailModel>> _groupByMonth(
      List<ReturnDetailModel> list) {
    final Map<String, List<ReturnDetailModel>> grouped = {};
    for (final r in list) {
      final key = "${_monthName(r.date.month)} ${r.date.year}";
      grouped.putIfAbsent(key, () => []).add(r);
    }
    return grouped;
  }

  double _monthTotal(List<ReturnDetailModel> list) =>
      list.fold(0, (s, e) => s + e.amount);

  double _monthQty(List<ReturnDetailModel> list) =>
      list.fold(0, (s, e) => s + e.quantity);

  double get _grandTotal =>
      _returns.fold(0, (s, e) => s + e.amount);

  double get _grandQty =>
      _returns.fold(0, (s, e) => s + e.quantity);

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.card,
      appBar: _buildAppBar(colors),
      body: Column(
        children: [
          // ── Summary KPI ─────────────────────────────────────────────
          _buildKpiCards(colors),

          // ── List ────────────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? _buildShimmer(context)
                : _returns.isEmpty
                ? _buildEmpty(colors)
                : _buildList(colors),
          ),
        ],
      ),
    );
  }

  // ─── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(AppColors colors) {
    return AppBar(
      backgroundColor: colors.card,
      elevation: 0,
      iconTheme: IconThemeData(color: colors.primaryText),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.crop.cropName,
            style: TextStyle(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          Text(
            "Returns · ${widget.year}",
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Divider(
            height: 0.5,
            thickness: 0.5,
            color: colors.border.withOpacity(0.3)),
      ),
    );
  }

  // ─── KPI Cards ─────────────────────────────────────────────────────────────
  //
  //  Row 1 (full width):
  //  ┌──────────────────────────────────────────────┐
  //  │  💰 Total Returns   ₹X.XL        2024        │
  //  └──────────────────────────────────────────────┘
  //
  //  Row 2 (half + half):
  //  ┌─────────────────────┬────────────────────────┐
  //  │  📦 Total Quantity  │  📋 Transactions        │
  //  │  1,240 units        │  18 entries             │
  //  └─────────────────────┴────────────────────────┘

  Widget _buildKpiCards(AppColors colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          // Row 1 — Total returns wide
          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: Colors.green.withOpacity(0.22), width: 0.8),
            ),
            child: Row(
              children: [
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
                        "₹${IndianCurrencyFormatter.format(_grandTotal.toString())}",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.green.shade700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${widget.crop.cropName}  ·  ${widget.year}",
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${widget.year}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.green.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Row 2 — Quantity + entries
          Row(
            children: [
              Expanded(
                child: _kpiSmallCard(
                  label: "Total Quantity",
                  value: _isLoading
                      ? "—"
                      : "${_grandQty.toStringAsFixed(1)} units",
                  icon: Icons.inventory_2_outlined,
                  iconColor: colors.accent,
                  iconBg: colors.accent.withOpacity(0.12),
                  valueColor: colors.primaryText,
                  colors: colors,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _kpiSmallCard(
                  label: "Transactions",
                  value: _isLoading ? "—" : "${_returns.length} entries",
                  icon: Icons.receipt_long_outlined,
                  iconColor: Colors.orange.shade700,
                  iconBg: Colors.orange.withOpacity(0.12),
                  valueColor: colors.primaryText,
                  colors: colors,
                ),
              ),
            ],
          ),
        ],
      ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.secondaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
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

  // ─── List ──────────────────────────────────────────────────────────────────

  Widget _buildList(AppColors colors) {
    final grouped = _groupByMonth(_returns);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: grouped.entries.map((entry) {
        final monthTotal = _monthTotal(entry.value);
        final monthQty   = _monthQty(entry.value);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Month header ──────────────────────────────────────
            _buildMonthHeader(
              month: entry.key,
              total: monthTotal,
              qty: monthQty,
              count: entry.value.length,
              colors: colors,
            ),
            const SizedBox(height: 8),

            // ── Return rows ───────────────────────────────────────
            ...entry.value.map((r) => _buildReturnRow(r, colors)),

            // ── Month footer ──────────────────────────────────────
            _buildMonthFooter(monthTotal, monthQty, colors),
            const SizedBox(height: 16),
          ],
        );
      }).toList(),
    );
  }

  // ─── Month Header ──────────────────────────────────────────────────────────

  Widget _buildMonthHeader({
    required String    month,
    required double    total,
    required double    qty,
    required int       count,
    required AppColors colors,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              month,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.primaryText,
              ),
            ),
          ],
        ),
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            "₹${IndianCurrencyFormatter.format(total.toString())}  ·  $count entries",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.green.shade700,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Return Row ────────────────────────────────────────────────────────────

  Widget _buildReturnRow(ReturnDetailModel ret, AppColors colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardGradientStart.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: date · quantity · amount
          Row(
            children: [
              // Date
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 13, color: colors.secondaryText),
                    const SizedBox(width: 5),
                    Text(
                      _formatDate(ret.date),
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              // Quantity badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.scale_outlined,
                        size: 11, color: colors.accent),
                    const SizedBox(width: 3),
                    Text(
                      "${ret.quantity} units",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Amount
              Text(
                "₹${IndianCurrencyFormatter.format(ret.amount.toString())}",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),

          // Description
          if (ret.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.notes_rounded,
                    size: 13, color: colors.secondaryText),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    ret.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ─── Month Footer ──────────────────────────────────────────────────────────

  Widget _buildMonthFooter(
      double total, double qty, AppColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: Colors.green.withOpacity(0.18), width: 0.5),
      ),
      child: Row(
        children: [
          // Quantity summary
          Expanded(
            child: Row(
              children: [
                Icon(Icons.inventory_2_outlined,
                    size: 14, color: colors.secondaryText),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Quantity",
                        style: TextStyle(
                            fontSize: 10, color: colors.secondaryText)),
                    Text(
                      qty.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.primaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 0.5,
            height: 28,
            color: colors.border.withOpacity(0.3),
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          // Amount summary
          Row(
            children: [
              Icon(Icons.currency_rupee_outlined,
                  size: 14, color: Colors.green.shade600),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Total Returns",
                      style: TextStyle(
                          fontSize: 10, color: colors.secondaryText)),
                  Text(
                    "₹${IndianCurrencyFormatter.format(total.toString())}",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Empty ─────────────────────────────────────────────────────────────────

  Widget _buildEmpty(AppColors colors) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 48, color: colors.secondaryText),
          const SizedBox(height: 14),
          Text(
            "No return records for ${widget.year}",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: colors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Shimmer ───────────────────────────────────────────────────────────────

  Widget _buildShimmer(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: List.generate(
        3,
            (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            shimmerBox(
              context: context,
              height: 18,
              width: 140,
              margin: const EdgeInsets.symmetric(vertical: 12),
            ),
            shimmerBox(context: context, height: 72,
                margin: const EdgeInsets.only(bottom: 8)),
            shimmerBox(context: context, height: 72,
                margin: const EdgeInsets.only(bottom: 8)),
            shimmerBox(context: context, height: 48,
                margin: const EdgeInsets.only(top: 4, bottom: 20)),
          ],
        ),
      ),
    );
  }
}