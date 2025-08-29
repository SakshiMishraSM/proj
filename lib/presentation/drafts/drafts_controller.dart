import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/data/models/DraftModel.dart';
import 'package:nyota_user/data/repositories/drafts_repository.dart';
import 'package:nyota_user/core/errors/failures.dart';
import 'package:nyota_user/core/services/notification_manager.dart';

/// Controller for the Drafts screen
class DraftsController extends GetxController {
  // Dependencies
  final DraftsRepository _draftsRepository = DraftsRepository();
  final NotificationManager _notificationManager = NotificationManager();
  final logger = Logger();

  // Observable state variables
  final RxList<DraftModel> drafts = <DraftModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isAuthenticated = true.obs;
  
  // Pagination state variables
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = true.obs;
  final RxBool isLoadingMore = false.obs;
  final int pageSize = 20;

  @override
  void onInit() {
    super.onInit();
    fetchDrafts();
  }

  /// Fetches first page of drafts from the API
  Future<void> fetchDrafts() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      isAuthenticated.value = true;
      currentPage.value = 1;
      hasMore.value = true;

      final response = await _draftsRepository.fetchDraftsPage(page: 1, pageSize: pageSize);

      // Reverse the drafts list to show latest first
      final reversedDrafts = response.results.reversed.toList();

      // Replace the drafts list (first page)
      drafts.assignAll(reversedDrafts);
      
      // Check if there are more pages
      hasMore.value = response.next != null;

