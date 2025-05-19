// lib/presentation/home_screen/home_screen_controller.dart

import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/services/user_data_service.dart';
import 'package:nyota_user/core/utils/refresh_history_manager.dart';
import 'package:nyota_user/presentation/home_screen/services/servicesModel.dart';
import '../../core/utils/pref_utils.dart';
import '../../routes/app_routes.dart';
import '../../core/app_constant.dart';
import '../edit_profile/profileService.dart';
import 'category/categoryModel.dart';
import 'category/categoryRepo.dart';
import 'services/serviceRepo.dart';
import 'package:nyota_user/presentation/home_screen/subCategory/HomeScreenSectionsModel.dart'
    hide Category;
import 'subCategory/homeSections_repository.dart';
import '../../../common_widgets/under_development_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/data/models/DraftModel.dart';

class HomeScreenController extends GetxController {
  // Logger instance
  final logger = Logger();

  // ────────────────────────────────────────────────
  // ─────────────── LAST EDIT STATE ────────────────
  // ────────────────────────────────────────────────
  final Rxn<DraftModel> lastEdit = Rxn<DraftModel>();
  final RxBool isLastEditLoading = false.obs;
  final RxBool hasLastEditError = false.obs;
  final RxString lastEditErrorMessage = ''.obs;
  final RxBool showLastEdit = false.obs;

  // ────────────────────────────────────────────────
  // ─────────────── REFRESH HISTORY MANAGER ────────
  // ────────────────────────────────────────────────
  late RefreshHistoryManager _refreshHistoryManager;

  // Getting reference to UserDataService
  final UserDataService _userDataService = UserDataService.to;

  // Profile image reference from the service (read-only)
  final RxString profileImage = ''.obs;

  // Rxn<File> get profileImage => _userDataService.profileImage;

  // Section keys for refresh history
  static const String SECTION_CATEGORIES = 'categories';
  static const String SECTION_SERVICES = 'services';
  static const String SECTION_HOME_SECTIONS = 'home_sections';
  static const String SECTION_LAST_EDIT = 'last_edit';
  static const String SECTION_ALL = 'all_content';

  // Observable refresh history text
  final RxString lastRefreshText = ''.obs;

  // ────────────────────────────────────────────────
  // ─────────────── REFRESH STATE ─────────────────
  // ────────────────────────────────────────────────
  final RxBool isRefreshing = false.obs;

  // ────────────────────────────────────────────────
  // ─────────────── CATEGORY DEPENDENCIES ──────────
  // ────────────────────────────────────────────────
  final CategoryRepository _categoryRepository = CategoryRepository();
  final RxList<Category> categories = <Category>[].obs;
  final RxBool isCategoryLoading = false.obs;
  final RxBool hasCategoryError = false.obs;
  final RxString categoryErrorMessage = ''.obs;
  final RxInt currentCategoryIndex = 0.obs;

  // ────────────────────────────────────────────────
  // ─────────────── SERVICE DEPENDENCIES ───────────
  // ────────────────────────────────────────────────
  final ServiceRepository _serviceRepository = ServiceRepository();
  final RxList<Service> services = <Service>[].obs;
  final RxBool isServicesLoading = false.obs;
  final RxBool hasServiceError = false.obs;
  final RxString serviceErrorMessage = ''.obs;

  // ────────────────────────────────────────────────
  // ─────────────── HOME SECTION DEPENDENCIES ──────
  // ────────────────────────────────────────────────
  final HomeSectionRepository _homeSectionRepository = HomeSectionRepository();
  final RxMap<String, HomeSection> homeSections = <String, HomeSection>{}.obs;
  final RxBool isHomeSectionsLoading = false.obs;
  final RxBool hasHomeSectionsError = false.obs;
  final RxString homeSectionsErrorMessage = ''.obs;

  @override
  void onInit() async {
    super.onInit();

    try {
      // Initialize the refresh history manager
      _refreshHistoryManager =
          await Get.putAsync(() => RefreshHistoryManager().init());

      // Update the refresh text
      updateLastRefreshText();

      _setupConnectivityListener();

      // Fetch user profile data
      refreshUserProfile();

      // Load other data
      loadCategories();
      loadServices();
      loadHomeSections();
      loadLastEdit();
    } catch (e) {
      // Log error but don't crash the app during startup
      logger.e('Error during HomeScreenController initialization: $e');
    }
  }

