import 'package:flutter/material.dart';

import '../models/artisan.dart';
import '../models/service_category.dart';
import 'artisan_portrait.dart';

/// Round illustrated portrait of the artisan (cap, uniform, smile).
class ArtisanAvatar extends StatelessWidget {
  const ArtisanAvatar({
    super.key,
    required this.artisan,
    this.size = 56,
    this.ringColor,
  });

  final Artisan artisan;
  final double size;

  /// Optional colored ring around the picture.
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    final category = ServiceCategory.byId(artisan.categoryId);
    final uniform = HSLColor.fromColor(category.color)
        .withLightness(0.34)
        .toColor();
    Widget face = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: ArtisanPortrait(seed: artisan.id, uniform: uniform, size: size),
      ),
    );
    if (ringColor != null) {
      face = Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(shape: BoxShape.circle, color: ringColor),
        child: face,
      );
    }
    return face;
  }
}
