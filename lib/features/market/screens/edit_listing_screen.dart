import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/cultivation/models/crop_option.dart';
import 'package:farmabook/features/cultivation/screens/select_crop_screen.dart';
import 'package:farmabook/features/location/models/location_option.dart';
import 'package:farmabook/features/location/widgets/village_picker.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/listing.dart';
import '../models/market_enums.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_widgets.dart';

/// Puts a crop on sale, or changes [detail]. Closes with the listing's id.
class EditListingScreen extends ConsumerStatefulWidget {
  const EditListingScreen({super.key, this.detail, this.crop});

  final ListingDetail? detail;

  /// Already chosen for a new listing.
  final CropOption? crop;

  @override
  ConsumerState<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends ConsumerState<EditListingScreen> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.detail?.listing;

  TextEditingController _field(String? text) =>
      TextEditingController(text: text ?? '');
  String? _number(double? value) =>
      value == null || value == 0 ? null : formatNumber(value);

  late final _variety = _field(_old?.variety);
  late final _quantity = _field(_number(_old?.quantity));
  late final _minOrder = _field(_number(_old?.minOrder));
  late final _price = _field(_number(_old?.price));
  late final _moisture = _field(_number(widget.detail?.moisture));
  late final _description = _field(widget.detail?.description);

  late CropOption? _crop =
      _old == null ? widget.crop : CropOption(id: _old.cropId, name: _old.cropName);
  late QualityGrade? _grade = _old?.grade;
  late bool _negotiable = _old?.negotiable ?? true;
  late bool _organic = _old?.organic ?? false;
  late DateTime? _harvested = widget.detail?.harvestDate;
  late DateTime _availableFrom = _old?.availableFrom ?? DateTime.now();
  bool _otherVillage = false;
  LocationOption? _village;
  bool _saving = false;

