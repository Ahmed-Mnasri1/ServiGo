import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/calendar.dart';

/// A month: tap a day. [marks] are days (dateKey) with a dot, [selected] is
/// highlighted, [isEnabled] greys out the days that cannot be chosen.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.onSelect,
    this.isEnabled,
    this.marks = const {},
    this.selected,
  });

  final void Function(DateTime day) onSelect;
  final bool Function(DateTime day)? isEnabled;
  final Set<String> marks;
  final DateTime? selected;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = () {
    final n = AppScope.read(context).now();
    return DateTime(n.year, n.month);
  }();

  void _move(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final today = state.now();
    final first = DateTime(_month.year, _month.month);
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final lead = first.weekday - 1; // the week starts on Monday
    final names = state.lang.isArabic
        ? ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح']
        : ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              key: const Key('cal-prev'),
              onPressed: () => _move(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                Strings.month(state.lang, _month),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              key: const Key('cal-next'),
              onPressed: () => _move(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Row(
          children: [
            for (final n in names)
              Expanded(
                child: Center(
                  child: Text(n, style: TextStyle(color: AppTheme.muted)),
                ),
              ),
          ],
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (var d = 1; d <= days; d++)
              _day(DateTime(_month.year, _month.month, d), today),
          ],
        ),
      ],
    );
  }

  Widget _day(DateTime day, DateTime today) {
    final key = dateKey(day);
    final enabled = widget.isEnabled?.call(day) ?? true;
    final selected =
        widget.selected != null && dateKey(widget.selected!) == key;
    final isToday = key == dateKey(today);
    return InkWell(
      key: Key('cal-day-$key'),
      onTap: enabled ? () => widget.onSelect(day) : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? context.navy : null,
          border: isToday && !selected ? Border.all(color: context.navy) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : enabled
                    ? null
                    : AppTheme.muted.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
            if (widget.marks.contains(key))
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? Colors.white : Colors.orange,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
