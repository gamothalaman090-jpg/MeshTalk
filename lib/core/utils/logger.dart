import 'package:logger/logger.dart';

/// Structured app logger — single instance.
/// Maps to backend-skill pattern of structured JSON logs with context.
final AppLogger log = AppLogger._();

class AppLogger {
  AppLogger._();

  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 100,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  void d(String message, {Object? data, String? tag}) =>
      _logger.d(_format(message, data, tag));

  void i(String message, {Object? data, String? tag}) =>
      _logger.i(_format(message, data, tag));

  void w(String message, {Object? data, String? tag}) =>
      _logger.w(_format(message, data, tag));

  void e(String message, {Object? error, StackTrace? stack, String? tag}) =>
      _logger.e(_format(message, error, tag), error: error, stackTrace: stack);

  String _format(String msg, Object? data, String? tag) =>
      tag != null ? '[$tag] $msg${data != null ? ' | $data' : ''}' : msg;
}