      if (drafts.isEmpty) {
        logger.d('No drafts found');
      } else {
        logger.d('Loaded ${drafts.length} drafts (page 1)');
      }
    } on AuthFailure catch (e) {
      // Authentication error - user needs to login
      logger.e('Authentication error: $e');
      isAuthenticated.value = false;
      hasError.value = true;
      errorMessage.value = 'Authentication required';
    } on Failure catch (e) {
      // Other typed errors
      logger.e('Error fetching drafts: $e');
      isAuthenticated.value = true;
      hasError.value = true;
      errorMessage.value = e.message;
    } catch (e) {
      // Unexpected errors
      logger.e('Unexpected error fetching drafts: $e');
      isAuthenticated.value = true;
      hasError.value = true;
      errorMessage.value = 'An unexpected error occurred. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Refreshes the drafts list (resets to first page)
  Future<void> refreshDrafts() async {
    try {
      isRefreshing.value = true;
      hasError.value = false;
      isAuthenticated.value = true;
      currentPage.value = 1;
      hasMore.value = true;

      final response = await _draftsRepository.fetchDraftsPage(page: 1, pageSize: pageSize);

      // Reverse the drafts list to show latest first
      final reversedDrafts = response.results.reversed.toList();

      // Replace the drafts list (reset to first page)
      drafts.assignAll(reversedDrafts);
      
      // Check if there are more pages
      hasMore.value = response.next != null;

      if (drafts.isEmpty) {
        logger.d('No drafts found after refresh');
      } else {
        logger.d('Refreshed ${drafts.length} drafts (page 1)');
      }
    } on AuthFailure catch (e) {
      // Authentication error - user needs to login
      logger.e('Authentication error: $e');
      isAuthenticated.value = false;
      hasError.value = true;
      errorMessage.value = 'Authentication required';
    } on Failure catch (e) {
      // Other typed errors
      logger.e('Error refreshing drafts: $e');
      isAuthenticated.value = true;
      hasError.value = true;
      errorMessage.value = e.message;
    } catch (e) {
      // Unexpected errors
      logger.e('Unexpected error refreshing drafts: $e');
      isAuthenticated.value = true;
      hasError.value = true;
      errorMessage.value = 'An unexpected error occurred. Please try again.';
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Loads more drafts (next page)
  Future<void> loadMoreDrafts() async {
    if (isLoadingMore.value || !hasMore.value) return;
    
    try {
      isLoadingMore.value = true;
      hasError.value = false;
      
      final nextPage = currentPage.value + 1;
      final response = await _draftsRepository.fetchDraftsPage(page: nextPage, pageSize: pageSize);

      // Reverse the new drafts to show latest first
      final reversedNewDrafts = response.results.reversed.toList();

      // Append new drafts to existing list
      drafts.addAll(reversedNewDrafts);
      
      // Update pagination state
      currentPage.value = nextPage;
      hasMore.value = response.next != null;

      logger.d('Loaded ${reversedNewDrafts.length} more drafts (page $nextPage). Total: ${drafts.length}');
    } on AuthFailure catch (e) {
      // Authentication error - user needs to login
      logger.e('Authentication error: $e');
      isAuthenticated.value = false;
      hasError.value = true;
      errorMessage.value = 'Authentication required';
    } on Failure catch (e) {
      // Other typed errors
      logger.e('Error loading more drafts: $e');
      isAuthenticated.value = true;
      hasError.value = true;
      errorMessage.value = e.message;
    } catch (e) {
      // Unexpected errors
      logger.e('Unexpected error loading more drafts: $e');
      isAuthenticated.value = true;
      hasError.value = true;
      errorMessage.value = 'An unexpected error occurred. Please try again.';
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Handles tap on a draft item
  void onDraftTap(DraftModel draft) async {
    try {
      logger.d('Tapped on draft with ID: ${draft.id}');
      
      // Show loading notification
      final loadingSnackbar = _notificationManager.showLoading(
        title: 'Loading Draft',
        message: 'Preparing your draft for editing...',
      );
      
      final backgroundImageUrl = await _draftsRepository.fetchSpecificDraft(draft.id);
      
      // Dismiss loading notification
      loadingSnackbar.close();
      
      logger.d('Background image URL: $backgroundImageUrl');

      // Navigate to the appropriate editor based on draft type
      // For now, assume drafts with grid data should go to grid collage
      // You could add draft type detection logic here
      Get.toNamed('/collage', arguments: {
        'draftId': draft.id,
        'imageUrl': backgroundImageUrl,
        'templateName': 'Draft ${draft.id}',
      });
    } on Failure catch (e) {
      logger.e('Error loading draft: $e');
      _notificationManager.showError(
        title: 'Failed to Load Draft',
        failure: e,
      );
    } catch (e) {
      logger.e('Unexpected error loading draft: $e');
      _notificationManager.showError(
        title: 'Error',
        message: 'An unexpected error occurred while loading the draft.',
      );
    }
  }

  /// Deletes a draft
  Future<void> deleteDraft(DraftModel draft) async {
    try {
      logger.d('Deleting draft with ID: ${draft.id}');

      // Show loading notification
      final loadingSnackbar = _notificationManager.showLoading(
        title: 'Deleting Draft',
        message: 'Please wait...',
      );

      final success = await _draftsRepository.deleteDraft(draft.id);

      // Dismiss loading notification
      loadingSnackbar.close();

      if (success) {
        // Remove the draft from the list
        drafts.removeWhere((item) => item.id == draft.id);

        // Show success message
        _notificationManager.showSuccess(
          title: 'Success',
          message: 'Draft deleted successfully',
        );
        
        logger.d('Draft deleted successfully. Remaining drafts: ${drafts.length}');
      }
    } on Failure catch (e) {
      logger.e('Error deleting draft: $e');
      _notificationManager.showError(
        title: 'Delete Failed',
        failure: e,
      );
    } catch (e) {
      logger.e('Unexpected error deleting draft: $e');
      _notificationManager.showError(
        title: 'Error',
        message: 'An unexpected error occurred while deleting the draft.',
      );
    }
  }

  @override
  void onClose() {
    // Clean up resources to prevent memory leaks
    try {
      // The logger instance doesn't need explicit disposal in most logger implementations
      logger.d('DraftsController: Disposing resources');
    } catch (e) {
      // Fail silently if logger is already disposed
    }
    super.onClose();
  }
}