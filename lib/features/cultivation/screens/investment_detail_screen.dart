import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/investment.dart';
import '../providers/investment_providers.dart';
import '../providers/report_providers.dart';

/// context.texts.paid or "₹500 unpaid"
class PaymentLabel extends StatelessWidget {
  const PaymentLabel({super.key, required this.investment, this.textAlign});

  final Investment investment;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    investment.isPaid ? context.texts.paid : context.texts.amountUnpaid(formatMoney(investment.unpaid)),
    textAlign: textAlign,
    style: TextStyle(
      fontSize: 13,
      color: investment.isPaid ? Colors.green : Colors.redAccent,
    ),
  );
}

/// One investment with its workers.
class InvestmentDetailScreen extends ConsumerStatefulWidget {
  const InvestmentDetailScreen({super.key, required this.investment});

  final Investment investment;

  @override
  ConsumerState<InvestmentDetailScreen> createState() =>
      _InvestmentDetailScreenState();
}

class _InvestmentDetailScreenState
    extends ConsumerState<InvestmentDetailScreen> {
  late Investment _investment = widget.investment;

  /// Null until loaded.
  List<Worker>? _workers;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadWorkers();
  }

  Future<void> _loadWorkers() async {
    try {
      final workers = await ref
          .read(investmentServiceProvider)
          .getWorkers(_investment.id);
      if (mounted) setState(() => _workers = workers);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Runs a payment change, then reloads what the backend calculated from it.
  Future<void> _update(Future<void> Function() change) async {
    setState(() => _busy = true);
    final service = ref.read(investmentServiceProvider);
    try {
      await change();
      refreshMoney(ref);
      final (investment, workers) = await (
        service.getInvestment(_investment.id),
        service.getWorkers(_investment.id),
      ).wait;
      if (!mounted) return;
      setState(() {
        _investment = investment;
        _workers = workers;
      });
    } on ParallelWaitError {
      if (mounted) {
        showMessage(
          context,
          context.texts.savedNotReloaded,
        );
      }
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final agreed = await confirm(
      context,
      title: context.texts.removeInvestmentTitle,
      message:
          context.texts.removeInvestmentText(
              _investment.description, formatMoney(_investment.amount)),
      confirmLabel: context.texts.remove,
    );
    if (!agreed || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(investmentServiceProvider).delete(_investment.id);
      refreshMoney(ref);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final service = ref.read(investmentServiceProvider);
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text(
          context.texts.investment,
          style: TextStyle(
            color: colors.primaryText,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: context.texts.removeInvestment,
            icon: const Icon(Icons.delete_outline),
            onPressed: _busy ? null : _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _investment.description,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _details(),
            style: TextStyle(fontSize: 13, color: colors.secondaryText),
          ),
          const SizedBox(height: 12),
          Text(
            formatMoney(_investment.amount),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.primaryText,
            ),
          ),
          PaymentLabel(investment: _investment),
          const SizedBox(height: 16),
          AppSaveButton(
            label: _investment.isPaid ? context.texts.markAsUnpaid : context.texts.markAsPaid,
            saving: _busy,
            onPressed: () => _update(
              () => service.setPaid(_investment.id, !_investment.isPaid),
            ),
          ),
          const SizedBox(height: 16),
          ..._workerList(),
        ],
      ),
    );
  }

  String _details() => [
    if (_investment.cropName != null) _investment.cropName!,
    if (_investment.season != null && _investment.cropYear != null)
      '${_investment.season!.label(context.texts)} '
          '${financialYearLabel(_investment.cropYear!)}',
    if (_investment.date != null) formatDate(_investment.date!),
  ].join(' · ');

  List<Widget> _workerList() {
    final colors = appColorsOf(context);
    final workers = _workers;
    if (workers == null) {
      return [
        if (_error == null)
          const Center(child: CircularProgressIndicator())
        else
          StateMessage(
            icon: Icons.cloud_off,
            message: apiErrorText(_error!),
            actionLabel: context.texts.tryAgain,
            onAction: () {
              setState(() => _error = null);
              _loadWorkers();
            },
          ),
      ];
    }
    if (workers.isEmpty) return const [];
    return [
      Text(
        context.texts.workersCount(workers.length),
        style: TextStyle(fontSize: 14, color: colors.secondaryText),
      ),
      for (final worker in workers)
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: Colors.green,
          title: Text(
            worker.name,
            style: TextStyle(fontSize: 15, color: colors.primaryText),
          ),
          subtitle: Text(
            [
              if (worker.role?.isNotEmpty ?? false) worker.role!,
              formatMoney(worker.wage),
              worker.isPaid ? context.texts.paid : context.texts.unpaid,
            ].join(' · '),
            style: TextStyle(fontSize: 13, color: colors.secondaryText),
          ),
          value: worker.isPaid,
          onChanged: _busy
              ? null
              : (paid) => _update(
                  () => ref
                      .read(investmentServiceProvider)
                      .setWorkerPaid(worker.id, paid),
                ),
        ),
    ];
  }
}