  // ────────────────────────────────────────────────
  // ─────────────── LAST EDIT METHODS ──────────────
  // ────────────────────────────────────────────────

  /// Loads the user's last edit from the API
  Future<void> loadLastEdit() async {
    try {
      isLastEditLoading.value = true;
      hasLastEditError.value = false;
      lastEditErrorMessage.value = '';

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        showLastEdit.value = false;
        return;
      }

      // Make API request to get last edit
      final response = await http.get(
        Uri.parse('${AppUrl.baseUrl}/design/?ordering=-updated_at&page_size=1'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body);

        if (responseData['count'] > 0 && responseData['results'].isNotEmpty) {
          lastEdit.value = DraftModel.fromJson(responseData['results'][0]);
          showLastEdit.value = true;
          logger.d('Last edit loaded successfully: ${lastEdit.value?.id}');
        } else {
          // User has no drafts
          showLastEdit.value = false;
          logger.d('User has no drafts');
        }
      } else {
        hasLastEditError.value = true;
        lastEditErrorMessage.value = 'Failed to load last edit';
        showLastEdit.value = false;
        logger.e('Failed to load last edit: ${response.statusCode}');
      }
    } catch (e) {
      hasLastEditError.value = true;
      lastEditErrorMessage.value = 'Error loading last edit';
      showLastEdit.value = false;
      logger.e('Error loading last edit: $e');
    } finally {
      isLastEditLoading.value = false;
    }
  }

  /// Refreshes the last edit data
  Future<void> refreshLastEdit() async {
    try {
      // Don't set loading to true during refresh to avoid UI flicker
      hasLastEditError.value = false;
      lastEditErrorMessage.value = '';

      await loadLastEdit();

      // Record refresh for this section
      await _refreshHistoryManager.recordRefresh(SECTION_LAST_EDIT);
    } catch (e) {
      hasLastEditError.value = true;
      lastEditErrorMessage.value = 'Failed to refresh last edit';
      logger.e('Error refreshing last edit: $e');
      rethrow; // Propagate error for handling in UI
    }
  }

  /// Navigates to the editor with the last edit draft
  void onLastEditTap() {
    if (lastEdit.value != null) {
      logger.d('Tapped on last edit with ID: ${lastEdit.value!.id}');

      // Navigate to the edit screen with the draft ID
      Get.toNamed('/image-edit', arguments: {
        'templateId': 0, // No template ID for drafts
        'draftId': lastEdit.value!.id,
        'imageUrl': lastEdit.value!.previewImage,
        'templateName': 'Draft ${lastEdit.value!.id}',
      });
    }
  }

  // Removed loadProfileImage method since it's handled by UserDataService

  // ────────────────────────────────────────────────
  // ─────────────── REFRESH HISTORY METHODS ────────
  // ────────────────────────────────────────────────

  /// Updates the last refresh text based on the SECTION_ALL timestamp
  void updateLastRefreshText() {
    final lastRefreshInfo =
        _refreshHistoryManager.getFormattedLastRefresh(SECTION_ALL);
    if (lastRefreshInfo == 'Never updated') {
      lastRefreshText.value = '';
    } else {
      lastRefreshText.value = 'Last updated: $lastRefreshInfo';
    }
  }

  /// Gets detailed refresh information for all sections
  Map<String, String> getDetailedRefreshInfo() {
    return {
      'All Content': _refreshHistoryManager.getDetailedRefreshInfo(SECTION_ALL),
      'Categories':
          _refreshHistoryManager.getDetailedRefreshInfo(SECTION_CATEGORIES),
      'Services':
          _refreshHistoryManager.getDetailedRefreshInfo(SECTION_SERVICES),
      'Home Sections':
          _refreshHistoryManager.getDetailedRefreshInfo(SECTION_HOME_SECTIONS),
      'Last Edit':
          _refreshHistoryManager.getDetailedRefreshInfo(SECTION_LAST_EDIT),
    };
  }

  // ────────────────────────────────────────────────
  // ─────────────── REFRESH METHODS ────────────────
  // ────────────────────────────────────────────────

  /// Update the refreshing state
  void setRefreshingState(bool isRefreshing) {
    this.isRefreshing.value = isRefreshing;
  }

  /// Refresh all data sources simultaneously, including user profile
  Future<void> refreshAll() async {
    try {
      setRefreshingState(true);
      await Future.wait([
        refreshUserProfile(),
        refreshCategories(),
        refreshServices(),
        refreshHomeSections(),
        refreshLastEdit(),
      ]);

      // Record the refresh for all sections
      await _refreshHistoryManager.recordMultiSectionRefresh([
        SECTION_ALL,
        SECTION_CATEGORIES,
        SECTION_SERVICES,
        SECTION_HOME_SECTIONS,
        SECTION_LAST_EDIT
      ]);

      // Update the last refresh text
      updateLastRefreshText();
    } finally {
      setRefreshingState(false);
    }
  }

  // ────────────────────────────────────────────────
  // ─────────────── HOME SECTIONS METHODS ──────────
  // ────────────────────────────────────────────────

  /// Loads all dynamic home sections from the API
  Future<void> loadHomeSections() async {
    try {
      isHomeSectionsLoading.value = true;
      hasHomeSectionsError.value = false;
      homeSectionsErrorMessage.value = '';

      final response = await _homeSectionRepository.getHomeSections();
      homeSections.assignAll(response.sections);
    } catch (e) {
      hasHomeSectionsError.value = true;
      homeSectionsErrorMessage.value =
          'Failed to load templates. Please try again.';
      print('Error loading home sections: $e');
    } finally {
      isHomeSectionsLoading.value = false;
    }
  }

  /// Refreshes home sections data
  Future<void> refreshHomeSections() async {
    try {
      // Don't set isHomeSectionsLoading to true during refresh
      // to avoid showing loading indicators
      hasHomeSectionsError.value = false;
      homeSectionsErrorMessage.value = '';

      final response = await _homeSectionRepository.getHomeSections();
      homeSections.assignAll(response.sections);

      // Record refresh for this section
      await _refreshHistoryManager.recordRefresh(SECTION_HOME_SECTIONS);
    } catch (e) {
      hasHomeSectionsError.value = true;
      homeSectionsErrorMessage.value =
          'Failed to refresh templates. Please try again.';
      print('Error refreshing home sections: $e');
      rethrow; // Propagate error for handling in UI
    }
  }

  /// Handles when a user taps on an item in a section
  void onSectionItemTap(String sectionName, TemplateItem item) {
    final sectionId = homeSections[sectionName]?.sectionId ?? 0;

    // Navigate directly to image edit screen with necessary data
    Get.toNamed('/image-edit', arguments: {
      'templateId': item.id,
      'imageUrl': item.backgroundImage,
      'templateName': item.name,
      'sectionId': sectionId,
      'sectionName': sectionName,
      'subCategoryId': item.subCategory.id,
      'subCategoryName': item.subCategory.name,
      'categoryId': item.category.id,
      'categoryName': item.category.name,
    });
  }

  /// Handles when a user taps "View All" for a section
  void onViewAllSection(String sectionName) {
    final sectionId = homeSections[sectionName]?.sectionId ?? 0;
    final firstItem = homeSections[sectionName]?.data.firstOrNull;

    // Navigate to templates list page with section info
    Get.toNamed(AppRoutes.ViewAll, arguments: {
      'sectionId': sectionId,
      'sectionName': sectionName,
      'subCategoryId': firstItem?.subCategory.id,
      'subCategoryName': firstItem?.subCategory.name,
    });
  }

  /// Handles when a user taps "View All" for a subcategory
  void onSubCategoryViewAll(int subCategoryId, String subCategoryName) {
    // Navigate to subcategory templates list page
    Get.toNamed(AppRoutes.ViewAllSubCategory, arguments: {
      'subCategoryId': subCategoryId,
      'subCategoryName': subCategoryName,
    });
  }

  // ────────────────────────────────────────────────
  // ─────────────── CATEGORY METHODS ───────────────
  // ────────────────────────────────────────────────

  Future<void> loadCategories() async {
    if (isCategoryLoading.value) return;
    _setCategoryLoading(true);
    try {
      final freshCategories = await _categoryRepository.getCategories();
      categories.assignAll(freshCategories);
      _resetCategoryError();
    } catch (e) {
      _setCategoryError('Failed to load categories. Please try again.');
    } finally {
      _setCategoryLoading(false);
    }
  }

  Future<void> refreshCategories() async {
    try {
      _resetCategoryError();
      final freshCategories = await _categoryRepository.getCategories();
      categories.assignAll(freshCategories);

      // Record refresh for this section
      await _refreshHistoryManager.recordRefresh(SECTION_CATEGORIES);
    } catch (e) {
      _setCategoryError('Failed to refresh categories. Please try again.');
      print('Error refreshing categories: $e');
      rethrow; // Propagate error for handling in UI
    }
  }

  void onCategoryTap(Category category) {
    print('${category.id}');
    Get.toNamed(
      AppRoutes.ViewCategoryScreen,
      arguments: {
        'id': category.id,
        'name': category.name,
      },
    );
  }

  // ────────────────────────────────────────────────
  // ─────────────── SERVICE METHODS ────────────────
  // ────────────────────────────────────────────────

  Future<void> loadServices() async {
    if (isServicesLoading.value) return;
    isServicesLoading.value = true;
    try {
      services.assignAll(await _serviceRepository.getServices());
      hasServiceError.value = false;
      serviceErrorMessage.value = '';
    } catch (e) {
      hasServiceError.value = true;
      serviceErrorMessage.value = 'Failed to load services. Try again.';
    } finally {
      isServicesLoading.value = false;
    }
  }

  /// Refreshes services data
  Future<void> refreshServices() async {
    try {
      // Don't set isServicesLoading to true during refresh
      hasServiceError.value = false;
      serviceErrorMessage.value = '';

      services.assignAll(await _serviceRepository.getServices());

      // Record refresh for this section
      await _refreshHistoryManager.recordRefresh(SECTION_SERVICES);
    } catch (e) {
      hasServiceError.value = true;
      serviceErrorMessage.value = 'Failed to refresh services. Try again.';
      print('Error refreshing services: $e');
      rethrow; // Propagate error for handling in UI
    }
  }

  void onServiceTap(Service service) {
    // Instead of navigating to the service detail page, show the under development screen

    if(service.description=="Family Tree")
      {
        Get.toNamed('/create-tree');
      }

    else {
      Get.to(() => UnderDevelopmentScreen(
          title: service.name ?? 'Service',
          fromBottomNav: false, // Not from bottom nav
        ));
    }
  }

  void onViewAllServices() {
    // Instead of navigating to the service detail page, show the under development screen
    Get.to(() => UnderDevelopmentScreen(
          title: 'Service',
          fromBottomNav: false, // Not from bottom nav
        ));
    // Get.toNamed('/services');
  }

  // ────────────────────────────────────────────────
  // ─────────────── CONNECTIVITY LISTENER ──────────
  // ────────────────────────────────────────────────

  void _setupConnectivityListener() {
    Connectivity().onConnectivityChanged.listen((connectivityResult) {
      if (connectivityResult != ConnectivityResult.none) {
        // Only load data if we're not currently refreshing
        if (!isRefreshing.value) {
          loadCategories();
          loadServices();
          loadHomeSections();
          loadLastEdit();
        }
      }
    });
  }

  // ────────────────────────────────────────────────
  // ─────────────── ERROR HANDLERS ─────────────────
  // ────────────────────────────────────────────────

  void _setCategoryLoading(bool value) {
    isCategoryLoading.value = value;
  }

  void _setCategoryError(String message) {
    hasCategoryError.value = true;
    categoryErrorMessage.value = message;
  }

  void _resetCategoryError() {
    hasCategoryError.value = false;
    categoryErrorMessage.value = '';
  }

  void onProfileTap() {
    Get.toNamed(AppRoutes.ProfileSettings);
  }

  // ────────────────────────────────────────────────
  // ─────────────── USER PROFILE METHODS ───────────
  // ────────────────────────────────────────────────

  /// Refreshes user profile data from the API
  Future<void> refreshUserProfile() async {
    try {
      final response= await ProfileApiService.fetchProfile();
      if (response != null) {
        profileImage.value = response['profile_pic'] ?? '';
        logger.d('Profile URL: ${profileImage.value}');
      } else {
        logger.e('Failed to fetch profile URL');
      }

    } catch (e) {
      logger.e('Error refreshing user profile: $e');
      // Handle errors silently - UserDataService already handles its own error states
    }
  }

  @override
  void onClose() {
    // Any cleanup if needed
    super.onClose();
  }

  void onSearchTap() {
    Get.toNamed(AppRoutes.searching);
  }
}
