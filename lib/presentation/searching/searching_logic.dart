// lib/presentation/searching/searching_logic.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'searchingModel.dart';
import 'service.dart';
import 'searching_state.dart';

class SearchingLogic extends GetxController {
  final SearchingState state = SearchingState();
  final SearchService _searchService = SearchService();

  // Debounce to prevent too many API calls when typing
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();

    // Listen for changes in the search field
    state.searchController.value.addListener(_onSearchChanged);

    // Load search history from local storage if available
    _loadSearchHistory();
  }

  // Method called when search text changes
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    // Set a debounce of 500ms to avoid rapid API calls
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final query = state.searchController.value.text.trim();
      state.searchQuery.value = query;

      if (query.isNotEmpty) {
        _performSearch(query);
      } else {
        state.reset();
      }
    });
  }

  // Method to perform search
  Future<void> _performSearch(String query) async {
    try {
      // Set loading state
      state.isLoading.value = true;
      state.hasError.value = false;
      state.errorMessage.value = '';

      // Reset pagination
      state.currentPage.value = 1;

      // Call API
      final response = await _searchService.searchTemplates(
        query: query,
        page: state.currentPage.value,
      );

      // Update state with results
      state.searchResults.clear();
      state.searchResults.addAll(response.results);
      state.totalItems.value = response.count;
      state.nextPageUrl?.value = response.next ?? '';
      state.hasMoreData.value = response.next != null;
      
      // Track search performed
      AnalyticsService.to.trackSearch(query, response.count);

      // Add query to search history
      _addToSearchHistory(query);

    } catch (e) {
      state.hasError.value = true;
      state.errorMessage.value = 'Failed to search. Please try again.';
      
      // Track search error
      AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeApi,
        'Search failed for query: $query - $e',
        context: 'performSearch',
      );
      
      debugPrint('Search error: $e');
    } finally {
      state.isLoading.value = false;
    }
  }

  // Method to load next page for pagination
  Future<void> loadMoreResults() async {
    if (!state.hasMoreData.value || state.isLoading.value) return;

    try {
      state.isLoading.value = true;

      // Increment page counter
      state.currentPage.value++;

      // Call API for next page
      final response = await _searchService.searchTemplates(
        query: state.searchQuery.value,
        page: state.currentPage.value,
      );

      // Add new results to existing list
      state.searchResults.addAll(response.results);

      // Update pagination state
      state.nextPageUrl?.value = response.next ?? '';
      state.hasMoreData.value = response.next != null;

    } catch (e) {
      debugPrint('Error loading more results: $e');
      // Don't set error state, just fail silently for pagination
    } finally {
      state.isLoading.value = false;
    }
  }

  // Method to add a query to search history
  void _addToSearchHistory(String query) {
    if (query.isNotEmpty) {
      // Remove if already exists to avoid duplicates
      state.searchHistory.remove(query);

      // Add to beginning of list
      state.searchHistory.insert(0, query);

      // Keep only last 10 searches
      if (state.searchHistory.length > 10) {
        state.searchHistory.removeLast();
      }

      // Save to local storage
      _saveSearchHistory();
    }
  }

  // Method to load search history from storage
  void _loadSearchHistory() {
    // For simplicity, this is not implemented
    // In a real app, you would use SharedPreferences or similar
  }

  // Method to save search history to storage
  void _saveSearchHistory() {
    // For simplicity, this is not implemented
    // In a real app, you would use SharedPreferences or similar
  }

  // Method to clear search history
  void clearSearchHistory() {
    // Track search history clearing
    AnalyticsService.to.trackScreenView('search_history_cleared', parameters: {
      'history_count': state.searchHistory.length,
    });
    
    state.searchHistory.clear();
    _saveSearchHistory();
  }

  // Method to handle template item tap
  void onTemplateTap(TemplateModel template) {
    // Track search result interaction
    AnalyticsService.to.trackTemplateInteraction(
      AnalyticsConstants.actionEdit,
      template.id,
      template.name,
      sectionName: 'search_results',
      categoryName: template.category.name,
    );
    
    Get.toNamed('/image-edit', arguments: {
      'templateId': template.id,
      'imageUrl': template.backgroundImage,
      'templateName': template.name,
      'subCategoryId': template.subCategory.id,
      'subCategoryName': template.subCategory.name,
      'categoryId': template.category.id,
      'categoryName': template.category.name,
    });
  }

  // Method to perform search immediately (for search history items)
  void searchByQuery(String query) {
    // Track search history usage
    AnalyticsService.to.trackScreenView('search_history_used', parameters: {
      'query_length': query.length,
    });
    
    state.searchController.value.text = query;
    _performSearch(query);
  }

  @override
  void onClose() {
    // Clean up
    state.searchController.value.removeListener(_onSearchChanged);
    state.searchController.value.dispose();
    _debounce?.cancel();
    super.onClose();
  }
}