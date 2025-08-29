// lib/presentation/view_all_subcategory/view_all_subcategory_controller.dart

import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/presentation/view_all_subcategory/subcategory_template_model.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'package:nyota_user/presentation/view_all_subcategory/subcategory_template_repository.dart';
import 'package:flutter/material.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ViewAllSubCategoryController extends GetxController {
  // Logger for debugging
  final logger = Logger();

  // Repository for fetching templates
  final SubCategoryTemplateRepository _repository =
      SubCategoryTemplateRepository();

  // Observable state variables
  final RxList<SubCategoryTemplateItem> templates =
      <SubCategoryTemplateItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  // Pagination variables
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxBool hasMorePages = false.obs;
  final RxBool isLoadingMore = false.obs;

  // Subcategory information
  final RxInt subCategoryId = 0.obs;
  final RxString subCategoryName = ''.obs;

  // Liked templates tracking
  final RxSet<int> likedTemplateIds = <int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadArgumentsAndData();
    loadLikedTemplates();
  }

  // Load liked templates from API or local storage
  void loadLikedTemplates() {
    try {
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isNotEmpty) {
        // If user is logged in, we can load their liked templates
        // This can be expanded to make an API call if needed
      }
    } catch (e) {
      logger.e('Error loading liked templates: $e');
    }
  }

  /// Loads arguments from navigation and fetches initial data
  void _loadArgumentsAndData() {
    final args = Get.arguments;
    if (args != null) {
      // Extract subcategory information from arguments
      subCategoryId.value = args['subCategoryId'] ?? 0;
      subCategoryName.value = args['subCategoryName'] ?? 'Templates';

      // Log what we're loading
      logger.d(
          'Loading templates for subcategory ID: ${subCategoryId.value}, name: ${subCategoryName.value}');

      // Load templates for this subcategory
      loadTemplates();
    } else {
      // Handle case where no arguments were provided
      hasError.value = true;
      errorMessage.value = 'No subcategory information provided';
      logger.e('No arguments provided to ViewAllSubCategoryController');
    }
  }

  /// Loads templates for the subcategory
  Future<void> loadTemplates() async {
    if (isLoading.value) return; // Prevent multiple simultaneous calls

    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      if (subCategoryId.value <= 0) {
        throw Exception('Invalid subcategory ID: ${subCategoryId.value}');
      }

      // Reset pagination to first page
      currentPage.value = 1;

      // Fetch templates from repository
      final response = await _repository.getTemplatesBySubCategory(
        subCategoryId.value,
        page: currentPage.value,
      );

      // Update state with fetched data
      templates.clear();
      templates.addAll(response.results);

      // Calculate total pages
      final totalItems = response.count;
      totalPages.value = (totalItems / 10).ceil(); // 10 items per page
      hasMorePages.value = currentPage.value < totalPages.value;

      logger.d(
          'Loaded ${templates.length} templates for subcategory ${subCategoryId.value}');
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load templates: ${e.toString()}';
      logger.e('Error loading templates: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads the next page of templates
  Future<void> loadMoreTemplates() async {
    if (isLoadingMore.value || !hasMorePages.value) return;

    try {
      isLoadingMore.value = true;

      // Increment page number
      currentPage.value++;

      // Fetch next page of templates
      final response = await _repository.getTemplatesBySubCategory(
        subCategoryId.value,
        page: currentPage.value,
      );

      // Add new templates to the list
      templates.addAll(response.results);

      // Update pagination status
      hasMorePages.value = currentPage.value < totalPages.value;

      logger.d('Loaded more templates, total now: ${templates.length}');
    } catch (e) {
      logger.e('Error loading more templates: $e');
      // Revert page number on error
      currentPage.value--;
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Refreshes the templates
  Future<void> refreshTemplates() async {
    try {
      // Don't set loading to true during refresh to avoid UI flicker
      hasError.value = false;
      errorMessage.value = '';

      await loadTemplates();
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to refresh templates';
      logger.e('Error refreshing templates: $e');
    }
  }

  /// Toggle like status for a template
  Future<void> toggleTemplateLike(int templateId) async {
    try {
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        // Redirect to login if not authenticated
        Get.toNamed('/login_signup_screen');
        return;
      }

      // Find template for analytics
      SubCategoryTemplateItem? template;
      for (var tmpl in templates) {
        if (tmpl.id == templateId) {
          template = tmpl;
          break;
        }
      }

      // Optimistically update UI
      final wasLiked = likedTemplateIds.contains(templateId);
      if (wasLiked) {
        likedTemplateIds.remove(templateId);
      } else {
        likedTemplateIds.add(templateId);
      }

      // Track favorite action
      if (template != null) {
        AnalyticsService.to.trackTemplateInteraction(
          wasLiked ? AnalyticsConstants.actionUnlike : AnalyticsConstants.actionLike,
          template.id,
          template.name,
          categoryName: template.category.name,
          sectionName: AnalyticsConstants.sourceSubcategory,
        );
        logger.d('Tracked favorite toggle: ${template.name} - ${wasLiked ? 'unliked' : 'liked'}');
      }

      // Update the template in the list
      _updateTemplateLikeStatus(templateId, !wasLiked);

      // Make API call
      final response = await http.post(
        Uri.parse('${AppUrl.baseUrl}/template/favourite'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'template': templateId,
        }),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        // Revert optimistic update on failure
        if (wasLiked) {
          likedTemplateIds.add(templateId);
        } else {
          likedTemplateIds.remove(templateId);
        }

        // Revert template data update
        _updateTemplateLikeStatus(templateId, wasLiked);

        logger.e('Failed to toggle like: ${response.statusCode}');

        // Show error message to user
        Get.snackbar(
          'Error',
          'Failed to update favorite status',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      } else {
        logger.d('Successfully toggled like for template $templateId');
      }
    } catch (e) {
      logger.e('Error toggling template like: $e');

      // Revert optimistic update on error
      final wasLiked = !likedTemplateIds.contains(templateId);
      if (wasLiked) {
        likedTemplateIds.add(templateId);
      } else {
        likedTemplateIds.remove(templateId);
      }

      // Revert template data update
      _updateTemplateLikeStatus(templateId, wasLiked);

      // Show error message to user
      Get.snackbar(
        'Error',
        'Network error occurred',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  /// Helper method to update like status in template data
  void _updateTemplateLikeStatus(int templateId, bool isLiked) {
    for (int i = 0; i < templates.length; i++) {
      if (templates[i].id == templateId) {
        // Create a new template with updated like status
        final updatedTemplate = SubCategoryTemplateItem(
          id: templates[i].id,
          name: templates[i].name,
          description: templates[i].description,
          previewImage: templates[i].previewImage,
          backgroundImage: templates[i].backgroundImage,
          subCategory: templates[i].subCategory,
          category: templates[i].category,
          averageRating: templates[i].averageRating,
          likesCount: isLiked
              ? templates[i].likesCount + 1
              : templates[i].likesCount - 1,
        );

        // Replace the template in the list
        templates[i] = updatedTemplate;
        return;
      }
    }
  }

  /// Handle template tap
  void onTemplateTap(SubCategoryTemplateItem template) {
    // Track template view
    AnalyticsService.to.trackTemplateView(
      template.id,
      template.name,
      categoryName: template.category.name,
      subcategoryName: template.subCategory.name,
      categoryId: template.category.id,
      subcategoryId: template.subCategory.id,
      source: AnalyticsConstants.sourceSubcategory,
    );
    logger.d('Tracked template view: ${template.name} from subcategory');
    
    // Navigate to template detail or editor
    Get.toNamed('/image-edit', arguments: {
      'templateId': template.id,
      'imageUrl': template.backgroundImage,
      'templateName': template.name,
      'subCategoryId': template.subCategory.id,
      'subCategoryName': template.subCategory.name,
      'categoryId': template.category.id,
      'categoryName': template.category.name,
      'source': AnalyticsConstants.sourceSubcategory,
    });
  }

  /// Handle template like
  void onTemplateLike(SubCategoryTemplateItem template) {
    toggleTemplateLike(template.id);
  }
}
