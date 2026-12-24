import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:farmabook/features/tractor/data/tractor_service.dart';
import 'package:farmabook/theme/app_colors.dart';

class AddClientPage extends ConsumerStatefulWidget {
  const AddClientPage({Key? key}) : super(key: key);

  @override
  ConsumerState<AddClientPage> createState() => _AddClientPageState();
}

class _AddClientPageState extends ConsumerState<AddClientPage> {
  final _formKey = GlobalKey<FormState>();
  TractorService get tractorService => ref.read(tractorServiceProvider);

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveClient() async {
    if (_formKey.currentState!.validate()) {
      final payload = {
        "name": _nameController.text.trim(),
        "phone": _phoneController.text.trim(),
        "address": _addressController.text.trim(),
        "notes": _descriptionController.text.trim(),
      };
      setState(() => _saving = true);
      try {
        await tractorService.addClient(payload);

        if (!mounted) return;

        refreshTractor(ref);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.texts.clientAdded),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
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
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.texts.addClient,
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
              _fieldLabel(context.texts.personName, colors.text),
              _buildTextField(
                controller: _nameController,
                hint: context.texts.enterClientName,
                validator: (val) =>
                val == null || val.isEmpty ? context.texts.needName : null,
                colors: colors,
              ),
              const SizedBox(height: 20),

              _fieldLabel(context.texts.phoneNumber, colors.text),
              _buildTextField(
                controller: _phoneController,
                hint: context.texts.enterPhoneNumber,
                keyboardType: TextInputType.phone,
                validator: (val) {
                  if (val == null || val.isEmpty) return context.texts.enterPhoneNumber;
                  if (val.length < 10) return context.texts.invalidPhone;
                  return null;
                },
                colors: colors,
              ),
              const SizedBox(height: 20),

              _fieldLabel(context.texts.addressOptional, colors.text),
              _buildTextField(
                controller: _addressController,
                hint: context.texts.enterAddress,
                validator: (_) => null,
                colors: colors,
              ),
              const SizedBox(height: 20),

              _fieldLabel(context.texts.descriptionOptionalTitle, colors.text),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: _inputDecoration(context.texts.writeNotes, colors),
                style: TextStyle(color: colors.text),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width:double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _saveClient,
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: Text(
                    context.texts.saveClient,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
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
    );
  }

  // -------------------- Helpers --------------------

  Widget _fieldLabel(String text, Color color) {
    return Padding(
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
