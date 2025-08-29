import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/services/user_data_service.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/services/notification_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/core/utils/app_preferences.dart';
import 'package:nyota_user/presentation/edit_profile/profileService.dart';
//import 'package:nyota_user/presentation/profile_edit/profile_edit_controller.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ProfileSettingsController extends GetxController {
  final RxBool notificationsEnabled = false.obs;

  // Track the last visited route for highlighting the active menu item
  final RxString lastVisitedRoute = ''.obs;

  // Reference to UserDataService
  final _userDataService = UserDataService.to;

  // Google Sign In instance
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Loading state
  final isRefreshing = false.obs;

  // User data observables
  // RxString get userName => _userDataService.userName;
  RxString userName = ''.obs;
  RxString profileUrl = ''.obs;
  RxString get userPhone => _userDataService.userPhone;
  RxString get userEmail => _userDataService.userEmail;

  // Contact info to display (email or phone)
  RxString contactInfo = ''.obs;

  // Whether the contact info is an email
  RxBool isEmailContact = false.obs;

  // Whether user is logged in (has name and phone number or email)
  RxBool isUserLoggedIn = false.obs;

  // Whether user logged in with Google
  RxBool isGoogleLogin = false.obs;

  @override
  void onInit() async {
    super.onInit();
    loadLastVisitedRoute();

    // Load notification preference
    await loadNotificationPreference();

    // Fetch latest profile data
    await refreshUserProfile();

    // Check if user is logged in
    checkLoginStatus();

    // Update contact info
    updateContactInfo();
  }

  /// Loads the user's notification preference from storage and syncs with OneSignal
  Future<void> loadNotificationPreference() async {
    try {
      final preference = await AppPreferences.getNotificationPreference();
      // New users default to true (notifications enabled by default)
      notificationsEnabled.value = preference;
      
      // Sync with actual OneSignal subscription state
      await _syncWithOneSignalState();
      
      debugPrint('Loaded notification preference: ${notificationsEnabled.value}');
    } catch (e) {
      // Default to true on error (consistent with new default behavior)
      notificationsEnabled.value = true;
      debugPrint('Error loading notification preference: $e');
    }
  }

  /// Syncs UI state with actual OneSignal subscription status
  Future<void> _syncWithOneSignalState() async {
    try {
      final service = NotificationService.toSafe;
      if (service != null && service.isInitialized) {
        // Get actual OneSignal subscription state
        final actualSubscriptionState = service.isSubscribed;
        
        debugPrint('OneSignal subscription state: $actualSubscriptionState');
        debugPrint('Stored preference: ${notificationsEnabled.value}');
        
        // If there's a mismatch, sync the UI with reality
        if (actualSubscriptionState != notificationsEnabled.value) {
          debugPrint('Syncing notification state with OneSignal reality');
          notificationsEnabled.value = actualSubscriptionState;
          
          // Update stored preference to match reality
          await AppPreferences.setNotificationPreference(actualSubscriptionState);
        }
      }
    } catch (e) {
      debugPrint('Error syncing with OneSignal state: $e');
    }
  }

  /// Check if user is logged in based on stored credentials
  void checkLoginStatus() {
    final storedName = PrefUtils.getString("nname");
    final storedPhone = PrefUtils.getString(AppConstants.phone);
    final storedEmail = PrefUtils.getString(AppConstants.email);
    final loginType = PrefUtils.getString("login_type");

    isGoogleLogin.value = loginType == "google";
    final isAppleLogin = loginType == "apple";
    final isPhoneLogin = loginType.isEmpty || loginType == "phone";

    // User is logged in if any login type and at least one identifier is present
    isUserLoggedIn.value =
        (isGoogleLogin.value || isAppleLogin || isPhoneLogin) &&
            (storedName.isNotEmpty ||
                storedPhone.isNotEmpty ||
                storedEmail.isNotEmpty);

    // debugPrint(
        // 'Login status check: isLoggedIn=isUserLoggedIn.value, isGoogleLogin=isGoogleLogin.value, isAppleLogin=$isAppleLogin, isPhoneLogin=$isPhoneLogin');
    // debugPrint(
        // 'Stored name: $storedName, Stored phone: $storedPhone, Stored email: $storedEmail, loginType: $loginType');
  }

  /// Updates the contact info to display based on login type
  void updateContactInfo() {
    if (isGoogleLogin.value && userEmail.isNotEmpty) {
      contactInfo.value = userEmail.value;
      isEmailContact.value = true;
    } else {
      contactInfo.value = userPhone.value;
      isEmailContact.value = false;
    }
  }

  /// Refreshes user profile data from SharedPreferences
  Future<void> refreshUserProfile() async {
    try {
      isRefreshing.value = true;
      await _userDataService.refreshUserData();
      final response = await ProfileApiService.fetchProfile();

      profileUrl.value = response['profile_pic'] ?? '';
      debugPrint('Profile URL: [profileUrl.value');

      // Update local userName observable from service
      userName.value = _userDataService.userName.value;

      // Check if this is a Google login
      isGoogleLogin.value = _userDataService.isGoogleLogin();

      // Check login status after refreshing data
      checkLoginStatus();

      // Update contact info
      updateContactInfo();
    } catch (e) {
      debugPrint('Error refreshing user profile: $e');
    } finally {
      isRefreshing.value = false;
    }
  }

  void loadLastVisitedRoute() {
    try {
      userName.value = PrefUtils.getString("nname");
      debugPrint("Loading username: ${userName.value}");

      String savedRoute = PrefUtils.getString('last_visited_route', '');
      if (savedRoute.isNotEmpty) {
        lastVisitedRoute.value = savedRoute;
      } else {
        lastVisitedRoute.value = '/profile-details'; // Default value
      }
    } catch (e) {
      lastVisitedRoute.value = '/profile-details'; // Default value on error
    }
  }

  /// Toggles notifications on/off and manages the actual service
  Future<void> toggleNotifications(bool value) async {
    try {
      debugPrint('ProfileSettingsController: Toggling notifications to: $value');
      debugPrint('ProfileSettingsController: Current UI state: ${notificationsEnabled.value}');
      
      if (value) {
        // User wants to enable notifications
        debugPrint('ProfileSettingsController: Calling _enableNotifications()');
        await _enableNotifications();
      } else {
        // User wants to disable notifications
        debugPrint('ProfileSettingsController: Calling _disableNotifications()');
        await _disableNotifications();
      }
      
      // Update UI state
      notificationsEnabled.value = value;
      debugPrint('ProfileSettingsController: Updated UI state to: ${notificationsEnabled.value}');
      
      // Track notification preference change
      AnalyticsService.to.trackScreenView('notification_toggled', parameters: {
        'enabled': value,
        'success': true,
      });
      
      debugPrint('ProfileSettingsController: Successfully toggled notifications');
      
    } catch (e) {
      debugPrint('ProfileSettingsController: Error toggling notifications: $e');
      
      // Revert UI state on error
      notificationsEnabled.value = !value;
      debugPrint('ProfileSettingsController: Reverted UI state to: ${notificationsEnabled.value}');
      
      // Track error
      AnalyticsService.to.trackError('notification_toggle_error', e.toString());
      
      // Show error message to user
      Get.snackbar(
        'Error',
        'Failed to ${value ? 'enable' : 'disable'} notifications. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Enables notifications by initializing the service and requesting permission
  Future<void> _enableNotifications() async {
    // Check if notification service is already initialized
    final service = NotificationService.toSafe;
    
    if (service == null) {
      // Initialize the notification service
      await Get.putAsync(() => NotificationService().init());
    }
    
    // Enable notifications through the service
    final notificationService = NotificationService.to;
    await notificationService.enableNotifications();
    
    debugPrint('Notifications enabled successfully');
  }

  /// Disables notifications through the service
  Future<void> _disableNotifications() async {
    final service = NotificationService.toSafe;
    
    if (service != null) {
      await service.disableNotifications();
    } else {
      // Service not initialized, just save the preference
      await AppPreferences.setNotificationPreference(false);
    }
    
    debugPrint('Notifications disabled successfully');
  }

  void setLastVisitedRoute(String route) {
    lastVisitedRoute.value = route;
    // Save to preferences
    PrefUtils.setString('last_visited_route', route);
  }

  void onProfileTap() {
    // Track profile tap
    AnalyticsService.to.trackScreenView('profile_edit_accessed', parameters: {
      'is_logged_in': isUserLoggedIn.value,
    });
    
    // If user is not logged in, redirect to sign up screen
    if (!isUserLoggedIn.value) {
      Get.toNamed(AppRoutes.signupScreen);
      return;
    }

    // Otherwise navigate to profile details
    setLastVisitedRoute('/profile-details');
    Get.toNamed('/profile-details');
  }

  Future<void> logout() async {
    // Track logout action
    AnalyticsService.to.trackScreenView('user_logout', parameters: {
      'login_method': isGoogleLogin.value ? AnalyticsConstants.methodGoogle : AnalyticsConstants.methodPhone,
    });
    
    // Sign out from Google if it was a Google login
    if (isGoogleLogin.value) {
      try {
        await _googleSignIn.signOut();
        debugPrint('Successfully signed out from Google');
      } catch (e) {
        debugPrint('Error signing out from Google: $e');
        // Track logout error
        AnalyticsService.to.trackError(
          AnalyticsConstants.errorTypeAuth,
          'Google sign out error: $e',
          context: 'logout',
        );
      }
    }

    // Clear all stored preferences
    PrefUtils.clearPreferencesData();

    // Reset login status
    isUserLoggedIn.value = false;
    isGoogleLogin.value = false;

    Get.offAllNamed(AppRoutes.signupScreen);
  }

  // final Uri _url = Uri.parse(
  //     'https://play.google.com/apps/internaltest/4701610535715674457');

  final Uri _url = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.kpro.nyota&pcampaignid=web_share');

  Future<void> launchUrl1() async {
    if (!await launchUrl(_url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $_url');
    }
  }
}
