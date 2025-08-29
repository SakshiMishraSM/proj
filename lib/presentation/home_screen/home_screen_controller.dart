// lib/presentation/home_screen/home_screen_controller.dart

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../core/utils/json_parser_utils.dart';
import '../../core/utils/api_request_manager.dart';
import 'package:nyota_user/core/services/user_data_service.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'package:nyota_user/core/utils/refresh_history_manager.dart';
import 'package:nyota_user/presentation/home_screen/Listing/ListingModel.dart';
import 'package:nyota_user/presentation/home_screen/services/servicesModel.dart';
import 'package:nyota_user/core/utils/app_preferences.dart';
import 'package:nyota_user/common_widgets/date_of_birth_dialog.dart';
import 'package:nyota_user/common_widgets/gender_dialog.dart';
import 'package:nyota_user/common_widgets/feature_showcase_carousel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
import 'dart:async';
import 'dart:convert';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/data/models/DraftModel.dart';

class HomeScreenController extends GetxController {
  // Logger instance
  final logger = Logger();
  
  // Network API services instance
  final NetworkApiServices _apiServices = NetworkApiServices();
  
  // Connectivity subscription for proper disposal
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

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
  // ─────────────── FEATURE SHOWCASE OVERLAY ───────
  // ────────────────────────────────────────────────
  final RxBool shouldShowFeatureShowcase = false.obs;
  final RxBool isFeatureShowcaseVisible = false.obs;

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

// Update the onInit method to remove loadLikedTemplates call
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

      // ✅ PROGRESSIVE LOADING: Load critical UI data first
      await _loadCriticalData();
      
      // ✅ Load secondary data in background without blocking UI
      _loadSecondaryDataInBackground();
      
