import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/formatting.dart';
import '../../models/app_settings.dart';
import '../../models/catch_entry.dart';

/// Card with the photo, species, size, place and time of one catch.
class CatchTile extends StatelessWidget {
  const CatchTile({
    super.key,
    required this.entry,
    required this.settings,
    required this.onTap,
    this.spotName,
    this.photo,
  });

  final CatchEntry entry;
  final AppSettings settings;
  final VoidCallback onTap;
  final String? spotName;
  final File? photo;

  /// Weight and length in the units chosen in the settings.
  String get _size {
    final parts = [
      if (entry.weightKg != null)
        formatWeight(entry.weightKg!, settings.weightUnit),
      if (entry.lengthCm != null)
        formatLength(entry.lengthCm!, settings.lengthUnit),
    ];
    return parts.isEmpty ? 'No size' : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = DateFormat.MMMd().add_Hm().format(entry.caughtAt.toLocal());
    return Card.filled(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _CatchThumbnail(photo: photo),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.species,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (entry.released) const _ReleasedTag(),
                      ],
                    ),
                    Text(_size),
                    const SizedBox(height: 4),
                    Text(
                      spotName == null ? time : '$spotName · $time',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small square with the catch photo, or a fish icon without one.
class _CatchThumbnail extends StatelessWidget {
  const _CatchThumbnail({required this.photo});

  final File? photo;

  static const double size = 64;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.primaryContainer,
      child: Icon(Icons.phishing, color: colors.onPrimaryContainer),
    );
    final photo = this.photo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: size,
        child: photo == null
            ? placeholder
            : Image.file(
                photo,
                fit: BoxFit.cover,
                cacheWidth: 192,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

/// Label shown on catches that were put back in the water.
class _ReleasedTag extends StatelessWidget {
  const _ReleasedTag();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(Icons.check, size: 14, color: colors.onPrimaryContainer),
      label: const Text('Released'),
      labelStyle: TextStyle(color: colors.onPrimaryContainer, fontSize: 11),
      backgroundColor: colors.primaryContainer,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
