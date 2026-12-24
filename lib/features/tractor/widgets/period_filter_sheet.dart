import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:flutter/material.dart';
import '../models/tractor_labels.dart';

const _shape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
);

/// Lets the user choose a month, a year or all time. Null when cancelled.
Future<TractorPeriod?> showPeriodFilterSheet(
  BuildContext context, {
  required String title,
  required TractorPeriod period,
}) =>
    showModalBottomSheet<TractorPeriod>(
      context: context,
      backgroundColor: appColorsOf(context).card,
      shape: _shape,
      isScrollControlled: true,
      builder: (_) => _PeriodSheet(title: title, period: period),
    );

class _PeriodSheet extends StatefulWidget {
  const _PeriodSheet({required this.title, required this.period});

  final String title;
  final TractorPeriod period;

  @override
  State<_PeriodSheet> createState() => _PeriodSheetState();
}

class _PeriodSheetState extends State<_PeriodSheet> {
  Map<String, String> get _filters => {
    'monthly': context.texts.filterMonthly,
    'yearly': context.texts.filterYearly,
    'all': context.texts.filterAllTime,
  };
  static const _months = [4, 5, 6, 7, 8, 9, 10, 11, 12, 1, 2, 3];
  static final _accent = Colors.green.shade700;

  final int _thisYear = financialYearOf(DateTime.now());
  late String _filter = widget.period.filter;
  late int _year = widget.period.year ?? _thisYear;
  late int _month = widget.period.month ?? DateTime.now().month;

  Future<int?> _pick(String title, List<int> items, int selected,
      String Function(int) label, int columns) {
    final colors = appColorsOf(context);
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: colors.card,
      shape: _shape,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: colors.text)),
            const SizedBox(height: 16),
            Flexible(
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: columns,
                childAspectRatio: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  for (final item in items)
                    InkWell(
                      onTap: () => Navigator.pop(sheet, item),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: item == selected ? _accent : colors.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color:
                                  item == selected ? _accent : colors.divider),
                        ),
                        child: Text(label(item),
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: item == selected
                                    ? Colors.white
                                    : colors.text)),
                      ),
                    ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _pickYear() async {
    final year = await _pick(
        context.texts.selectYearTitle,
        [for (var i = 0; i < 6; i++) _thisYear - i],
        _year,
        financialYearLabel,
        3);
    if (year != null && mounted) setState(() => _year = year);
  }

  Future<void> _pickMonth() async {
    final month = await _pick(context.texts.selectMonth, _months, _month,
        (m) => shortMonthName(m), 4);
    if (month != null && mounted) setState(() => _month = month);
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.text.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 16),
          Text(widget.title,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.text)),
          const SizedBox(height: 24),
          Align(alignment: Alignment.centerLeft, child: _label(context.texts.viewFilter)),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(spacing: 10, children: [
              for (final MapEntry(:key, :value) in _filters.entries)
                ChoiceChip(
                  label: Text(value),
                  selected: _filter == key,
                  color: WidgetStatePropertyAll(
                      _filter == key ? _accent : colors.card),
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                      color: _filter == key ? Colors.white : colors.text),
                  side: BorderSide(
                      color: _filter == key ? _accent : colors.divider),
                  onSelected: (_) => setState(() => _filter = key),
                ),
            ]),
          ),
          const SizedBox(height: 24),
          if (_filter != 'all')
            _selector(context.texts.year, financialYearLabel(_year), _pickYear),
          if (_filter == 'monthly')
            _selector(
                context.texts.month,
                '${monthName(_month)} ${calendarYearOf(_year, _month)}',
                _pickMonth),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(context.texts.cancel),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop<TractorPeriod>(context, (
                  filter: _filter,
                  year: _filter == 'all' ? null : _year,
                  month: _filter == 'monthly' ? _month : null,
                )),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(context.texts.applyFilter),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: appColorsOf(context).text)),
      );

  Widget _selector(String label, String value, VoidCallback onTap) {
    final colors = appColorsOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.divider),
            ),
            child: Row(children: [
              Expanded(
                child: Text(value,
                    style: TextStyle(fontSize: 16, color: colors.text)),
              ),
              Icon(Icons.keyboard_arrow_down, color: _accent),
            ]),
          ),
        ),
      ]),
    );
  }
}
