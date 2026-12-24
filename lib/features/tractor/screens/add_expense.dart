import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/features/tractor/widgets/bottom_sheet_selector.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:farmabook/features/tractor/models/tractor.dart';
import 'package:farmabook/features/tractor/data/tractor_service.dart';
import 'package:farmabook/theme/app_colors.dart';
import '../models/tractor_labels.dart';

class AddExpensePage extends ConsumerStatefulWidget {
  const AddExpensePage({Key? key}) : super(key: key);

  @override
  ConsumerState<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends ConsumerState<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  TractorService get tractorService => ref.read(tractorServiceProvider);

  List<Tractor> tractorNames = [];
  Tractor? _selectedTractor;

  DateTime? _selectedDate;
  String? _selectedExpenseType;

  // Controllers
  final TextEditingController _litresController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final List<String> _expenseTypes = ["Fuel", "Repair", "Maintenance", "Other"];

  @override
  void dispose() {
    _litresController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _selectedExpenseType = _expenseTypes.first;
    _loadTractors();
  }

  Future<void> _loadTractors() async {
    try {
      final tractors = await tractorService.getTractorList();
      if (!mounted) return;

      setState(() {
        tractorNames = tractors;

        if (tractorNames.isNotEmpty) {
          _selectedTractor = tractorNames.first;
        }
      });
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  bool _saving = false;

  void _saveExpense() async {
    if (_saving) return;
    if (_selectedTractor == null) {
      showMessage(context, context.texts.needActiveTractor);
      return;
    }
    if (_formKey.currentState!.validate()) {
      final tractorId = _selectedTractor?.id;
      final date = _selectedDate?.toIso8601String();
      final type = _selectedExpenseType;
      final litres = type == "Fuel" ? double.tryParse(_litresController.text) : 0;
      final amount = double.parse(_amountController.text);
      final notes = _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim();

      final payload = {
        "id": 0,
        "tractorId": tractorId,
        "expenseDate": date,
        "type": type,
        "litres": litres,
        "cost": amount,
        "notes": notes,
      };

      setState(() => _saving = true);
      try {
        await tractorService.addTractorExpense(payload);
        if (!mounted) return;
        refreshTractor(ref);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.texts.expenseAdded),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        Navigator.pop(context, payload);
      } catch (e) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErrorText(e)),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: colors.card,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.texts.addExpenseTitle,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: colors.text,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------------- Tractor ----------------
              _fieldLabel(context.texts.tabTractor, colors.text),
              GestureDetector(
                onTap: () async {
                  final selected = await showBottomSheetSelector<Tractor>(
                    context: context,
                    title: context.texts.selectTractorTitle,
                    items: tractorNames,
                    displayText: (t) => t.displayName,
                    selected: _selectedTractor,
                    color: colors.card
                  );

                  if (selected != null) {
                    setState(() => _selectedTractor = selected);
                  }
                },
                child: _dropdownLikeField(
                  isHint: _selectedTractor == null,
                  value: _selectedTractor?.displayName ?? context.texts.selectTractor,
                  colors: colors,
                ),
              ),

              const SizedBox(height: 20),

              // ---------------- Date ----------------
              _fieldLabel(context.texts.date, colors.text),
              TextFormField(
                readOnly: true,
                onTap: () => _pickDate(context),
                controller: TextEditingController(
                  text: _selectedDate == null
                      ? ""
                      : DateFormat('dd MMM yyyy').format(_selectedDate!),
                ),
                decoration: _inputDecoration(context.texts.selectDate, colors).copyWith(
                  suffixIcon:
                  Icon(Icons.calendar_today, color: Colors.green.shade600),
                ),
                style: TextStyle(color: colors.text),
                validator: (_) =>
                _selectedDate == null ? context.texts.needDate : null,
              ),

              const SizedBox(height: 20),

              // ---------------- Expense Type ----------------
              _fieldLabel(context.texts.expenseType, colors.text),
              GestureDetector(
                onTap: () async {
                  final selected = await showBottomSheetSelector<String>(
                    context: context,
                    title: context.texts.selectExpenseType,
                    items: _expenseTypes,
                    displayText: expenseTypeLabel,
                    selected: _selectedExpenseType,
                      color: colors.card
                  );

                  if (selected != null) {
                    setState(() => _selectedExpenseType = selected);
                  }
                },
                child: _dropdownLikeField(
                  isHint: _selectedExpenseType == null,
                  value: _selectedExpenseType == null
                      ? context.texts.selectType
                      : expenseTypeLabel(_selectedExpenseType!),
                  colors: colors,
                ),
              ),

              // ---------------- Fuel Litres ----------------
              if (_selectedExpenseType == "Fuel") ...[
                const SizedBox(height: 20),
                _fieldLabel(context.texts.litres, colors.text),
                _buildTextField(
                  controller: _litresController,
                  hint: context.texts.enterLitres,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (val) {
                    if (_selectedExpenseType == "Fuel") {
                      if (val == null || val.isEmpty) {
                        return context.texts.needLitres;
                      }
                      if (parseAmount(val) == null) {
                        return context.texts.validNumber;
                      }
                    }
                    return null;
                  },
                  colors: colors,
                ),
              ],

              const SizedBox(height: 20),

              // ---------------- Amount ----------------
              _fieldLabel(context.texts.amountLabel, colors.text),
              _buildTextField(
                controller: _amountController,
                hint: context.texts.enterExpenseAmount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.isEmpty) return context.texts.needAmount;
                  if (parseAmount(val) == null) return context.texts.validNumber;
                  return null;
                },
                colors: colors,
              ),
              const SizedBox(height: 20),
              _fieldLabel(context.texts.descriptionOptionalTitle, colors.text),
              _buildTextField(
                controller: _descriptionController,
                hint: context.texts.enterShortDescription,
                colors: colors,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _saveExpense,
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: Text(
                    context.texts.saveExpense,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdownLikeField({
    required String value,
    required bool isHint,
    required AppColors colors,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                color: colors.text.withOpacity(
                    isHint ? 0.5 : 1),
              ),
            ),
          ),
          Icon(Icons.keyboard_arrow_down, color: Colors.green.shade700),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          color: color.withOpacity(0.9),
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required AppColors colors,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      decoration: _inputDecoration(hint, colors),
      style: TextStyle(color: colors.text),
    );
  }

  InputDecoration _inputDecoration(String hint, AppColors colors) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: colors.text.withOpacity(0.5)),
      filled: true,
      fillColor: colors.card,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.green.shade600, width: 1.2),
      ),
    );
  }
}
