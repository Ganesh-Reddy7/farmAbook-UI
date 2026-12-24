import 'dart:convert';
import 'dart:typed_data';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/market_admin_service.dart';
import '../models/listing.dart';
import '../models/market_admin.dart';
import '../models/market_enums.dart';
import '../models/market_order.dart';
import '../models/market_page.dart';
import '../providers/market_providers.dart';
import '../widgets/listing_card.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_photo.dart';
import '../widgets/market_widgets.dart';
import '../widgets/paged_list.dart';
import 'listing_screen.dart';
import 'order_forms.dart';
import 'order_screen.dart';

/// Things of one kind that wait for a decision, oldest first.
class _Queue<T> extends ConsumerWidget {
  const _Queue(
      {required this.title, required this.load, required this.itemBuilder});

  final String title;
  final Future<List<T>> Function(MarketAdminService) load;
  final Widget Function(T) itemBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ProfilePage(
        title: title,
        child: PagedList<T>(
          query: title,
          // The backend sends the first ones. More come after these are done.
          load: (_) async =>
              MarketPage(await load(ref.read(marketAdminServiceProvider))),
          emptyIcon: Icons.check_circle_outline,
          emptyMessage: context.texts.adminNothing,
          itemBuilder: itemBuilder,
        ),
      );
}

Future<void> _run(BuildContext context, WidgetRef ref,
        Future<void> Function(MarketAdminService) action) =>
    runMarketAction(
        context, ref, () => action(ref.read(marketAdminServiceProvider)));

Future<String?> _askReason(BuildContext context, String title) {
  final texts = context.texts;
  return askMarketText(context,
      title: title,
      label: texts.adminReason,
      confirmLabel: title,
      check: (text) => text.isEmpty ? texts.marketFieldNeeded : null);
}

class _Pair extends StatelessWidget {
  const _Pair(this.left, this.right);

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(children: [
          Expanded(child: left),
          const SizedBox(width: 8),
          Expanded(child: right),
        ]),
      );
}

class _OpenOrder extends StatelessWidget {
  const _OpenOrder(this.orderId, {this.number});

  final String orderId;
  final int? number;

  @override
  Widget build(BuildContext context) => TextButton(
        style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: appColorsOf(context).accent),
        onPressed: () =>
            openMarketPage(context, OrderScreen(id: orderId, admin: true)),
        child: Text(number == null
            ? context.texts.adminOpenOrder
            : context.texts.marketOrderNumber('$number')),
      );
}

class VerificationQueue extends ConsumerWidget {
  const VerificationQueue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    return _Queue<VerificationRequest>(
      title: texts.adminVerifications,
      load: (service) => service.getVerifications(),
      itemBuilder: (request) => SurfaceCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DetailRow(texts.name, request.name, bold: true),
          DetailRow(texts.phoneNumber, request.phone,
              icon: Icons.call, onTap: () => callPhone(context, request.phone)),
          if (request.buyerType != null)
            DetailRow(texts.marketBuyerType, request.buyerType!.label(texts)),
          if (request.address != null)
            DetailRow(texts.address, request.address!),
          DetailRow(texts.marketDocumentType,
              request.document?.label(texts) ?? ''),
          const SizedBox(height: 8),
          PhotoBox(photo: base64Decode(request.image), size: 160),
          _Pair(
            MarketButton(
                label: texts.marketReject,
                danger: true,
                onPressed: () async {
                  final note = await _askReason(context, texts.marketReject);
                  if (note == null || !context.mounted) return;
                  await _run(
                      context, ref, (s) => s.reject(request.userId, note));
                }),
            MarketButton(
                label: texts.adminApprove,
                primary: true,
                onPressed: () =>
                    _run(context, ref, (s) => s.approve(request.userId))),
          ),
        ]),
      ),
    );
  }
}

class PaymentQueue extends ConsumerWidget {
  const PaymentQueue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    return _Queue<MarketPayment>(
      title: texts.adminPayments,
      load: (service) => service.getPayments(),
      itemBuilder: (payment) => SurfaceCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DetailRow(payment.buyerName, formatMoney(payment.amount), bold: true),
          DetailRow(texts.marketReference, payment.reference, bold: true),
          if (payment.submittedAt != null)
            DetailRow(texts.date, formatDateTime(payment.submittedAt!)),
          _OpenOrder(payment.orderId, number: payment.orderNumber),
          _Pair(
            MarketButton(
                label: texts.adminNotFound,
                danger: true,
                onPressed: () async {
                  final note = await _askReason(context, texts.adminNotFound);
                  if (note == null || !context.mounted) return;
                  await _run(
                      context, ref, (s) => s.rejectPayment(payment.id, note));
                }),
            MarketButton(
                label: texts.adminPaymentArrived,
                primary: true,
                onPressed: () async {
                  final yes = await confirm(context,
                      title: texts
                          .adminPaymentArrivedQ(formatMoney(payment.amount)),
                      message:
                          texts.adminPaymentArrivedText(payment.reference),
                      confirmLabel: texts.adminPaymentArrived);
                  if (!yes || !context.mounted) return;
                  await _run(context, ref, (s) => s.confirmPayment(payment.id));
                }),
          ),
        ]),
      ),
    );
  }
}

