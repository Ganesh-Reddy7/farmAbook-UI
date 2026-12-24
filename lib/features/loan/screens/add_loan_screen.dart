import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/loan_providers.dart';

/// Records money the user lent ([isGiven]) or borrowed. Closes with true once
/// it is saved.
class AddLoanScreen extends ConsumerStatefulWidget {
  const AddLoanScreen({super.key, required this.isGiven});

  final bool isGiven;

  @override
  ConsumerState<AddLoanScreen> createState() => _AddLoanScreenState();
}

class _AddLoanScreenState extends ConsumerState<AddLoanScreen> {
  static const _maxYears = 50;

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _rate = TextEditingController();
  final _years = TextEditingController();
  final _description = TextEditingController();
  DateTime _startDate = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;

  @override
  void dispose() {
    for (final field in [_name, _amount, _rate, _years, _description]) {
      field.dispose();
    }
    super.dispose();
  }

  String? _validateRate(String? text) {
    final rate = parseAmount(text, min: 0);
    return rate == null || rate > 100 ? context.texts.enterRate : null;
  }

  String? _validateYears(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final years = int.tryParse(text.trim());
    return years == null || years < 1 || years > _maxYears
        ? context.texts.enterYears('$_maxYears')
        : null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(loanServiceProvider).addLoan(
            source: _name.text.trim(),
            amount: parseAmount(_amount.text)!,
            interest: parseAmount(_rate.text, min: 0)!,
            startDate: _startDate,
            maturityYears: int.tryParse(_years.text.trim()),
            description: _description.text.trim(),
            isGiven: widget.isGiven,
          );
      refreshLoans(ref);
      if (mounted) Navigator.pop(context, true);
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
        title: Text(widget.isGiven ? context.texts.addLent : context.texts.addOwed,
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
                AppTextField(
                  label: widget.isGiven ? context.texts.lentTo : context.texts.borrowedFrom,
                  icon: Icons.person_outline,
                  controller: _name,
                  validator: (text) => text == null || text.trim().isEmpty
                      ? context.texts.enterTheName
                      : null,
                ),
                gap,
                AppTextField(
                  label: context.texts.amountLabel,
                  icon: Icons.currency_rupee,
                  controller: _amount,
                  decimal: true,
                  validator: (text) =>
                      parseAmount(text) == null ? context.texts.enterValidAmount : null,
                ),
                gap,
                AppTextField(
                  label: context.texts.interestPerMonth,
                  icon: Icons.percent,
                  controller: _rate,
                  decimal: true,
                  validator: _validateRate,
                ),
                gap,
                AppTapField(
                  label: context.texts.startDate,
                  icon: Icons.calendar_today,
                  value: formatDate(_startDate),
                  onTap: _pickDate,
                ),
                gap,
                AppTextField(
                  label: context.texts.maturityYearsOptional,
                  icon: Icons.event_repeat,
                  controller: _years,
                  decimal: true,
                  validator: _validateYears,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                  child: Text(
                      context.texts.maturityYearsHint,
                      style:
                          TextStyle(fontSize: 12, color: colors.secondaryText)),
                ),
                gap,
                AppTextField(
                  label: context.texts.descriptionOptional,
                  icon: Icons.notes,
                  controller: _description,
                ),
                const SizedBox(height: 24),
                AppSaveButton(
                    label: context.texts.saveLoan, saving: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
