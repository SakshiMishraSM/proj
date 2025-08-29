import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

/// A production-ready logging service that provides different log levels
/// and includes functionality to save logs to files for production environments.
class LoggerService {
  static final LoggerService _instance = LoggerService._internal();
  factory LoggerService() => _instance;

  late Logger _logger;
  String? _logFilePath;
  final String _sessionId = const Uuid().v4();
  final DateFormat _dateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
  bool _isInitialized = false;

  // Log levels configuration
  static const Level _debugLevel = Level.debug;
  static const Level _productionLevel = Level.warning;

  LoggerService._internal() {
    _initializeLogger();
  }

  /// Initialize the logger based on environment
  Future<void> _initializeLogger() async {
    if (_isInitialized) return;

    // Configure file output in production mode
    if (!kDebugMode) {
      await _setupLogFile();
    }

    // Configure the logger based on the environment
    _logger = Logger(
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: kDebugMode, // Only use colors in debug mode
        printEmojis: kDebugMode, // Only use emojis in debug mode
        printTime: true,
      ),
      level: kDebugMode ? _debugLevel : _productionLevel,
      output: kDebugMode ? ConsoleOutput() : _getLogOutput(),
    );

    _isInitialized = true;
  }

  /// Configure the output destination based on environment
  LogOutput _getLogOutput() {
    return MultiOutput([
      ConsoleOutput(),
      if (_logFilePath != null) FileOutput(file: File(_logFilePath!)),
    ]);
  }

  /// Set up a log file for production mode
  Future<void> _setupLogFile() async {
    try {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String logDirPath = '${appDocDir.path}/logs';

      // Create the logs directory if it doesn't exist
      final Directory logDir = Directory(logDirPath);
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
      }

      // Create a log file with the current date and session ID
      final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _logFilePath = '$logDirPath/app_log_${today}_$_sessionId.log';

      // Clean up old log files
      await _cleanupOldLogs(logDir);
    } catch (e) {
      // If we can't set up the log file, we'll fall back to console logging only
      debugPrint('Failed to set up log file: $e');
    }
  }

  /// Clean up log files older than 7 days
  Future<void> _cleanupOldLogs(Directory logDir) async {
    try {
      final DateTime now = DateTime.now();
      final List<FileSystemEntity> files = await logDir.list().toList();

      for (FileSystemEntity file in files) {
        if (file is File && file.path.endsWith('.log')) {
          final FileStat stat = await file.stat();
          final DateTime fileDate = stat.modified;

          // If the file is older than 7 days, delete it
          if (now.difference(fileDate).inDays > 7) {
            await file.delete();
          }
        }
      }
    } catch (e) {
      // If we can't clean up logs, just continue
      debugPrint('Failed to clean up old logs: $e');
    }
  }

  // Log methods
  void d(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  void i(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  void w(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  void e(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  void wtf(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// Log HTTP requests with appropriate level
  void logRequest(String method, String url,
      {dynamic body, Map<String, String>? headers}) {
    final String timestamp = _dateFormatter.format(DateTime.now());
    final String message = '''
    REQUEST [$timestamp]:
    → $method $url
    → Headers: ${_sanitizeHeaders(headers)}
    → Body: ${_truncateIfNeeded(body)}
    ''';

    _logger.d(message);
  }

  /// Log HTTP responses with appropriate level
  void logResponse(String method, String url, int statusCode, dynamic body,
      {int responseTimeMs = 0}) {
    final String timestamp = _dateFormatter.format(DateTime.now());
    final level = statusCode >= 400 ? 'ERROR' : 'INFO';
    final String message = '''
    RESPONSE [$timestamp] $level:
    ← $method $url
    ← Status Code: $statusCode
    ← Response time: ${responseTimeMs}ms
    ← Body: ${_truncateIfNeeded(body)}
    ''';

    if (statusCode >= 400) {
      _logger.e(message);
    } else {
      _logger.d(message);
    }
  }

  /// Log errors with appropriate level and context
  void logError(String context, dynamic error, [StackTrace? stackTrace]) {
    final String timestamp = _dateFormatter.format(DateTime.now());
    final String message = '''
    ERROR [$timestamp] in $context:
    → ${error.toString()}
    ''';

    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Sanitize headers to remove sensitive information
  String _sanitizeHeaders(Map<String, String>? headers) {
    if (headers == null) return 'null';

    final sanitizedHeaders = Map<String, String>.from(headers);

    // Remove sensitive information
    if (sanitizedHeaders.containsKey('Authorization')) {
      sanitizedHeaders['Authorization'] = 'Bearer [REDACTED]';
    }

    return sanitizedHeaders.toString();
  }

  /// Truncate long responses to avoid overloading logs
  String _truncateIfNeeded(dynamic data) {
    if (data == null) return 'null';

    final String stringData = data.toString();
    if (stringData.length > 1000) {
      return '${stringData.substring(0, 1000)}... [truncated, total length: ${stringData.length}]';
    }

    return stringData;
  }

  /// Get the file path where logs are being saved
  String? getLogFilePath() {
    return _logFilePath;
  }

  /// Export logs as a file for support/debugging
  Future<File?> exportLogs() async {
    if (_logFilePath == null) return null;

    try {
      final File logFile = File(_logFilePath!);
      if (await logFile.exists()) {
        final Directory tempDir = await getTemporaryDirectory();
        final String exportPath =
            '${tempDir.path}/export_logs_${DateTime.now().millisecondsSinceEpoch}.log';

        // Copy the log file to the export location
        await logFile.copy(exportPath);
        return File(exportPath);
      }
    } catch (e) {
      _logger.e('Failed to export logs', error: e);
    }

    return null;
  }
}

// Global logger instance for easy access throughout the app
final logger = LoggerService();
