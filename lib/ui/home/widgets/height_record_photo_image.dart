import 'dart:io';

import 'package:flutter/material.dart';

class HeightRecordPhotoImage extends StatelessWidget {
  const HeightRecordPhotoImage({
    required this.photoPath,
    super.key,
  });

  final String photoPath;

  @override
  Widget build(BuildContext context) {
    final File imageFile = File(photoPath);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.0),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: Image.file(
          imageFile,
          fit: BoxFit.cover,
          errorBuilder:
              (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return Container(
                  height: 180,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.broken_image,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                );
              },
        ),
      ),
    );
  }
}
