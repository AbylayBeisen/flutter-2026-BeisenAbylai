import 'dart:developer' as developer;

/// Logs an error with a tag. Works in debug and profile builds.
void logError(String tag, Object error, [StackTrace? stackTrace]) {
  developer.log(
    error.toString(),
    name: tag,
    level: 1000,
    error: error is String ? null : error,
    stackTrace: stackTrace,
  );
}