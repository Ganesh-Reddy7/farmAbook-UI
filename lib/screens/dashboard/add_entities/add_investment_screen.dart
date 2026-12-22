import 'package:flutter/material.dart';
import 'package:farmabook/models/crop.dart';
import '../../../services/investment_service.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/IndianCurrencyFormatter.dart';
import '../../../widgets/FrostedInput.dart';
import '../../../widgets/commonDateSelector.dart';

class AddInvestmentScreen extends StatefulWidget {
  final int year;
  const AddInvestmentScreen({Key? key, required this.year}) : super(key: key);

  @override
  State<AddInvestmentScreen> createState() => _AddInvestmentScreenState();
}

class _AddInvestmentScreenState extends State<AddInvestmentScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _dateCtrl = TextEditingController();

  DateTime? _selectedDate;
  cropDTO? _selectedCrop;
  List<cropDTO> _cropOptions = [];

  final List<Worker> _workers = [];
  bool _isSaving = false;

  late TabController _tabController;
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() => _currentTab = _tabController.index);
    });
    _fetchCrops();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _dateCtrl.dispose();
    _tabController.dispose();
    for (final w in _workers) {
      w.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchCrops() async {
    _cropOptions = await InvestmentService().getCrops(widget.year);
    setState(() {});
  }

  double get totalWorkerWage {
    return _workers.fold<double>(0, (sum, w) {
      final raw = w.wageController.text.replaceAll(',', '');
      return sum + (double.tryParse(raw) ?? 0);
    });
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.card,
      appBar: _buildAppBar(colors),
      body: Column(
        children: [
          _buildTabBar(colors),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _singleInvestmentTab(colors),
                _workersInvestmentTab(colors),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  APP BAR
  // ─────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(AppColors colors) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded, color: colors.text),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Add Investment",
            style: TextStyle(
              color: colors.text,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(
            "FY ${widget.year}–${widget.year + 1}",
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  CUSTOM TAB BAR
  // ─────────────────────────────────────────────

  Widget _buildTabBar(AppColors colors) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.divider.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _tabChip(colors, 0, Icons.receipt_long_rounded, "Single"),
          _tabChip(colors, 1, Icons.group_rounded, "With Workers"),
        ],
      ),
    );
  }

  Widget _tabChip(AppColors colors, int index, IconData icon, String label) {
    final selected = _currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _tabController.animateTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: selected ? Colors.white : colors.secondaryText),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : colors.secondaryText,
                  fontWeight:
                  selected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  SINGLE INVESTMENT TAB
  // ─────────────────────────────────────────────

  Widget _singleInvestmentTab(AppColors colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Date tile ──────────────────────────
          _sectionLabel("Date", colors),
          const SizedBox(height: 8),
          _dateTile(colors),

          const SizedBox(height: 20),

          // ── Crop tile ──────────────────────────
          _sectionLabel("Crop", colors),
          const SizedBox(height: 8),
          _cropTile(colors),

          const SizedBox(height: 20),

          // ── Amount ─────────────────────────────
          _sectionLabel("Amount", colors),
          const SizedBox(height: 8),
          _fieldCard(colors, children: [
            FrostedInput(
              label: "Amount (₹)",
              icon: Icons.currency_rupee,
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              compact: true,
              onChanged: _currencyFormatter(_amountCtrl),
            ),
          ]),

          const SizedBox(height: 20),

          // ── Notes ──────────────────────────────
          _sectionLabel("Notes", colors),
          const SizedBox(height: 8),
          _fieldCard(colors, children: [
            FrostedInput(
              label: "Description",
              icon: Icons.notes_rounded,
              controller: _descCtrl,
              maxLines: 3,
              compact: true,
            ),
          ]),

          const SizedBox(height: 32),
          _saveButton(colors),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  WITH WORKERS TAB
  // ─────────────────────────────────────────────

  Widget _workersInvestmentTab(AppColors colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Date tile ──────────────────────────
          _sectionLabel("Date", colors),
          const SizedBox(height: 8),
          _dateTile(colors),

          const SizedBox(height: 20),

          // ── Crop tile ──────────────────────────
          _sectionLabel("Crop", colors),
          const SizedBox(height: 8),
          _cropTile(colors),

          const SizedBox(height: 20),

          // ── Notes ──────────────────────────────
          _sectionLabel("Notes", colors),
          const SizedBox(height: 8),
          _fieldCard(colors, children: [
            FrostedInput(
              label: "Description",
              icon: Icons.notes_rounded,
              controller: _descCtrl,
              maxLines: 3,
              compact: true,
            ),
          ]),

          const SizedBox(height: 24),

          // ── Workers header ─────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel("Workers (${_workers.length})", colors),
              TextButton.icon(
                onPressed: () => setState(
                      () => _workers.add(Worker(onUpdate: () => setState(() {}))),
                ),
                icon: Icon(Icons.add_circle_outline_rounded,
                    size: 18, color: colors.accent),
                label: Text(
                  "Add Worker",
                  style: TextStyle(color: colors.accent, fontSize: 13),
                ),
                style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8)),
              ),
            ],
          ),

          const SizedBox(height: 10),

          if (_workers.isEmpty) _emptyWorkersHint(colors),

          ..._workers.asMap().entries.map(
                (e) => _workerCard(e.value, e.key + 1, colors),
          ),

          if (_workers.isNotEmpty) ...[
            const SizedBox(height: 4),
            _wageSummaryRow(colors),
          ],

          const SizedBox(height: 32),
          _saveButton(colors),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  DATE TILE  (replaces date inside fieldCard)
  // ─────────────────────────────────────────────

  Widget _dateTile(AppColors colors) {
    final hasDate = _selectedDate != null;
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasDate
                ? colors.accent.withOpacity(0.5)
                : colors.divider.withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: hasDate
                    ? colors.accent.withOpacity(0.12)
                    : colors.divider.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: hasDate ? colors.accent : colors.secondaryText,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasDate ? "Investment Date" : "Select Date",
                    style: TextStyle(
                      color: hasDate ? colors.secondaryText : colors.secondaryText,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasDate ? _dateCtrl.text : "Tap to pick a date",
                    style: TextStyle(
                      color: hasDate ? colors.text : colors.secondaryText,
                      fontSize: 15,
                      fontWeight:
                      hasDate ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: colors.secondaryText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  CROP TILE  (tappable → bottom sheet)
  // ─────────────────────────────────────────────

  Widget _cropTile(AppColors colors) {
    final hasCrop = _selectedCrop != null;
    return GestureDetector(
      onTap: () => _showCropBottomSheet(colors),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasCrop
                ? colors.accent.withOpacity(0.5)
                : colors.divider.withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: hasCrop
                    ? colors.accent.withOpacity(0.12)
                    : colors.divider.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.grass_rounded,
                size: 18,
                color: hasCrop ? colors.accent : colors.secondaryText,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Crop",
                    style: TextStyle(
                      color: colors.secondaryText,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasCrop ? _selectedCrop!.cropName : "Select a crop",
                    style: TextStyle(
                      color: hasCrop ? colors.text : colors.secondaryText,
                      fontSize: 15,
                      fontWeight:
                      hasCrop ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: colors.secondaryText,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  CROP BOTTOM SHEET
  // ─────────────────────────────────────────────

  void _showCropBottomSheet(AppColors colors) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            String _search = '';
            final filtered = _cropOptions
                .where((c) =>
                c.cropName.toLowerCase().contains(_search.toLowerCase()))
                .toList();

            return StatefulBuilder(
              builder: (ctx2, setInnerState) {
                final filteredList = _cropOptions
                    .where((c) => c.cropName
                    .toLowerCase()
                    .contains(_search.toLowerCase()))
                    .toList();

                return Container(
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24)),
                  ),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(ctx2).viewInsets.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── Handle ──────────────────
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colors.divider.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Title ───────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colors.accent.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.grass_rounded,
                                  color: colors.accent, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "Select Crop",
                              style: TextStyle(
                                color: colors.text,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pop(ctx2),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: colors.divider.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.close,
                                    color: colors.secondaryText, size: 16),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ── Search bar ──────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          onChanged: (v) => setInnerState(() => _search = v),
                          style: TextStyle(color: colors.text, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: "Search crops…",
                            hintStyle: TextStyle(
                                color: colors.secondaryText, fontSize: 14),
                            prefixIcon: Icon(Icons.search_rounded,
                                color: colors.secondaryText, size: 20),
                            filled: true,
                            fillColor: colors.divider.withOpacity(0.15),
                            contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // ── Crop list ───────────────
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight:
                          MediaQuery.of(ctx2).size.height * 0.45,
                        ),
                        child: filteredList.isEmpty
                            ? Padding(
                          padding:
                          const EdgeInsets.symmetric(vertical: 32),
                          child: Column(
                            children: [
                              Icon(Icons.grass_outlined,
                                  color: colors.secondaryText, size: 36),
                              const SizedBox(height: 8),
                              Text(
                                "No crops found",
                                style: TextStyle(
                                    color: colors.secondaryText,
                                    fontSize: 14),
                              ),
                            ],
                          ),
                        )
                            : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(
                              16, 4, 16, 20),
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) =>
                              Divider(
                                height: 1,
                                color:
                                colors.divider.withOpacity(0.3),
                              ),
                          itemBuilder: (_, i) {
                            final crop = filteredList[i];
                            final isSelected =
                                _selectedCrop?.cropId ==
                                    crop.cropId;
                            return ListTile(
                              contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 2),
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.accent.withOpacity(0.15)
                                      : colors.divider
                                      .withOpacity(0.15),
                                  borderRadius:
                                  BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.grass_rounded,
                                  size: 18,
                                  color: isSelected
                                      ? colors.accent
                                      : colors.secondaryText,
                                ),
                              ),
                              title: Text(
                                crop.cropName,
                                style: TextStyle(
                                  color: isSelected
                                      ? colors.accent
                                      : colors.text,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  fontSize: 15,
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(Icons.check_circle_rounded,
                                  color: colors.accent, size: 20)
                                  : null,
                              onTap: () {
                                setState(
                                        () => _selectedCrop = crop);
                                Navigator.pop(ctx2);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ─────────────────────────────────────────────
  //  SHARED WIDGETS
  // ─────────────────────────────────────────────

  Widget _sectionLabel(String text, AppColors colors) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: colors.secondaryText,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _fieldCard(AppColors colors, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(children: children),
      ),
    );
  }

  Widget _emptyWorkersHint(AppColors colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: colors.divider.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.group_add_rounded,
              color: colors.secondaryText, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "No workers added yet",
                  style: TextStyle(
                    color: colors.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Tap 'Add Worker' to log wages",
                  style: TextStyle(
                      color: colors.secondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _workerCard(Worker worker, int index, AppColors colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Card header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: colors.accent.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      "$index",
                      style: TextStyle(
                        color: colors.accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  worker.nameController.text.isEmpty
                      ? "Worker $index"
                      : worker.nameController.text,
                  style: TextStyle(
                    color: colors.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent.withOpacity(0.8), size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                      minWidth: 36, minHeight: 36),
                  onPressed: () => setState(() => _workers.remove(worker)),
                ),
              ],
            ),
          ),
          Divider(
              height: 1,
              thickness: 1,
              color: colors.divider.withOpacity(0.35)),
          // Fields
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                FrostedInput(
                  label: "Worker Name",
                  icon: Icons.person_outline_rounded,
                  controller: worker.nameController,
                  compact: true,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FrostedInput(
                        label: "Wage (₹)",
                        icon: Icons.currency_rupee,
                        controller: worker.wageController,
                        keyboardType: TextInputType.number,
                        compact: true,
                        onChanged: _currencyFormatter(
                          worker.wageController,
                          onDone: () => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FrostedInput(
                        label: "Role",
                        icon: Icons.badge_outlined,
                        controller: worker.roleController,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _wageSummaryRow(AppColors colors) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.accent.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.summarize_rounded, color: colors.accent, size: 18),
          const SizedBox(width: 10),
          Text("Total Wages",
              style:
              TextStyle(color: colors.secondaryText, fontSize: 13)),
          const Spacer(),
          Text(
            "₹${IndianCurrencyFormatter.format(totalWorkerWage.toString())}",
            style: TextStyle(
              color: colors.accent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _saveButton(AppColors colors) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveInvestment,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: _isSaving
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
              color: Colors.white, strokeWidth: 2.5),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.check_circle_outline_rounded, size: 18),
            SizedBox(width: 8),
            Text(
              "Save Investment",
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  LOGIC
  // ─────────────────────────────────────────────

  Future<void> _pickDate() async {
    final picked = await CommonDateSelector.show(
      context: context,
      title: "Select Investment Date",
      initialDate: _selectedDate ?? DateTime.now(),
      minDate: DateTime(2000),
      maxDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateCtrl.text =
        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  ValueChanged<String> _currencyFormatter(
      TextEditingController controller, {
        VoidCallback? onDone,
      }) {
    return (value) {
      final raw = value.replaceAll(',', '');
      if (raw.isEmpty) return;
      final number = double.tryParse(raw);
      if (number == null) return;
      final formatted = IndianCurrencyFormatter.format(raw);
      if (formatted != value) {
        controller.value = TextEditingValue(
          text: formatted,
          selection:
          TextSelection.collapsed(offset: formatted.length),
        );
        onDone?.call();
      }
    };
  }

  Future<void> _saveInvestment() async {
    if (_selectedDate == null ||
        _selectedCrop == null ||
        _descCtrl.text.isEmpty) {
      _showSnack("Please fill all required fields");
      return;
    }

    if (_workers.isEmpty && _amountCtrl.text.isEmpty) {
      _showSnack("Enter an amount or add workers");
      return;
    }

    setState(() => _isSaving = true);

    final service = InvestmentService();
    bool success;

    if (_workers.isEmpty) {
      success = await service.saveInvestment(
        amount: double.parse(_amountCtrl.text.replaceAll(',', '')),
        description: _descCtrl.text,
        date: _selectedDate!,
        cropId: _selectedCrop!.cropId,
      );
    } else {
      success = await service.saveInvestmentWithWorkers(
        description: _descCtrl.text,
        date: _selectedDate!,
        cropId: _selectedCrop!.cropId,
        workers: _workers.map((w) => w.toMap()).toList(),
      );
    }

    setState(() => _isSaving = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      _showSnack("Failed to save investment");
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  WORKER MODEL
// ─────────────────────────────────────────────

class Worker {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController wageController = TextEditingController();
  final TextEditingController roleController = TextEditingController();

  final VoidCallback onUpdate;

  Worker({required this.onUpdate});

  void dispose() {
    nameController.dispose();
    wageController.dispose();
    roleController.dispose();
  }

  Map<String, dynamic> toMap() => {
    "name": nameController.text,
    "wage": double.tryParse(
        wageController.text.replaceAll(',', '')) ??
        0,
    "role": roleController.text,
  };
}