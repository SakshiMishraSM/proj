import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/theme_helper.dart';
import '../errors/failures.dart';
import 'api_response_handler.dart';

/// Centralized notification/alert system for consistent user feedback
class NotificationManager {
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal();

  final ThemeHelper _themeHelper = ThemeHelper();
  final ApiResponseHandler _responseHandler = ApiResponseHandler();

  /// Show success snackbar
  void showSuccess({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withValues(alpha: 0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: duration,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }

  /// Show error snackbar with smart error handling
  void showError({
    String? title,
    String? message,
    Failure? failure,
    Duration duration = const Duration(seconds: 4),
  }) {
    String errorTitle = title ?? _getErrorTitle(failure);
    String errorMessage = message ?? _getErrorMessage(failure);

    Get.snackbar(
      errorTitle,
      errorMessage,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withValues(alpha: 0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.error, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: duration,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }

  /// Show warning snackbar
  void showWarning({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange.withValues(alpha: 0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.warning, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: duration,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }

  /// Show info snackbar
  void showInfo({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.withValues(alpha: 0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.info, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: duration,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }

  /// Show loading snackbar (can be dismissed manually)
  SnackbarController showLoading({
    String title = 'Please wait',
    String message = 'Processing your request...',
  }) {
    return Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: _themeHelper.primaryColor.withValues(alpha: 0.9),
      colorText: Colors.white,
      icon: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 30), // Long duration for manual dismiss
      isDismissible: false,
      showProgressIndicator: false,
    );
  }

  /// Show confirmation dialog
  Future<bool?> showConfirmation({
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
  }) {
    return Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              cancelText,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor ?? _themeHelper.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              confirmText,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Show error dialog with retry option
  Future<bool?> showErrorDialog({
    String? title,
    String? message,
    Failure? failure,
    String retryText = 'Retry',
    String cancelText = 'Cancel',
    bool showRetry = true,
  }) {
    String errorTitle = title ?? _getErrorTitle(failure);
    String errorMessage = message ?? _getErrorMessage(failure);

    return Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                errorTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          errorMessage,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          if (showRetry)
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(
                cancelText,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ElevatedButton(
            onPressed: () => Get.back(result: showRetry ? true : false),
            style: ElevatedButton.styleFrom(
              backgroundColor: showRetry ? _themeHelper.primaryColor : Colors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              showRetry ? retryText : 'OK',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Get appropriate error title based on failure type
  String _getErrorTitle(Failure? failure) {
    if (failure == null) return 'Error';

    if (_responseHandler.isNetworkError(failure)) {
      return 'Connection Error';
    } else if (_responseHandler.isAuthError(failure)) {
      return 'Authentication Error';
    } else if (_responseHandler.isServerError(failure)) {
      return 'Server Error';
    } else {
      return 'Error';
    }
  }

  /// Get error message from failure or default
  String _getErrorMessage(Failure? failure) {
    if (failure == null) return 'An unexpected error occurred';
    return _responseHandler.getErrorMessage(failure);
  }
}

/// Global instance for easy access
final NotificationManager notificationManager = NotificationManager();