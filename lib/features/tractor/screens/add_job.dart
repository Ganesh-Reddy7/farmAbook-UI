import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tractor_labels.dart';

/// Plans a tractor job for later.
class AddJobPage extends ConsumerStatefulWidget {
  const AddJobPage({super.key});

  @override
  ConsumerState<AddJobPage> createState() => _AddJobPageState();
}

class _AddJobPageState extends ConsumerState<AddJobPage> {
  /// Units the backend accepts for a job.
  Map<String, String> get _units => {
        'ACRE': context.texts.unitAcre,
        'HECTARE': context.texts.unitHectare,
        'GUNTA': context.texts.unitGuntas,
        'BIGHA': context.texts.unitBighas,
  };

  final _form = GlobalKey<FormState>();
  final _type = TextEditingController();
  final _clientName = TextEditingController();
  final _area = TextEditingController();
  final _rate = TextEditingController();
  final _notes = TextEditingController();
  JsonRow? _tractor;
  JsonRow? _client;
  String _unit = 'ACRE';
  late DateTime _when;
  bool _saving = false;

  /// "Others" stands for people who are not saved as clients.
  bool get _needsName => _client?['clientType'] == 'OTHERS';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _when = DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  @override
  void dispose() {
    for (final c in [_type, _clientName, _area, _rate, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (date == null || !mounted) return;
    setState(() => _when = DateTime(
        date.year, date.month, date.day, _when.hour, _when.minute));
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(_when));
    if (time == null || !mounted) return;
    setState(() => _when = DateTime(
        _when.year, _when.month, _when.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    if (_tractor == null || _client == null) {
      showMessage(context, context.texts.needTractorClient);
      return;
    }
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    String two(int value) => value.toString().padLeft(2, '0');
    final notes = _notes.text.trim();
    try {
      await ref.read(tractorServiceProvider).addJob({
        'tractorId': _tractor!['tractorId'],
        'clientId': _client!['id'],
        if (_needsName) 'clientDisplayName': _clientName.text.trim(),
        'jobType': _type.text.trim(),
        'scheduleDateTime':
            '${apiDate(_when)}T${two(_when.hour)}:${two(_when.minute)}:00',
        'area': parseAmount(_area.text),
        'areaUnit': _unit,
        'ratePerAcre': parseAmount(_rate.text),
        if (notes.isNotEmpty) 'notes': notes,
      });
      if (!mounted) return;
      refreshTractor(ref);
      showMessage(context, context.texts.jobAdded);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.text),
        title: Text(context.texts.addJobTitle,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: colors.text)),
      ),
      body: TractorAsync(
        value: ref.watch(tractorListProvider),
        builder: (tractors) => TractorAsync(
          value: ref.watch(tractorClientsProvider),
          builder: (clients) => _fields(
              tractors.where((t) => t['status'] == 'Active').toList(),
              clients),
        ),
      ),
    );
  }

  Widget _fields(List<JsonRow> tractors, List<JsonRow> clients) {
    if (tractors.isEmpty) {
      return StateMessage(
          icon: Icons.agriculture,
          message: context.texts.needActiveTractor);
    }
    _tractor ??= tractors.first;
    String? required(String? text) =>
        text == null || text.trim().isEmpty ? context.texts.fillThisIn : null;
    String? number(String? text) =>
        parseAmount(text) == null ? context.texts.enterValidNumber : null;
    return Form(
      key: _form,
      child: ListView(padding: const EdgeInsets.all(20), children: [
        for (final field in [
          AppSelectField<JsonRow>(
            label: context.texts.tabTractor,
            icon: Icons.agriculture,
            items: tractors,
            itemLabel: (t) => '${t['model']} (${t['serialNumber']})',
            value: _tractor,
            onChanged: (t) => setState(() => _tractor = t),
          ),
          AppSelectField<JsonRow>(
            label: context.texts.client,
            icon: Icons.person_outline,
            items: clients,
            itemLabel: (c) => clientLabel(c['name']),
            value: _client,
            onChanged: (c) => setState(() => _client = c),
          ),
          if (_needsName)
            AppTextField(
              label: context.texts.clientNameLabel,
              icon: Icons.badge_outlined,
              controller: _clientName,
              validator: required,
            ),
          AppTextField(
            label: context.texts.typeOfWork,
            icon: Icons.work_outline,
            controller: _type,
            validator: required,
          ),
          AppTapField(
            label: context.texts.date,
            icon: Icons.calendar_today,
            value: formatDate(_when),
            onTap: _pickDate,
          ),
          AppTapField(
            label: context.texts.time,
            icon: Icons.access_time,
            value: TimeOfDay.fromDateTime(_when).format(context),
            onTap: _pickTime,
          ),
          AppTextField(
            label: context.texts.area,
            icon: Icons.landscape,
            controller: _area,
            decimal: true,
            validator: number,
          ),
          AppSelectField<String>(
            label: context.texts.areaUnit,
            icon: Icons.straighten,
            items: _units.keys.toList(),
            itemLabel: (unit) => _units[unit]!,
            value: _unit,
            onChanged: (unit) => setState(() => _unit = unit),
          ),
          AppTextField(
            label: context.texts.ratePerAcre,
            icon: Icons.currency_rupee,
            controller: _rate,
            decimal: true,
            validator: number,
          ),
          AppTextField(
            label: context.texts.notesOptional,
            icon: Icons.notes,
            controller: _notes,
          ),
        ])
          Padding(padding: const EdgeInsets.only(bottom: 16), child: field),
        AppSaveButton(label: context.texts.saveJob, saving: _saving, onPressed: _save),
      ]),
    );
  }
}
