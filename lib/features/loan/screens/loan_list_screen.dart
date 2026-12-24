import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';

import '../models/lent_loan_dto.dart';
import '../providers/loan_providers.dart';
import '../widgets/loan_card.dart';
import '../widgets/loan_stat_cards.dart';
import '../widgets/loan_style.dart';
import '../widgets/loans_view.dart';
import 'add_loan_screen.dart';
import 'loan_summary_screen.dart' show byMaturity;

enum LoanListKind { lent, debt, maturity }

enum _Filter {
  active,
  closed,
  soon,
  all,
  lent,
  debt;

  String label(AppTexts texts) => switch (this) {
    active => texts.loanActive,
    closed => texts.loanClosed,
    soon => texts.maturingSoon,
    all => texts.all,
    lent => texts.lent,
    debt => texts.debt,
  };

  bool matches(LentLoanDTO loan) => switch (this) {
    active => !loan.closed,
    closed => loan.closed,
    soon => loan.maturesSoon,
    all => true,
    lent => loan.lent,
    debt => !loan.lent,
  };
}

enum _Sort {
  maturity,
  newest,
  amount,
  interest;

  String label(AppTexts texts) => switch (this) {
    maturity => texts.sortMaturity,
    newest => texts.sortNewest,
    amount => texts.sortAmount,
    interest => texts.sortInterest,
  };

  int compare(LentLoanDTO a, LentLoanDTO b) => switch (this) {
    maturity => byMaturity(a, b),
    newest => (b.startedOn ?? DateTime(0)).compareTo(
      a.startedOn ?? DateTime(0),
    ),
    amount => _amount(b).compareTo(_amount(a)),
    interest => b.interestDue.compareTo(a.interestDue),
  };

  /// The amount shown on the card.
  static double _amount(LentLoanDTO loan) =>
      loan.closed ? loan.principal ?? 0 : loan.amountLeft;
}

/// The Lent, Debt and Maturity tabs: loans to search, filter and sort.
class LoanListScreen extends StatefulWidget {
  const LoanListScreen({super.key, required this.kind});

  final LoanListKind kind;

  @override
  State<LoanListScreen> createState() => _LoanListScreenState();
}

