import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/figure_cards.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/loan_providers.dart';
import '../widgets/loan_style.dart';
import 'loan_list_screen.dart';
import 'loan_summary_screen.dart';

/// The Loan Management tab: money lent and owed.
class LoanManagementScreen extends ConsumerStatefulWidget {
  const LoanManagementScreen({super.key});

  @override
  ConsumerState<LoanManagementScreen> createState() =>
      _LoanManagementScreenState();
}

class _LoanManagementScreenState extends ConsumerState<LoanManagementScreen>
    with SingleTickerProviderStateMixin {
  static const _lent = 1;
  static const _debt = 2;
  static const _maturity = 3;

  late final TabController _tabController =
      TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final loans = ref.watch(loansProvider).valueOrNull;
    String money(double? value) => value == null ? '–' : loanMoney(value);
    void openLent() => _tabController.animateTo(_lent);
    void openDebt() => _tabController.animateTo(_debt);
    return Column(
      children: [
        FigureCards(figures: [
          (
            title: context.texts.youLent,
            value: money(loans?.openLent.amountLeft),
            icon: Icons.savings,
            color: Colors.green,
            onTap: openLent,
          ),
          (
            title: context.texts.youOwe,
            value: money(loans?.openDebts.amountLeft),
            icon: Icons.money_off,
            color: Colors.redAccent,
            onTap: openDebt,
          ),
          (
            title: context.texts.interestToReceive,
            value: money(loans?.openLent.interestDue),
            icon: Icons.trending_up,
            color: Colors.green,
            onTap: openLent,
          ),
          (
            title: context.texts.interestToPay,
            value: money(loans?.openDebts.interestDue),
            icon: Icons.payment,
            color: Colors.orange,
            onTap: openDebt,
          ),
        ]),
        TabBar(
          controller: _tabController,
          labelColor: colors.accent,
          unselectedLabelColor: colors.secondaryText,
          indicatorColor: colors.accent,
          dividerColor: colors.border,
          labelPadding: EdgeInsets.zero,
          tabs: [
            Tab(text: context.texts.summary),
            Tab(text: context.texts.lent),
            Tab(text: context.texts.debt),
            Tab(text: context.texts.maturity),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              LoanSummaryScreen(
                onOpenLent: openLent,
                onOpenDebt: openDebt,
                onOpenMaturity: () => _tabController.animateTo(_maturity),
              ),
              const LoanListScreen(kind: LoanListKind.lent),
              const LoanListScreen(kind: LoanListKind.debt),
              const LoanListScreen(kind: LoanListKind.maturity),
            ],
          ),
        ),
      ],
    );
  }
}
