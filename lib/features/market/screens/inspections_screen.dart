import 'dart:typed_data';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/formatters.dart';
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

/// What waits for an inspection and what is finished.
class InspectionList extends StatelessWidget {
  const InspectionList({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    return ColoredBox(
      color: colors.card,
      child: DefaultTabController(
        length: 2,
        child: Column(children: [
          TabBar(
            labelColor: colors.accent,
            unselectedLabelColor: colors.secondaryText,
            indicatorColor: colors.accent,
            dividerColor: colors.border,
            tabs: [
              Tab(text: texts.inspectorWaiting),
              Tab(text: texts.inspectorDone),
            ],
          ),
          const Expanded(
            child: TabBarView(children: [_Requests(), _Finished()]),
          ),
        ]),
      ),
    );
  }
}

/// Crops whose farmers asked for an inspection, oldest first.
class _Requests extends ConsumerWidget {
  const _Requests();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    return PagedList<InspectionRequest>(
      query: 'inspections',
      // The backend sends the first ones. More come after these are done.
      load: (_) async => MarketPage(
          await ref.read(marketAdminServiceProvider).getInspections()),
      emptyIcon: Icons.fact_check_outlined,
      emptyMessage: texts.inspectorNothing,
      header: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(texts.inspectorHint,
              style: TextStyle(
                  fontSize: 13, color: appColorsOf(context).secondaryText)),
        ),
      ],
      itemBuilder: (request) => _RequestCard(request),
    );
  }
}

/// Finished inspections, newest first. Inspectors see their own.
class _Finished extends ConsumerStatefulWidget {
  const _Finished();

  @override
  ConsumerState<_Finished> createState() => _FinishedState();
}

class _FinishedState extends ConsumerState<_Finished> {
  /// Null for all.
  bool? _passed;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final passed = _passed;
    final admin = ref.watch(currentUserProvider).valueOrNull?.isAdmin ?? false;
    return PagedList<Inspection>(
      query: (passed,),
      load: (page) => ref
          .read(marketAdminServiceProvider)
          .getFinishedInspections(page, passed),
      emptyIcon: Icons.fact_check_outlined,
      emptyMessage: texts.inspectorDoneNone,
      header: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: MarketChips<bool?>(
              values: const [null, true, false],
              label: (passed) => switch (passed) {
                    null => texts.all,
                    true => texts.adminPassed,
                    false => texts.adminFailed,
                  },
              selected: passed,
              onSelected: (passed) => setState(() => _passed = passed)),
        ),
      ],
      itemBuilder: (inspection) =>
          _FinishedCard(inspection, showInspector: admin),
    );
  }
}

class _FinishedCard extends StatelessWidget {
  const _FinishedCard(this.inspection, {required this.showInspector});

  final Inspection inspection;
  final bool showInspector;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final i = inspection;
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    return SurfaceCard(
      onTap: () => openMarketPage(context, ListingScreen(id: i.listingId)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (i.fileId != null) ...[
            MarketPhoto(fileId: i.fileId, canOpen: true),
            const SizedBox(width: 12),
          ],
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(i.title,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.primaryText)),
              const SizedBox(height: 2),
              Text(
                  '${i.grade.short(texts)} · '
                  '${texts.quintalsValue(formatNumber(i.quantity))}',
                  style: small),
              Text(formatDate(i.date), style: small),
              const SizedBox(height: 6),
              i.passed
                  ? MarketTag(texts.adminPassed,
                      color: Colors.green, icon: Icons.check_circle_outline)
                  : MarketTag(texts.adminFailed,
                      color: Colors.redAccent, icon: Icons.cancel_outlined),
            ]),
          ),
        ]),
        if (i.note.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(i.note,
              style: TextStyle(fontSize: 14, color: colors.primaryText)),
        ],
        const SizedBox(height: 6),
        DetailRow(texts.roleFarmer, i.farmerName),
        DetailRow(texts.marketPlace, i.place),
        if (showInspector)
          DetailRow(texts.inspectorName, i.inspectorName ?? '–'),
      ]),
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
