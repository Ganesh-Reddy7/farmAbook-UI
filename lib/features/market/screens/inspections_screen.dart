import 'dart:typed_data';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/listing.dart';
import '../models/market_admin.dart';
import '../models/market_page.dart';
import '../providers/market_providers.dart';
import '../widgets/listing_card.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_photo.dart';
import '../widgets/market_widgets.dart';
import '../widgets/paged_list.dart';
import 'listing_screen.dart';

/// The inspections as a page of their own, for admins and trading inspectors.
class InspectionQueue extends StatelessWidget {
  const InspectionQueue({super.key});

  @override
  Widget build(BuildContext context) => ProfilePage(
      title: context.texts.adminInspections, child: const InspectionList());
}

/// Crops whose farmers asked for an inspection, oldest first.
class InspectionList extends ConsumerWidget {
  const InspectionList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    return ColoredBox(
      color: colors.card,
      child: PagedList<InspectionRequest>(
        query: 'inspections',
        // The backend sends the first ones. More come after these are done.
        load: (_) async => MarketPage(
            await ref.read(marketAdminServiceProvider).getInspections()),
        emptyIcon: Icons.fact_check_outlined,
        emptyMessage: texts.inspectorNothing,
        header: [
          SectionTitle(texts.adminInspections),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(texts.inspectorHint,
                style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          ),
        ],
        itemBuilder: (request) => _RequestCard(request),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard(this.request);

  final InspectionRequest request;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final listing = request.listing;
    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ListingCard(
            listing: listing,
            onTap: () =>
                openMarketPage(context, ListingScreen(id: listing.id))),
        DetailRow(texts.marketPlace,
            '${request.village}, ${listing.districtName}, ${listing.stateName}'),
        DetailRow(texts.phoneNumber, request.farmerPhone,
            icon: Icons.call,
            onTap: () => callPhone(context, request.farmerPhone)),
        const SizedBox(height: 10),
        MarketButton(
            label: texts.adminReport,
            icon: Icons.edit_note,
            primary: true,
            onPressed: () => showMarketSheet<void>(context, listing.title,
                (_) => _InspectionForm(listing: listing))),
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
