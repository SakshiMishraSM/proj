import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'pref_utils.dart';
import '../../routes/app_routes.dart';

class SessionHandler {
  static bool _isShowingDialog = false;

  static void handleSessionExpired(BuildContext context) {
    if (_isShowingDialog) return;
    _isShowingDialog = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Session Expired'),
          content: const Text(
              'Your session has expired. Please login again to continue.'),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                _isShowingDialog = false;
                // Clear all stored preferences
                PrefUtils.clearPreferencesData();
                // Navigate to sign up screen
                Get.offAllNamed(AppRoutes.signupScreen);
              },
            ),
          ],
        );
      },
    );
  }
}
