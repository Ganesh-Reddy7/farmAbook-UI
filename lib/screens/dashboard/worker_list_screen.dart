import 'package:flutter/material.dart';
import '../../../models/investment.dart';
import '../../services/worker_service.dart';
import '../../theme/app_colors.dart';

class WorkerListScreen extends StatefulWidget {
  final Investment investment;
  final VoidCallback? onPaymentUpdated;

  const WorkerListScreen({
    Key? key,
    required this.investment,
    this.onPaymentUpdated,
  }) : super(key: key);

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  final WorkerService _service = WorkerService();

  List<Worker> fullList    = [];
  List<Worker> visibleList = [];

  String search = "";
  String filter = "ALL";

  int  currentIndex  = 0;
  final int itemsPerPage = 20;
  bool loadingMore   = false;
  bool showShimmer   = true;

  final ScrollController _scrollCtrl = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  // ─── Init / Dispose ────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    fullList = List.from(widget.investment.workers ?? []);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => showShimmer = false);
    });
    _resetPagination();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ─── Pagination ────────────────────────────────────────────────────────────

  void _resetPagination() {
    currentIndex = itemsPerPage;
    visibleList  = fullList.take(currentIndex).toList();
    setState(() {});
  }

  void _loadMore() async {
    if (loadingMore || currentIndex >= fullList.length) return;
    loadingMore = true;
    await Future.delayed(const Duration(milliseconds: 150));
    final next  = (currentIndex + itemsPerPage).clamp(0, fullList.length);
    visibleList = fullList.take(next).toList();
    currentIndex = next;
    loadingMore  = false;
    setState(() {});
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >
        _scrollCtrl.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  // ─── Filter / Search ───────────────────────────────────────────────────────

  void _applyFilters() {
    List<Worker> list = List.from(widget.investment.workers ?? []);
    if (search.isNotEmpty) {
      list = list
          .where((w) => w.name.toLowerCase().contains(search.toLowerCase()))
          .toList();
    }
    if (filter == "PAID")   list = list.where((w) => w.paymentDone).toList();
    if (filter == "UNPAID") list = list.where((w) => !w.paymentDone).toList();
    fullList = list;
    _resetPagination();
  }

  // ─── Payment Toggle ────────────────────────────────────────────────────────

  Future<void> _togglePayment(Worker worker) async {
    final newStatus = !worker.paymentDone;
    try {
      final updated = await _service.updateWorkerPayment(worker.id, newStatus);
      if (updated != null) {
        final idx = widget.investment.workers!
            .indexWhere((w) => w.id == worker.id);
        widget.investment.workers![idx] = updated;
        _applyFilters();
        widget.onPaymentUpdated?.call();
        if (!mounted) return;
        _showToast(
          newStatus
              ? "Payment marked for ${worker.name}"
              : "Marked unpaid: ${worker.name}",
          success: newStatus,
        );
      }
    } catch (_) {
      if (mounted) _showToast("Failed to update ${worker.name}", success: false);
    }
  }

  void _showToast(String msg, {required bool success}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(
            success ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
            size: 16,
            color: success ? Colors.green : Colors.redAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(msg,
                style: const TextStyle(fontSize: 13)),
          ),
        ]),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ─── Computed stats ────────────────────────────────────────────────────────

  String _fmt(num v) {
    final a = v.abs();
    if (a >= 100000) return "${(a / 100000).toStringAsFixed(1)}L";
    if (a >= 1000)   return "${(a / 1000).toStringAsFixed(1)}K";
    return a.toStringAsFixed(0);
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness != Brightness.dark;
    final colors  = AppColors.fromTheme(isDark);
    final workers = widget.investment.workers ?? [];

    final totalWage   = workers.fold<double>(0, (s, w) => s + w.wage);
    final paidCount   = workers.where((w) => w.paymentDone).length;
    final unpaidCount = workers.length - paidCount;
    final paidWage    = workers
        .where((w) => w.paymentDone)
        .fold<double>(0, (s, w) => s + w.wage);
    final pendingWage = totalWage - paidWage;

    return Scaffold(
      backgroundColor: colors.card,
      appBar: _buildAppBar(colors),
      body: Column(
        children: [
          // ── KPI strip ──────────────────────────────────────────────
          _buildKpiStrip(
            workers.length, paidCount, unpaidCount,
            totalWage, paidWage, pendingWage,
            colors,
          ),

          // ── Search + filter ────────────────────────────────────────
          _buildSearchBar(colors),
          _buildFilterRow(colors),

          // ── List ───────────────────────────────────────────────────
          Expanded(
            child: showShimmer
                ? _buildShimmer(colors)
                : visibleList.isEmpty
                ? _buildEmpty(colors)
                : ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: visibleList.length +
                  (currentIndex < fullList.length ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == visibleList.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                return _buildWorkerCard(visibleList[i], colors);
              },
            ),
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
            "Workers",
            style: TextStyle(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          Text(
            widget.investment.description,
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

  // ─── KPI Strip ─────────────────────────────────────────────────────────────
  //
  //  ┌──────────────────────────────────────────────────┐
  //  │  Total ₹X  ·  Workers: N  ·  Paid: N  Unpaid: N │
  //  └──────────────────────────────────────────────────┘
  //  ┌────────────────────┬─────────────────────────────┐
  //  │  ✅ Paid  ₹X       │  ⏳ Pending  ₹X             │
  //  └────────────────────┴─────────────────────────────┘

  Widget _buildKpiStrip(
      int total, int paid, int unpaid,
      double totalWage, double paidWage, double pendingWage,
      AppColors colors,
      ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          // Row 1: total wage wide card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: colors.accent.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: colors.accent.withOpacity(0.22), width: 0.8),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.accent.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(Icons.people_outline_rounded,
                      size: 20, color: colors.accent),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Total Wages",
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "₹${_fmt(totalWage)}",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: colors.primaryText,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                // Worker count badges
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _countBadge("$total Workers",
                        colors.accent.withOpacity(0.12), colors.accent),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        _countBadge("$paid Paid",
                            Colors.green.withOpacity(0.12),
                            Colors.green.shade700),
                        const SizedBox(width: 5),
                        _countBadge("$unpaid Unpaid",
                            Colors.red.withOpacity(0.1),
                            Colors.red.shade700),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Row 2: Paid + Pending
          Row(
            children: [
              Expanded(
                child: _kpiSmallCard(
                  label: "Paid Amount",
                  value: "₹${_fmt(paidWage)}",
                  sub: "$paid workers",
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: Colors.green.shade600,
                  iconBg: Colors.green.withOpacity(0.12),
                  valueColor: Colors.green.shade700,
                  colors: colors,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _kpiSmallCard(
                  label: "Pending Amount",
                  value: "₹${_fmt(pendingWage)}",
                  sub: "$unpaid workers",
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
      ),
    );
  }

  Widget _countBadge(String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _kpiSmallCard({
    required String    label,
    required String    value,
    required String    sub,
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
                Text(label,
                    style: TextStyle(
                        fontSize: 10, color: colors.secondaryText)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                    height: 1.1,
                  ),
                ),
                Text(sub,
                    style: TextStyle(
                        fontSize: 10,
                        color: colors.secondaryText.withOpacity(0.7))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Search Bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar(AppColors colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (val) {
          search = val;
          _applyFilters();
        },
        style: TextStyle(color: colors.primaryText, fontSize: 14),
        cursorColor: colors.accent,
        decoration: InputDecoration(
          hintText: "Search by name…",
          hintStyle: TextStyle(color: colors.secondaryText, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded,
              color: colors.secondaryText, size: 20),
          suffixIcon: search.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.close_rounded,
                color: colors.secondaryText, size: 18),
            onPressed: () {
              _searchCtrl.clear();
              search = "";
              _applyFilters();
            },
          )
              : null,
          filled: true,
          fillColor: colors.cardGradientStart.withOpacity(0.07),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.border.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.border.withOpacity(0.25)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.accent.withOpacity(0.6)),
          ),
        ),
      ),
    );
  }

  // ─── Filter Row ────────────────────────────────────────────────────────────

  Widget _buildFilterRow(AppColors colors) {
    final workers = widget.investment.workers ?? [];
    final allCount    = workers.length;
    final paidCount   = workers.where((w) => w.paymentDone).length;
    final unpaidCount = workers.length - paidCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          _filterChip("ALL", "$allCount", colors),
          const SizedBox(width: 8),
          _filterChip("PAID", "$paidCount", colors,
              activeColor: Colors.green),
          const SizedBox(width: 8),
          _filterChip("UNPAID", "$unpaidCount", colors,
              activeColor: Colors.red.shade600),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String count, AppColors colors,
      {Color? activeColor}) {
    final isActive = filter == label;
    final accent   = activeColor ?? colors.accent;

    return GestureDetector(
      onTap: () {
        setState(() => filter = label);
        _applyFilters();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? accent.withOpacity(0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? accent.withOpacity(0.4)
                : colors.border.withOpacity(0.3),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? accent : colors.secondaryText,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isActive
                    ? accent.withOpacity(0.2)
                    : colors.border.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isActive ? accent : colors.secondaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Worker Card ───────────────────────────────────────────────────────────

  Widget _buildWorkerCard(Worker w, AppColors colors) {
    final isPaid      = w.paymentDone;
    final statusColor = isPaid ? Colors.green.shade600 : Colors.orange.shade700;
    final statusBg    = isPaid
        ? Colors.green.withOpacity(0.1)
        : Colors.orange.withOpacity(0.1);

    return Dismissible(
      key: ValueKey(w.id),
      background: _swipeBg(
          Colors.green.shade600, Icons.check_rounded, "Mark Paid",
          isLeft: true),
      secondaryBackground: _swipeBg(
          Colors.red.shade600, Icons.close_rounded, "Mark Unpaid",
          isLeft: false),
      confirmDismiss: (_) async {
        await _togglePayment(w);
        return false;
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.cardGradientStart.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border.withOpacity(0.22)),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  w.name.isNotEmpty ? w.name[0].toUpperCase() : "?",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Name + role
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.name,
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
                    w.role,
                    style: TextStyle(
                        fontSize: 12, color: colors.secondaryText),
                  ),
                ],
              ),
            ),

            // Wage + status + toggle
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "₹${_fmt(w.wage)}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _togglePayment(w),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: statusColor.withOpacity(0.3), width: 0.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPaid
                              ? Icons.check_circle_outline_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 13,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isPaid ? "Paid" : "Unpaid",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Swipe Background ──────────────────────────────────────────────────────

  Widget _swipeBg(Color color, IconData icon, String label,
      {required bool isLeft}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
      padding: EdgeInsets.only(left: isLeft ? 20 : 0, right: isLeft ? 0 : 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isLeft) ...[
            Text(label,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(width: 6),
          ],
          Icon(icon, color: color, size: 20),
          if (isLeft) ...[
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ],
      ),
    );
  }

  // ─── Shimmer ───────────────────────────────────────────────────────────────

  Widget _buildShimmer(AppColors colors) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: 7,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 72,
        decoration: BoxDecoration(
          color: colors.border.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  // ─── Empty ─────────────────────────────────────────────────────────────────

  Widget _buildEmpty(AppColors colors) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline_rounded,
              size: 48, color: colors.secondaryText),
          const SizedBox(height: 14),
          Text(
            search.isNotEmpty
                ? "No workers match \"$search\""
                : "No workers found",
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: colors.secondaryText),
          ),
          if (filter != "ALL") ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () {
                setState(() => filter = "ALL");
                _applyFilters();
              },
              child: Text(
                "Clear filter",
                style: TextStyle(
                  fontSize: 13,
                  color: colors.accent,
                  decoration: TextDecoration.underline,
                  decorationColor: colors.accent,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}