import 'package:intl/intl.dart';

class DateRangeHelper {
  static List<DateTimeRange> getCommonDateRanges() {
    final now = DateTime.now();
    
    return [
      DateTimeRange(
        name: 'Hari Ini',
        start: DateTime(now.year, now.month, now.day),
        end: now,
      ),
      DateTimeRange(
        name: 'Kemarin',
        start: DateTime(now.year, now.month, now.day - 1),
        end: DateTime(now.year, now.month, now.day - 1, 23, 59, 59),
      ),
      DateTimeRange(
        name: '7 Hari Terakhir',
        start: now.subtract(const Duration(days: 7)),
        end: now,
      ),
      DateTimeRange(
        name: '30 Hari Terakhir',
        start: now.subtract(const Duration(days: 30)),
        end: now,
      ),
      DateTimeRange(
        name: 'Bulan Ini',
        start: DateTime(now.year, now.month, 1),
        end: now,
      ),
      DateTimeRange(
        name: 'Bulan Lalu',
        start: DateTime(now.year, now.month - 1, 1),
        end: DateTime(now.year, now.month, 0, 23, 59, 59),
      ),
    ];
  }

  static String formatDateRange(DateTimeRange range) {
    final format = DateFormat('dd MMM yyyy');
    return '${format.format(range.start)} - ${format.format(range.end)}';
  }

  static String formatDateRangeShort(DateTimeRange range) {
    final startFormat = DateFormat('dd/MM');
    final endFormat = DateFormat('dd/MM/yy');
    
    if (range.start.year == range.end.year && 
        range.start.month == range.end.month) {
      return '${startFormat.format(range.start)}-${startFormat.format(range.end)}';
    }
    
    return '${startFormat.format(range.start)} - ${endFormat.format(range.end)}';
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
           date.month == now.month &&
           date.day == now.day;
  }

  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
           date.month == yesterday.month &&
           date.day == yesterday.day;
  }

  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return date.isAfter(startOfWeek.subtract(const Duration(days: 1)));
  }

  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }
}

class DateTimeRange {
  final String name;
  final DateTime start;
  final DateTime end;

  DateTimeRange({
    required this.name,
    required this.start,
    required this.end,
  });
}