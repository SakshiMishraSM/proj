// lib/presentation/view_all_category/view_all_category_logic.dart

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'TemplateApiService.dart';
import 'view_all_category_state.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:http/http.dart' as http;
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'dart:convert';

class View_all_categoryLogic extends GetxController {
  final View_all_categoryState state = View_all_categoryState();
  late final TemplateService _templateService;

  @override
  void onInit() {
    super.onInit();

    // Initialize service
    _templateService = TemplateService(NetworkApiServices());

    // Get category data from parameters
    _getArgumentsData();

    // Fetch templates data
    fetchTemplates();
  }

  /// Process arguments passed to this screen
  void _getArgumentsData() {
    // Get category ID from route parameters
    final arguments = Get.arguments;
    print(arguments);

    if (arguments != null && arguments is Map<String, dynamic>) {
      // If we received a category object
      if (arguments.containsKey('id')) {
        state.selectedCategoryId.value = arguments['id'] as int;
      }

      if (arguments.containsKey('name')) {
        state.selectedCategoryName.value = arguments['name'] as String;
      }
    } else if (Get.parameters.containsKey('id')) {
      // If we received parameters in the URL
      state.selectedCategoryId.value =
          int.tryParse(Get.parameters['id'] ?? '0') ?? 0;
    }

    debugPrint('Selected Category ID: ${state.selectedCategoryId.value}');
  }

  /// Fetch templates from API for the selected category
  Future<void> fetchTemplates() async {
    try {
      // Show loading state
      state.isLoading.value = true;
      state.hasError.value = false;

      // Check if we have a valid category ID
      if (state.selectedCategoryId.value <= 0) {
        state.hasError.value = true;
        state.errorMessage.value = 'Invalid category ID';
        return;
      }

      // Fetch templates data from API
      final result = await _templateService
          .getTemplatesByCategory(state.selectedCategoryId.value);

      // Process response
      result.fold((failure) {
        // Handle error
        state.hasError.value = true;
        state.errorMessage.value = failure.message;
        debugPrint('Error fetching templates: ${failure.message}');
      }, (response) {
        // Store response data
        state.templateResponse.value = response;
        debugPrint('Fetched ${response.templates.length} template categories');
      });
    } catch (e) {
      // Handle unexpected errors
      state.hasError.value = true;
      state.errorMessage.value = 'Unexpected error occurred: $e';
      debugPrint('Unexpected error fetching templates: $e');
    } finally {
      // Hide loading state
      state.isLoading.value = false;
    }
  }

  /// Toggle favorite filter
  void toggleFavoriteFilter() {
    state.showFavoriteOnly.value = !state.showFavoriteOnly.value;
  }

  /// Add template to favorites
  Future<void> toggleFavorite(int templateId) async {
    // Check if user is logged in
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    if (token.isEmpty) {
      // Redirect to sign up screen if token is not available
      Get.toNamed('/login_signup_screen');
      return;
    }

    try {
      // Show loading indicator if needed
      // state.isLoading.value = true;

      final url = '${AppUrl.baseUrl}/template/favourite';

      // Make API call to add template to favorites
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'template': templateId,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Successfully added to favorites
        Get.snackbar(
          'Success',
          'Added to favorites',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        // Handle error
        Get.snackbar(
          'Error',
          'Failed to add to favorites',
          snackPosition: SnackPosition.BOTTOM,
        );
        debugPrint('Error adding to favorites: ${response.body}');
      }
    } catch (e) {
      // Handle unexpected errors
      Get.snackbar(
        'Error',
        'An error occurred',
        snackPosition: SnackPosition.BOTTOM,
      );
      debugPrint('Unexpected error adding to favorites: $e');
    } finally {
      // Hide loading indicator if needed
      // state.isLoading.value = false;
    }
  }

  /// Retry fetching data
  void retryFetch() {
    fetchTemplates();
  }
}
