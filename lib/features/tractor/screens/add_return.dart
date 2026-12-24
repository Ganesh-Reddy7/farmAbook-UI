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

class AddReturnPage extends ConsumerStatefulWidget {
  final int? clientId;
  final String? clientName;

  const AddReturnPage({Key? key, this.clientId, this.clientName})
      : super(key: key);

  @override
  ConsumerState<AddReturnPage> createState() => _AddReturnPageState();
}

class _AddReturnPageState extends ConsumerState<AddReturnPage> {
  final _formKey = GlobalKey<FormState>();
  TractorService get tractorService => ref.read(tractorServiceProvider);

  List<Tractor> tractorList = [];
  Tractor? _selectedTractor;

  DateTime? _selectedDate = DateTime.now();

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _areaTripsController = TextEditingController();
  final TextEditingController _earnedController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  /// The saved client chosen here; "Others" means the name is typed instead.
  JsonRow? _client;

  bool get _typesName => _client?['clientType'] == 'OTHERS';

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadTractors();
    if (widget.clientName != null) {
      _nameController.text = widget.clientName!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaTripsController.dispose();
    _earnedController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadTractors() async {
    try {
      final tractors = await tractorService.getTractorList();
      if (!mounted) return;
      setState(() {
        tractorList = tractors;
        if (tractorList.isNotEmpty && _selectedTractor == null) {
          _selectedTractor = tractorList.first;
        }
      });
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    }
  }

  Future<void> _pickClient() async {
    // A failed load is tried again on the next tap
    if (ref.read(tractorClientsProvider).hasError) {
      ref.invalidate(tractorClientsProvider);
    }
    final List<JsonRow> clients;
    try {
      clients = await ref.read(tractorClientsProvider.future);
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
      return;
    }
    if (!mounted) return;
    bool isOthers(JsonRow c) => c['clientType'] == 'OTHERS';
    final selected = await showBottomSheetSelector<JsonRow>(
      context: context,
      title: context.texts.selectClientTitle,
      items: [
        ...clients.where((c) => !isOthers(c)),
        clients.firstWhere(isOthers,
            orElse: () => {'name': 'Others', 'clientType': 'OTHERS'}),
      ],
      displayText: (c) {
        if (isOthers(c)) return context.texts.othersTypeName;
        final phone = (c['phone'] ?? '').toString();
        return phone.isEmpty ? c['name'] : "${c['name']} • $phone";
      },
      selected: _client,
      color: AppColors.fromTheme(
              Theme.of(context).brightness != Brightness.dark)
          .background,
    );
    if (selected != null && mounted) setState(() => _client = selected);
  }

  Future<void> _pickDate() async {
    DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickStartTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );
    if (t != null) setState(() => _startTime = t);
  }

