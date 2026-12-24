import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lent_loan_dto.dart';
import '../models/payment_history_dto.dart';
import '../providers/loan_providers.dart';
import '../widgets/add_payment_sheet.dart';
import '../widgets/loan_style.dart';

/// One loan with its payments. Follows changes to the loan while it is open.
class LoanDetailScreen extends ConsumerStatefulWidget {
  const LoanDetailScreen({super.key, required this.loan});

  final LentLoanDTO loan;

  @override
  ConsumerState<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends ConsumerState<LoanDetailScreen> {
  _Amount _amount = _Amount.actual;
  bool _closing = false;

  Future<void> _addPayment(LentLoanDTO loan) async {
    final after = await showAddPaymentSheet(context, loan);
    if (after == null || !mounted) return;
    showMessage(
      context,
      after.closed
          ? context.texts.paymentSavedClosed
          : context.texts.paymentSaved,
    );
  }

  Future<void> _close(LentLoanDTO loan) async {
    final sure = await confirm(
      context,
      title: context.texts.closeLoanTitle,
      message:
          context.texts.closeLoanText(loanMoney(loan.totalDue)),
      confirmLabel: context.texts.closeLoan,
    );
    if (!sure || !mounted) return;
    setState(() => _closing = true);
    try {
      await ref.read(loanServiceProvider).closeLoan(loan.id!);
      refreshLoans(ref);
      if (!mounted) return;
      showMessage(context, context.texts.loanClosedMessage);
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    }
    if (mounted) setState(() => _closing = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final loan = ref
            .watch(loansProvider)
            .valueOrNull
            ?.where((loan) => loan.id == widget.loan.id)
            .firstOrNull ??
        widget.loan;
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text(context.texts.loanDetails,
            style: TextStyle(color: colors.primaryText)),
      ),
      bottomNavigationBar: loan.closed ? null : _actions(loan),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Overview(loan: loan),
          const SizedBox(height: 20),
          _amountTabs(),
          const SizedBox(height: 20),
          _amountPanel(loan),
          const SizedBox(height: 20),
          if (!loan.closed && loan.maturesOn != null) ...[
            _MaturityProgress(loan: loan),
            const SizedBox(height: 20),
          ],
          ..._details(loan),
          const SizedBox(height: 28),
          Text(context.texts.paymentHistory,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: colors.primaryText)),
          const SizedBox(height: 8),
          ..._payments(loan),
        ],
      ),
    );
  }

  Widget _amountTabs() {
    final colors = appColorsOf(context);
    final accent = _accentOf(context);
    return Row(spacing: 8, children: [
      for (final amount in _Amount.values)
        Expanded(
          child: Semantics(
            button: true,
            selected: amount == _amount,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() => _amount = amount),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: amount == _amount ? accent : _surfaceOf(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: amount == _amount ? accent : colors.border,
                      width: 1.2),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(amount.label(context.texts),
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color:
                              amount == _amount ? Colors.black87 : accent)),
                ),
              ),
            ),
          ),
        ),
    ]);
  }

  Widget _amountPanel(LentLoanDTO loan) {
    final accent = _accentOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [
          accent.withValues(alpha: 0.3),
          accent.withValues(alpha: 0.1),
        ]),
      ),
      child: Column(children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(loanMoney(_amount.of(loan)),
              style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold, color: accent)),
        ),
        const SizedBox(height: 4),
        Text(_amount.meaning(context.texts),
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12, color: appColorsOf(context).secondaryText)),
      ]),
    );
  }

  Widget _actions(LentLoanDTO loan) {
    final style = ElevatedButton.styleFrom(
      foregroundColor: Colors.black87,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    const bold = TextStyle(fontWeight: FontWeight.bold);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(spacing: 12, children: [
          Expanded(
            child: ElevatedButton(
              style: style.copyWith(
                  backgroundColor: const WidgetStatePropertyAll(Colors.white)),
              onPressed: _closing ? null : () => _close(loan),
              child: Text(context.texts.closeLoan, style: bold),
            ),
          ),
          Expanded(
            child: ElevatedButton(
              style: style.copyWith(
                  backgroundColor: WidgetStatePropertyAll(_accentOf(context))),
              onPressed: _closing ? null : () => _addPayment(loan),
              child: Text(context.texts.addPayment, style: bold),
            ),
          ),
        ]),
      ),
    );
  }

  List<Widget> _details(LentLoanDTO loan) {
    String date(DateTime? value) => value == null ? '–' : formatDate(value);
    final years = loan.maturityPeriodYears ?? 0;
    final description = loan.description?.trim() ?? '';
    return [
      for (final (label, value) in [
        (context.texts.principal, loanMoney(loan.principal ?? 0)),
        (context.texts.updatedPrincipal, loanMoney(_Amount.updated.of(loan))),
        (context.texts.paid, loanMoney(loan.amountPaid ?? 0)),
        if (!loan.closed) ...[
          (context.texts.principalLeft, loanMoney(loan.amountLeft)),
          (context.texts.interestOrReturns, loanMoney(loan.interestDue)),
          (context.texts.totalAmount, loanMoney(loan.totalDue)),
        ],
        if (loan.closed && loan.finalInterest != null)
          (context.texts.interestAtClosing, loanMoney(loan.finalInterest!)),
        (context.texts.startDate, date(loan.startedOn)),
        if (loan.closed) (context.texts.endDate, date(loan.closedOn)),
        if (years > 0) (context.texts.maturityYears, '$years'),
        if (description.isNotEmpty) (context.texts.description, description),
      ])
        _DetailRow(label: label, value: value),
    ];
  }

  List<Widget> _payments(LentLoanDTO loan) {
    final id = loan.id;
    if (id == null) return const [];
    return ref.watch(loanPaymentsProvider(id)).when(
          loading: () => const [
            Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          error: (error, _) => [
            StateMessage(
              icon: Icons.cloud_off,
              message: apiErrorText(error),
              actionLabel: context.texts.tryAgain,
              onAction: () => ref.invalidate(loanPaymentsProvider(id)),
            ),
          ],
          data: (payments) => payments.isEmpty
              ? [
                  Text(context.texts.noPayments,
                      style: TextStyle(
                          fontSize: 14,
                          color: appColorsOf(context).secondaryText)),
                ]
              : [
                  for (final payment in [...payments]
                    ..sort((a, b) => b.paymentDate == a.paymentDate
                        ? b.id.compareTo(a.id)
                        : b.paymentDate.compareTo(a.paymentDate)))
                    _PaymentCard(payment: payment),
                ],
        );
  }
}

