import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../utils/calendar.dart';

/// The hours of one day. With [onToggle] (provider) a tap ticks the hour as
/// taken; without it (client) the grid only shows what is free or taken.
class HoursGrid extends StatelessWidget {
  const HoursGrid({
    super.key,
    required this.day,
    required this.busy,
    this.onToggle,
  });

  final DateTime day;
  final List<String> busy;
  final void Function(String key)? onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final h in calendarHours) _hour(context, h)],
    );
  }

  Widget _hour(BuildContext context, int h) {
    final key = hourKey(day, h);
    final taken = busy.contains(key);
    final label = '${h.toString().padLeft(2, '0')}:00';
    return FilterChip(
      key: Key('hour-$h'),
      label: Text(
        taken ? '$label · ${context.t('hour_busy')}' : label,
        style: TextStyle(
          decoration: taken && onToggle == null
              ? TextDecoration.lineThrough
              : null,
        ),
      ),
      selected: taken,
      selectedColor: Colors.orange.shade200,
      showCheckmark: onToggle != null,
      onSelected: onToggle == null ? null : (_) => onToggle!(key),
    );
  }
}
