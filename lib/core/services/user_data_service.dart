import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';

/// A simplified service for managing user data across the app using SharedPreferences
class UserDataService extends GetxService {
  static UserDataService get to => Get.find<UserDataService>();

  // Observable user data
  final userName = ''.obs;
  final userPhone = ''.obs;
  final userEmail = ''.obs;
  final loginType = ''.obs;
  final profileImage = Rxn<File>();
  final profileImagePath = ''.obs;

  Future<UserDataService> init() async {
    await loadUserData();
    return this;
  }

  /// Load user data from preferences
  Future<void> loadUserData() async {
    try {
      // Load basic user info from SharedPreferences

      userName.value = PrefUtils.getString("nname");
      userPhone.value = PrefUtils.getString(AppConstants.phone);
      userEmail.value = PrefUtils.getString(AppConstants.email);
      loginType.value = PrefUtils.getString("login_type");

      debugPrint("Loading user data - Name: ${userName.value}");
      debugPrint("Loading user data - Phone: ${userPhone.value}");
      debugPrint("Loading user data - Email: ${userEmail.value}");
      debugPrint("Loading user data - Login Type: ${loginType.value}");
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  /// Refresh user data from SharedPreferences
  Future<bool> refreshUserData() async {
    await loadUserData();
    return true;
  }

  /// Check if the user logged in with Google
  bool isGoogleLogin() {
    return loginType.value == 'google';
  }

  /// Get contact info (email for Google login, phone for regular login)
  String getContactInfo() {
    if (isGoogleLogin() && userEmail.value.isNotEmpty) {
      return userEmail.value;
    }
    return userPhone.value;
  }

  /// Update profile image
  Future<void> updateProfileImage(File? image) async {
    try {
      if (image != null && image.existsSync()) {
        profileImage.value = image;
        profileImagePath.value = image.path;
        await PrefUtils.setString(AppConstants.profileImage, image.path);
      } else if (image == null) {
        profileImage.value = null;
        profileImagePath.value = '';
        await PrefUtils.setString(AppConstants.profileImage, '');
      }
    } catch (e) {
      debugPrint('Error updating profile image: $e');
    }
  }

  @override
  void onClose() {
    // Clean up reactive variables to prevent memory leaks
    try {
      // Clear profile image reference
      profileImage.value = null;
      debugPrint('UserDataService: Disposed resources');
    } catch (e) {
      // Fail silently if resources are already disposed
      debugPrint('UserDataService: Error during disposal: $e');
    }
    super.onClose();
  }
}
