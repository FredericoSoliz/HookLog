import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Photo of the catch with buttons to take, choose or remove it.
class CatchPhotoField extends StatelessWidget {
  const CatchPhotoField({
    super.key,
    required this.photo,
    required this.isPicking,
    required this.onPick,
    required this.onRemove,
  });

  final File? photo;
  final bool isPicking;
  final ValueChanged<ImageSource> onPick;
  final VoidCallback onRemove;

  static const double height = 200;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: height,
            child: photo == null
                ? _PhotoPlaceholder(isPicking: isPicking)
                : Image.file(
                    photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const _PhotoPlaceholder(isMissing: true),
                  ),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: isPicking ? null : () => onPick(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Camera'),
            ),
            TextButton.icon(
              onPressed: isPicking ? null : () => onPick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Gallery'),
            ),
            if (photo != null)
              TextButton.icon(
                onPressed: isPicking ? null : onRemove,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove'),
              ),
          ],
        ),
      ],
    );
  }
}

/// Grey box shown when there is no photo or it cannot be opened.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({this.isPicking = false, this.isMissing = false});

  final bool isPicking;
  final bool isMissing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: isPicking
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isMissing
                        ? Icons.broken_image_outlined
                        : Icons.add_a_photo_outlined,
                    size: 40,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isMissing ? 'Photo not found' : 'No photo',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
      ),
    );
  }
}
