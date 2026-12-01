
String formatTemp(double celsius, bool useFahrenheit, {bool showUnit = true}) {
  final value = useFahrenheit ? celsius * 9 / 5 + 32 : celsius;
  final unit = showUnit ? (useFahrenheit ? '°F' : '°C') : '°';
  return '${value.round()}$unit';
}

String formatTime(DateTime t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String formatDay(DateTime date, int index) {
  if (index == 0) return 'Today';
  if (index == 1) return 'Tomorrow';
  return _weekdays[date.weekday - 1];
}

String uvLabel(double uv) {
  if (uv < 3) return 'Low';
  if (uv < 6) return 'Moderate';
  if (uv < 8) return 'High';
  if (uv < 11) return 'Very high';
  return 'Extreme';
}
