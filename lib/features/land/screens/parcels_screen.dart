import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/parcel.dart';
import '../providers/parcel_providers.dart';
import 'add_parcel_screen.dart';

/// context.texts.myLand: the farmer's parcels.
class ParcelsScreen extends ConsumerWidget {
  const ParcelsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    try {
      ref.invalidate(parcelsProvider);
      await ref.read(parcelsProvider.future);
    } catch (_) {
      // the list shows the error
    }
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, Parcel parcel) async {
    final agreed = await confirm(
      context,
      title: context.texts.removeLandTitle,
      message: context.texts.removeLandText(parcel.title),
      confirmLabel: context.texts.remove,
    );
    if (!agreed) return;
    try {
      await ref.read(parcelServiceProvider).deleteParcel(parcel.id);
      ref.invalidate(parcelsProvider);
      if (context.mounted) showMessage(context, context.texts.landRemoved);
    } catch (e) {
      if (context.mounted) showMessage(context, apiErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final parcels = ref.watch(parcelsProvider);
    void add() => Navigator.of(context)
        .push(SlideFromRightRoute(page: const AddParcelScreen()));

    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text(context.texts.myLand,
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        heroTag: 'add-parcel',
        tooltip: context.texts.addLand,
        backgroundColor: colors.accent,
        onPressed: add,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          children: parcels.when(
            loading: () => const [
              Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (error, _) => [
              StateMessage(
                icon: Icons.cloud_off,
                message: apiErrorText(error),
                actionLabel: context.texts.tryAgain,
                onAction: () => ref.invalidate(parcelsProvider),
              ),
            ],
            data: (list) => list.isEmpty
                ? [
                    StateMessage(
                      icon: Icons.landscape_outlined,
                      message: context.texts.noLand,
                      actionLabel: context.texts.addLand,
                      onAction: add,
                    ),
                  ]
                : [
                    for (final parcel in list)
                      _ParcelCard(
                        parcel: parcel,
                        onDelete: () => _delete(context, ref, parcel),
                      ),
                  ],
          ),
        ),
      ),
    );
  }
}

class _ParcelCard extends StatelessWidget {
  const _ParcelCard({required this.parcel, required this.onDelete});

  final Parcel parcel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final area = parcel.areaInAcres;
    final details = [
      area == null ? context.texts.sizeUnknown : context.texts.acresValue(formatNumber(area)),
      if (parcel.ownership != null) parcel.ownership!.label(context.texts),
      if (parcel.districtName != null) parcel.districtName!,
    ];
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(parcel.title,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.primaryText)),
                const SizedBox(height: 4),
                Text(details.join(' · '),
                    style:
                        TextStyle(fontSize: 13, color: colors.secondaryText)),
              ],
            ),
          ),
          IconButton(
            tooltip: context.texts.removeLand,
            icon: Icon(Icons.delete_outline, color: colors.secondaryText),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
