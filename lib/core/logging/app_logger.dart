import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._();
  static final Logger instance = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 120,
      colors: false,
      printEmojis: false,
      noBoxingByDefault: true,
    ),
  );
}
