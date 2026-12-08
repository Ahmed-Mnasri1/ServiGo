import 'package:flutter/material.dart';

/// What a suggestion is about (used to choose the icon and the action).
enum SuggestionKind { trade, artisan, governorate }

/// One line of the list shown under a search bar while the user types.
class Suggestion {
  const Suggestion({
    required this.text,
    required this.kind,
    required this.icon,
    this.subtitle,
    this.color,
    this.payload,
  });

  final String text;
  final SuggestionKind kind;
  final IconData icon;
  final String? subtitle;
  final Color? color;

  /// The object behind the suggestion: a ServiceCategory, an Artisan or the
  /// French name of a governorate.
  final Object? payload;
}
