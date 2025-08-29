import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'logger_service.dart';

// Global logger instance
final LoggerService logger = LoggerService();

/// A global exception handler that captures uncaught exceptions
/// and logs them appropriately
class GlobalExceptionHandler {
  static final GlobalExceptionHandler _instance =
      GlobalExceptionHandler._internal();
  factory GlobalExceptionHandler() => _instance;

  GlobalExceptionHandler._internal();

  /// Initialize the global exception handlers
  void initialize() {
    // Handle Flutter errors
    FlutterError.onError = (FlutterErrorDetails details) {
      _handleFlutterError(details);
    };

    // Handle Dart errors
    PlatformDispatcher.instance.onError = (error, stack) {
      _handlePlatformError(error, stack);
      return true;
    };

    // Handle Zone errors (for async operations)
    runZonedGuarded(() {}, (error, stackTrace) {
      _handleZoneError(error, stackTrace);
    });
  }

  /// Handle Flutter-specific errors
  void _handleFlutterError(FlutterErrorDetails details) {
    logger.e('Flutter Error', details.exception, details.stack);

    // Report to the Flutter framework
    FlutterError.presentError(details);
  }

  /// Handle platform-level errors
  bool _handlePlatformError(Object error, StackTrace stack) {
    logger.e('Platform Error', error, stack);
    return true;
  }

  /// Handle Zone errors (usually from async operations)
  void _handleZoneError(Object error, StackTrace stackTrace) {
    logger.e('Uncaught Async Error', error, stackTrace);
  }

  /// Show a user-friendly error dialog
  void showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show a user-friendly error snackbar
  void showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withValues(alpha: 0.8),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 5),
    );
  }
}
