import '../models/artisan.dart';

/// Hours of the parts of the day.
/// shortcut: the same hours for everybody, upgrade when the form asks real
/// opening hours.
const _slotHours = {
  'morning': (6, 12),
  'afternoon': (12, 17),
  'evening': (17, 22),
};

/// The artisan is available, works today and the hour is inside one of the
/// parts of the day they chose. `now` is the phone's local time.
bool isOpenAt(Artisan a, DateTime now) {
  if (!a.available || !a.days.contains(now.weekday)) return false;
  return a.slots.any((s) {
    final h = _slotHours[s];
    return h != null && now.hour >= h.$1 && now.hour < h.$2;
  });
}
