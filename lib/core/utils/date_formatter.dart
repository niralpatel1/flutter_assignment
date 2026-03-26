import 'package:intl/intl.dart';

class DateFormatter {
  /// Format: dd-MMM-yyyy HH:mm  e.g. 01-Nov-2022 11:10
  static final DateFormat displayFormat = DateFormat('dd-MMM-yyyy HH:mm');

  /// Format for API body: yyyy-MM-dd HH:mm:ss
  static final DateFormat apiFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  static String toDisplay(DateTime dt) => displayFormat.format(dt);

  static String toApi(DateTime dt) => apiFormat.format(dt);

  /// Parse display string back to DateTime — returns null if invalid
  static DateTime? parseDisplay(String value) {
    try {
      return displayFormat.parseStrict(value);
    } catch (_) {
      return null;
    }
  }

  /// Returns true if given string is a valid date in display format
  static bool isValidDate(String value) => parseDisplay(value) != null;
}