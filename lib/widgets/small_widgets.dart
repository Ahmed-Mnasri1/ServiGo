import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

/// The logo. In the dark theme it sits on a light plate: its navy part would
/// disappear on a dark background.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height, this.width});

  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/images/logo_clear.png',
      height: height,
      width: width,
      semanticLabel: 'ServiGo',
    );
    if (Theme.of(context).brightness != Brightness.dark) return image;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: image,
    );
  }
}

/// A small rounded label such as "Vérifié" or "Disponible".
class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.background,
    this.dot = false,
  });

  final String label;
  final IconData? icon;

  /// `null` = the navy of the theme.
  final Color? color;
  final Color? background;

  /// A small colored dot instead of an icon (availability).
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.navy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot)
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            )
          else if (icon != null)
            Icon(icon, size: 13, color: color),
          if (dot || icon != null) const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "عربي" / "Français": switches the language from any header.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      key: const Key('language-toggle'),
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: context.navy,
        side: BorderSide(color: Colors.blueGrey.shade100),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Text(
        context.t('lang_toggle'),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// The place chip of the home screen ("📍 Ben Arous").
class PlaceChip extends StatelessWidget {
  const PlaceChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.location_on_outlined,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.orange : context.navy;
    return Material(
      color: selected ? AppTheme.orange.withValues(alpha: 0.1) : context.card,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppTheme.orange : Colors.blueGrey.shade100,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Key of the "whole country" line of the governorate sheet.
const String allGovernorates = '*';

/// Bottom sheet to choose a governorate. Returns the French name, or
/// [allGovernorates], or `null` when the user closes the sheet.
Future<String?> showGovernorateSheet(
  BuildContext context, {
  String? selected,
  bool includeAll = false,
}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppTheme.background,
    builder: (sheetContext) {
      final lang = sheetContext.lang;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  sheetContext.t('pick_governorate'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: context.navy,
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (includeAll)
                      ListTile(
                        key: const Key('governorate-all'),
                        leading: const Icon(Icons.public_rounded),
                        title: Text(sheetContext.t('all_tunisia')),
                        selected: selected == null,
                        onTap: () =>
                            Navigator.of(sheetContext).pop(allGovernorates),
                      ),
                    for (final g in tunisianGovernorates.keys)
                      ListTile(
                        key: Key('governorate-$g'),
                        leading: const Icon(Icons.location_on_outlined),
                        title: Text(governorateName(g, lang)),
                        trailing: selected == g
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppTheme.orange,
                              )
                            : null,
                        onTap: () => Navigator.of(sheetContext).pop(g),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// A drawn "photo" of a finished job (tile of the portfolio).
/// An image file picked by the user; an icon if the file is gone.
class FilePhoto extends StatelessWidget {
  const FilePhoto(this.path, {super.key, required this.icon});

  final String path;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Image.file(
    File(path),
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (_, _, _) => Center(child: Icon(icon, color: context.navy)),
  );
}

class WorkPhoto extends StatelessWidget {
  const WorkPhoto({
    super.key,
    required this.index,
    required this.icon,
    this.path,
    this.size,
    this.onRemove,
  });

  final int index;

  /// The real photo; `null` = a colored example tile.
  final String? path;
  final IconData icon;
  final double? size;
  final VoidCallback? onRemove;

  static const _tints = [
    Color(0xFF8FB8DE),
    Color(0xFFE9B872),
    Color(0xFF9CCBB3),
    Color(0xFFD9A3A3),
    Color(0xFFB7A9DB),
  ];

  @override
  Widget build(BuildContext context) {
    final tint = _tints[index % _tints.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint, Color.lerp(tint, context.navy, 0.35)!],
        ),
      ),
      child: Stack(
        children: [
          if (path == null)
            Center(
              child: Icon(
                icon,
                size: 34,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            )
          else
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: FilePhoto(path!, icon: icon),
              ),
            ),
          if (onRemove != null)
            PositionedDirectional(
              top: 2,
              end: 2,
              child: InkWell(
                onTap: onRemove,
                child: const CircleAvatar(
                  radius: 11,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.close_rounded, size: 15),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
