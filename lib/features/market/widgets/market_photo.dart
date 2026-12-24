import 'dart:convert';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../providers/market_providers.dart';
import 'market_actions.dart';

/// A photo of the market, loaded by its id. Tapping opens it large.
class MarketPhoto extends ConsumerWidget {
  const MarketPhoto(
      {super.key, required this.fileId, this.size = 64, this.canOpen = false});

  /// Null shows a placeholder.
  final String? fileId;
  final double size;
  final bool canOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = fileId;
    final photo =
        id == null ? null : ref.watch(marketFileProvider(id)).valueOrNull;
    return PhotoBox(photo: photo, size: size, canOpen: canOpen);
  }
}

class PhotoBox extends StatelessWidget {
  const PhotoBox(
      {super.key, required this.photo, this.size = 64, this.canOpen = true});

  final Uint8List? photo;
  final double size;
  final bool canOpen;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final empty = Container(
      width: size,
      height: size,
      color: colors.accent.withValues(alpha: 0.10),
      child: Icon(Icons.grass, size: size * 0.4, color: colors.accent),
    );
    final box = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: photo == null
          ? empty
          : Image.memory(photo!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => empty),
    );
    if (!canOpen || photo == null) return box;
    return Semantics(
      button: true,
      image: true,
      child: GestureDetector(
        onTap: () => openMarketPage(context, _LargePhoto(photo!)),
        child: box,
      ),
    );
  }
}

class _LargePhoto extends StatelessWidget {
  const _LargePhoto(this.photo);

  final Uint8List photo;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white)),
        body: SafeArea(
          child: InteractiveViewer(
              maxScale: 5, child: Center(child: Image.memory(photo))),
        ),
      );
}

typedef PickMarketPhoto = Future<Uint8List?> Function(ImageSource source);

/// Large enough to read a document, small enough for a normal request.
final pickMarketPhotoProvider = Provider<PickMarketPhoto>((_) => (source) async {
      final file = await ImagePicker().pickImage(
          source: source, maxWidth: 1280, maxHeight: 1280, imageQuality: 65);
      return file?.readAsBytes();
    });

/// The most the backend accepts, as Base64.
const _maxPhotoLength = 700000;

/// Lets the user take or choose a photo. Null when nothing was chosen.
Future<Uint8List?> chooseMarketPhoto(BuildContext context, WidgetRef ref) async {
  final colors = appColorsOf(context);
  final texts = context.texts;
  final source = await CommonBottomSheetSelector.show<ImageSource>(
    context: context,
    title: texts.marketAddPhoto,
    items: const [ImageSource.camera, ImageSource.gallery],
    displayText: (source) => source == ImageSource.camera
        ? texts.photoCamera
        : texts.photoGallery,
    backgroundColor: colors.card,
    textColor: colors.primaryText,
  );
  if (source == null || !context.mounted) return null;
  try {
    final photo = await ref.read(pickMarketPhotoProvider)(source);
    if (photo == null || !context.mounted) return null;
    if (base64Encode(photo).length > _maxPhotoLength) {
      showMessage(context, texts.errorPhotoTooLarge);
      return null;
    }
    return photo;
  } on PlatformException {
    if (context.mounted) showMessage(context, texts.photoOpenFailed);
    return null;
  }
}

/// A form field for one photo.
class PhotoField extends ConsumerWidget {
  const PhotoField(
      {super.key,
      required this.label,
      required this.photo,
      required this.onChanged});

  final String label;
  final Uint8List? photo;
  final ValueChanged<Uint8List?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppTapField(
        label: label,
        icon: Icons.photo_camera_outlined,
        value: photo == null ? null : context.texts.marketPhotoAdded,
        onTap: () async {
          final picked = await chooseMarketPhoto(context, ref);
          if (picked != null) onChanged(picked);
        },
        onClear: () => onChanged(null),
      ),
      if (photo != null) ...[
        const SizedBox(height: 10),
        PhotoBox(photo: photo, size: 120),
      ],
    ]);
  }
}
