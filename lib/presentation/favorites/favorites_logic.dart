import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/errors/failures.dart';
import 'package:nyota_user/core/services/notification_manager.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/repositories/favorites_repository.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'favorites_state.dart';

class FavoritesLogic extends GetxController {
  final FavoritesState state = FavoritesState();
  final FavoritesRepository _favoritesRepository = FavoritesRepository();
  final NotificationManager _notificationManager = NotificationManager();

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
    Get.toNamed(AppRoutes.signupScreen);
  }

  /// Fetch favorite templates from API
  Future<void> fetchFavorites() async {
    if (state.isLoading.value) return;

    try {
      state.isLoading.value = true;
      state.hasError.value = false;
      state.errorMessage.value = '';
      state.isAuthenticated.value = true;

      final favorites = await _favoritesRepository.fetchFavorites();

      // Update state
      state.favorites.assignAll(favorites);
      state.hasMoreItems.value = false; // Assuming no pagination for now

      if (favorites.isEmpty) {
        state.errorMessage.value = 'No favorites found.';
      }
    } on AuthFailure catch (e) {
      // Authentication error - user needs to login
      debugPrint('Authentication error: $e');
      state.isAuthenticated.value = false;
      state.hasError.value = true;
      state.errorMessage.value = 'Authentication required';
    } on Failure catch (e) {
      // Other typed errors
      debugPrint('Error fetching favorites: $e');
      state.isAuthenticated.value = true;
      state.hasError.value = true;
      state.errorMessage.value = e.message;
    } catch (e) {
      // Unexpected errors
      debugPrint('Unexpected error fetching favorites: $e');
      state.isAuthenticated.value = true;
      state.hasError.value = true;
      state.errorMessage.value = 'An unexpected error occurred. Please try again.';
    } finally {
      state.isLoading.value = false;
    }
  }

  /// Remove template from favorites with optimistic UI update
  Future<void> removeFavorite(int templateId) async {
    // Store the removed item for potential rollback
    final removedFavorite = state.favorites.firstWhereOrNull(
          (favorite) => favorite.template['id'] == templateId,
    );

    if (removedFavorite == null) {
      debugPrint('Template with ID $templateId not found in favorites');
      return;
    }

    final originalIndex = state.favorites.indexOf(removedFavorite);

    try {
      // Optimistic UI update - remove immediately from UI
      state.favorites.removeWhere((favorite) => favorite.template['id'] == templateId);

      // Call repository method
      await _favoritesRepository.removeFavorite(templateId);

      // Show success notification
      _notificationManager.showSuccess(
        title: 'Removed',
        message: 'Template removed from favorites',
        duration: const Duration(seconds: 2),
      );
      
    } on Failure catch (e) {
      // Repository error - rollback the UI change
      _rollbackFavoriteRemoval(removedFavorite, originalIndex);
      _notificationManager.showError(
        title: 'Remove Failed',
        failure: e,
      );
      debugPrint('Error removing from favorites: $e');
    } catch (e) {
      // Unexpected error - rollback the UI change
      _rollbackFavoriteRemoval(removedFavorite, originalIndex);
      _notificationManager.showError(
        title: 'Error',
        message: 'An unexpected error occurred while removing from favorites.',
      );
      debugPrint('Unexpected error removing from favorites: $e');
    }
  }

  /// Rollback favorite removal in case of API failure
  void _rollbackFavoriteRemoval(FavoriteTemplate favorite, int originalIndex) {
    if (originalIndex >= 0 && originalIndex <= state.favorites.length) {
      state.favorites.insert(originalIndex, favorite);
    } else {
      state.favorites.add(favorite);
    }
  }

  /// Show removal feedback
  // void _showRemovalFeedback(String message) {
  //   Get.showSnackbar(
  //     GetSnackBar(
  //       message: message,
  //       duration: const Duration(milliseconds: 1500),
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.orange.withValues(alpha: 0.8),
  //       margin: const EdgeInsets.all(16),
  //       borderRadius: 8,
  //       isDismissible: true,
  //     ),
  //   );
  // }

  /// Show success feedback
  // void _showSuccessFeedback(String message) {
  //   Get.showSnackbar(
  //     GetSnackBar(
  //       message: message,
  //       duration: const Duration(seconds: 2),
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.green.withValues(alpha: 0.8),
  //       margin: const EdgeInsets.all(16),
  //       borderRadius: 8,
  //       isDismissible: true,
  //     ),
  //   );
  // }


  /// Navigate to image editor with template data
  void navigateToEditor(FavoriteTemplate favorite) {
    final template = favorite.template;
    Get.toNamed('/image-edit', arguments: {
      'templateId': template['id'],
      'imageUrl': template['preview_image'],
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

  /// Batch remove multiple favorites (for future enhancement)
  Future<void> removeFavorites(List<int> templateIds) async {
    final List<MapEntry<FavoriteTemplate, int>> removedItems = [];

    try {
      // Optimistically remove all items
      for (final templateId in templateIds) {
        final removedFavorite = state.favorites.firstWhereOrNull(
              (favorite) => favorite.template['id'] == templateId,
        );

        if (removedFavorite != null) {
          final originalIndex = state.favorites.indexOf(removedFavorite);
          removedItems.add(MapEntry(removedFavorite, originalIndex));
          state.favorites.removeWhere((favorite) => favorite.template['id'] == templateId);
        }
      }

      // Show loading notification
      final loadingSnackbar = _notificationManager.showLoading(
        title: 'Removing Items',
        message: 'Removing ${templateIds.length} items from favorites...',
      );

      // Use repository method for batch removal
      final results = await _favoritesRepository.removeFavorites(templateIds);

      // Dismiss loading notification
      loadingSnackbar.close();

      final failedRemovals = <MapEntry<FavoriteTemplate, int>>[];
      for (int i = 0; i < results.length; i++) {
        if (!results[i]) {
          failedRemovals.add(removedItems[i]);
        }
      }

      // Rollback failed removals
      for (final failed in failedRemovals) {
        _rollbackFavoriteRemoval(failed.key, failed.value);
      }

      final successCount = templateIds.length - failedRemovals.length;
      if (successCount > 0) {
        _notificationManager.showSuccess(
          title: 'Success',
          message: 'Removed $successCount items from favorites',
        );
      }
      if (failedRemovals.isNotEmpty) {
        _notificationManager.showError(
          title: 'Partial Failure',
          message: 'Failed to remove ${failedRemovals.length} items',
        );
      }

    } catch (e) {
      // Rollback all changes
      for (final item in removedItems) {
        _rollbackFavoriteRemoval(item.key, item.value);
      }
      _notificationManager.showError(
        title: 'Error',
        message: 'Failed to remove items from favorites',
      );
    }
  }

  @override
  void onClose() {
    // Clean up resources to prevent memory leaks
    try {
      // Dispose of state resources
      state.dispose();
      debugPrint('FavoritesLogic: Disposed successfully');
    } catch (e) {
      // Fail silently if resources are already disposed
      debugPrint('FavoritesLogic: Error during disposal: $e');
    }
    super.onClose();
  }
}