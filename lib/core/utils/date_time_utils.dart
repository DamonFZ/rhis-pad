import 'package:intl/intl.dart';

abstract final class DateTimeUtils {
  static final _date = DateFormat('yyyy-MM-dd');
  static final _dateTime = DateFormat('yyyy-MM-dd HH:mm');
  static final _time = DateFormat('HH:mm');
  static final _md = DateFormat('M/d');
  static final _weekday = DateFormat('EEEE', 'zh');

  static String formatDate(DateTime value) => _date.format(value);
  static String formatDateTime(DateTime value) => _dateTime.format(value);
  static String formatTime(DateTime value) => _time.format(value);
  static String formatMd(DateTime value) => _md.format(value);
  static String formatWeekday(DateTime value) => _weekday.format(value);

  static DateTime startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime startOfWeek(DateTime value) {
    final day = startOfDay(value);
    // 周一为一周起点
    final offset = (day.weekday - DateTime.monday) % 7;
    return day.subtract(Duration(days: offset));
  }

  static List<DateTime> weekDates(DateTime value) {
    final start = startOfWeek(value);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// 解析后端 YYYY-MM-DDTHH:mm:ss 等本地时间字符串。
  static DateTime? parse(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw.replaceFirst(' ', 'T'))?.toLocal();
  }

  static String? toApiDate(DateTime? value) =>
      value == null ? null : _date.format(value);

  static String toApiDateTime(DateTime value) => _dateTime.format(value);
}
