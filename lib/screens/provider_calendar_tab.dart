import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../widgets/hours_grid.dart';
import '../widgets/month_calendar.dart';

/// "Calendrier" of a provider: pick a day, tick the hours already taken.
/// Clients see the ticked hours as busy on the public profile.
class ProviderCalendarTab extends StatefulWidget {
  const ProviderCalendarTab({super.key});

  @override
  State<ProviderCalendarTab> createState() => _ProviderCalendarTabState();
}

class _ProviderCalendarTabState extends State<ProviderCalendarTab> {
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final busy = state.provider.busy;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            context.t('nav_calendar'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(context.t('cal_pro_hint')),
          const SizedBox(height: 12),
          MonthCalendar(
            selected: _day,
            marks: {for (final k in busy) k.split('_').first},
            onSelect: (d) => setState(() => _day = d),
          ),
          const SizedBox(height: 12),
          if (_day == null)
            Text(context.t('cal_pick_day'))
          else
            HoursGrid(day: _day!, busy: busy, onToggle: state.toggleBusy),
        ],
      ),
    );
  }
}
