import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:farmabook/theme/app_colors.dart';
import '../models/tractor_labels.dart';

class PaymentDetailsPage extends ConsumerStatefulWidget {
  final int activityId;
  final String title;
  final double totalAmount;
  final double amountReceived;
  final String date;
  final double acres;

  const PaymentDetailsPage({
    Key? key,
    required this.activityId,
    required this.title,
    required this.totalAmount,
    required this.amountReceived,
    required this.date,
    required this.acres,
  }) : super(key: key);

  @override
  ConsumerState<PaymentDetailsPage> createState() => _PaymentDetailsPageState();
}

class _PaymentDetailsPageState extends ConsumerState<PaymentDetailsPage> {
  final TextEditingController _paymentController = TextEditingController();
  bool _loading = false;

  double get remaining =>
      parseAmount('${widget.totalAmount - widget.amountReceived}') ?? 0;

  @override
  void dispose() {
    _paymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context, true),
        ),
        title: Text(
          clientLabel(widget.title),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: colors.text,
            fontSize: 20,
          ),
        ),
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32), // less the padding
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      _buildDetailsCard(colors),
                      const SizedBox(height: 20),

                      if (remaining <= 0) _buildFullyPaidCard(),
                      if (remaining > 0) _buildAddPaymentCard(colors, isDark),

                      const Spacer(),

                      if (remaining > 0) _buildClosePaymentButton(colors),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailsCard(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildRow(context.texts.acresWorked, context.texts.acresValue(formatNumber(widget.acres)), colors),
          _buildRow(context.texts.activityDate, widget.date, colors),
          const Divider(height: 24),
          _buildRow(context.texts.calcTotalAmount, formatMoney(widget.totalAmount), colors, bold: true),
          _buildRow(context.texts.amountReceivedLabel, formatMoney(widget.amountReceived), colors),
          _buildRow(
            context.texts.remainingAmount,
            formatMoney(remaining),
            colors,
            color: remaining > 0 ? Colors.orange.shade700 : Colors.green.shade700,
          ),
        ],
      ),
    );
  }

  Widget _buildFullyPaidCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              context.texts.fullyReceived,
              style: TextStyle(
                fontSize: 16,
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAddPaymentCard(AppColors colors, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.texts.addPaymentTitle,
              style: TextStyle(
                  color: colors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),

          TextField(
            controller: _paymentController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              _MaxAmountFormatter(remaining),
            ],
            decoration: InputDecoration(
              hintText: context.texts.enterAmount,
              prefixIcon: const Icon(Icons.currency_rupee),
              filled: true,
              fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text(context.texts.addPaymentTitle,
                  style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _loading ? null : _addPaymentAPI,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClosePaymentButton(AppColors colors) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.lock, color: Colors.white),
        label: Text(context.texts.closePaymentTitle,
            style: TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange.shade700,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: _loading ? null : _closePaymentAPI,
      ),
    );
  }

  Future<void> _addPaymentAPI() async {
    final amount = parseAmount(_paymentController.text);
    if (amount == null) {
      _showSnack(context.texts.validAmount, Colors.red);
      return;
    }
    await _pay(amount, context.texts.paymentAdded);
  }

  Future<void> _closePaymentAPI() async {
    final sure = await confirm(
      context,
      title: context.texts.closePaymentQ,
      message: context.texts
          .closePaymentText(formatMoney(remaining), clientLabel(widget.title)),
      confirmLabel: context.texts.closePayment,
    );
    if (sure && mounted) await _pay(remaining, context.texts.paymentClosed);
  }

  Future<void> _pay(double amount, String done) async {
    setState(() => _loading = true);
    try {
      await ref.read(tractorServiceProvider).addClosePayment(
          activityId: widget.activityId, paymentAmount: amount);
      if (!mounted) return;
      refreshTractor(ref);
      _showSnack(done, Colors.green);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showSnack(apiErrorText(e), Colors.red);
    }
  }

  Widget _buildRow(String title, String value, AppColors colors,
      {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(title,
                  style: TextStyle(color: colors.text.withOpacity(0.7)))),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              color: color ?? colors.text,
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }
}

class _MaxAmountFormatter extends TextInputFormatter {
  final double max;

  _MaxAmountFormatter(this.max);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;

    final value = double.tryParse(newValue.text) ?? 0;

    if (value > max) {
      return oldValue;
    }

    return newValue;
  }
}