  @override
  void dispose() {
    for (final field in [
      _variety, _quantity, _minOrder, _price, _moisture, _description //
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseCrop() async {
    final crop =
        await openMarketPage<CropOption>(context, const SelectCropScreen());
    if (crop != null && mounted) setState(() => _crop = crop);
  }

  Future<void> _chooseDate(
      DateTime? current, ValueChanged<DateTime> onChanged,
      {bool past = false}) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: past ? now : DateTime(now.year + 1, now.month, now.day),
    );
    if (date != null && mounted) setState(() => onChanged(date));
  }

  Future<void> _save() async {
    final texts = context.texts;
    if (_crop == null) return showMessage(context, texts.marketCropNeeded);
    if (!_form.currentState!.validate()) {
      return showMessage(context, texts.marketCheckFields);
    }
    if (_grade == null) return showMessage(context, texts.marketGradeNeeded);
    if (_otherVillage && _village == null) {
      return showMessage(context, texts.errorNoVillage);
    }
    setState(() => _saving = true);
    Listing? saved;
    final done = await runMarketAction(context, ref, () async {
      saved = await ref.read(marketServiceProvider).saveListing({
        'cropId': _crop!.id,
        'variety': _variety.text.trim(),
        'quantity': parseAmount(_quantity.text),
        'minOrderQuantity': parseAmount(_minOrder.text),
        'price': parseAmount(_price.text),
        'negotiable': _negotiable,
        'grade': _grade!.json,
        'moisture': double.tryParse(_moisture.text.trim()),
        'organic': _organic,
        'harvestDate': _harvested == null ? null : apiDate(_harvested!),
        'availableFrom': apiDate(_availableFrom),
        'description': _description.text.trim(),
        // Left out, the backend takes the farmer's village or keeps the old one
        'villageId': _otherVillage ? _village!.id : null,
      }, id: _old?.id);
    }, done: _old == null ? texts.marketListingSaved : null);
    if (!mounted) return;
    setState(() => _saving = false);
    if (done) Navigator.pop(context, saved!.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    const gap = SizedBox(height: 14);
    String? amount(String? text) =>
        parseAmount(text) == null ? texts.marketEnterNumber : null;
    Widget option(String text, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(text,
              style: TextStyle(fontSize: 15, color: colors.primaryText)),
          activeThumbColor: colors.accent,
          value: value,
          onChanged: (on) => setState(() => onChanged(on)),
        );
    return ProfilePage(
      title: _old == null ? texts.marketAddListing : texts.marketEditListing,
      child: Form(
        key: _form,
        // All fields stay built, so that all of them are checked
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // The backend does not let the crop of a listing change
            AppTapField(
                label: texts.crop,
                icon: Icons.grass,
                value: _crop?.name,
                trailingIcon:
                    _old == null ? Icons.chevron_right : Icons.lock_outline,
                onTap: _old == null ? _chooseCrop : () {}),
            gap,
            AppTextField(
                label: texts.marketVariety,
                icon: Icons.local_florist_outlined,
                controller: _variety),
            gap,
            AppTextField(
                label: texts.marketQuantityQuintals,
                icon: Icons.scale_outlined,
                controller: _quantity,
                decimal: true,
                validator: amount),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(texts.quintalHint,
                  style: TextStyle(fontSize: 12, color: colors.secondaryText)),
            ),
            gap,
            AppTextField(
              label: texts.marketMinOrder,
              icon: Icons.shopping_basket_outlined,
              controller: _minOrder,
              decimal: true,
              validator: (text) {
                final value = parseAmount(text);
                if (value == null) return texts.marketEnterNumber;
                final all = parseAmount(_quantity.text);
                return all != null && value > all
                    ? texts.marketMinOrderTooHigh
                    : null;
              },
            ),
            gap,
            AppTextField(
              label: texts.marketPricePerQuintal,
              icon: Icons.currency_rupee,
              controller: _price,
              decimal: true,
              onChanged: (_) => setState(() {}),
              validator: (text) => parseAmount(text, min: 1) == null
                  ? texts.marketEnterNumber
                  : null,
            ),
            if (_crop != null)
              _PriceHint(
                cropId: _crop!.id,
                stateId: widget.detail?.stateId ??
                    ref.watch(marketProfileProvider).valueOrNull?.region.state?.id,
                price: parseAmount(_price.text),
                onUse: (price) =>
                    setState(() => _price.text = formatNumber(price)),
              ),
            option(texts.marketNegotiable, _negotiable, (on) => _negotiable = on),
            const SizedBox(height: 6),
            AppSelectField<QualityGrade>(
              label: texts.marketGrade,
              icon: Icons.workspace_premium_outlined,
              items: QualityGrade.values,
              itemLabel: (grade) => grade.label(texts),
              value: _grade,
              onChanged: (grade) => setState(() => _grade = grade),
            ),
            option(texts.marketOrganic, _organic, (on) => _organic = on),
            const SizedBox(height: 6),
            AppTextField(
              label: texts.marketMoisture,
              icon: Icons.water_drop_outlined,
              controller: _moisture,
              decimal: true,
              validator: (text) {
                if ((text ?? '').trim().isEmpty) return null;
                final value = double.tryParse(text!.trim());
                return value == null || value > 100
                    ? texts.marketEnterNumber
                    : null;
              },
            ),
            gap,
            AppTapField(
              label: texts.marketHarvestDate,
              icon: Icons.event_outlined,
              value: _harvested == null ? null : formatDate(_harvested!),
              onTap: () => _chooseDate(
                  _harvested, (date) => _harvested = date, past: true),
              onClear: () => setState(() => _harvested = null),
            ),
            gap,
            AppTapField(
              label: texts.marketAvailableFrom,
              icon: Icons.event_available_outlined,
              value: formatDate(_availableFrom),
              onTap: () =>
                  _chooseDate(_availableFrom, (date) => _availableFrom = date),
            ),
            gap,
            AppTextField(
                label: texts.marketDescription,
                icon: Icons.notes,
                controller: _description,
                maxLength: 1000,
                maxLines: 5),
            SectionTitle(texts.marketCropPlace),
            MarketChips<bool>(
              values: const [false, true],
              label: (other) => other
                  ? texts.marketOtherVillage
                  : widget.detail?.villageName ?? texts.marketMyVillage,
              selected: _otherVillage,
              onSelected: (other) => setState(() => _otherVillage = other),
            ),
            if (_otherVillage) ...[
              const SizedBox(height: 10),
              VillagePicker(
                onChanged: (village) => _village = village,
                labelBuilder: (label) => Text(label,
                    style:
                        TextStyle(fontSize: 13, color: colors.secondaryText)),
                colors: VillagePickerColors(
                    fill: colors.card,
                    border: colors.border,
                    hint: colors.secondaryText,
                    secondaryText: colors.secondaryText,
                    text: colors.primaryText,
                    accent: colors.accent),
              ),
            ],
            const SizedBox(height: 22),
            AppSaveButton(label: texts.save, saving: _saving, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}

/// What others get for the crop, and a warning below the support price.
class _PriceHint extends ConsumerWidget {
  const _PriceHint(
      {required this.cropId,
      required this.stateId,
      required this.price,
      required this.onUse});

  final String cropId;
  final String? stateId;
  final double? price;
  final ValueChanged<double> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestion = ref
        .watch(priceSuggestionProvider((cropId: cropId, stateId: stateId)))
        .valueOrNull;
    final suggested = suggestion?.price;
    // Without data there is nothing to say, and the farmer can go on
    if (suggestion == null || suggested == null) {
      return const SizedBox(height: 6);
    }
    final colors = appColorsOf(context);
    final texts = context.texts;
    final msp = suggestion.msp;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SurfaceCard(
        gap: 4,
        tint: colors.accent,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(texts.marketSuggestedPrice(formatMoney(suggested)),
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
          const SizedBox(height: 2),
          Text(suggestion.explain(texts),
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          if (msp != null && price != null && price! < msp)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(texts.marketBelowMsp(formatMoney(msp)),
                  style: const TextStyle(fontSize: 13, color: Colors.orange)),
            ),
          if (price != suggested)
            TextButton(
              style: TextButton.styleFrom(
                  padding: EdgeInsets.zero, foregroundColor: colors.accent),
              onPressed: () => onUse(suggested),
              child: Text(texts.marketUsePrice),
            ),
        ]),
      ),
    );
  }
}
