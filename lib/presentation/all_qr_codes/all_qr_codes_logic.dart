// lib/presentation/all_qr_codes/all_qr_codes_logic.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/routes/app_routes.dart';
import '../../core/app_constant.dart';
import '../../core/utils/pref_utils.dart';
import '../../data/apiClient/app_url.dart';
import '../../data/apiClient/base_api.dart';
import 'all_qr_codes_state.dart';
import 'allQrCodeModels.dart';

class AllQrCodesLogic extends GetxController {
  final AllQrCodesState state = AllQrCodesState();
  final NetworkApiServices _apiServices = NetworkApiServices();

  @override
  void onInit() {
    super.onInit();
    // Load initial data
    loadQrCodes();

    // Setup scroll listener for pagination
    _setupScrollListener();

    // Setup search debounce
    debounce(
      state.searchQuery,
          (_) => state.applyFiltersAndSort(),
      time: const Duration(milliseconds: 300),
    );
  }

  @override
  void onClose() {
    state.dispose();
    super.onClose();
  }

  /// Setup scroll listener for infinite scrolling
  void _setupScrollListener() {
    state.scrollController.addListener(() {
      if (state.scrollController.position.pixels >=
          state.scrollController.position.maxScrollExtent - 200) {
        // Load more when user is 200 pixels from bottom
        if (state.canLoadMore) {
          loadMoreQrCodes();
        }
      }
    });
  }

  /// Load QR codes from API
  Future<void> loadQrCodes({bool isRefresh = false}) async {
    try {
      // Set loading states appropriately
      if (isRefresh) {
        state.isRefreshing.value = true;
        state.resetPagination();
      } else {
        state.isLoading.value = true;
      }

      // Reset error states
      state.hasError.value = false;
      state.errorMessage.value = '';

      // Get auth token
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      // Make API call
      final response = await _apiServices.getApi(
        '${AppUrl.baseUrl}/masters/upi-qr?page=${state.currentPage.value}&page_size=${state.pageSize.value}',
       token:  token,
      );

      debugPrint('QR Codes API Response: $response'); // Debug log

      if (response != null) {
        // Parse the response
        final qrListResponse = QrCodeListResponse.fromJson(response);

        // Update state
        state.totalCount.value = qrListResponse.count;
        state.hasNextPage.value = qrListResponse.next != null;

        // Fix: Safely handle null values
        if (qrListResponse.next != null) {
          state.nextPageUrl.value = qrListResponse.next!;
        } else {
          state.nextPageUrl.value = '';
        }

        // Update QR codes list
        if (isRefresh) {
          state.qrCodes.assignAll(qrListResponse.results);
        } else {
          state.qrCodes.addAll(qrListResponse.results);
        }

        // Apply filters and sorting after loading data
        state.applyFiltersAndSort();

        // Show empty state message if no QR codes
        if (state.qrCodes.isEmpty) {
          state.errorMessage.value = 'No QR codes generated yet';
        }

        debugPrint('Total QR codes loaded: ${state.qrCodes.length}'); // Debug log
        debugPrint('Filtered QR codes: ${state.filteredQrCodes.length}'); // Debug log
      } else {
        throw Exception('No data received from server');
      }
    } catch (e) {
      debugPrint('Error loading QR codes: $e'); // Debug log

      state.hasError.value = true;
      state.errorMessage.value = _getErrorMessage(e);

      // Only show error snackbar if it's not a refresh
      if (!isRefresh) {
        Get.snackbar(
          'Error',
          state.errorMessage.value,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.withValues(alpha: 0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          borderRadius: 8,
          icon: const Icon(Icons.error_outline, color: Colors.white),
        );
      }
    } finally {
      state.isLoading.value = false;
      state.isRefreshing.value = false;
    }
  }

  /// Load more QR codes (pagination)
  Future<void> loadMoreQrCodes() async {
    if (!state.canLoadMore || state.isLoadingMore.value) return;

    try {
      state.isLoadingMore.value = true;
      state.currentPage.value++;

      // Get auth token
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      // Make API call
      final response = await _apiServices.getApi(
        '${AppUrl.baseUrl}/masters/upi-qr?page=${state.currentPage.value}&page_size=${state.pageSize.value}',
       token:  token,
      );

      if (response != null) {
        final qrListResponse = QrCodeListResponse.fromJson(response);

        // Update state
        state.hasNextPage.value = qrListResponse.next != null;

        // Fix: Safely handle null values
        if (qrListResponse.next != null) {
          state.nextPageUrl.value = qrListResponse.next!;
        } else {
          state.nextPageUrl.value = '';
        }

        state.qrCodes.addAll(qrListResponse.results);

        // Apply filters and sorting after loading more data
        state.applyFiltersAndSort();
      }
    } catch (e) {
      // Revert page number on error
      state.currentPage.value--;

      Get.snackbar(
        'Error',
        'Failed to load more QR codes',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } finally {
      state.isLoadingMore.value = false;
    }
  }

  /// Refresh QR codes list
  Future<void> refreshQrCodes() async {
    // Get.offAndToNamed(AppRoutes.signupScreen);
    await loadQrCodes(isRefresh: true);
  }


  /// Quick share QR code details without opening the display screen
  // Future<void> quickShareQrCode(QrCodeItem qrCode) async {
  //   try {
  //     final shareText = _createShareText(qrCode);
  //
  //     await Share.share(
  //       shareText,
  //       subject: 'Event QR Code - ${qrCode.eventName}',
  //     );
  //   } catch (e) {
  //     Get.snackbar(
  //       'Error',
  //       'Failed to share QR code details',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red.withValues(alpha: 0.9),
  //       colorText: Colors.white,
  //       duration: const Duration(seconds: 2),
  //     );
  //   }
  // }


  /// Handle QR code item tap
  /// Handle QR code item tap
  void onQrCodeTap(QrCodeItem qrCode) {
    // Navigate to QR code display screen with proper arguments
    Get.toNamed(
      AppRoutes.qrCodeDisplay, // Use the same route as your QR generator
      arguments: {
        'qrCodeUrl': qrCode.qrCode,
        'eventName': qrCode.eventName,
        'hostName': qrCode.hostName,
        'eventDate': qrCode.eventDate,
        'venue': qrCode.venue,
        'upiId': qrCode.upiId,
        'amount': qrCode.amount ?? '',
        'qrCodeId': qrCode.user.toString(),
        'venue_map_link': qrCode.venueMapLink ?? '', // Ensure this is included
      },
    );
  }


  /// Handle search
  void onSearchChanged(String query) {
    state.searchQuery.value = query;
  }

  /// Clear search
  void clearSearch() {
    state.searchController.clear();
    state.searchQuery.value = '';
  }

  /// Change sort option
  void changeSortOption(String option) {
    state.sortBy.value = option;
  }

  /// Navigate to QR code generator
  void navigateToGenerator() {
    // Get.toNamed(AppRoutes.qrCodeGenerator)?.then((_) {
    //   // Refresh list when returning from generator
    //   refreshQrCodes();
    // });
  Get.toNamed(AppRoutes.qrCodeGenerator);
  }

  /// Delete QR code (if API supports it)
  /// Delete QR code (if API supports it)
  Future<void> deleteQrCode(QrCodeItem qrCode) async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete QR Code'),
        content: Text('Are you sure you want to delete the QR code for "${qrCode.eventName}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Show loading indicator
        state.isLoading.value = true;

        // Get auth token
        final token = PrefUtils.getString(AppConstants.accessToken, '');
        if (token.isEmpty) {
          throw Exception('Authentication token not found. Please login again.');
        }

        // Make DELETE API call
        final response = await _apiServices.deleteApi(
          '${AppUrl.baseUrl}/masters/upi-qr/${qrCode.id}', // Using qrCode.id as per your requirement
          token,
        );

        debugPrint('Delete QR Code API Response: $response'); // Debug log

        // Remove from local list if API call is successful
        state.qrCodes.removeWhere((item) => item.id == qrCode.id);
        state.totalCount.value = state.qrCodes.length;

        // Apply filters after deletion
        state.applyFiltersAndSort();

        Get.snackbar(
          'Success',
          'QR Code deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withValues(alpha: 0.9),
          colorText: Colors.white,
        );
      } catch (e) {
        debugPrint('Error deleting QR code: $e'); // Debug log

        Get.snackbar(
          'Error',
          'Failed to delete QR code: ${_getErrorMessage(e)}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.9),
          colorText: Colors.white,
        );
      } finally {
        state.isLoading.value = false;
      }
    }
  }


