import 'dart:io';

import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Takes a photo with the camera or picks one from the gallery, and frames it
/// square, as the apps show it. Null when the person leaves it, and when it
/// could not be done, which is said.
Future<File?> takeProductPhoto(
  BuildContext context,
  ImageSource source, {
  ImageCompressFormat format = ImageCompressFormat.jpg,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final colors = Theme.of(context).colorScheme;
  try {
    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null) return null;
    final framed = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      // Light on a phone's network: customers and shops load it in lists
      maxWidth: 600,
      maxHeight: 600,
      compressFormat: format,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: l10n.cropPhoto,
          toolbarColor: colors.primary,
          toolbarWidgetColor: colors.onPrimary,
          activeControlsWidgetColor: colors.primary,
          lockAspectRatio: true,
        ),
      ],
    );
    return framed == null ? null : File(framed.path);
  } catch (_) {
    // (the phone's own error text is for developers: not shown)
    if (context.mounted) ErrorSnackBar.show(context, l10n.photoNotPicked);
    return null;
  }
}

/// A product's photo in its form: a tap takes one with the camera or picks
/// one from the gallery, framed by [takeProductPhoto].
class ProductPhotoField extends StatelessWidget {
  /// The photo just taken or picked, over [url], the one the product has.
  final File? photo;
  final String? url;

  /// The photo framed; null once it is removed.
  final ValueChanged<File?> onChanged;

  /// In a shop, a tap opens the camera at once.
  final bool opensCamera;

  /// Whether what is shown may be removed; any photo when nothing is said.
  final bool? canRemove;

  /// The picture of a kind of place, on the customer's home: kept in PNG (a
  /// transparent background stays), and never removed, only changed.
  final bool ofKind;

  const ProductPhotoField({
    super.key,
    this.photo,
    this.url,
    required this.onChanged,
    this.opensCamera = false,
    this.canRemove,
  }) : ofKind = false;

  const ProductPhotoField.ofKind({
    super.key,
    this.photo,
    this.url,
    required this.onChanged,
  }) : ofKind = true,
       opensCamera = false,
       canRemove = null;

  static const _size = 200.0;

  Future<void> _pick(BuildContext context) async {
    final source = opensCamera ? ImageSource.camera : await _ask(context);
    if (source == null || !context.mounted) return;
    final photo = await takeProductPhoto(
      context,
      source,
      format: ofKind ? ImageCompressFormat.png : ImageCompressFormat.jpg,
    );
    if (photo != null) onChanged(photo);
  }

  Future<ImageSource?> _ask(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<ImageSource>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.selectImage),
        children: [
          for (final (source, icon, label) in [
            (ImageSource.camera, Icons.camera_alt, l10n.takePhoto),
            (ImageSource.gallery, Icons.photo_library, l10n.chooseFromGallery),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.of(context).pop(source),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasPhoto = photo != null || url != null;

    return Column(
      children: [
        Semantics(
          identifier: ofKind ? 'kind.photo' : 'catalogProduct.photo',
          container: true,
          button: true,
          label: hasPhoto ? l10n.selectImage : null,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _pick(context),
            child: switch (photo) {
              final photo? => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(photo, width: _size, height: _size),
              ),
              null when url != null => ProductPhoto(url: url, size: _size),
              null => Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outline),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.selectImage, textAlign: TextAlign.center),
                  ],
                ),
              ),
            },
          ),
        ),
        if (canRemove ?? (ofKind ? photo != null : hasPhoto))
          TextButton.icon(
            onPressed: () => onChanged(null),
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.remove),
          ),
      ],
    );
  }
}
