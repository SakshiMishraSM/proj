import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'favorites_state.dart';

class FavoritesLogic extends GetxController {
  final FavoritesState state = FavoritesState();

  @override
  void onInit() {
    super.onInit();
    checkAuthAndLoadFavorites();
  }

  /// Check if user is authenticated and load favorites
  void checkAuthAndLoadFavorites() {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    if (token.isEmpty) {
      // Update state to show authentication required message instead of redirecting
      state.isLoading.value = false;
      state.hasError.value = true;
      state.isAuthenticated.value = false;
      state.errorMessage.value = 'Authentication required';
      return;
    }

    // User is authenticated, load favorites
    state.isAuthenticated.value = true;
    fetchFavorites();
  }

  /// Navigate to sign up screen
  void navigateToSignUp() {
    Get.toNamed(AppRoutes.SignupScreen);
  }

  /// Fetch favorite templates from API
  Future<void> fetchFavorites() async {
    if (state.isLoading.value) return;

    try {
      state.isLoading.value = true;
      state.hasError.value = false;
      state.errorMessage.value = '';

      final token = PrefUtils.getString(AppConstants.accessToken, '');
      final url = '${AppUrl.baseUrl}/template/favourite?page_size=1200';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final jsonData = jsonDecode(response.body);

        // Parse response data
        final count = jsonData['count'] ?? 0;
        final next = jsonData['next'];
        final previous = jsonData['previous'];
        final results = jsonData['results'] as List<dynamic>;

        // Convert results to FavoriteTemplate objects
        final favorites =
        results.map((item) => FavoriteTemplate.fromJson(item)).toList();

        // Update state
        state.favorites.assignAll(favorites);
        state.hasMoreItems.value = next != null;

        if (favorites.isEmpty) {
          state.errorMessage.value = 'No favorites found.';
        }
      } else {
        // Handle error response
        state.hasError.value = true;
        state.errorMessage.value = 'Failed to load favorites.';
        debugPrint('Error fetching favorites: ${response.body}');
      }
    } catch (e) {
      // Handle unexpected errors
      state.hasError.value = true;
      state.errorMessage.value = 'Unexpected error occurred: $e';
      debugPrint('Unexpected error fetching favorites: $e');
    } finally {
      state.isLoading.value = false;
    }
  }

  /// Remove template from favorites
  Future<void> removeFavorite(int templateId) async {
    try {
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      final url = '${AppUrl.baseUrl}/template/unfavourite/$templateId';

      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Successfully removed from favorites
        state.favorites
            .removeWhere((favorite) => favorite.template['id'] == templateId);

        Get.snackbar(
          'Success',
          'Removed from favorites',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        // Handle error
        Get.snackbar(
          'Error',
          'Failed to remove from favorites',
          snackPosition: SnackPosition.BOTTOM,
        );
        debugPrint('Error removing from favorites: ${response.body}');
      }
    } catch (e) {
      // Handle unexpected errors
      Get.snackbar(
        'Error',
        'An error occurred',
        snackPosition: SnackPosition.BOTTOM,
      );
      debugPrint('Unexpected error removing from favorites: $e');
    }
  }

  /// Navigate to image editor with template data
  void navigateToEditor(FavoriteTemplate favorite) {
    final template = favorite.template;
    Get.toNamed('/image-edit', arguments: {
      'templateId': template['id'],
      'imageUrl': template['background_image'],
      'templateName': template['name'],
    });
  }

  /// Refresh favorites list
  Future<void> refreshFavorites() async {
    if (!state.isAuthenticated.value) {
      // If not authenticated, just refresh the state to show login message
      state.isLoading.value = false;
      state.hasError.value = true;
      state.errorMessage.value = 'Authentication required';
      return;
    }

    state.currentPage.value = 1;
    state.favorites.clear();
    return fetchFavorites();
  }
}