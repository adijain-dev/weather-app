String _two(int n) => n.toString().padLeft(2, '0');

/// Clock time (HH:mm) of a UTC instant shifted by a city's UTC offset.
String formatCityClock(DateTime utc, int offsetSeconds) {
  final t = utc.add(Duration(seconds: offsetSeconds));
  return '${_two(t.hour)}:${_two(t.minute)}';
}

/// "08 Dec, 14:05" in the device's local time.
String formatShortDateTime(DateTime dt) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = dt.toLocal();
  return '${_two(l.day)} ${months[l.month - 1]}, ${_two(l.hour)}:${_two(l.minute)}';
}
