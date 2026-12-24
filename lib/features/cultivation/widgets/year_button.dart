import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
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
/// another. Looks like the total cards, which it stands next to.
class DashboardYearButton extends ConsumerWidget {
  const DashboardYearButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final year = ref.watch(dashboardYearProvider);
    return Semantics(
      button: true,
      label: context.texts.year,
      child: SurfaceCard(
        padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
        gap: 8,
        onTap: () async {
          final picked = await CommonBottomSheetSelector.show<int>(
            context: context,
            title: context.texts.selectYear,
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
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(financialYearLabel(year),
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
          Icon(Icons.arrow_drop_down, size: 18, color: colors.secondaryText),
        ]),
      ),
    );
  }
}
