// lib/presentation/searching/searching_state.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'searchingModel.dart';

class SearchingState {
  // Observable variables for reactive UI updates
  final RxList<TemplateModel> searchResults = <TemplateModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasMoreData = true.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalItems = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearching = false.obs;

  // For the search text field
  final searchController = TextEditingController().obs;

  // History of recent searches
  final RxList<String> searchHistory = <String>[].obs;

  // Store next page URL for pagination
  RxString? nextPageUrl = RxString('');

  SearchingState() {
    // Initialize variables if needed
  }

  // Method to reset search state
  void reset() {
    searchResults.clear();
    isLoading.value = false;
    hasError.value = false;
    errorMessage.value = '';
    hasMoreData.value = true;
    currentPage.value = 1;
    totalItems.value = 0;
    nextPageUrl?.value = '';
  }

  // Method to clear search query
  void clearSearch() {
    searchController.value.clear();
    searchQuery.value = '';
    reset();
  }
}