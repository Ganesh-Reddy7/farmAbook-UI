import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/dashboard_year_provider.dart';

/// Next year and the last five, newest first.
List<int> cropYears() {
  final current = financialYearOf(DateTime.now());
  return [for (var year = current + 1; year >= current - 4; year--) year];
}

/// Shows the year of the dashboard tabs as "2026-27" and lets the user pick
/// another. Sits in the app's top bar while the Dashboard is open.
class DashboardYearButton extends ConsumerWidget {
  const DashboardYearButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final year = ref.watch(dashboardYearProvider);
    return OutlinedButton(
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
        if (picked != null && context.mounted) {
          ref.read(dashboardYearProvider.notifier).state = picked;
        }
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primaryText,
        side: BorderSide(color: colors.border),
        padding: const EdgeInsets.only(left: 12, right: 6),
        minimumSize: const Size(0, 36),
        shape: const StadiumBorder(),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(financialYearLabel(year), style: const TextStyle(fontSize: 14)),
        const Icon(Icons.arrow_drop_down, size: 20),
      ]),
    );
  }
}
