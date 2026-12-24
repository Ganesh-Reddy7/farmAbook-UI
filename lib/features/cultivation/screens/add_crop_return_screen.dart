import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/crop_return_providers.dart';
import '../providers/report_providers.dart';
import '../widgets/crop_cycle_field.dart';

/// Records what a crop earned. Closes with the date it was saved for.
class AddCropReturnScreen extends ConsumerStatefulWidget {
  const AddCropReturnScreen({super.key, required this.year});

  /// The year whose crops are offered first.
  final int year;

  @override
  ConsumerState<AddCropReturnScreen> createState() =>
      _AddCropReturnScreenState();
}

class _AddCropReturnScreenState extends ConsumerState<AddCropReturnScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _quantity = TextEditingController();
  final _description = TextEditingController();

  String? _cycleId;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _quantity.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5, DateTime.april),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cycleId = _cycleId;
    if (cycleId == null) {
      showMessage(context, context.texts.pleaseSelectCrop);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(cropReturnServiceProvider).add(
            cycleId: cycleId,
            date: _date,
            amount: parseAmount(_amount.text, min: 0)!,
            quantity: parseAmount(_quantity.text, min: 0),
            description: _description.text.trim(),
          );
      refreshMoney(ref);
      if (mounted) Navigator.pop(context, _date);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text(context.texts.addReturn,
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CropCycleField(
                  initialYear: widget.year,
                  onChanged: (cycle) => _cycleId = cycle?.id,
                ),
                gap,
                AppTextField(
                  label: context.texts.amountReceived,
                  icon: Icons.currency_rupee,
                  controller: _amount,
                  decimal: true,
                  // Zero is allowed: a harvest can be kept instead of sold
                  validator: (text) => parseAmount(text, min: 0) == null
                      ? context.texts.enterValidAmount
                      : null,
                ),
                gap,
                AppTextField(
                  label: context.texts.quantityOptional,
                  icon: Icons.scale_outlined,
                  controller: _quantity,
                  decimal: true,
                  validator: (text) => text == null ||
                          text.trim().isEmpty ||
                          parseAmount(text, min: 0) != null
                      ? null
                      : context.texts.enterValidQuantity,
                ),
                gap,
                AppTapField(
                  label: context.texts.date,
                  icon: Icons.calendar_today,
                  value: formatDate(_date),
                  onTap: _pickDate,
                ),
                gap,
                AppTextField(
                  label: context.texts.noteOptional,
                  icon: Icons.notes,
                  controller: _description,
                ),
                const SizedBox(height: 24),
                AppSaveButton(
                    label: context.texts.saveReturn, saving: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
