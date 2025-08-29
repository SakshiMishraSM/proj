
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_constant.dart';
import '../../core/utils/pref_utils.dart';

/// Controller for Refer and Earn screen
class ReferEarnController extends GetxController {
  // Observable state variables
  final RxBool isLoading = false.obs;
  final RxString referralCode = ''.obs;
  final RxDouble animationValue = 0.0.obs;
  final RxInt currentTab = 0.obs;
  NetworkApiServices networkApiServices = NetworkApiServices();

  @override
  void onInit() {
    super.onInit();
    // Initialize data
    getReferralCode();
    getReferredUsers();

    // Start the animation
    _startAnimation();
  }

  // Add this to ReferEarnController
  final RxList<ReferredUser> referredUsers = <ReferredUser>[].obs;
  final RxInt referredCount = 0.obs;

// Add this method to fetch referral data
  Future<void> getReferredUsers() async {
    final String token = PrefUtils.getString(AppConstants.accessToken);
    try {
      isLoading.value = true;
      // Replace with your actual API call
      final response = await networkApiServices.getApi(
        '${AppUrl.baseUrl}/auth/api/referrals',
        token: token,
      );

      debugPrint(
          'Raw API Response: $response'); // This will show you the actual structure

      // The response is already a Map, no need to decode
      if (response is Map) {
        referredCount.value = response['count'] ?? 0;
        if (response['referred_users'] != null) {
          referredUsers.value = (response['referred_users'] as List)
              .map((user) => ReferredUser.fromJson(user))
              .toList();
        }
      } else {
        throw Exception('Unexpected response format');
      }
    } catch (e) {
      debugPrint('Error loading referred users: $e');
      // _showSnackbar('Error', 'Failed to load referral data');
    } finally {
      isLoading.value = false;
    }
  }

  /// Retrieves referral code from local storage
  void getReferralCode() {
    try {
      isLoading.value = true;
      String code = PrefUtils.getString(AppConstants.referralCode);

      // If code is empty, use a placeholder
      if (code.isEmpty) {
        code = 'NYOTA123';
      }

      referralCode.value = code;

      // In a real app, you might fetch additional referral data from the server here
      // Such as current points, rewards earned, etc.

      // Simulate network delay
      Future.delayed(const Duration(milliseconds: 800), () {
        isLoading.value = false;
      });
    } catch (e) {
      debugPrint('Error getting referral code: $e');
      isLoading.value = false;
    }
  }

  /// Shares the referral code via platform share dialog
  Future<void> shareReferralCode() async {
    try {
      // Create deep link with referral code
      final String deepLink =
          'https://mynyota.kpro.co.in/referral/${referralCode.value}';

      // Play Store and App Store links
      const String playStoreLink =
          'https://play.google.com/store/apps/details?id=com.kpro.nyota&pcampaignid=web_share';
      const String appStoreLink =
          'https://apps.apple.com/us/app/nyota-user/id6743346384';

      final String shareText =
          "Nyota isn't just an app - it's your creative studio! 🎨 Edit photos, create templates & plan events.\n\n"
          "Start Your Nyota Journey in 2 Simple Steps! \n\n"
          "👉 Step 1: Download the Nyota App\n"
          "Click here to get the app on your phone:\n"
          "• Android: $playStoreLink\n"
          "• iOS: $appStoreLink\n\n"
          "👉 Step 2: Join with My Referral Code to Unlock Free Access\n"
          "After installing the app, open this message again and tap the link below to join using my referral code:\n"
          "$deepLink\n\n"
          "📲 Using this referral ensures you get full access for free!";

      await Share.share(
        shareText,
        subject: 'Join Nyota with my referral code',
      );

      // Optionally track this sharing event
      _trackReferralShare();
    } catch (e) {
      debugPrint('Error sharing referral code: $e');
      // Optionally show error feedback to user
      // _showSnackbar('Error', 'Could not share referral code. Please try again.');
    }
  }

  /// Track referral share event - would integrate with analytics in a real app
  void _trackReferralShare() {
    // In a real app, this would send analytics event
    debugPrint('Referral share tracked');
  }

  /// Copies the referral code to clipboard
  Future<void> copyReferralCode() async {
    try {
      await Clipboard.setData(ClipboardData(text: referralCode.value));
      // _showSnackbar('Success', 'Referral code copied to clipboard!');
    } catch (e) {
      debugPrint('Error copying referral code: $e');
      // _showSnackbar('Error', 'Could not copy referral code. Please try again.');
    }
  }

  /// Display enhanced snackbar with better visibility
  // void _showSnackbar(String title, String message) {
  //   // Get.snackbar(
  //   //   title,
  //   //   message,
  //   //   snackPosition: SnackPosition.BOTTOM,
  //   //   backgroundColor: title == 'Success' ? Colors.green[800] : Colors.red[800],
  //   //   colorText: Colors.white,
  //   //   margin: const EdgeInsets.all(16),
  //   //   duration: const Duration(seconds: 3),
  //   //   borderRadius: 10,
  //   //   isDismissible: true,
  //   //   dismissDirection: DismissDirection.horizontal,
  //   //   forwardAnimationCurve: Curves.easeOutBack,
  //   //   icon: Icon(
  //   //     title == 'Success' ? Icons.check_circle : Icons.error,
  //   //     color: Colors.white,
  //   //   ),
  //   //   shouldIconPulse: true,
  //   // );
  // }

  /// Change current tab
  void changeTab(int index) {
    currentTab.value = index;
  }

  /// Animates the UI elements for a smoother experience
  void _startAnimation() {
    // Reset animation value
    animationValue.value = 0.0;

    // Start animation after a short delay
    Future.delayed(const Duration(milliseconds: 100), () {
      // Use an asynchronous loop for smoother animation
      Future.doWhile(() async {
        await Future.delayed(const Duration(milliseconds: 16));
        // Increment animation value, making sure it stays within valid range
        if (animationValue.value < 1.0) {
          animationValue.value = (animationValue.value + 0.05).clamp(0.0, 1.0);
          return true; // Continue the loop
        }
        return false; // Stop the loop when we reach 1.0
      });
    });
  }
}

// Add this model class
class ReferredUser {
  final String? email;
  final String phone;
  final String referralCode;
  final String? firstName;
  final String? lastName;

  ReferredUser({
    this.email,
    required this.phone,
    required this.referralCode,
    this.firstName,
    this.lastName,
  });

  factory ReferredUser.fromJson(Map<String, dynamic> json) {
    return ReferredUser(
      email: json['email'],
      phone: json['phone'],
      referralCode: json['referral_code'],
      firstName: json['first_name'],
      lastName: json['last_name'],
    );
  }

  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return phone;
  }
}
