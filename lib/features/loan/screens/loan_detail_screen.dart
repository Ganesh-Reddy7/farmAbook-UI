import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/money_figures.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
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
  bool _closing = false;

  Future<void> _addPayment(LentLoanDTO loan) async {
    final after = await showAddPaymentSheet(context, loan);
    if (after == null || !mounted) return;
    showMessage(
      context,
      after.closed
          ? 'Payment saved. The loan is paid back and closed.'
          : 'Payment saved',
    );
  }

  Future<void> _close(LentLoanDTO loan) async {
    final sure = await confirm(
      context,
      title: 'Close this loan?',
      message:
          '${loanMoney(loan.totalDue)} is still due. Closing marks the '
          'loan as settled without recording a payment. It cannot be reopened.',
      confirmLabel: 'Close loan',
    );
    if (!sure || !mounted) return;
    setState(() => _closing = true);
    try {
      await ref.read(loanServiceProvider).closeLoan(loan.id!);
      refreshLoans(ref);
      if (!mounted) return;
      showMessage(context, 'Loan closed');
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    }
    if (mounted) setState(() => _closing = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final loan =
        ref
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
        title: Text(
          loan.name,
          style: TextStyle(
            color: colors.primaryText,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      bottomNavigationBar: loan.closed ? null : _actions(loan),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _amountDue(loan),
          MoneyFigures(
            figures: [
              (
                'Principal',
                loanMoney(loan.amountLeft),
                loanColor(lent: loan.lent),
              ),
              ('Interest', loanMoney(loan.interestDue), Colors.orange),
              ('Paid', loanMoney(loan.amountPaid ?? 0), Colors.blue),
            ],
          ),
          if (!loan.closed && loan.maturesOn != null) _MaturityBar(loan: loan),
          const SectionTitle('Payments'),
          ..._payments(loan),
          const SectionTitle('Details'),
          _LoanFacts(loan: loan),
        ],
      ),
    );
  }

  Widget _amountDue(LentLoanDTO loan) {
    final colors = appColorsOf(context);
    final kind = loan.lent ? 'Money you lent' : 'Money you owe';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Text(
            loan.closed ? '$kind · Closed' : '$kind · Total today',
            style: TextStyle(fontSize: 14, color: colors.secondaryText),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              loanMoney(loan.closed ? loan.principal ?? 0 : loan.totalDue),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: loan.closed
                    ? colors.secondaryText
                    : loanColor(lent: loan.lent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions(LentLoanDTO loan) {
    final colors = appColorsOf(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _closing ? null : () => _close(loan),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primaryText,
                  side: BorderSide(color: colors.border),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Close loan'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppSaveButton(
                label: 'Add payment',
                saving: _closing,
                onPressed: () => _addPayment(loan),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _payments(LentLoanDTO loan) {
    final colors = appColorsOf(context);
    final id = loan.id;
    if (id == null) return const [];
    return ref
        .watch(loanPaymentsProvider(id))
        .when(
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
              actionLabel: 'Try again',
              onAction: () => ref.invalidate(loanPaymentsProvider(id)),
            ),
          ],
          data: (payments) => payments.isEmpty
              ? [
                  Text(
                    'No payments yet.',
                    style: TextStyle(fontSize: 14, color: colors.secondaryText),
                  ),
                ]
              : [
                  for (final payment
                      in [...payments]..sort(
                        (a, b) => b.paymentDate == a.paymentDate
                            ? b.id.compareTo(a.id)
                            : b.paymentDate.compareTo(a.paymentDate),
                      ))
                    _PaymentCard(payment: payment),
                ],
        );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.payment});

  final PaymentHistoryDTO payment;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final date = DateTime.tryParse(payment.paymentDate);
    return SurfaceCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date == null ? 'No date' : formatDate(date),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Interest ${loanMoney(payment.interestPaid)} · '
                  'Principal ${loanMoney(payment.principalPaid)}',
                  style: TextStyle(fontSize: 13, color: colors.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            formatMoney(payment.amount),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }
}

/// How much of the current maturity period has passed.
class _MaturityBar extends StatelessWidget {
  const _MaturityBar({required this.loan});

  final LentLoanDTO loan;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final end = loan.maturesOn!;
    final start = DateTime(
      end.year - (loan.maturityPeriodYears ?? 1),
      end.month,
      end.day,
    );
    final passed =
        DateTime.now().difference(start).inHours /
        end.difference(start).inHours;
    final color = loan.maturesSoon ? Colors.orange : Colors.green;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: passed.clamp(0.0, 1.0),
              color: color,
              backgroundColor: colors.border,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            maturityText(loan)!,
            style: TextStyle(
              fontSize: 13,
              color: loan.maturesSoon ? Colors.orange : colors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanFacts extends StatelessWidget {
  const _LoanFacts({required this.loan});

  final LentLoanDTO loan;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    String date(DateTime? value) => value == null ? '–' : formatDate(value);
    final years = loan.maturityPeriodYears ?? 0;
    final description = loan.description?.trim() ?? '';
    final withInterest = loan.updatedPrincipal;
    final facts = [
      ('Original amount', formatMoney(loan.principal ?? 0)),
      if (withInterest != null && withInterest != loan.principal)
        ('Principal with added interest', loanMoney(withInterest)),
      ('Interest rate', '${formatNumber(loan.interestRate ?? 0)}% a month'),
      ('Start date', date(loan.startedOn)),
      if (years > 0)
        ('Maturity period', '$years ${years == 1 ? 'year' : 'years'}'),
      if (!loan.closed && loan.maturesOn != null)
        ('Maturity date', date(loan.maturesOn)),
      if (loan.closed) ('Closed on', date(loan.closedOn)),
      if (loan.closed && loan.finalInterest != null)
        ('Interest at closing', loanMoney(loan.finalInterest!)),
      if (description.isNotEmpty) ('Description', description),
    ];
    return SurfaceCard(
      child: Column(
        children: [
          for (final (index, (label, value)) in facts.indexed) ...[
            if (index > 0) Divider(height: 20, color: colors.border),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 14, color: colors.secondaryText),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 14, color: colors.primaryText),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
