class HydrationLog {
  final Map<DateTime, int> _totals = {};

  int totalFor(DateTime day) => _totals[_calendarDay(day)] ?? 0;

  void adjust(DateTime day, int millilitres) {
    final key = _calendarDay(day);
    final total = totalFor(day) + millilitres;
    if (total > 0) {
      _totals[key] = total;
    } else {
      _totals.remove(key);
    }
  }

  static DateTime _calendarDay(DateTime instant) {
    final local = instant.toLocal();
    return DateTime(local.year, local.month, local.day);
  }
}
