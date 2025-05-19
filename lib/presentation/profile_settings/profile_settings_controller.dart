import 'package:get/get.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/services/user_data_service.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/presentation/edit_profile/profileService.dart';
//import 'package:nyota_user/presentation/profile_edit/profile_edit_controller.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ProfileSettingsController extends GetxController {
  final RxBool notificationsEnabled = true.obs;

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

    // Fetch latest profile data
    await refreshUserProfile();

    // Check if user is logged in
    checkLoginStatus();

    // Update contact info
    updateContactInfo();
  }

  /// Check if user is logged in based on stored credentials
  void checkLoginStatus() {
    final storedName = PrefUtils.getString("nname");
    final storedPhone = PrefUtils.getString(AppConstants.phone);
    final storedEmail = PrefUtils.getString(AppConstants.email);
    final loginType = PrefUtils.getString("login_type");

    isGoogleLogin.value = loginType == "google";
    isUserLoggedIn.value = storedName.isNotEmpty &&
        (storedPhone.isNotEmpty || storedEmail.isNotEmpty);

    print(
        'Login status check: isLoggedIn=${isUserLoggedIn.value}, isGoogleLogin=${isGoogleLogin.value}');
    print(
        'Stored name: $storedName, Stored phone: $storedPhone, Stored email: $storedEmail');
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
    final response=  await ProfileApiService.fetchProfile();

      if (response != null) {
        profileUrl.value = response['profile_pic'] ?? '';
        print('Profile URL: ${profileUrl.value}');
      } else {
        print('Failed to fetch profile URL');
      }


      // Update local userName observable from service
      userName.value = _userDataService.userName.value;

      // Check if this is a Google login
      isGoogleLogin.value = _userDataService.isGoogleLogin();

      // Check login status after refreshing data
      checkLoginStatus();

      // Update contact info
      updateContactInfo();
    } catch (e) {
      print('Error refreshing user profile: $e');
    } finally {
      isRefreshing.value = false;
    }
  }

  void loadLastVisitedRoute() {
    try {
      userName.value = PrefUtils.getString("nname");
      print("Loading username: ${userName.value}");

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

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  void setLastVisitedRoute(String route) {
    lastVisitedRoute.value = route;
    // Save to preferences
    PrefUtils.setString('last_visited_route', route);
  }

  void onProfileTap() {
    // If user is not logged in, redirect to sign up screen
    if (!isUserLoggedIn.value) {
      Get.toNamed(AppRoutes.SignupScreen);
      return;
    }

    // Otherwise navigate to profile details
    setLastVisitedRoute('/profile-details');
    Get.toNamed('/profile-details');
  }

  Future<void> logout() async {
    // Sign out from Google if it was a Google login
    if (isGoogleLogin.value) {
      try {
        await _googleSignIn.signOut();
        print('Successfully signed out from Google');
      } catch (e) {
        print('Error signing out from Google: $e');
      }
    }

    // Clear all stored preferences
    PrefUtils.clearPreferencesData();

    // Reset login status
    isUserLoggedIn.value = false;
    isGoogleLogin.value = false;

    Get.offAllNamed(AppRoutes.SignupScreen);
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
