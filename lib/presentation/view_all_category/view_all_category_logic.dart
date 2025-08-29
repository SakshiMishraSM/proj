// lib/presentation/view_all_category/view_all_category_logic.dart
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'TemplateApiService.dart';
import 'view_all_category_state.dart';
import 'Template_model.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:http/http.dart' as http;
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'dart:convert';
import 'package:logger/logger.dart';

class View_all_categoryLogic extends GetxController {
  final View_all_categoryState state = View_all_categoryState();
  late final TemplateService _templateService;
  final logger = Logger();

  @override
  void onInit() {
    super.onInit();

    // Get service from dependency injection
    _templateService = Get.find<TemplateService>();

    // Get category data from parameters
    _getArgumentsData();

    // Fetch templates data
    fetchTemplates();

    // Load liked templates
    loadLikedTemplates();
  }

  // Load liked templates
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

  /// Track subcategory navigation
  void trackSubcategoryNavigation(int subcategoryId, String subcategoryName) {
    AnalyticsService.to.trackSubcategoryTap(
      subcategoryId,
      subcategoryName,
      state.selectedCategoryName.value,
      categoryId: state.selectedCategoryId.value,
    );
    logger.d('Tracked subcategory navigation: $subcategoryName in ${state.selectedCategoryName.value}');
  }

  /// Track template view when user taps on a template
  void trackTemplateView(Template template) {
    AnalyticsService.to.trackTemplateView(
      template.id,
      template.name,
      categoryName: template.category.name,
      subcategoryName: template.subCategory.name,
      categoryId: template.category.id,
      subcategoryId: template.subCategory.id,
      source: AnalyticsConstants.sourceCategory,
    );
    logger.d('Tracked template view: ${template.name} from category');
  }

  /// Process arguments passed to this screen
  void _getArgumentsData() {
    // Get category ID from route parameters
    final arguments = Get.arguments;
    // debugPrint(arguments);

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
      // Find template details for analytics
      Template? template;
      final templateResponse = state.templateResponse.value;
      if (templateResponse != null) {
        for (var subCategoryTemplates in templateResponse.templates.values) {
          for (var tmpl in subCategoryTemplates.data) {
            if (tmpl.id == templateId) {
              template = tmpl;
              break;
            }
          }
          if (template != null) break;
        }
      }

      // Optimistically update UI
      final wasLiked = state.likedTemplateIds.contains(templateId);
      if (wasLiked) {
        state.likedTemplateIds.remove(templateId);
      } else {
        state.likedTemplateIds.add(templateId);
      }

      // Track favorite action
      if (template != null) {
        AnalyticsService.to.trackTemplateInteraction(
          wasLiked ? AnalyticsConstants.actionUnlike : AnalyticsConstants.actionLike,
          template.id,
          template.name,
          categoryName: template.category.name,
          sectionName: AnalyticsConstants.sourceCategory,
        );
        logger.d('Tracked favorite toggle: ${template.name} - ${wasLiked ? 'unliked' : 'liked'}');
      }

      // Update the template in the data
      _updateTemplateLikeStatus(templateId, !wasLiked);

      // Make API call
      final apiResponse = await http.post(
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

      if (apiResponse.statusCode < 200 || apiResponse.statusCode >= 300) {
        // Revert optimistic update on failure
        if (wasLiked) {
          state.likedTemplateIds.add(templateId);
        } else {
          state.likedTemplateIds.remove(templateId);
        }

        // Revert template data update
        _updateTemplateLikeStatus(templateId, wasLiked);

        // Show error message
        Get.snackbar(
          'Error',
          'Failed to update favorite status',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      // Handle unexpected errors
      Get.snackbar(
        'Error',
        'An error occurred',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
      logger.e('Unexpected error toggling favorite: $e');
    }
  }

  /// Helper method to update like status in template data
  void _updateTemplateLikeStatus(int templateId, bool isLiked) {
    if (state.templateResponse.value != null) {
      for (final entry in state.templateResponse.value!.templates.entries) {
        final subCategory = entry.value;
        for (int i = 0; i < subCategory.data.length; i++) {
          if (subCategory.data[i].id == templateId) {
            // Update the likes count
            subCategory.data[i].likesCount = isLiked
                ? subCategory.data[i].likesCount + 1
                : subCategory.data[i].likesCount > 0
                    ? subCategory.data[i].likesCount - 1
                    : 0;
            return;
          }
        }
      }
    }
  }

  /// Retry fetching data
  void retryFetch() {
    fetchTemplates();
  }
}
