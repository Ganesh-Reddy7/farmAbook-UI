import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/land/providers/parcel_providers.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/crop_cycle.dart';
import '../providers/crop_cycle_providers.dart';
import '../providers/investment_providers.dart';
import '../widgets/year_button.dart';
import 'add_crop_cycle_screen.dart';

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

  late int _year = widget.year;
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

  /// Rupees and paise, or null when [text] is not a usable amount.
  double? _money(String text) {
    final value = double.tryParse(text.trim());
    if (value == null || value < 0.01 || value >= 100000000) return null;
    return double.parse(value.toStringAsFixed(2));
  }

  double get _totalWages => _workers.fold(
      0, (sum, worker) => sum + (_money(worker.wage.text) ?? 0));

  String? _validateMoney(String? text) =>
      _money(text ?? '') == null ? 'Enter a valid amount' : null;

  String? _validateName(String? text) =>
      text == null || text.trim().isEmpty ? 'Enter the name' : null;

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

  Future<void> _addCrop() async {
    final cycle = await Navigator.of(context).push<CropCycle>(
        SlideFromRightRoute(page: AddCropCycleScreen(year: _year)));
    if (cycle == null || !mounted) return;
    setState(() {
      _year = cycle.year;
      _cycleId = cycle.id;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cycleId = _cycleId;
    if (cycleId == null) {
      showMessage(context, 'Please select the crop');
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
                wage: _money(worker.wage.text)!,
              ),
          ],
        );
      } else {
        await service.addExpense(
          cycleId: cycleId,
          amount: _money(_amount.text)!,
          description: description,
          date: _date,
          paid: _paid,
        );
      }
      refreshInvestments(ref);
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
        title: Text('Add investment',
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
                AppDropdown<int>(
                  // A new key shows the year of a crop added from this screen
                  key: ValueKey('year $_year'),
                  label: 'Crop year',
                  icon: Icons.date_range,
                  items: cropYears(),
                  itemLabel: financialYearLabel,
                  value: _year,
                  onChanged: (year) => setState(() {
                    _year = year ?? _year;
                    _cycleId = null;
                  }),
                ),
                gap,
                _cropField(),
                gap,
                AppTextField(
                  label: 'What was it for?',
                  icon: Icons.notes,
                  controller: _description,
                  validator: (text) => text == null || text.trim().isEmpty
                      ? 'Enter what it was for'
                      : null,
                ),
                gap,
                AppTapField(
                  label: 'Date',
                  icon: Icons.calendar_today,
                  value: formatDate(_date),
                  onTap: _pickDate,
                ),
                gap,
                if (_forWorkers) ..._workerFields() else ..._expenseFields(),
                const SizedBox(height: 24),
                AppSaveButton(
                    label: 'Save investment',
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
      segments: const [
        ButtonSegment(value: false, label: Text('Expense')),
        ButtonSegment(value: true, label: Text('Workers')),
      ],
      selected: {_forWorkers},
      onSelectionChanged: (choice) =>
          setState(() => _forWorkers = choice.single),
    );
  }

  Widget _cropField() {
    final colors = appColorsOf(context);
    return ref.watch(cropCyclesProvider(_year)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => TextButton(
            onPressed: () => ref.invalidate(cropCyclesProvider(_year)),
            child: Text('${apiErrorText(error)} · Tap to retry',
                style: const TextStyle(color: Colors.redAccent)),
          ),
          data: (cycles) {
            if (cycles.isEmpty) {
              return Row(children: [
                Expanded(
                  child: Text(
                      'No crops recorded for ${financialYearLabel(_year)}.',
                      style: TextStyle(color: colors.secondaryText)),
                ),
                TextButton(
                  onPressed: _addCrop,
                  child: Text('Add crop', style: TextStyle(color: colors.accent)),
                ),
              ]);
            }
            // The land tells apart the same crop grown in two places
            final lands = {
              for (final parcel
                  in ref.watch(parcelsProvider).valueOrNull ?? const [])
                parcel.id: parcel.title,
            };
            final selected =
                cycles.where((cycle) => cycle.id == _cycleId).firstOrNull;
            return AppDropdown<CropCycle>(
              key: ValueKey('crop $_year ${selected?.id}'),
              label: 'Crop',
              icon: Icons.grass,
              items: cycles,
              itemLabel: (cycle) => [
                cycle.cropName,
                cycle.season.label,
                if (lands[cycle.parcelId] != null) lands[cycle.parcelId]!,
              ].join(' · '),
              value: selected,
              onChanged: (cycle) => setState(() => _cycleId = cycle?.id),
            );
          },
        );
  }

  List<Widget> _expenseFields() => [
        AppTextField(
          label: 'Amount (₹)',
          icon: Icons.currency_rupee,
          controller: _amount,
          decimal: true,
          validator: _validateMoney,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: Colors.green,
          title: Text('Already paid',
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
                  child: Text('Worker ${index + 1}',
                      style: TextStyle(
                          fontSize: 13, color: colors.secondaryText)),
                ),
                if (_workers.length > 1)
                  IconButton(
                    tooltip: 'Remove worker ${index + 1}',
                    icon: Icon(Icons.close,
                        size: 18, color: colors.secondaryText),
                    onPressed: () => _removeWorker(worker),
                  ),
              ]),
              const SizedBox(height: 8),
              AppTextField(
                label: 'Name',
                icon: Icons.person_outline,
                controller: worker.name,
                validator: _validateName,
              ),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: AppTextField(
                    label: 'Wage (₹)',
                    icon: Icons.currency_rupee,
                    controller: worker.wage,
                    decimal: true,
                    validator: _validateMoney,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Work',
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
                'Total wages ${formatMoney(_totalWages)}',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
          ),
        ),
        TextButton.icon(
          onPressed: () => setState(() => _workers.add(_WorkerFields())),
          icon: Icon(Icons.add, color: colors.accent),
          label: Text('Add worker', style: TextStyle(color: colors.accent)),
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
