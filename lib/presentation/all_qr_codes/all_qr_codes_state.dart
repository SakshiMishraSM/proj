// lib/presentation/all_qr_codes/all_qr_codes_state.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'allQrCodeModels.dart';

class AllQrCodesState {
  // Pagination
  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 10.obs;
  final RxInt totalCount = 0.obs;
  final RxBool hasNextPage = false.obs;
  final RxString nextPageUrl = ''.obs; // Fixed: Removed nullable and null assertion

  // QR Codes List
  final RxList<QrCodeItem> qrCodes = <QrCodeItem>[].obs;

  // Loading States
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isRefreshing = false.obs;

  // Error States
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  // Search and Filter
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxList<QrCodeItem> filteredQrCodes = <QrCodeItem>[].obs;

  // Scroll Controller for pagination
  final ScrollController scrollController = ScrollController();

  // Selected Sort Option
  final RxString sortBy = 'recent'.obs; // recent, name, date

  AllQrCodesState() {
    // Initialize filtered list with all QR codes
    ever(qrCodes, (_) => applyFiltersAndSort());
    ever(searchQuery, (_) => applyFiltersAndSort());
    ever(sortBy, (_) => applyFiltersAndSort());
  }

  // Apply filters and sorting
  void applyFiltersAndSort() {
    try {
      List<QrCodeItem> filtered = List.from(qrCodes);

      // Apply search filter
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        filtered = filtered.where((item) {
          return item.eventName.toLowerCase().contains(query) ||
              item.hostName.toLowerCase().contains(query) ||
              item.venue.toLowerCase().contains(query);
        }).toList();
      }

      // Apply sorting
      switch (sortBy.value) {
        case 'name':
          filtered.sort((a, b) => a.eventName.compareTo(b.eventName));
          break;
        case 'date':
          filtered.sort((a, b) {
            try {
              final dateA = DateTime.parse(a.eventDate);
              final dateB = DateTime.parse(b.eventDate);
              return dateA.compareTo(dateB);
            } catch (e) {
              return a.eventDate.compareTo(b.eventDate);
            }
          });
          break;
        case 'recent':
        default:
        // Assuming the API returns in reverse chronological order
        // No additional sorting needed
          break;
      }

      filteredQrCodes.assignAll(filtered);
      debugPrint('Applied filters: ${filteredQrCodes.length} items after filtering/sorting');
    } catch (e) {
      debugPrint('Error in applyFiltersAndSort: $e');
      // Fallback: just assign all QR codes
      filteredQrCodes.assignAll(qrCodes);
    }
  }

  // Reset pagination
  void resetPagination() {
    currentPage.value = 1;
    hasNextPage.value = false;
    nextPageUrl.value = '';
    qrCodes.clear();
    filteredQrCodes.clear();
  }

  // Check if can load more
  bool get canLoadMore => hasNextPage.value && !isLoadingMore.value && !isLoading.value;

  // Dispose
  void dispose() {
    searchController.dispose();
    scrollController.dispose();
  }
}