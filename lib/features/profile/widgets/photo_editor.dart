import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../providers/profile_providers.dart';
import 'profile_tiles.dart';

typedef PickPhoto = Future<Uint8List?> Function(ImageSource source);

/// Small enough to save as part of a normal request.
final pickPhotoProvider = Provider<PickPhoto>((_) => (source) async {
      final file = await ImagePicker().pickImage(
          source: source, maxWidth: 512, maxHeight: 512, imageQuality: 80);
      return file?.readAsBytes();
    });

/// The profile photo with a button to change or remove it.
class PhotoEditor extends ConsumerStatefulWidget {
  const PhotoEditor({super.key, required this.name});

  final String name;

  @override
  ConsumerState<PhotoEditor> createState() => _PhotoEditorState();
}

class _PhotoEditorState extends ConsumerState<PhotoEditor> {
  static const _gallery = 'Choose from gallery';
  static const _camera = 'Take a photo';
  static const _remove = 'Remove photo';
  bool _saving = false;

  Future<void> _change() async {
    final colors = appColorsOf(context);
    final hasPhoto = ref.read(profilePhotoProvider).valueOrNull != null;
    final choice = await CommonBottomSheetSelector.show<String>(
      context: context,
      title: 'Profile photo',
      items: [_gallery, _camera, if (hasPhoto) _remove],
      displayText: (label) => label,
      backgroundColor: colors.card,
      textColor: colors.primaryText,
    );
    if (choice == null || !mounted) return;
    final service = ref.read(profileServiceProvider);
    try {
      if (choice == _remove) {
        setState(() => _saving = true);
        await service.deletePhoto();
      } else {
        final photo = await ref.read(pickPhotoProvider)(
            choice == _camera ? ImageSource.camera : ImageSource.gallery);
        if (photo == null || !mounted) return;
        setState(() => _saving = true);
        await service.savePhoto(photo);
      }
      ref.invalidate(profilePhotoProvider);
    } on PlatformException {
      if (mounted) showMessage(context, 'Could not open the camera or gallery');
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Column(children: [
      InitialsAvatar(
          name: widget.name,
          radius: 44,
          photo: ref.watch(profilePhotoProvider).valueOrNull),
      TextButton(
        onPressed: _saving ? null : _change,
        child: Text(_saving ? 'Saving…' : 'Change photo',
            style: TextStyle(fontSize: 14, color: colors.accent)),
      ),
    ]);
  }
}
