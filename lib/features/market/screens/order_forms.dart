
import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/market_enums.dart';
import '../models/market_order.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_photo.dart';
import '../widgets/market_widgets.dart';

/// The bank's transaction numbers are letters and digits only.
String? checkReference(AppTexts texts, String? text) =>
    RegExp(r'^[A-Za-z0-9]{6,50}$').hasMatch((text ?? '').trim())
        ? null
        : texts.marketReferenceInvalid;

/// Where to pay, and the transaction number once it is done.
class PaymentForm extends ConsumerStatefulWidget {
  const PaymentForm(
      {super.key,
      required this.orderId,
      required this.orderNumber,
      required this.payTo,
      this.lastPayment});

  final String orderId;
  final int orderNumber;
  final PaymentInstructions payTo;

  /// Shown when it was not found on the account.
  final MarketPayment? lastPayment;

  @override
  ConsumerState<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<PaymentForm> {
  final _form = GlobalKey<FormState>();
  final _reference = TextEditingController();

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _openUpi() async {
    final payTo = widget.payTo;
    // UPI apps do not read "+" as a space
    final query = {
      'pa': payTo.upiId!,
      'pn': payTo.payeeName,
      'am': payTo.amount.toStringAsFixed(2),
      'cu': 'INR',
      'tn': '$appName ${widget.orderNumber}',
    }.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse('upi://pay?$query'),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      // reported below
    }
    if (!opened && mounted) showMessage(context, context.texts.marketUpiFailed);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final payTo = widget.payTo;
    final last = widget.lastPayment;
    if (payTo.upiId == null) {
      return Text(texts.marketNoPaymentSetup,
          style: const TextStyle(fontSize: 14, color: Colors.orange));
    }
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (last != null && last.status == PaymentStatus.rejected)
          Text(texts.marketPaymentRejected(last.note ?? ''),
              style: const TextStyle(fontSize: 14, color: Colors.redAccent)),
        DetailRow(texts.marketPayTo, payTo.payeeName),
        DetailRow(texts.marketUpiId, payTo.upiId!,
            icon: Icons.copy,
            onTap: () => Clipboard.setData(ClipboardData(text: payTo.upiId!))),
        DetailRow(texts.total, formatMoney(payTo.amount), bold: true),
        const SizedBox(height: 6),
        MarketButton(
            label: texts.marketOpenUpi,
            icon: Icons.open_in_new,
            onPressed: _openUpi),
        const SizedBox(height: 14),
        AppTextField(
            label: texts.marketReference,
            icon: Icons.tag,
            controller: _reference,
            maxLength: 50,
            validator: (text) => checkReference(texts, text)),
        const SizedBox(height: 10),
        MarketButton(
          label: texts.marketIPaid,
          primary: true,
          onPressed: () async {
            if (!_form.currentState!.validate()) return;
            await runMarketAction(
                context,
                ref,
                () => ref
                    .read(marketServiceProvider)
                    .submitPayment(widget.orderId, _reference.text.trim()),
                done: texts.marketPaymentSent);
          },
        ),
      ]),
    );
  }
}

/// Vehicle and driver for the whole order. In a sheet.
class PickupForm extends ConsumerStatefulWidget {
  const PickupForm({super.key, required this.orderId, this.shipment});

  final String orderId;
  final Shipment? shipment;

  @override
  ConsumerState<PickupForm> createState() => _PickupFormState();
}

class _PickupFormState extends ConsumerState<PickupForm> {
  final _form = GlobalKey<FormState>();
  late final _vehicle =
      TextEditingController(text: widget.shipment?.vehicleNumber);
  late final _driver = TextEditingController(text: widget.shipment?.driverName);
  late final _phone = TextEditingController(text: widget.shipment?.driverPhone);
  late DateTime? _date = widget.shipment?.pickupDate;
  bool _saving = false;

