import 'package:flutter/material.dart';
import '../../../services/return_service.dart';
import '../../../services/investment_service.dart';
import '../../../models/crop.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/IndianCurrencyFormatter.dart';
import '../../../widgets/FrostedInput.dart';
import '../../../widgets/commonDateSelector.dart';

class AddReturnScreen extends StatefulWidget {
  final int year;
  const AddReturnScreen({Key? key, required this.year}) : super(key: key);

  @override
  State<AddReturnScreen> createState() => _AddReturnScreenState();
}

class _AddReturnScreenState extends State<AddReturnScreen> {
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _quantityCtrl = TextEditingController();
  final TextEditingController _dateCtrl = TextEditingController();

  cropDTO? _selectedCrop;
  List<cropDTO> _cropOptions = [];

  DateTime? _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchCrops();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _quantityCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchCrops() async {
    _cropOptions = await InvestmentService().getCrops(widget.year);
    setState(() {});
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Date ───────────────────────────
            _sectionLabel("Date", colors),
            const SizedBox(height: 8),
            _dateTile(colors),

            const SizedBox(height: 20),

            // ── Crop ───────────────────────────
            _sectionLabel("Crop", colors),
            const SizedBox(height: 8),
            _cropTile(colors),

            const SizedBox(height: 20),

            // ── Sale Details ───────────────────
            _sectionLabel("Sale Details", colors),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _inputTile(
                  colors: colors,
                  label: "Quantity",
                  hint: "e.g. 50",
                  icon: Icons.scale_rounded,
                  controller: _quantityCtrl,
                  keyboardType: TextInputType.number,
                )),
                const SizedBox(width: 12),
                Expanded(child: _inputTile(
                  colors: colors,
                  label: "Amount (₹)",
                  hint: "e.g. 10,000",
                  icon: Icons.currency_rupee,
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: _currencyFormatter(_amountCtrl),
                )),
              ],
            ),

            const SizedBox(height: 20),

            // ── Notes ──────────────────────────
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
            "Add Return",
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
  //  DATE TILE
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
                    "Return Date",
                    style: TextStyle(
                      color: colors.secondaryText,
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
  //  CROP TILE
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
        String _search = '';
        return StatefulBuilder(
          builder: (ctx2, setInnerState) {
            final filteredList = _cropOptions
                .where((c) =>
                c.cropName.toLowerCase().contains(_search.toLowerCase()))
                .toList();

            return Container(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx2).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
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

                  // Title row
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

                  // Search bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      onChanged: (v) =>
                          setInnerState(() => _search = v),
                      style:
                      TextStyle(color: colors.text, fontSize: 14),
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

                  // Crop list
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
                      padding:
                      const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: filteredList.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: colors.divider.withOpacity(0.3),
                      ),
                      itemBuilder: (_, i) {
                        final crop = filteredList[i];
                        final isSelected =
                            _selectedCrop?.cropId == crop.cropId;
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
                                  : colors.divider.withOpacity(0.15),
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
                            setState(() => _selectedCrop = crop);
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

  Widget _dividerLine(AppColors colors) {
    return Divider(
      height: 1,
      thickness: 1,
      color: colors.divider.withOpacity(0.35),
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _inputTile({
    required AppColors colors,
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.divider.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: colors.secondaryText),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: colors.secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: TextStyle(
              color: colors.text,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: colors.secondaryText.withOpacity(0.5),
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
              isDense: true,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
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
        onPressed: _isSaving ? null : _saveReturn,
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
              "Save Return",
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
      title: "Select Return Date",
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
      TextEditingController controller) {
    return (value) {
      final raw = value.replaceAll(',', '');
      if (raw.isEmpty) return;
      final num = double.tryParse(raw);
      if (num == null) return;
      final formatted = IndianCurrencyFormatter.format(raw);
      if (formatted != value) {
        controller.value = TextEditingValue(
          text: formatted,
          selection:
          TextSelection.collapsed(offset: formatted.length),
        );
      }
    };
  }

  Future<void> _saveReturn() async {
    if (_selectedDate == null ||
        _selectedCrop == null ||
        _descCtrl.text.isEmpty ||
        _amountCtrl.text.isEmpty ||
        _quantityCtrl.text.isEmpty) {
      _showSnack("Please fill all fields");
      return;
    }

    setState(() => _isSaving = true);

    final success = await ReturnService().saveReturn(
      amount: double.parse(_amountCtrl.text.replaceAll(',', '')),
      quantity: double.parse(_quantityCtrl.text),
      description: _descCtrl.text,
      date: _selectedDate!,
      cropId: _selectedCrop!.cropId,
    );

    setState(() => _isSaving = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      _showSnack("Failed to save return");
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