  Future<void> _pickEndTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
    );
    if (t != null) setState(() => _endTime = t);
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  Future<void> _saveReturn() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedTractor == null) {
      showMessage(context, context.texts.needActiveTractor);
      return;
    }
    if (_startTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.texts.needStartTime)),
      );
      return;
    }
    if (_endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.texts.needEndTime)),
      );
      return;
    }

    if (widget.clientId == null && _client == null) {
      showMessage(context, context.texts.needClient);
      return;
    }

    // Prepare payload
    final payload = {
      "tractorId": _selectedTractor?.id,
      "activityDate": _selectedDate == null
          ? null
          : apiDate(_selectedDate!),
      "startTime": _formatTimeOfDay(_startTime!),
      "endTime": _formatTimeOfDay(_endTime!),
      "clientName": widget.clientName ??
          (_typesName ? _nameController.text.trim() : _client?['name']),
      "acresWorked": double.tryParse(_areaTripsController.text) ?? 0.0,
      "amountEarned": double.tryParse(_earnedController.text) ?? 0.0,
      "notes": _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      // Not sent for "Others": the backend would replace the typed name
      "clientId": widget.clientId ?? (_typesName ? null : _client?['id']),
      // farmerId will be appended by service (if your service does so)
    };

    setState(() => _isSubmitting = true);

    try {
      await tractorService.addReturn(payload);

      if (!mounted) return;

      refreshTractor(ref);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.texts.returnAdded),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, payload);
    } catch (e) {
        if (!mounted) return;
      debugPrint("Error adding return: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorText(e)),
          backgroundColor: Colors.orange,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    // Loads the clients early and keeps them while the form is open
    if (widget.clientId == null) ref.watch(tractorClientsProvider);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(context.texts.addReturnTitle,
            style: TextStyle(
              color: colors.text,
              fontWeight: FontWeight.w700,
              fontSize: 22,
            )),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tractor Picker
              _fieldLabel(context.texts.tabTractor, colors.text),
              GestureDetector(
                onTap: () async {
                  final selected = await showBottomSheetSelector<Tractor>(
                    context: context,
                    title: context.texts.selectTractorTitle,
                    items: tractorList,
                    displayText: (t) => t.displayName,
                    selected: _selectedTractor,
                    color: colors.background,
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

              // Name / Worked With (hide if client passed in)
              if (widget.clientId == null) ...[
                _fieldLabel(context.texts.workedWith, colors.text),
                GestureDetector(
                  onTap: _pickClient,
                  child: _dropdownLikeField(
                    isHint: _client == null,
                    value: _client == null ? context.texts.selectClient : clientLabel(_client!['name']),
                    colors: colors,
                  ),
                ),
                if (_typesName) ...[
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: _nameController,
                    hint: context.texts.enterName,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? context.texts.enterName : null,
                    colors: colors,
                  ),
                ],
                const SizedBox(height: 20),
              ],

              // Date Picker (native)
              _fieldLabel(context.texts.date, colors.text),
              GestureDetector(
                onTap: _pickDate,
                child: _dropdownLikeField(
                  isHint: _selectedDate == null,
                  value: _selectedDate == null
                      ? context.texts.selectDate
                      : DateFormat('dd MMM yyyy').format(_selectedDate!),
                  colors: colors,
                ),
              ),

              const SizedBox(height: 20),

              // Start Time & End Time (side-by-side)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(context.texts.startTime, colors.text),
                        GestureDetector(
                          onTap: _pickStartTime,
                          child: _dropdownLikeField(
                            isHint: _startTime == null,
                            value: _startTime == null
                                ? context.texts.selectStartTime
                                : _startTime!.format(context),
                            colors: colors,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(context.texts.endTime, colors.text),
                        GestureDetector(
                          onTap: _pickEndTime,
                          child: _dropdownLikeField(
                            isHint: _endTime == null,
                            value: _endTime == null
                                ? context.texts.selectEndTime
                                : _endTime!.format(context),
                            colors: colors,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Acres / Trips
              _fieldLabel(context.texts.acresTrips, colors.text),
              _buildTextField(
                controller: _areaTripsController,
                hint: context.texts.enterAcresTrips,
                validator: (v) =>
                parseAmount(v) == null ? context.texts.enterValidNumber : null,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                colors: colors,
              ),

              const SizedBox(height: 20),

              // Earned Amount
              _fieldLabel(context.texts.earnedAmount, colors.text),
              _buildTextField(
                controller: _earnedController,
                hint: context.texts.enterEarnedAmount,
                validator: (v) => parseAmount(v) == null ? context.texts.enterValidAmount : null,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                colors: colors,
              ),

              const SizedBox(height: 20),

              // Description
              _fieldLabel(context.texts.descriptionOptionalTitle, colors.text),
              _buildTextField(
                controller: _descriptionController,
                hint: context.texts.enterDescription,
                colors: colors,
              ),

              const SizedBox(height: 30),

              // Save Button (full width)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _saveReturn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    _isSubmitting ? Colors.green.shade200 : Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    context.texts.saveReturnTitle,
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600),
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
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: isHint
                    ? colors.text.withOpacity(0.5)
                    : colors.text,
                overflow: TextOverflow.ellipsis,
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
      style: TextStyle(color: colors.text),
      decoration: InputDecoration(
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
      ),
    );
  }
}
