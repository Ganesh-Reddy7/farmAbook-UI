import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/cultivation/widgets/total_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/year_statement.dart';
import '../providers/profile_providers.dart';

/// This year's profit from crops and tractor, and the open loans. The amounts
/// can be hidden from people looking on.
class OverviewCard extends ConsumerWidget {
  const OverviewCard({super.key, required this.onOpenReports});

  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final year = currentFinancialYear();
    final statement = ref.watch(yearStatementProvider(year));
    final hidden = ref.watch(appSettingsProvider).hideAmounts;
    final data = statement.valueOrNull;
    String money(double Function(YearStatement) amount) => data == null
        ? '–'
        : hidden
            ? '₹ ••••'
            : formatMoney(amount(data).round());

    if (statement.hasError && !statement.isLoading) {
      return SurfaceCard(
        gap: 20,
        onTap: () => refreshStatements(ref),
        child: Row(children: [
          Icon(Icons.cloud_off_outlined, color: colors.secondaryText),
          const SizedBox(width: 12),
          Expanded(
            child: Text(context.texts.errorTapToRetry(apiErrorText(statement.error!)),
                style: TextStyle(fontSize: 14, color: colors.primaryText)),
          ),
        ]),
      );
    }
    // Nothing gives the result away while the amounts are hidden
    final profitTint = data == null || hidden
        ? colors.primaryText
        : profitColor(data.profit);
    return SurfaceCard(
      gap: 20,
      tint: Colors.green,
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 14),
      onTap: onOpenReports,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(context.texts.profitInYear(financialYearLabel(year)),
                style: TextStyle(fontSize: 14, color: colors.secondaryText)),
          ),
          IconButton(
            tooltip: hidden ? context.texts.showAmounts : context.texts.hideAmounts,
            icon: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: colors.secondaryText),
            onPressed: () =>
                ref.read(appSettingsProvider.notifier).setHideAmounts(!hidden),
          ),
        ]),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(money((s) => s.profit),
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: profitTint)),
        ),
        const SizedBox(height: 14),
        for (final row in [
          [
            (context.texts.income, money((s) => s.income)),
            (context.texts.spending, money((s) => s.spending)),
          ],
          [
            (context.texts.youLent, money((s) => s.lent)),
            (context.texts.youOwe, money((s) => s.owed)),
          ],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8, right: 8),
            child: Row(children: [
              for (final (label, value) in row)
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: TextStyle(
                                fontSize: 13, color: colors.secondaryText)),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(value,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: colors.primaryText)),
                        ),
                      ]),
                ),
            ]),
          ),
      ]),
    );
  }
}
