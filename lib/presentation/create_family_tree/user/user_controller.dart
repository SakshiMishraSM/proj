
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/user/user_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserController extends GetxController {
  static UserController get instance => Get.find();

  final userData = UserData().obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize with default values first
    userData.value = UserData();
    // Then try to load saved data
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataJson = prefs.getString('user_data');
      if (userDataJson != null) {
        userData.value = UserData.fromJson(json.decode(userDataJson));
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      // Continue with default values if loading fails
    }
  }

  Future<void> saveUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataJson = json.encode(userData.value.toJson());
      await prefs.setString('user_data', userDataJson);
    } catch (e) {
      debugPrint('Error saving user data: $e');
      // Show a user-friendly message
      Get.snackbar(
        'Notice',
        'Changes may not persist after app restart',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.white,
        colorText: Colors.black,
        duration: const Duration(seconds: 3),
      );
    }
  }
}
