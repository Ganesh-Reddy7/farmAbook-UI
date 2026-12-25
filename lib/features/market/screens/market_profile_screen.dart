import 'dart:typed_data';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_enums.dart';
import '../models/market_profile.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_photo.dart';
import '../widgets/market_widgets.dart';
import '../widgets/region_fields.dart';

/// Name, address and payment details for trading, and the verification.
class MarketProfileScreen extends ConsumerWidget {
  const MarketProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(marketProfileProvider);
    return ProfilePage(
      title: context.texts.marketProfile,
      child: MarketAsync(
        value: profile,
        onRetry: () => ref.invalidate(marketProfileProvider),
        builder: (profile) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _ProfileForm(profile: profile),
            if (profile.exists) ...[
              const SizedBox(height: 10),
              _Verification(profile: profile),
            ],
          ]),
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final MarketProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.displayName);
  late final _address = TextEditingController(text: widget.profile.address);
  late final _upi = TextEditingController(text: widget.profile.upiId);
  late BuyerType? _type = widget.profile.buyerType;
  late var _region = widget.profile.region;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _upi.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final texts = context.texts;
    if (!_form.currentState!.validate()) return;
    if (_region.district == null) {
      return showMessage(context, texts.marketDistrictNeeded);
    }
    setState(() => _saving = true);
    await runMarketAction(
        context,
        ref,
        () => ref.read(marketServiceProvider).saveProfile(
            name: _name.text.trim(),
            buyerType: _type,
            address: _address.text.trim(),
            districtId: _region.district!.id,
            upiId: _upi.text.trim()),
        done: texts.marketProfileSaved);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    String? needed(String? text) =>
        (text ?? '').trim().isEmpty ? texts.marketFieldNeeded : null;
    const gap = SizedBox(height: 14);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(texts.marketProfileHint,
            style: TextStyle(
                fontSize: 14, color: appColorsOf(context).secondaryText)),
        const SizedBox(height: 16),
        AppTextField(
            label: texts.marketNameLabel,
            icon: Icons.person_outline,
            controller: _name,
            maxLength: 150,
            validator: needed),
        gap,
        AppSelectField<BuyerType>(
            label: texts.marketBuyerTypeOptional,
            icon: Icons.storefront,
            items: BuyerType.values,
            itemLabel: (type) => type.label(texts),
            value: _type,
            onChanged: (type) => setState(() => _type = type),
            onClear: () => setState(() => _type = null)),
        gap,
        AppTextField(
            label: texts.address,
            icon: Icons.home_outlined,
            controller: _address,
            maxLength: 500,
            maxLines: 3,
            validator: needed),
        gap,
        RegionFields(
            region: _region,
            canClear: false,
            onChanged: (region) => setState(() => _region = region)),
        gap,
        AppTextField(
            label: texts.marketUpiOptional,
            icon: Icons.account_balance_wallet_outlined,
            controller: _upi,
            keyboardType: TextInputType.emailAddress,
            validator: (text) {
              final upi = (text ?? '').trim();
              return upi.isEmpty ||
                      RegExp(r'^[A-Za-z0-9._-]{2,64}@[A-Za-z0-9.-]{2,34}$')
                          .hasMatch(upi)
                  ? null
                  : texts.marketUpiInvalid;
            }),
        const SizedBox(height: 18),
        AppSaveButton(label: texts.save, saving: _saving, onPressed: _save),
      ]),
    );
  }
}

class _Verification extends ConsumerStatefulWidget {
  const _Verification({required this.profile});

  final MarketProfile profile;

  @override
  ConsumerState<_Verification> createState() => _VerificationState();
}

class _VerificationState extends ConsumerState<_Verification> {
  VerificationDocument? _type;
  Uint8List? _photo;
  bool _saving = false;

  Future<void> _send() async {
    setState(() => _saving = true);
    final done = await runMarketAction(context, ref,
        () => ref.read(marketServiceProvider).sendDocument(_type!, _photo!));
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (done) _photo = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final profile = widget.profile;
    final (text, color, icon) = switch (profile.status) {
      VerificationStatus.notSubmitted =>
        (texts.verificationNone, colors.primaryText, Icons.info_outline),
      VerificationStatus.pending =>
        (texts.verificationPending, Colors.orange, Icons.hourglass_top),
      VerificationStatus.verified =>
        (texts.verificationDone, Colors.green, Icons.verified),
      VerificationStatus.rejected => (
          texts.verificationRejected(profile.note ?? ''),
          Colors.redAccent,
          Icons.error_outline
        ),
    };
    final canSend = profile.status == VerificationStatus.notSubmitted ||
        profile.status == VerificationStatus.rejected;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(texts.marketVerification),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text, style: TextStyle(fontSize: 14, color: color))),
      ]),
      if (canSend) ...[
        const SizedBox(height: 14),
        AppSelectField<VerificationDocument>(
            label: texts.marketDocumentType,
            icon: Icons.badge_outlined,
            items: VerificationDocument.values,
            itemLabel: (type) => type.label(texts),
            value: _type,
            onChanged: (type) => setState(() => _type = type)),
        const SizedBox(height: 14),
        PhotoField(
            label: texts.marketDocumentPhoto,
            photo: _photo,
            onChanged: (photo) => setState(() => _photo = photo)),
        const SizedBox(height: 6),
        Text(texts.marketDocumentHint,
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        const SizedBox(height: 14),
        if (_type != null && _photo != null)
          AppSaveButton(
              label: texts.marketSendDocument,
              saving: _saving,
              onPressed: _send),
      ],
    ]);
  }
}
