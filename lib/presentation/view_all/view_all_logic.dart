// lib/presentation/view_all/view_all_logic.dart
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/pref_utils.dart';
import '../home_screen/subCategory/HomeScreenSectionsModel.dart';
import 'templateRepo.dart';
import 'view_all_state.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:logger/logger.dart';

class View_allLogic extends GetxController {
  final View_allState state = View_allState();
  final TemplateRepository _templateRepository = TemplateRepository();
  final NetworkApiServices _apiServices = NetworkApiServices();
  final logger = Logger();
  
  // Connectivity subscription for proper disposal
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  // Scroll controller for pagination
  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    _setupConnectivityListener();
    _setupScrollListener();
    loadFavorites();
    fetchTemplates();
  }

  // Set up scroll listener for pagination
  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        // Reached the end of the list, load more templates
        if (state.hasMoreTemplates.value && !state.isLoadingMore.value) {
          fetchMoreTemplates();
        }
      }
    });
  }

  // Load saved favorites from preferences
  void loadFavorites() {
    try {
      final favoriteIds = PrefUtils.getStringList(AppConstants.favoriteTemplateIds);
      state.favoriteIds.clear();
      state.favoriteIds.addAll(favoriteIds.map((id) => int.parse(id)));
      logger.d('Loaded ${favoriteIds.length} favorite template IDs from preferences');
    } catch (e) {
      logger.e('Error loading favorites from preferences: $e');
      state.favoriteIds.clear();
    }
  }

  // Save favorites to preferences
  void saveFavorites() {
    try {
      final favoriteIdStrings = state.favoriteIds.map((id) => id.toString()).toList();
      PrefUtils.setStringList(AppConstants.favoriteTemplateIds, favoriteIdStrings);
      logger.d('Saved ${favoriteIdStrings.length} favorite template IDs to preferences');
    } catch (e) {
      logger.e('Error saving favorites to preferences: $e');
    }
  }

  // Set up connectivity listener
  void _setupConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        // Check if any connection is available
        final hasConnection = results.any((result) => 
          result != ConnectivityResult.none
        );
        
        state.isConnected.value = hasConnection;
        
        if (hasConnection && state.templates.isEmpty) {
          // Reconnected and no templates loaded, try fetching
          fetchTemplates();
        }
      },
    );
  }

  // Fetch templates from repository
  Future<void> fetchTemplates() async {
    if (state.isLoading.value) return;
    
    try {
      state.isLoading.value = true;
      state.error.value = '';
      state.currentPage.value = 1;
      
      final templates = await _templateRepository.fetchTemplates(
        sectionId: state.sectionId.value,
        categoryId: state.categoryId.value,
        subCategoryId: state.subCategoryId.value,
        page: 1,
      );
      
      if (templates.isNotEmpty) {
        state.templates.assignAll(templates);
        state.hasMoreTemplates.value = templates.length >= 10; // Assume more if we got a full page
        logger.d('Fetched ${templates.length} templates for page 1');
      } else {
        state.templates.clear();
        state.hasMoreTemplates.value = false;
        logger.d('No templates found');
      }
    } catch (e) {
      logger.e('Error fetching templates: $e');
      state.error.value = 'Failed to load templates. Please try again.';
      state.templates.clear();
    } finally {
      state.isLoading.value = false;
    }
  }

  // Fetch more templates (pagination)
  Future<void> fetchMoreTemplates() async {
    if (state.isLoadingMore.value || !state.hasMoreTemplates.value) return;
    
    try {
      state.isLoadingMore.value = true;
      final nextPage = state.currentPage.value + 1;
      
      final moreTemplates = await _templateRepository.fetchTemplates(
        sectionId: state.sectionId.value,
        categoryId: state.categoryId.value,
        subCategoryId: state.subCategoryId.value,
        page: nextPage,
      );
      
      if (moreTemplates.isNotEmpty) {
        state.templates.addAll(moreTemplates);
        state.currentPage.value = nextPage;
        state.hasMoreTemplates.value = moreTemplates.length >= 10; // Assume more if we got a full page
        logger.d('Fetched ${moreTemplates.length} more templates for page $nextPage');
      } else {
        state.hasMoreTemplates.value = false;
        logger.d('No more templates available');
      }
    } catch (e) {
      logger.e('Error fetching more templates: $e');
      // Don't show error for pagination failures, just stop loading more
    } finally {
      state.isLoadingMore.value = false;
    }
  }

  // Toggle favorite status for a template
  Future<void> toggleFavorite(int templateId) async {
    try {
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        // Redirect to login if not authenticated
        Get.toNamed('/login_signup_screen');
        return;
      }

      // Optimistically update UI
      final wasLiked = state.favoriteIds.contains(templateId);
      if (wasLiked) {
        state.favoriteIds.remove(templateId);
      } else {
        state.favoriteIds.add(templateId);
      }

      // Update the template in the list
      _updateTemplateLikeStatus(templateId, !wasLiked);

      // Make API call using base API service
      try {
        await _apiServices.postApi(
          {'template': templateId},
          '${AppUrl.baseUrl}/template/favourite',
          token,
        );
        
        // Success - API call completed without throwing exception
        logger.d('Successfully toggled like for template $templateId');
        saveFavorites();
      } catch (e) {
        // Revert optimistic update on failure
        if (wasLiked) {
          state.favoriteIds.add(templateId);
        } else {
          state.favoriteIds.remove(templateId);
        }

        // Revert template data update
        _updateTemplateLikeStatus(templateId, wasLiked);
        
        logger.e('Error toggling template like: $e');

        // Show error message to user
        Get.snackbar(
          'Error',
          'Failed to update favorite status',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      logger.e('Unexpected error in toggleFavorite: $e');
      
      // Show error message to user
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    }
  }

  // Helper method to update template like status in the list
  void _updateTemplateLikeStatus(int templateId, bool isLiked) {
    final templateIndex = state.templates.indexWhere((template) => template.id == templateId);
    if (templateIndex != -1) {
      final template = state.templates[templateIndex];
      // Create a new template object with updated like status
      final updatedTemplate = TemplateItem(
        id: template.id,
        name: template.name,
        description: template.description,
        previewImage: template.previewImage,
        backgroundImage: template.backgroundImage,
        subCategory: template.subCategory,
        category: template.category,
        averageRating: template.averageRating,
        likesCount: isLiked ? template.likesCount + 1 : template.likesCount - 1,
        favourite: isLiked,
      );
      state.templates[templateIndex] = updatedTemplate;
    }
  }

  // Set category filter
  void setCategoryFilter(int? categoryId) {
    if (state.categoryId.value != categoryId) {
      state.categoryId.value = categoryId;
      fetchTemplates(); // Refetch with new filter
    }
  }

  // Set subcategory filter
  void setSubCategoryFilter(int? subCategoryId) {
    if (state.subCategoryId.value != subCategoryId) {
      state.subCategoryId.value = subCategoryId;
      fetchTemplates(); // Refetch with new filter
    }
  }

  // Refresh templates (pull to refresh)
  Future<void> refreshTemplates() async {
    state.currentPage.value = 1;
    state.hasMoreTemplates.value = true;
    await fetchTemplates();
  }

  // Template selection handler for UI compatibility
  void onTemplateSelected(TemplateItem template) {
    logger.d('Template selected: ${template.name} (ID: ${template.id})');
    
    // Navigate to template editing screen
    Get.toNamed('/image-edit', arguments: {
      'templateId': template.id,
      'imageUrl': template.backgroundImage,
      'templateName': template.name,
      'isTemplate': true,
    });
  }

  // Check if template is favorited
  bool isFavorite(int templateId) {
    return state.favoriteIds.contains(templateId);
  }

  @override
  void onClose() {
    // Dispose of resources to prevent memory leaks
    _connectivitySubscription?.cancel();
    scrollController.dispose();
    super.onClose();
  }
}