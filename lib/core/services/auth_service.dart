import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:nyota_user/routes/app_routes.dart';

/// Service for handling authentication-related operations
class AuthService {


  /// Delete the user account
  static Future<bool> deleteAccount({
    required BuildContext context,
    bool showConfirmation = true,
  }) async {
    // Get the auth token
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    if (token.isEmpty) {
      _showErrorMessage('Authentication token not found. Please login again.');
      return false;
    }

    try {
      // If confirmation is required, show dialog first
      if (showConfirmation) {
        final bool confirmed = await _showDeleteConfirmationDialog(context);
        if (!confirmed) {
          return false;
        }
      }

      // Show loading dialog
      _showLoadingDialog(context);

      // Make DELETE request
      final response = await http.delete(
        Uri.parse('${AppUrl.baseUrl}/auth/delete-account/'),
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request timed out');
        },
      );

      // Hide loading dialog
      Navigator.of(context, rootNavigator: true).pop();

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 204) {
        // Successfully deleted account
        _showSuccessMessage('Account successfully deleted');

        // Clear all stored preferences
        PrefUtils.clearPreferencesData();

        // Navigate to signup screen
        Get.offAllNamed(AppRoutes.signupScreen);
        return true;
      } else {
        // Error deleting account
        final responseData =
            response.body.isNotEmpty ? jsonDecode(response.body) : null;
        final errorMessage = responseData != null
            ? responseData['message'] ?? 'Failed to delete account'
            : 'Failed to delete account';

        _showErrorMessage(errorMessage);
        return false;
      }
    } catch (error) {
      // Hide loading dialog if it's showing
      if (Navigator.canPop(context)) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      _showErrorMessage('Error: ${error.toString()}');
      return false;
    }
  }

  // Show a confirmation dialog for account deletion
  static Future<bool> _showDeleteConfirmationDialog(
      BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: const Text(
            'Are you sure you want to delete your account? This action cannot be undone, and all your data will be permanently deleted.',
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'DELETE',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  // Show a loading dialog
  static void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Deleting account...'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Show error message
  static void _showErrorMessage(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    );
  }

  // Show success message
  static void _showSuccessMessage(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade900,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    );
  }

  static void userActivityView(int TemplateId) async{
    final requestBody = {"template": TemplateId, "action_type": "view"};
    String token = PrefUtils.getString(AppConstants.accessToken, '');

    var response = NetworkApiServices().postApi(
        requestBody, "${AppUrl.baseUrl}/template/api/user/activity/", token);

    debugPrint("User activity response: ${response.toString()}");
  }


  static void userActivityEdit(int TemplateId) async{
    final requestBody = {"template": TemplateId, "action_type": "edit"};
    String token = PrefUtils.getString(AppConstants.accessToken, '');

    var response = NetworkApiServices().postApi(
        requestBody, "${AppUrl.baseUrl}/template/api/user/activity/", token);

    debugPrint("User activity response: ${response.toString()}");
  }
}
