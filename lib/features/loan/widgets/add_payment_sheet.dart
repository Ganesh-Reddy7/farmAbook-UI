import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lent_loan_dto.dart';
import '../providers/loan_providers.dart';
import 'loan_style.dart';

/// Asks for a payment on [loan] and saves it. Returns the loan as it is after
/// the payment, or null when nothing was saved.
Future<LentLoanDTO?> showAddPaymentSheet(
        BuildContext context, LentLoanDTO loan) =>
    showModalBottomSheet<LentLoanDTO>(
      context: context,
      backgroundColor: appColorsOf(context).card,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddPaymentSheet(loan: loan),
    );

class _AddPaymentSheet extends ConsumerStatefulWidget {
  const _AddPaymentSheet({required this.loan});

  final LentLoanDTO loan;

  @override
  ConsumerState<_AddPaymentSheet> createState() => _AddPaymentSheetState();
}

class _AddPaymentSheetState extends ConsumerState<_AddPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;
  String? _error;

  /// Rounded up, so that paying it leaves nothing open.
  int get _fullAmount => widget.loan.totalDue.ceil();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String? _validateAmount(String? text) {
    final amount = parseAmount(text);
    if (amount == null) return 'Enter a valid amount';
    return amount > _fullAmount
        ? 'Only ${formatMoney(_fullAmount)} is due'
        : null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final started = widget.loan.startedOn;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate:
          started != null && started.isBefore(now) ? started : DateTime(2000),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final loan = await ref
          .read(loanServiceProvider)
          .addPayment(widget.loan.id!, parseAmount(_amount.text)!, _date);
      refreshLoans(ref);
      if (mounted) Navigator.pop(context, loan);
    } catch (e) {
      // Shown in the sheet, which would cover a snack bar
      if (mounted) {
        setState(() {
          _saving = false;
          _error = apiErrorText(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 20, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add payment',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.primaryText)),
            const SizedBox(height: 4),
            Text(
                '${loanMoney(widget.loan.interestDue)} interest and '
                '${loanMoney(widget.loan.amountLeft)} principal are due. '
                'Interest is paid first.',
                style: TextStyle(fontSize: 13, color: colors.secondaryText)),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Amount (₹)',
              icon: Icons.currency_rupee,
              controller: _amount,
              decimal: true,
              validator: _validateAmount,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _amount.text = '$_fullAmount',
                child: Text('Full amount, ${formatMoney(_fullAmount)}',
                    style: TextStyle(color: colors.accent)),
              ),
            ),
            AppTapField(
              label: 'Date',
              icon: Icons.calendar_today,
              value: formatDate(_date),
              onTap: _pickDate,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.redAccent)),
              ),
            const SizedBox(height: 20),
            AppSaveButton(
                label: 'Save payment', saving: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
