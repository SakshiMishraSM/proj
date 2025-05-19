import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/data/models/DraftModel.dart';
import 'package:nyota_user/presentation/drafts/drafts_service.dart';

/// Controller for the Drafts screen
class DraftsController extends GetxController {
  // Dependencies
  final DraftsService _draftsService = DraftsService();
  final logger = Logger();

  // Observable state variables
  final RxList<DraftModel> drafts = <DraftModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDrafts();
  }

  /// Fetches drafts from the API
  Future<void> fetchDrafts() async {
    try {
      isLoading.value = true;
      hasError.value = false;

      final response = await _draftsService.fetchDrafts();

      // Reverse the drafts list to show latest first
      final reversedDrafts = response.results.reversed.toList();

      // Update the drafts list
      drafts.assignAll(reversedDrafts);

      if (drafts.isEmpty) {
        logger.d('No drafts found');
      } else {
        logger.d('Loaded ${drafts.length} drafts');
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load drafts: ${e.toString()}';
      logger.e('Error fetching drafts: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Refreshes the drafts list
  Future<void> refreshDrafts() async {
    try {
      isRefreshing.value = true;
      hasError.value = false;

      final response = await _draftsService.fetchDrafts();

      // Reverse the drafts list to show latest first
      final reversedDrafts = response.results.reversed.toList();

      // Update the drafts list
      drafts.assignAll(reversedDrafts);

      if (drafts.isEmpty) {
        logger.d('No drafts found after refresh');
      } else {
        logger.d('Refreshed ${drafts.length} drafts');
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to refresh drafts: ${e.toString()}';
      logger.e('Error refreshing drafts: $e');
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Handles tap on a draft item
  void onDraftTap(DraftModel draft) async {
    logger.d('Tapped on draft with ID: ${draft.id}');
    String backgroundImageUrl = await _draftsService.fetchSpecificDraft(draft.id);
    logger.d('Background image URL: $backgroundImageUrl');

    // Navigate to the edit screen with the draft ID
    Get.toNamed('/image-edit', arguments: {
      'draftId': draft.id,
      'imageUrl': backgroundImageUrl,
      'templateName': 'Draft ${draft.id}',
    });
  }

  /// Deletes a draft
  Future<void> deleteDraft(DraftModel draft) async {
    try {
      logger.d('Deleting draft with ID: ${draft.id}');

      final success = await _draftsService.deleteDraft(draft.id);

      if (success) {
        // Remove the draft from the list
        drafts.removeWhere((item) => item.id == draft.id);

        // Show success message
        Get.snackbar(
          'Success',
          'Draft deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      logger.e('Error deleting draft: $e');

      // Show error message
      Get.snackbar(
        'Error',
        'Failed to delete draft: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        duration: const Duration(seconds: 3),
      );
    }
  }
}