  /// Get formatted date string
  String getFormattedDate(String dateString) {
    try {
      if (dateString.isEmpty) return 'No date';

      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      // For future dates
      if (difference.isNegative) {
        final futureDiff = date.difference(now);
        if (futureDiff.inDays == 0) {
          return 'Today';
        } else if (futureDiff.inDays == 1) {
          return 'Tomorrow';
        } else if (futureDiff.inDays < 7) {
          return 'In ${futureDiff.inDays} days';
        } else {
          return '${date.day}/${date.month}/${date.year}';
        }
      }

      // For past dates
      if (difference.inDays == 0) {
        return 'Today';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      debugPrint('Error formatting date: $e');
      return dateString.isNotEmpty ? dateString : 'Invalid date';
    }
  }

  /// Get error message based on exception
  String _getErrorMessage(dynamic error) {
    final errorString = error.toString();

    if (errorString.contains('token') || errorString.contains('Token')) {
      return 'Session expired. Please login again.';
    } else if (errorString.contains('Internet') || errorString.contains('network')) {
      return 'No internet connection. Please check your network.';
    } else if (errorString.contains('timeout')) {
      return 'Request timed out. Please try again.';
    } else {
      return 'Failed to load QR codes. Please try again.';
    }
  }

  /// Edit QR code details
  void editQrCode(QrCodeItem qrCode) {
    // Navigate to QR code generator screen with existing data for editing
    Get.toNamed(
      AppRoutes.qrCodeGenerator,
      arguments: {
        'isEditMode': true,
        'id': qrCode.id,
        'upiId': qrCode.upiId,
        'hostName': qrCode.hostName,
        'eventName': qrCode.eventName,
        'eventDate': qrCode.eventDate,
        'venue': qrCode.venue,
        'amount': qrCode.amount ?? '',
      },
    )?.then((_) {
      // Refresh the list when returning from the edit screen
      refreshQrCodes();
    });
  }
}