class PayoutQueue extends ConsumerWidget {
  const PayoutQueue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    return _Queue<MarketPayout>(
      title: texts.adminPayouts,
      load: (service) => service.getPayouts(),
      itemBuilder: (payout) => SurfaceCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DetailRow(payout.payeeName, formatMoney(payout.amount), bold: true),
          DetailRow(texts.marketUpiId, payout.upiId ?? texts.adminNoUpi,
              color: payout.upiId == null ? Colors.orange : null),
          Row(children: [
            MarketTag(
                payout.kind == PayoutKind.farmer
                    ? texts.adminPayoutFarmer
                    : texts.adminPayoutRefund,
                color: payout.kind == PayoutKind.farmer
                    ? Colors.green
                    : Colors.orange),
            const Spacer(),
            _OpenOrder(payout.orderId, number: payout.orderNumber),
          ]),
          MarketButton(
              label: texts.adminMarkPaid,
              primary: true,
              onPressed: () async {
                final reference = await askMarketText(context,
                    title: texts.adminMarkPaid,
                    label: texts.marketReference,
                    confirmLabel: texts.save,
                    check: (text) => checkReference(texts, text));
                if (reference == null || !context.mounted) return;
                await _run(
                    context, ref, (s) => s.markPaid(payout.id, reference));
              }),
        ]),
      ),
    );
  }
}

class DisputeQueue extends ConsumerWidget {
  const DisputeQueue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    return _Queue<Dispute>(
      title: texts.adminDisputes,
      load: (service) => service.getDisputes(),
      itemBuilder: (dispute) => SurfaceCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(dispute.reason.label(texts),
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
          Text(texts.marketReportedBy(dispute.openedBy),
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          const SizedBox(height: 6),
          Text(dispute.description,
              style: TextStyle(fontSize: 14, color: colors.primaryText)),
          Align(
              alignment: Alignment.centerLeft,
              child: _OpenOrder(dispute.orderId)),
          MarketButton(
              label: texts.adminDecision,
              primary: true,
              onPressed: () => showMarketSheet<void>(
                  context,
                  texts.adminDecision,
                  (_) => _DecisionForm(orderId: dispute.orderId))),
        ]),
      ),
    );
  }
}

class _DecisionForm extends ConsumerStatefulWidget {
  const _DecisionForm({required this.orderId});

  final String orderId;

  @override
  ConsumerState<_DecisionForm> createState() => _DecisionFormState();
}

class _DecisionFormState extends ConsumerState<_DecisionForm> {
  final _form = GlobalKey<FormState>();
  final _refund = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _refund.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTextField(
            label: texts.adminRefundAmount,
            icon: Icons.currency_rupee,
            controller: _refund,
            decimal: true,
            validator: (text) => parseAmount(text, min: 0) == null
                ? texts.marketEnterNumber
                : null),
        const SizedBox(height: 14),
        AppTextField(
            label: texts.adminReason,
            icon: Icons.notes,
            controller: _reason,
            maxLength: 500,
            maxLines: 5,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.marketFieldNeeded : null),
        const SizedBox(height: 18),
        MarketButton(
            label: texts.adminResolve,
            primary: true,
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
              final done = await runMarketAction(
                  context,
                  ref,
                  () => ref.read(marketAdminServiceProvider).resolve(
                      widget.orderId,
                      parseAmount(_refund.text, min: 0)!,
                      _reason.text.trim()));
              if (done && context.mounted) Navigator.pop(context);
            }),
      ]),
    );
  }
}

class InspectionQueue extends ConsumerWidget {
  const InspectionQueue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    return _Queue<Listing>(
      title: texts.adminInspections,
      load: (service) => service.getInspections(),
      itemBuilder: (listing) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListingCard(
                listing: listing,
                onTap: () =>
                    openMarketPage(context, ListingScreen(id: listing.id))),
            MarketButton(
                label: texts.adminReport,
                primary: true,
                onPressed: () => showMarketSheet<void>(context,
                    listing.title, (_) => _InspectionForm(listing: listing))),
            const SizedBox(height: 18),
          ]),
    );
  }
}

class _InspectionForm extends ConsumerStatefulWidget {
  const _InspectionForm({required this.listing});

  final Listing listing;

  @override
  ConsumerState<_InspectionForm> createState() => _InspectionFormState();
}

class _InspectionFormState extends ConsumerState<_InspectionForm> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  bool? _passed;
  Uint8List? _photo;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MarketChips<bool>(
            values: const [true, false],
            label: (passed) => passed ? texts.adminPassed : texts.adminFailed,
            selected: _passed,
            onSelected: (passed) => setState(() => _passed = passed)),
        const SizedBox(height: 14),
        AppTextField(
            label: texts.adminReport,
            icon: Icons.notes,
            controller: _note,
            maxLength: 500,
            maxLines: 5,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.marketFieldNeeded : null),
        const SizedBox(height: 14),
        PhotoField(
            label: texts.marketAddPhoto,
            photo: _photo,
            onChanged: (photo) => setState(() => _photo = photo)),
        const SizedBox(height: 18),
        if (_passed != null)
          MarketButton(
              label: texts.save,
              primary: true,
              onPressed: () async {
                if (!_form.currentState!.validate()) return;
                final done = await runMarketAction(
                    context,
                    ref,
                    () => ref.read(marketAdminServiceProvider).saveInspection(
                        widget.listing.id,
                        passed: _passed!,
                        note: _note.text.trim(),
                        photo: _photo));
                if (done && context.mounted) Navigator.pop(context);
              }),
      ]),
    );
  }
}
