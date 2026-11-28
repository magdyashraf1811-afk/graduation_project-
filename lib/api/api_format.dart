/// '01:00 PM' -> '13:00'
String toApiTime(String uiTime) {
  final parts = uiTime.trim().split(RegExp(r'[\s:]+')); // [01, 00, PM]
  var hour = int.parse(parts[0]);
  final minute = parts[1];
  final isPm = parts.length > 2 && parts[2].toUpperCase() == 'PM';
  if (isPm && hour != 12) hour += 12;
  if (!isPm && hour == 12) hour = 0;
  return '${hour.toString().padLeft(2, '0')}:$minute';
}

/// DateTime -> '2026-12-01'
String toApiDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';