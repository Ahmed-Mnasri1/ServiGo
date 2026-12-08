import 'package:flutter/material.dart';

import '../l10n/strings.dart';

/// A trade customers can look for (the six tiles of the home screen).
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.icon,
    required this.color,
  });

  final String id;
  final IconData icon;
  final Color color;

  /// Name of the trade ("Plomberie").
  String label(AppLang lang) => Strings.get(lang, 'trade_$id');

  /// Name of the person doing it ("Plombier").
  String job(AppLang lang) => Strings.get(lang, 'job_$id');

  static const List<ServiceCategory> all = [
    ServiceCategory(
      id: 'plomberie',
      icon: Icons.water_drop_outlined,
      color: Color(0xFFE8700A),
    ),
    ServiceCategory(
      id: 'electricite',
      icon: Icons.bolt_rounded,
      color: Color(0xFFE8700A),
    ),
    ServiceCategory(
      id: 'climatisation',
      icon: Icons.ac_unit_rounded,
      color: Color(0xFFE8700A),
    ),
    ServiceCategory(
      id: 'electromenager',
      icon: Icons.local_laundry_service_outlined,
      color: Color(0xFFE8700A),
    ),
    ServiceCategory(
      id: 'menuiserie',
      icon: Icons.handyman_outlined,
      color: Color(0xFFE8700A),
    ),
    ServiceCategory(
      id: 'peinture',
      icon: Icons.format_paint_outlined,
      color: Color(0xFFE8700A),
    ),
  ];

  static ServiceCategory byId(String id) =>
      all.firstWhere((c) => c.id == id, orElse: () => all.first);
}