  @override
  void dispose() {
    _vehicle.dispose();
    _driver.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final date = _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: date == null || date.isBefore(now) ? now : date,
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final texts = context.texts;
    if (!_form.currentState!.validate()) return;
    if (_date == null) return _chooseDate();
    setState(() => _saving = true);
    final done = await runMarketAction(
        context,
        ref,
        () => ref.read(marketServiceProvider).schedulePickup(
            widget.orderId,
            Shipment(
                pickupDate: _date!,
                vehicleNumber: _vehicle.text.trim(),
                driverName: _driver.text.trim(),
                driverPhone: _phone.text.trim())),
        done: texts.marketPickupSaved);
    if (!mounted) return;
    setState(() => _saving = false);
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    String? needed(String? text) =>
        (text ?? '').trim().isEmpty ? texts.marketFieldNeeded : null;
    const gap = SizedBox(height: 14);
    return Form(
      key: _form,
      child: Column(children: [
        AppTapField(
            label: texts.marketPickupDate,
            icon: Icons.event_outlined,
            value: _date == null ? null : formatDate(_date!),
            onTap: _chooseDate),
        gap,
        AppTextField(
            label: texts.marketVehicleNumber,
            icon: Icons.local_shipping_outlined,
            controller: _vehicle,
            maxLength: 20,
            validator: needed),
        gap,
        AppTextField(
            label: texts.marketDriverName,
            icon: Icons.person_outline,
            controller: _driver,
            validator: needed),
        gap,
        AppTextField(
            label: texts.marketDriverPhone,
            icon: Icons.call_outlined,
            controller: _phone,
            maxLength: 10,
            keyboardType: TextInputType.phone,
            validator: (text) =>
                RegExp(r'^[6-9]\d{9}$').hasMatch((text ?? '').trim())
                    ? null
                    : texts.marketPhoneInvalid),
        const SizedBox(height: 18),
        AppSaveButton(label: texts.save, saving: _saving, onPressed: _save),
      ]),
    );
  }
}

/// Stars and a comment for one farmer. In a sheet.
class RatingForm extends ConsumerStatefulWidget {
  const RatingForm({super.key, required this.orderId, required this.item});

  final String orderId;
  final OrderItem item;

  @override
  ConsumerState<RatingForm> createState() => _RatingFormState();
}

class _RatingFormState extends ConsumerState<RatingForm> {
  final _comment = TextEditingController();
  int _stars = 0;
  bool _saving = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final done = await runMarketAction(
        context,
        ref,
        () => ref.read(marketServiceProvider).rate(
            widget.orderId, widget.item.id, _stars, _comment.text.trim()),
        done: context.texts.marketRated);
    if (!mounted) return;
    setState(() => _saving = false);
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: texts.marketStarsLabel('$i'),
            iconSize: 36,
            color: Colors.amber,
            icon: Icon(
                i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded),
            onPressed: () => setState(() => _stars = i),
          ),
      ]),
      const SizedBox(height: 10),
      AppTextField(
          label: texts.marketMessage,
          icon: Icons.chat_bubble_outline,
          controller: _comment,
          maxLength: 500,
          maxLines: 4),
      const SizedBox(height: 18),
      if (_stars > 0)
        AppSaveButton(
            label: texts.marketRate, saving: _saving, onPressed: _save),
    ]);
  }
}

/// Stops the order until an admin has decided.
class ProblemScreen extends ConsumerStatefulWidget {
  const ProblemScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ProblemScreen> createState() => _ProblemScreenState();
}

class _ProblemScreenState extends ConsumerState<ProblemScreen> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  var _reason = DisputeReason.quality;
  Uint8List? _photo;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final done = await runMarketAction(
        context,
        ref,
        () => ref.read(marketServiceProvider).reportProblem(
            widget.orderId, _reason, _text.text.trim(), _photo),
        done: context.texts.marketProblemSent);
    if (!mounted) return;
    setState(() => _saving = false);
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    const gap = SizedBox(height: 14);
    return ProfilePage(
      title: texts.marketReportProblem,
      child: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          AppSelectField<DisputeReason>(
              label: texts.marketProblemWhat,
              icon: Icons.report_problem_outlined,
              items: DisputeReason.values,
              itemLabel: (reason) => reason.label(texts),
              value: _reason,
              onChanged: (reason) => setState(() => _reason = reason)),
          gap,
          AppTextField(
              label: texts.marketProblemText,
              icon: Icons.notes,
              controller: _text,
              maxLength: 1000,
              maxLines: 6,
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? texts.marketFieldNeeded : null),
          gap,
          PhotoField(
              label: texts.marketAddPhoto,
              photo: _photo,
              onChanged: (photo) => setState(() => _photo = photo)),
          const SizedBox(height: 20),
          AppSaveButton(
              label: texts.marketReportProblem,
              saving: _saving,
              onPressed: _send),
        ]),
      ),
    );
  }
}
