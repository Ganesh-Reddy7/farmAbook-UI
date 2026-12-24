import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:farmabook/theme/app_colors.dart';
import 'package:farmabook/widgets/common_bottom_sheet.dart';
import '../models/tractor_labels.dart';

class AddTractorPage extends ConsumerStatefulWidget {
  const AddTractorPage({Key? key}) : super(key: key);

  @override
  ConsumerState<AddTractorPage> createState() => _AddTractorPageState();
}
class _AddTractorPageState extends ConsumerState<AddTractorPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _purchaseCostController = TextEditingController();
  final TextEditingController _purchaseDateController = TextEditingController();

  String _status = "Active";
  DateTime? _purchaseDate;

  final List<String> _statuses = ["Active", "Inactive", "Maintenance"];
  bool _isLoading = false;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.green.shade700,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.green.shade700),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _purchaseDate = picked;
        _purchaseDateController.text = DateFormat('dd MMM yyyy').format(picked);
      });
    }
  }

  Future<void> _saveTractor() async {
    if (!_formKey.currentState!.validate()) return;

    final tractorService = ref.read(tractorServiceProvider);

    final body = {
      "serialNumber": _serialController.text.trim(),
      "model": _modelController.text.trim(),
      "capacityHp": _capacityController.text.trim(),
      "purchaseDate": _purchaseDate?.toIso8601String(),
      "purchaseCost": _purchaseCostController.text.trim(),
      "status": _status,
    };

    setState(() => _isLoading = true);

    try {
      await tractorService.addTractor(body);
      setState(() => _isLoading = false);

      if (!mounted) return;

      refreshTractor(ref);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.texts.tractorAdded),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
        if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorText(e)),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.texts.addTractorTitle,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: colors.text,
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel(context.texts.serialNumber, colors.text),
                  _buildTextField(
                    controller: _serialController,
                    hint: context.texts.enterSerial,
                    validator: (val) => val == null || val.isEmpty
                        ? context.texts.needSerial
                        : null,
                    colors: colors,
                  ),
                  const SizedBox(height: 20),

                  _fieldLabel(context.texts.model, colors.text),
                  _buildTextField(
                    controller: _modelController,
                    hint: context.texts.enterModel,
                    validator: (val) =>
                    val == null || val.isEmpty ? context.texts.needModel : null,
                    colors: colors,
                  ),
                  const SizedBox(height: 20),

                  _fieldLabel(context.texts.capacityHp, colors.text),
                  _buildTextField(
                    controller: _capacityController,
                    hint: context.texts.enterHp,
                    keyboardType: TextInputType.number,
                    validator: (val) => val == null || val.isEmpty
                        ? context.texts.needHp
                        : null,
                    colors: colors,
                  ),
                  const SizedBox(height: 20),

                  _fieldLabel(context.texts.purchaseDate, colors.text),
                  TextFormField(
                    controller: _purchaseDateController,
                    readOnly: true,
                    onTap: () => _pickDate(context),
                    decoration: _inputDecoration(context.texts.selectDate, colors).copyWith(
                      suffixIcon:
                      Icon(Icons.calendar_today, color: Colors.green.shade600),
                    ),
                    style: TextStyle(color: colors.text),
                    validator: (value) =>
                    value == null || value.isEmpty ? context.texts.needDate : null,
                  ),
                  const SizedBox(height: 20),

                  _fieldLabel(context.texts.purchaseCost, colors.text),
                  _buildTextField(
                    controller: _purchaseCostController,
                    hint: context.texts.enterPurchaseCost,
                    keyboardType: TextInputType.number,
                    validator: (val) => val == null || val.isEmpty
                        ? context.texts.needCost
                        : null,
                    colors: colors,
                  ),
                  const SizedBox(height: 20),

                  _fieldLabel(context.texts.status, colors.text),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: GestureDetector(
                      onTap: () async {
                        final selected = await CommonBottomSheet.showSelector(
                          context: context,
                          options: _statuses,
                          label: tractorStatusLabel,
                          selectedValue: _status,
                          background: colors.card,
                          textColor: colors.text,
                        );

                        if (selected != null) {
                          setState(() => _status = selected);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tractorStatusLabel(_status), style: TextStyle(fontSize: 16, color: colors.text)),
                            Icon(Icons.keyboard_arrow_down, color: Colors.green.shade600),
                          ],
                        ),
                      ),
                    ),
                  ),
                    const SizedBox(height: 30),

                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _saveTractor,
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: Text(
                        context.texts.saveTractor,
                        style: TextStyle(
                            fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.green),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        color: color.withOpacity(0.85),
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
    ),
  );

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