      // Check if we should show feature showcase
      await checkFeatureShowcaseStatus();
    } catch (e) {
      // Log error but don't crash the app during startup
      logger.e('Error during HomeScreenController initialization: $e');
    }
  }

  // ────────────────────────────────────────────────
  // ─────────────── PROGRESSIVE LOADING METHODS ────
  // ────────────────────────────────────────────────

  /// Load critical data that's needed for initial UI display
  /// This runs synchronously to show basic UI structure quickly
  Future<void> _loadCriticalData() async {
    try {
      // Load categories first (small data, needed for navigation)
      await loadCategories();
      
      // Load services (medium data, visible on main screen)
      await loadServices();
    } catch (e) {
      logger.e('Error loading critical data: $e');
      // Don't rethrow - allow app to continue with other data
    }
  }

  /// Load secondary data in background without blocking UI
  /// This runs asynchronously to improve perceived performance
  void _loadSecondaryDataInBackground() {
    // Use microtask to ensure UI thread isn't blocked
    scheduleMicrotask(() async {
      try {
        // Load heavy data in parallel
        await Future.wait([
          loadHomeSections(), // Large data with templates
          loadLastEdit(),     // User-specific data
        ]);
      } catch (e) {
        logger.e('Error loading secondary data: $e');
        // Errors are handled individually in each method
      }
    });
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

      // Use API request manager to prevent duplicate calls and cache results
      final lastEditData = await ApiRequestManager.deduplicate(
        RequestKeys.lastEdit,
        () async {
          // Use the base API service instead of direct HTTP calls
          final response = await _apiServices.getApi(AppUrl.lastEditUrl, token: token);
          return response;
        },
        cacheTTLMinutes: 3, // Cache last edit for 3 minutes (more frequently updated)
      );

      if (lastEditData['count'] > 0 && lastEditData['results'].isNotEmpty) {
        lastEdit.value = DraftModel.fromJson(lastEditData['results'][0]);
        showLastEdit.value = true;
        logger.d('Last edit loaded successfully: ${lastEdit.value?.id}');
      } else {
        // User has no drafts
        showLastEdit.value = false;
        logger.d('User has no drafts');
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
      
      // Track last edit continuation
      AnalyticsService.to.trackDraftAction(AnalyticsConstants.actionResume, draftId: lastEdit.value!.id);

      // Navigate to the edit screen with the draft ID
      Get.toNamed('/image-edit', arguments: {
        'templateId': 0, // No template ID for drafts
        'draftId': lastEdit.value!.id,
        'imageUrl': lastEdit.value!.previewImage,
        'templateName': 'Draft ${lastEdit.value!.id}',
        'source': AnalyticsConstants.sourceDraft,
      });
    }
  }

  // Removed loadProfileImage method since it's handled by UserDataService

  // ────────────────────────────────────────────────
  // ─────────────── FEATURE SHOWCASE METHODS ───────
  // ────────────────────────────────────────────────
  
  /// Check if feature showcase should be displayed
  Future<void> checkFeatureShowcaseStatus() async {
    try {
      bool shouldShow = await AppPreferences.shouldShowFeatureShowcase();
      shouldShowFeatureShowcase.value = shouldShow;
      logger.d('Feature showcase should show: $shouldShow');
    } catch (e) {
      logger.e('Error checking feature showcase status: $e');
      shouldShowFeatureShowcase.value = false;
    }
  }
  
  /// Show the feature showcase overlay
  void showFeatureShowcaseOverlay(BuildContext context) {
    if (!shouldShowFeatureShowcase.value || isFeatureShowcaseVisible.value) {
      return;
    }
    
    isFeatureShowcaseVisible.value = true;
    
    // Show overlay dialog directly
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => FeatureShowcaseOverlay(
        onSkip: onFeatureShowcaseSkipped,
        onPageChanged: onFeatureShowcasePageChanged,
        autoPlay: true,
        autoPlayInterval: 3000,
      ),
    );
  }
  
  /// Handle when user skips the feature showcase
  void onFeatureShowcaseSkipped() async {
    try {
      isFeatureShowcaseVisible.value = false;
      
      // Mark showcase as shown with current timestamp (will reappear after 3 days)
      await AppPreferences.markFeatureShowcaseShown();
      shouldShowFeatureShowcase.value = false;
      
      // Track analytics with 3-day interval information
      final int daysSinceLastShown = await AppPreferences.getDaysSinceFeatureShowcaseLastShown();
      final bool isFirstTimeUser = daysSinceLastShown == -1;
      
      AnalyticsService.to.trackScreenView(
        'feature_showcase_skipped_from_overlay',
        parameters: {
          'is_first_time_user': isFirstTimeUser,
          'days_since_last_shown': daysSinceLastShown,
          'will_reappear_in_days': 3,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      
      logger.d('Feature showcase skipped and marked as shown');
    } catch (e) {
      logger.e('Error handling feature showcase skip: $e');
    }
  }
  
  /// Handle page changes in feature showcase
  void onFeatureShowcasePageChanged(int index) {
    // Track page views for analytics
    AnalyticsService.to.trackScreenView(
      'feature_showcase_overlay_page_viewed',
      parameters: {
        'page_index': index,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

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

  /// Refreshes home sections data

  /// Handles when a user taps on an item in a section
  void onSectionItemTap(String sectionName, TemplateItem item) {
    final sectionId = homeSections[sectionName]?.sectionId ?? 0;
    
    // Track template view with enhanced analytics
    AnalyticsService.to.trackTemplateView(
      item.id,
      item.name,
      categoryName: item.category.name,
      subcategoryName: item.subCategory.name,
      categoryId: item.category.id,
      subcategoryId: item.subCategory.id,
      source: AnalyticsConstants.sourceHome,
    );

    // Also track as template interaction for backwards compatibility
    AnalyticsService.to.trackTemplateInteraction(
      AnalyticsConstants.actionEdit,
      item.id,
      item.name,
      sectionName: sectionName,
      categoryName: item.category.name,
    );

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
      'source': AnalyticsConstants.sourceHome,
    });
  }

  /// Handles when a user taps "View All" for a section
  void onViewAllSection(String sectionName) {
    final sectionId = homeSections[sectionName]?.sectionId ?? 0;
    final firstItem = homeSections[sectionName]?.data.firstOrNull;
    
    // Track view all section action
    AnalyticsService.to.trackViewAllTap(AnalyticsConstants.sectionTypeHomeSection, sectionName);

    // Navigate to templates list page with section info
    Get.toNamed(AppRoutes.viewAll, arguments: {
      'sectionId': sectionId,
      'sectionName': sectionName,
      'subCategoryId': firstItem?.subCategory.id,
      'subCategoryName': firstItem?.subCategory.name,
    });
  }

  /// Handles when a user taps "View All" for a subcategory
  void onSubCategoryViewAll(int subCategoryId, String subCategoryName) {
    // Track subcategory view all action
    AnalyticsService.to.trackViewAllTap('subcategory', subCategoryName);
    
    // Navigate to subcategory templates list page
    Get.toNamed(AppRoutes.viewAllSubCategory, arguments: {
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
      final freshCategories = await ApiRequestManager.deduplicate(
        RequestKeys.categories,
        () => _categoryRepository.getCategories(),
        cacheTTLMinutes: 10, // Cache categories for 10 minutes
      );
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
      debugPrint('Error refreshing categories: $e');
      rethrow; // Propagate error for handling in UI
    }
  }

  void onCategoryTap(Category category) {
    debugPrint('${category.id}');
    
    // Track category selection
    AnalyticsService.to.trackCategoryTap(category.id, category.name);
    
    Get.toNamed(
      AppRoutes.viewCategoryScreen,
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
      final servicesData = await ApiRequestManager.deduplicate(
        RequestKeys.services,
        () => _serviceRepository.getServices(),
        cacheTTLMinutes: 15, // Cache services for 15 minutes
      );
      services.assignAll(servicesData);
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
      debugPrint('Error refreshing services: $e');
      rethrow; // Propagate error for handling in UI
    }
  }

  void onServiceTap(Service service) {
    // Instead of navigating to the service detail page, show the under development screen
    debugPrint(service.name);
    debugPrint(service.description);
    
    // Track service selection
    AnalyticsService.to.trackServiceTap(service.name, service.description);

    if (service.description == "Family Tree") {
      Get.toNamed('/create-tree');
    } else if (service.description == "QR Code Generator" &&
        service.name == "QR Code Generator") {
      Get.toNamed(AppRoutes.allQrCodes);
    } else if (service.description == "invitees") {
      Get.toNamed(AppRoutes.inviteesList);
    } else {
      Get.to(() => ContactSupportScreen(
            title: service.name, // service.name can't be null
            fromBottomNav: false, // Not from bottom nav
          ));
    }
  }

  void onViewAllServices() {
    // Track view all services action
    AnalyticsService.to.trackViewAllTap(AnalyticsConstants.sectionTypeService, 'services');
    
    // Navigate to the services screen
    Get.toNamed(AppRoutes.services);
  }

  // ────────────────────────────────────────────────
  // ─────────────── CONNECTIVITY LISTENER ──────────
  // ────────────────────────────────────────────────

  void _setupConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((connectivityResults) {
      if (connectivityResults.isNotEmpty && connectivityResults.first != ConnectivityResult.none) {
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
    // Track profile access
    AnalyticsService.to.trackScreenView('profile_access');
    
    Get.toNamed(AppRoutes.profileSettings);
  }

  void onNotificationsTap() {
    // Track notifications access
    AnalyticsService.to.trackScreenView('notifications_access');
    
    Get.toNamed(AppRoutes.notifications);
  }

  // ────────────────────────────────────────────────
  // ─────────────── USER PROFILE METHODS ───────────
  // ────────────────────────────────────────────────

  /// Observable to track if profile data has been loaded
  final RxBool profileDataLoaded = false.obs;
  final Rxn<Map<String, dynamic>> profileData = Rxn<Map<String, dynamic>>();

  /// Refreshes user profile data from the API and checks for DOB dialog
  Future<void> refreshUserProfile() async {
    try {
      // Record app open for DOB dialog tracking
      await AppPreferences.recordAppOpen();

      final response = await ProfileApiService.fetchProfile();
      profileImage.value = response['profile_pic'] ?? '';
      profileData.value = response;
      profileDataLoaded.value = true;

      await PrefUtils.setString(
          AppConstants.referralCode, response['referral_code']);

      // Check if dialogs should be shown after profile is loaded (with delay)
      _checkAndShowDialogs(response);
        } catch (e) {
      logger.e('Error refreshing user profile: $e');
      // Handle errors silently - UserDataService already handles its own error states
    }
  }

  /// Checks if DOB or gender are missing and shows dialogs with delay if needed
  void _checkAndShowDialogs(Map<String, dynamic> profileResponse) async {
    try {
      // Check if DOB and gender are missing from the profile response
      bool dobMissing = _isDobMissing(profileResponse);
      bool genderMissing = _isGenderMissing(profileResponse);

      // Check if it's the third day and dialogs should be shown
      bool shouldShowDob = await AppPreferences.shouldShowDobDialog();
      bool shouldShowGender = await AppPreferences.shouldShowGenderDialog();

      logger.d('DOB missing: $dobMissing, Should show DOB dialog: $shouldShowDob');
      logger.d('Gender missing: $genderMissing, Should show gender dialog: $shouldShowGender');

      // Only show dialogs if data is missing and we should show them
      bool showDobDialog = dobMissing && shouldShowDob;
      bool showGenderDialog = genderMissing && shouldShowGender;

      if (showDobDialog || showGenderDialog) {
        // Add 5-6 second delay before showing dialogs for better UX
        Timer(const Duration(seconds: 5), () {
          _showDialogsSequentially(showDobDialog, showGenderDialog);
        });
      }
    } catch (e) {
      logger.e('Error checking dialogs: $e');
    }
  }

  /// Checks if date of birth is missing from profile response
  bool _isDobMissing(Map<String, dynamic> profileResponse) {
    final birthDate = profileResponse['birth_date'];
    return birthDate == null ||
           birthDate.toString().isEmpty ||
           birthDate.toString().trim() == '';
  }

  /// Checks if gender is missing from profile response
  bool _isGenderMissing(Map<String, dynamic> profileResponse) {
    final gender = profileResponse['gender'];
    return gender == null ||
           gender.toString().isEmpty ||
           gender.toString().trim() == '';
  }

  /// Shows dialogs sequentially - DOB first, then gender
  void _showDialogsSequentially(bool showDobDialog, bool showGenderDialog) {
    if (Get.context == null) return;

    if (showDobDialog) {
      // Show DOB dialog first
      _showDobDialog(onComplete: () {
        // After DOB dialog is completed, show gender dialog if needed
        if (showGenderDialog) {
          Future.delayed(const Duration(milliseconds: 500), () {
            _showGenderDialog();
          });
        }
      });
    } else if (showGenderDialog) {
      // Show only gender dialog if DOB is not needed
      _showGenderDialog();
    }
  }

  /// Shows the date of birth dialog
  void _showDobDialog({VoidCallback? onComplete}) {
    if (Get.context != null) {
      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (context) => DateOfBirthDialog(
          onDateSelected: (date) async {
            await _updateDateOfBirth(date);
            await AppPreferences.markDobDialogShown();
            onComplete?.call();
          },
          onSkip: () async {
            await AppPreferences.markDobDialogShown();
            logger.d('User skipped DOB dialog');
            
            // Show notification about DOB not being filled
            Get.snackbar(
              'Date of Birth Not Added',
              'You can add your date of birth later in Profile Settings for personalized recommendations.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.orange.shade100,
              colorText: Colors.orange.shade800,
              duration: const Duration(seconds: 5),
              icon: Icon(
                Icons.cake_outlined,
                color: Colors.orange.shade800,
                size: 28,
              ),
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              isDismissible: true,
              dismissDirection: DismissDirection.horizontal,
            );
            onComplete?.call();
          },
        ),
      );
    }
  }

  /// Updates the user's date of birth via API
  Future<void> _updateDateOfBirth(DateTime date) async {
    try {
      logger.d('Updating date of birth: ${DateFormat('yyyy-MM-dd').format(date)}');

      // Get current profile data
      final currentProfile = profileData.value;
      if (currentProfile == null) {
        logger.e('No profile data available for update');
        return;
      }

      // Update profile with new birth date
      await ProfileApiService.updateProfile(
        firstName: currentProfile['first_name'] ?? '',
        lastName: currentProfile['last_name'] ?? '',
        address: currentProfile['address'] ?? '',
        city: currentProfile['city'] ?? '',
        state: currentProfile['state'] ?? '',
        zipCode: currentProfile['zip_code'] ?? '',
        birthDate: DateFormat('yyyy-MM-dd').format(date),
        anniversaryDate: currentProfile['anniversary_date'] ?? '',
      );

      // Refresh profile data to get updated information
      await refreshUserProfile();

      logger.d('Date of birth updated successfully');

      // Show success message
      Get.snackbar(
        'Success',
        'Your date of birth has been saved successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: const Duration(seconds: 3),
      );

    } catch (e) {
      logger.e('Error updating date of birth: $e');

      // Show error message
      Get.snackbar(
        'Error',
        'Failed to save date of birth. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Shows the gender dialog
  void _showGenderDialog() {
    if (Get.context != null) {
      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (context) => GenderDialog(
          onGenderSelected: (gender) async {
            await _updateGender(gender);
            await AppPreferences.markGenderDialogShown();
          },
          onSkip: () async {
            await AppPreferences.markGenderDialogShown();
            logger.d('User skipped gender dialog');
            
            // Show notification about gender not being filled
            Get.snackbar(
              'Gender Not Selected',
              'You can select your gender later in Profile Settings for more personalized content.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.orange.shade100,
              colorText: Colors.orange.shade800,
              duration: const Duration(seconds: 5),
              icon: Icon(
                Icons.person_outline,
                color: Colors.orange.shade800,
                size: 28,
              ),
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              isDismissible: true,
              dismissDirection: DismissDirection.horizontal,
            );
          },
        ),
      );
    }
  }

  /// Updates the user's gender via API
  Future<void> _updateGender(String gender) async {
    try {
      logger.d('Updating gender: $gender');

      // Get current profile data
      final currentProfile = profileData.value;
      if (currentProfile == null) {
        logger.e('No profile data available for update');
        return;
      }

      // Update profile with new gender
      await ProfileApiService.updateProfile(
        firstName: currentProfile['first_name'] ?? '',
        lastName: currentProfile['last_name'] ?? '',
        address: currentProfile['address'] ?? '',
        city: currentProfile['city'] ?? '',
        state: currentProfile['state'] ?? '',
        zipCode: currentProfile['zip_code'] ?? '',
        birthDate: currentProfile['birth_date'] ?? '',
        anniversaryDate: currentProfile['anniversary_date'] ?? '',
        gender: gender,
      );

      // Refresh profile data to get updated information
      await refreshUserProfile();

      logger.d('Gender updated successfully');

      // Show success message
      Get.snackbar(
        'Success',
        'Your gender preference has been saved successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: const Duration(seconds: 3),
      );

    } catch (e) {
      logger.e('Error updating gender: $e');

      // Show error message
      Get.snackbar(
        'Error',
        'Failed to save gender preference. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        duration: const Duration(seconds: 3),
      );
    }
  }

  @override
  void onClose() {
    // Cancel connectivity listener subscription to prevent memory leaks
    _connectivitySubscription?.cancel();
    
    // Any other cleanup if needed in the future
    logger.d('HomeScreenController: Disposed resources');
    super.onClose();
  }

  void onSearchTap() {
    // Track search feature access
    AnalyticsService.to.trackScreenView('search_access');
    
    Get.toNamed(AppRoutes.searching);
  }

  void onCreativeStudioTap() {
    // Track creative studio access
    AnalyticsService.to.trackScreenView('creative_studio_access');
    
    Get.toNamed(AppRoutes.collage);
  }

  final RxSet<int> likedTemplateIds = <int>{}.obs;
  Future<void> toggleTemplateLike(int templateId) async {
    try {
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        return;
      }

      // Optimistically update UI
      final wasLiked = likedTemplateIds.contains(templateId);
      
      if (wasLiked) {
        likedTemplateIds.remove(templateId);
      } else {
        likedTemplateIds.add(templateId);
      }

      // Also update the favourite field in the actual template data
      _updateTemplateFavouriteStatus(templateId, !wasLiked);
      
      // Track the like/unlike action
      AnalyticsService.to.trackFavoriteAction(wasLiked ? AnalyticsConstants.actionRemove : AnalyticsConstants.actionAdd, templateId);

      // Make API call using base API service
      try {
        await _apiServices.postApi(
          {'template': templateId},
          AppUrl.favouriteUrl,
          token,
        );
        logger.d('Successfully toggled like for template $templateId');
      } catch (e) {
        // Revert optimistic update on failure
        if (wasLiked) {
          likedTemplateIds.add(templateId);
        } else {
          likedTemplateIds.remove(templateId);
        }

        // Revert template data update
        _updateTemplateFavouriteStatus(templateId, wasLiked);

        logger.e('Failed to toggle like: $e');
        
        // Track the error
        AnalyticsService.to.trackError(
          AnalyticsConstants.errorTypeApi,
          'Failed to toggle like for template $templateId: $e',
          context: 'toggleTemplateLike',
        );
        
        rethrow; // Re-throw to be caught by outer catch
      }
    } catch (e) {
      logger.e('Error toggling template like: $e');
      
      // Track the error
      AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeNetwork,
        'Network error toggling like for template $templateId: $e',
        context: 'toggleTemplateLike',
      );

      // Show error message to user
      // Get.snackbar(
      //   'Error',
      //   'Network error occurred',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red[100],
      //   colorText: Colors.red[800],
      // );
    }
  }

  /// Helper method to update favourite status in template data
  void _updateTemplateFavouriteStatus(int templateId, bool isFavourite) {
    for (final section in homeSections.values) {
      for (int i = 0; i < section.data.length; i++) {
        if (section.data[i].id == templateId) {
          // Create a new TemplateItem with updated favourite status
          final updatedTemplate = TemplateItem(
            id: section.data[i].id,
            name: section.data[i].name,
            description: section.data[i].description,
            previewImage: section.data[i].previewImage,
            backgroundImage: section.data[i].backgroundImage,
            subCategory: section.data[i].subCategory,
            category: section.data[i].category,
            averageRating: section.data[i].averageRating,
            likesCount: section.data[i].likesCount,
            favourite: isFavourite,
          );

          // Replace the template in the list
          section.data[i] = updatedTemplate;
          return;
        }
      }
    }
  }

// Update the onSectionItemLike method
  void onSectionItemLike(String sectionName, ListingItem item) {
    debugPrint(item.id.toString());
    toggleTemplateLike(item.id);
  }

  /// Loads all dynamic home sections from the API
  Future<void> loadHomeSections() async {
    try {
      isHomeSectionsLoading.value = true;
      hasHomeSectionsError.value = false;
      homeSectionsErrorMessage.value = '';

      final response = await ApiRequestManager.deduplicate(
        RequestKeys.homeSections,
        () => _homeSectionRepository.getHomeSections(),
        cacheTTLMinutes: 5, // Cache home sections for 5 minutes (more dynamic content)
      );
      homeSections.assignAll(response.sections);

      // ✅ ADD THIS LINE: Extract liked templates after loading sections
      updateLikedTemplatesFromSections();
    } catch (e) {
      hasHomeSectionsError.value = true;
      homeSectionsErrorMessage.value =
          'Failed to load templates. Please try again.';
      logger.e('Error loading home sections: $e');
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

      // ✅ ADD THIS LINE: Extract liked templates after refreshing sections
      updateLikedTemplatesFromSections();

      // Record refresh for this section
      await _refreshHistoryManager.recordRefresh(SECTION_HOME_SECTIONS);
    } catch (e) {
      hasHomeSectionsError.value = true;
      homeSectionsErrorMessage.value =
          'Failed to refresh templates. Please try again.';
      logger.e('Error refreshing home sections: $e');
      rethrow; // Propagate error for handling in UI
    }
  }

// ✅ UPDATE THIS METHOD: Make sure it's properly extracting liked templates
  void updateLikedTemplatesFromSections() {
    final Set<int> likedIds = <int>{};

    for (final section in homeSections.values) {
      for (final template in section.data) {
        if (template.favourite == true) {
          // Make sure to check boolean value
          likedIds.add(template.id);
        }
      }
    }

    likedTemplateIds.assignAll(likedIds);
    logger.d(
        'Updated ${likedIds.length} liked templates from sections: $likedIds');
  }
}