class _LoanListScreenState extends State<LoanListScreen>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  late final _filters = _maturity
      ? const [_Filter.all, _Filter.lent, _Filter.debt]
      : const [_Filter.active, _Filter.closed, _Filter.soon];
  late _Filter _filter = _filters.first;
  late _Sort _sort = _maturity ? _Sort.maturity : _Sort.newest;

  bool get _maturity => widget.kind == LoanListKind.maturity;
  bool get _lent => widget.kind == LoanListKind.lent;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _belongsHere(LentLoanDTO loan) =>
      _maturity ? loan.maturesSoon : loan.lent == _lent;

  Future<void> _add() async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(SlideFromRightRoute(page: AddLoanScreen(isGiven: _lent)));
    if (saved == true && mounted) showMessage(context, context.texts.loanSaved);
  }

  Future<void> _chooseSort() async {
    FocusScope.of(context).unfocus();
    final colors = appColorsOf(context);
    final picked = await CommonBottomSheetSelector.show<_Sort>(
      context: context,
      title: context.texts.sortBy,
      items: _Sort.values,
      displayText: (sort) => sort.label(context.texts),
      backgroundColor: colors.card,
      textColor: colors.primaryText,
      selected: _sort,
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return LoansView(
      floatingButton: _maturity
          ? null
          : FloatingActionButton(
              heroTag: 'add-loan-${widget.kind.name}',
              tooltip: _lent ? context.texts.addLent : context.texts.addOwed,
              backgroundColor: appColorsOf(context).accent,
              onPressed: _add,
              child: const Icon(Icons.add, color: Colors.black87),
            ),
      builder: (all) => _content(all.where(_belongsHere).toList()),
    );
  }

  List<Widget> _content(List<LentLoanDTO> loans) {
    if (loans.isEmpty) return [_empty()];
    final colors = appColorsOf(context);
    final query = _search.text.trim().toLowerCase();
    final shown =
        loans
            .where(_filter.matches)
            .where((loan) => loan.name.toLowerCase().contains(query))
            .toList()
          ..sort(_sort.compare);
    return [
      LoanStatCards(stats: _maturity ? _maturityStats(loans) : _stats(loans)),
      const SizedBox(height: 4),
      Row(
        children: [
          Expanded(child: _searchField()),
          const SizedBox(width: 4),
          IconButton(
            tooltip: context.texts.sortByValue(_sort.label(context.texts)),
            icon: Icon(Icons.sort, color: colors.primaryText),
            onPressed: _chooseSort,
          ),
        ],
      ),
      const SizedBox(height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [
            for (final filter in _filters)
              ChoiceChip(
                showCheckmark: false,
                label: Text(
                  '${filter.label(context.texts)} (${loans.where(filter.matches).length})',
                ),
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: filter == _filter
                      ? Colors.black87
                      : colors.primaryText,
                ),
                // Transparent would show the theme's surface colour
                color: WidgetStatePropertyAll(
                  filter == _filter ? colors.accent : colors.card,
                ),
                side: BorderSide(
                  color: filter == _filter ? colors.accent : colors.border,
                ),
                shape: const StadiumBorder(),
                selected: filter == _filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      if (shown.isEmpty)
        StateMessage(
          icon: Icons.search_off,
          message: query.isEmpty
              ? context.texts.noLoansHere
              : context.texts.noLoansMatch(_search.text.trim()),
        ),
      for (final loan in shown) LoanCard(loan: loan, showKind: _maturity),
    ];
  }

  List<LoanStat> _stats(List<LentLoanDTO> loans) {
    final open = loans.where((loan) => !loan.closed);
    return [
      (
        title: _lent ? context.texts.totalLent : context.texts.totalDebt,
        value: loanMoney(open.amountLeft),
        icon: Icons.currency_rupee,
        color: loanColor(lent: _lent),
      ),
      (
        title: context.texts.interest,
        value: loanMoney(open.interestDue),
        icon: Icons.percent,
        color: Colors.orange,
      ),
      (
        title: context.texts.activeLoans,
        value: '${open.length}',
        icon: Icons.play_arrow,
        color: Colors.blue,
      ),
      (
        title: context.texts.closedLoans,
        value: '${loans.length - open.length}',
        icon: Icons.done_all,
        color: Colors.grey,
      ),
    ];
  }

  List<LoanStat> _maturityStats(List<LentLoanDTO> loans) {
    final lent = loans.where((loan) => loan.lent).length;
    return [
      (
        title: context.texts.loansNearMaturity,
        value: '${loans.length}',
        icon: Icons.bar_chart,
        color: Colors.blue,
      ),
      (
        title: context.texts.lent,
        value: '$lent',
        icon: Icons.upload,
        color: Colors.green,
      ),
      (
        title: context.texts.debt,
        value: '${loans.length - lent}',
        icon: Icons.download,
        color: Colors.redAccent,
      ),
    ];
  }

  Widget _empty() => switch (widget.kind) {
    LoanListKind.lent => StateMessage(
      icon: Icons.savings_outlined,
      message: context.texts.noLentYet,
      actionLabel: context.texts.addLoan,
      onAction: _add,
    ),
    LoanListKind.debt => StateMessage(
      icon: Icons.account_balance_outlined,
      message: context.texts.noDebtYet,
      actionLabel: context.texts.addDebt,
      onAction: _add,
    ),
    LoanListKind.maturity => StateMessage(
      icon: Icons.event_available,
      message: context.texts.noneMature,
    ),
  };

  Widget _searchField() {
    final colors = appColorsOf(context);
    return TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      style: TextStyle(color: colors.primaryText, fontSize: 15),
      cursorColor: colors.accent,
      decoration: appInputDecoration(
        colors,
        context.texts.searchByName,
        Icons.search,
        suffixIcon: _search.text.isEmpty
            ? null
            : IconButton(
                tooltip: context.texts.clear,
                icon: Icon(Icons.close, size: 18, color: colors.secondaryText),
                onPressed: () => setState(_search.clear),
              ),
      ).copyWith(isDense: true),
    );
  }
}
