import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/investment_providers.dart';
import '../providers/report_providers.dart';
import '../widgets/crop_cycle_field.dart';

/// Text fields for one worker.
class _WorkerFields {
  final name = TextEditingController();
  final role = TextEditingController();
  final wage = TextEditingController();

  void dispose() {
    name.dispose();
    role.dispose();
    wage.dispose();
  }
}

/// Records an expense or workers' wages. Closes with the date it was saved for.
class AddInvestmentScreen extends ConsumerStatefulWidget {
  const AddInvestmentScreen({super.key, required this.year});

  /// The year whose crops are offered first.
  final int year;

  @override
  ConsumerState<AddInvestmentScreen> createState() =>
      _AddInvestmentScreenState();
}

class _AddInvestmentScreenState extends ConsumerState<AddInvestmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _amount = TextEditingController();
  final _workers = [_WorkerFields()];

  String? _cycleId;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _forWorkers = false;
  bool _paid = false;
  bool _saving = false;

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    for (final worker in _workers) {
      worker.dispose();
    }
    super.dispose();
  }

  double get _totalWages => _workers.fold(
      0, (sum, worker) => sum + (parseAmount(worker.wage.text) ?? 0));

  String? _validateMoney(String? text) =>
      parseAmount(text) == null ? context.texts.enterValidAmount : null;

  String? _validateName(String? text) =>
      text == null || text.trim().isEmpty ? context.texts.enterTheName : null;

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
    final service = ref.read(investmentServiceProvider);
    final description = _description.text.trim();
    try {
      if (_forWorkers) {
        await service.addWages(
          cycleId: cycleId,
          description: description,
          date: _date,
          workers: [
            for (final worker in _workers)
              (
                name: worker.name.text.trim(),
                role: worker.role.text.trim(),
                wage: parseAmount(worker.wage.text)!,
              ),
          ],
        );
      } else {
        await service.addExpense(
          cycleId: cycleId,
          amount: parseAmount(_amount.text)!,
          description: description,
          date: _date,
          paid: _paid,
        );
      }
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
        title: Text(context.texts.addInvestment,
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
                _typeSelector(),
                gap,
                CropCycleField(
                  initialYear: widget.year,
                  onChanged: (cycle) => _cycleId = cycle?.id,
                ),
                gap,
                AppTextField(
                  label: context.texts.whatFor,
                  icon: Icons.notes,
                  controller: _description,
                  validator: (text) => text == null || text.trim().isEmpty
                      ? context.texts.enterWhatFor
                      : null,
                ),
                gap,
                AppTapField(
                  label: context.texts.date,
                  icon: Icons.calendar_today,
                  value: formatDate(_date),
                  onTap: _pickDate,
                ),
                gap,
                if (_forWorkers) ..._workerFields() else ..._expenseFields(),
                const SizedBox(height: 24),
                AppSaveButton(
                    label: context.texts.saveInvestment,
                    saving: _saving,
                    onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _typeSelector() {
    final colors = appColorsOf(context);
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        foregroundColor: colors.primaryText,
        selectedBackgroundColor: colors.accent,
        selectedForegroundColor: Colors.black87,
        side: BorderSide(color: colors.border),
      ),
      segments: [
        ButtonSegment(value: false, label: Text(context.texts.expense)),
        ButtonSegment(value: true, label: Text(context.texts.workers)),
      ],
      selected: {_forWorkers},
      onSelectionChanged: (choice) =>
          setState(() => _forWorkers = choice.single),
    );
  }

  List<Widget> _expenseFields() => [
        AppTextField(
          label: context.texts.amountLabel,
          icon: Icons.currency_rupee,
          controller: _amount,
          decimal: true,
          validator: _validateMoney,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: Colors.green,
          title: Text(context.texts.alreadyPaid,
              style: TextStyle(
                  fontSize: 15, color: appColorsOf(context).primaryText)),
          value: _paid,
          onChanged: (paid) => setState(() => _paid = paid),
        ),
      ];

  List<Widget> _workerFields() {
    final colors = appColorsOf(context);
    return [
      for (final (index, worker) in _workers.indexed)
        Padding(
          key: ObjectKey(worker),
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              Row(children: [
                Expanded(
                  child: Text(context.texts.workerNumber(index + 1),
                      style: TextStyle(
                          fontSize: 13, color: colors.secondaryText)),
                ),
                if (_workers.length > 1)
                  IconButton(
                    tooltip: context.texts.removeWorker(index + 1),
                    icon: Icon(Icons.close,
                        size: 18, color: colors.secondaryText),
                    onPressed: () => _removeWorker(worker),
                  ),
              ]),
              const SizedBox(height: 8),
              AppTextField(
                label: context.texts.name,
                icon: Icons.person_outline,
                controller: worker.name,
                validator: _validateName,
              ),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: AppTextField(
                    label: context.texts.wage,
                    icon: Icons.currency_rupee,
                    controller: worker.wage,
                    decimal: true,
                    validator: _validateMoney,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: context.texts.work,
                    icon: Icons.work_outline,
                    controller: worker.role,
                  ),
                ),
              ]),
            ],
          ),
        ),
      Row(children: [
        Expanded(
          child: ListenableBuilder(
            listenable:
                Listenable.merge([for (final worker in _workers) worker.wage]),
            builder: (context, _) => Text(
                context.texts.totalWages(formatMoney(_totalWages)),
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
          ),
        ),
        TextButton.icon(
          onPressed: () => setState(() => _workers.add(_WorkerFields())),
          icon: Icon(Icons.add, color: colors.accent),
          label: Text(context.texts.addWorker, style: TextStyle(color: colors.accent)),
        ),
      ]),
    ];
  }

  void _removeWorker(_WorkerFields worker) {
    setState(() => _workers.remove(worker));
    // Its text fields are still on screen until the next frame
    WidgetsBinding.instance.addPostFrameCallback((_) => worker.dispose());
  }
}