/// The amounts the user can switch between.
enum _Amount {
  actual,
  updated,
  returns,
  total;

  String label(AppTexts texts) => switch (this) {
        actual => texts.amountActual,
        updated => texts.amountUpdated,
        returns => texts.amountReturns,
        total => texts.amountTotal,
      };

  String meaning(AppTexts texts) => switch (this) {
        actual => texts.amountActualHint,
        updated => texts.amountUpdatedHint,
        returns => texts.amountReturnsHint,
        total => texts.amountTotalHint,
      };

  double of(LentLoanDTO loan) => switch (this) {
        actual => loan.principal ?? 0,
        updated => loan.updatedPrincipal ?? loan.principal ?? 0,
        returns => loan.interestDue,
        total => loan.totalDue,
      };
}

bool _looksDark(BuildContext context) =>
    Theme.of(context).brightness != Brightness.dark;

Color _accentOf(BuildContext context) =>
    _looksDark(context) ? Colors.greenAccent.shade400 : Colors.green;

Color _surfaceOf(BuildContext context) =>
    _looksDark(context) ? Colors.white12 : Colors.white;

class _Overview extends StatelessWidget {
  const _Overview({required this.loan});

  final LentLoanDTO loan;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final accent = _accentOf(context);
    final (status, statusColor) = loan.closed
        ? (context.texts.statusClosed, Colors.grey)
        : loan.maturesSoon
            ? (context.texts.statusNearMaturity, Colors.orange)
            : (context.texts.statusActive, accent);
    final maturesOn = loan.maturesOn;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: _surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              shape: BoxShape.circle, color: accent.withValues(alpha: 0.2)),
          child: Icon(Icons.account_balance_wallet, color: accent, size: 36),
        ),
        const SizedBox(height: 12),
        Text(loan.name,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.primaryText)),
        const SizedBox(height: 2),
        Text(loan.lent ? context.texts.youLent : context.texts.youOwe,
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 20,
          runSpacing: 8,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12)),
              child: Text(status,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor)),
            ),
            _fact(context, Icons.percent,
                context.texts
                    .ratePerMonth(formatNumber(loan.interestRate ?? 0))),
            if (maturesOn != null)
              _fact(context, Icons.calendar_today, formatDate(maturesOn)),
          ],
        ),
      ]),
    );
  }

  Widget _fact(BuildContext context, IconData icon, String text) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: _accentOf(context), size: 16),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                fontSize: 12, color: appColorsOf(context).secondaryText)),
      ]);
}

/// How much of the current maturity period has passed.
class _MaturityProgress extends StatelessWidget {
  const _MaturityProgress({required this.loan});

  final LentLoanDTO loan;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final end = loan.maturesOn!;
    final years = loan.maturityPeriodYears ?? 0;
    final start =
        DateTime(end.year - (years > 0 ? years : 1), end.month, end.day);
    final passed = (DateTime.now().difference(start).inHours /
            end.difference(start).inHours)
        .clamp(0.0, 1.0);
    final small = TextStyle(fontSize: 12, color: colors.secondaryText);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.texts.maturityProgress,
          style: TextStyle(
              color: colors.secondaryText, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      LinearProgressIndicator(
        value: passed,
        minHeight: 10,
        borderRadius: BorderRadius.circular(12),
        color: passed < 0.7
            ? Colors.green
            : passed < 0.9
                ? Colors.orange
                : Colors.redAccent,
        backgroundColor: Colors.grey.withValues(alpha: 0.3),
      ),
      const SizedBox(height: 4),
      Row(children: [
        Expanded(
            child: Text('${(passed * 100).toStringAsFixed(1)}%', style: small)),
        Text(maturityText(loan)!, style: small),
      ]),
    ]);
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          color: _surfaceOf(context), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Expanded(
          child: Text(label,
              style: TextStyle(
                  color: colors.secondaryText, fontWeight: FontWeight.w500)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(value,
              textAlign: TextAlign.end,
              style: TextStyle(
                  color: colors.primaryText, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.payment});

  final PaymentHistoryDTO payment;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final accent = _accentOf(context);
    final date = DateTime.tryParse(payment.paymentDate);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.15),
            _looksDark(context)
                ? Colors.black.withValues(alpha: 0.4)
                : Colors.white,
          ],
        ),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              accent.withValues(alpha: 0.8),
              accent.withValues(alpha: 0.2),
            ]),
          ),
          child:
              const Icon(Icons.payments_rounded, color: Colors.black, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(formatMoney(payment.amount),
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colors.primaryText)),
                if (date != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: accent.withValues(alpha: 0.3)),
                    ),
                    child: Text(formatDate(date),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: accent)),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
                context.texts.paymentSplit(loanMoney(payment.principalPaid),
                    loanMoney(payment.interestPaid)),
                style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          ]),
        ),
      ]),
    );
  }
}
