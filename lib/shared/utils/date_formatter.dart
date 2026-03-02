class DateFormatter {
  static const Map<int, String> _months = {
    1: 'ene',
    2: 'feb',
    3: 'mar',
    4: 'abr',
    5: 'may',
    6: 'jun',
    7: 'jul',
    8: 'ago',
    9: 'sep',
    10: 'oct',
    11: 'nov',
    12: 'dic',
  };

  /// Formats a date string (ISO 8601) to "dd mes año" (e.g., "05 feb 2026")
  static String format(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Desconocido';
    
    try {
      final dateTime = DateTime.parse(dateStr);
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = _months[dateTime.month] ?? '';
      final year = dateTime.year;

      return '$day $month $year';
    } catch (e) {
      return dateStr; // Return original if parsing fails
    }
  }
}
