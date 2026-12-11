class HydrationLog {
  final Map<DateTime, int> _totals = {};

  int totalFor(DateTime day) => _totals[localCalendarDay(day)] ?? 0;

  void adjust(DateTime day, int millilitres) {
    final key = localCalendarDay(day);
    final total = totalFor(day) + millilitres;
    if (total > 0) {
      _totals[key] = total;
    } else {
      _totals.remove(key);
    }
  }
}

DateTime localCalendarDay(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day);
}
