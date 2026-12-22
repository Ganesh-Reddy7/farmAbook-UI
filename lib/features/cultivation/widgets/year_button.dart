import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';

/// Next year and the last five, newest first.
List<int> cropYears() {
  final current = financialYearOf(DateTime.now());
  return [for (var year = current + 1; year >= current - 4; year--) year];
}

/// Shows a year as "2026-27" and lets the user pick another.
class YearButton extends StatelessWidget {
  const YearButton({super.key, required this.year, required this.onChanged});

  final int year;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return TextButton.icon(
      onPressed: () async {
        final picked = await CommonBottomSheetSelector.show<int>(
          context: context,
          title: 'Select year',
          items: cropYears(),
          displayText: financialYearLabel,
          backgroundColor: colors.card,
          textColor: colors.primaryText,
          selected: year,
        );
        if (picked != null && context.mounted) onChanged(picked);
      },
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      icon: Icon(Icons.date_range, size: 18, color: colors.primaryText),
      label: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(financialYearLabel(year),
            style: TextStyle(fontSize: 16, color: colors.primaryText)),
        Icon(Icons.arrow_drop_down, color: colors.primaryText),
      ]),
    );
  }
}
