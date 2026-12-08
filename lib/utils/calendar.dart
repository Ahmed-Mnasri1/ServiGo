import '../models/artisan.dart';

/// "2026-12-10": the key of a day in the calendars.
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The hours shown on the calendars (8:00 to 19:00).
const calendarHours = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19];

/// "2026-12-10_14": a day and an hour.
String hourKey(DateTime day, int hour) => '${dateKey(day)}_$hour';

/// Available, works today, and at least one hour is left today that the
/// provider has not ticked as taken.
bool isFreeToday(Artisan a, DateTime now) {
  if (!a.available) return false;
  if (a.days.isNotEmpty && !a.days.contains(now.weekday)) return false;
  return calendarHours.any(
    (h) => h > now.hour && !a.busy.contains(hourKey(now, h)),
  );
}
