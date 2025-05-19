// lib/presentation/view_all/view_all_logic.dart
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/pref_utils.dart';
import '../home_screen/subCategory/HomeScreenSectionsModel.dart';
import 'templateRepo.dart';
import 'view_all_state.dart';

class View_allLogic extends GetxController {
  final View_allState state = View_allState();
  final TemplateRepository _templateRepository = TemplateRepository();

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
      final favsString = PrefUtils.getString('favorite_templates');
      if (favsString.isNotEmpty) {
        final List favoritesList = List.from(favsString.split(','));
        final Set favoritesSet = favoritesList
            .map((e) => int.tryParse(e.toString()))
            .where((e) => e != null)
            .cast()
            .toSet();
        state.favoriteIds.addAll(favoritesSet);
      }
    } catch (e) {
      print('Error loading favorites: $e');
    }
  }

  // Save favorites to preferences
  void saveFavorites() {
    try {
      final favsString = state.favoriteIds.join(',');
      PrefUtils.setString('favorite_templates', favsString);
    } catch (e) {
      print('Error saving favorites: $e');
    }
  }

  // Fetch initial templates for the current section
  Future fetchTemplates() async {
    if (state.isLoading.value) return;

    try {
      state.isLoading.value = true;
      state.hasError.value = false;
      state.errorMessage.value = '';
      state.currentPage.value = 1;

      final result = await _templateRepository.getTemplatesBySection(state.sectionId.value);
      final templates = result['templates'] as List<TemplateItem>;

      state.templates.assignAll(templates);
      state.totalPages.value = result['total_pages'] ?? 0;
      state.hasMoreTemplates.value = state.currentPage.value < state.totalPages.value;

      if (templates.isEmpty) {
        state.errorMessage.value = 'No templates found for this section.';
      }
    } catch (e) {
      state.hasError.value = true;
      state.errorMessage.value = 'Failed to load templates. Please try again.';
      print('Error fetching templates: $e');
    } finally {
      state.isLoading.value = false;
    }
  }

  // Fetch more templates when scrolling
  Future fetchMoreTemplates() async {
    if (state.isLoadingMore.value ||
        state.currentPage.value >= state.totalPages.value) {
      return;
    }

    try {
      state.isLoadingMore.value = true;
      state.currentPage.value++;

      final result = await _templateRepository.getTemplatesBySection(
          state.sectionId.value,
          page: state.currentPage.value
      );

      final moreTemplates = result['templates'] as List<TemplateItem>;

      // Append new templates to existing list
      state.templates.addAll(moreTemplates);

      // Update pagination state
      state.totalPages.value = result['total_pages'] ?? 0;
      state.hasMoreTemplates.value = state.currentPage.value < state.totalPages.value;
    } catch (e) {
      state.currentPage.value--; // Rollback page number
      print('Error fetching more templates: $e');
    } finally {
      state.isLoadingMore.value = false;
    }
  }

  // Toggle favorite status for a template
  void toggleFavorite(int templateId) {
    if (state.favoriteIds.contains(templateId)) {
      state.favoriteIds.remove(templateId);
    } else {
      state.favoriteIds.add(templateId);
    }
    saveFavorites();
  }

  // Check if a template is favorited
  bool isFavorite(int templateId) {
    return state.favoriteIds.contains(templateId);
  }

  void onTemplateSelected(TemplateItem template) {
    Get.toNamed('/image-edit', arguments: {
      'templateId': template.id,
      'imageUrl': template.backgroundImage,
      'templateName': template.name,
      'sectionId': state.sectionId.value,
      'sectionName': state.sectionName.value,
      'subCategoryId': template.subCategory.id,
      'subCategoryName': template.subCategory.name,
      'categoryId': template.category.id,
      'categoryName': template.category.name,
    });
  }

  // Set up connectivity listener to reload data when connection is restored
  void _setupConnectivityListener() {
    Connectivity().onConnectivityChanged.listen((connectivityResult) {
      if (connectivityResult != ConnectivityResult.none) {
        fetchTemplates();
      }
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}