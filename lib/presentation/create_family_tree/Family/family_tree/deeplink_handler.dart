import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_api_service.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/web_view/familytreescreen.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';
import 'package:nyota_user/routes/app_routes.dart';

class DeepLinkHandler {
  static bool _isInitialized = false;
  final FamilyTreeApiService _apiService = FamilyTreeApiService();

  late AppLinks _appLinks;

  /// Handles deep links for the family tree app
  /// Format: nyotauser://family_tree/{personId}
  /// Format: nyotauser://referral/{referralCode}
  /// Format: https://mynyota.kpro.co.in/referral/{referralCode}
  Future<void> handleDeepLink(Uri uri) async {
    try {
      debugPrint('Handling deep link: $uri');

      // Check if this is a family tree deep link
      if (uri.host == 'family_tree' && uri.pathSegments.isNotEmpty) {
        final String personIdStr = uri.pathSegments.first;
        final int? personId = int.tryParse(personIdStr);

        if (personId != null) {
          // Show loading dialog
          Get.dialog(
            const Center(
              child: CircularProgressIndicator(),
            ),
            barrierDismissible: false,
          );

          // Fetch the person and all persons for the tree
          final Person? person = await _apiService.getPersonById(personId);
          final List<Person> allPersons = await _apiService.getAllPersons();

          // Close loading dialog
          if (Get.isDialogOpen ?? false) {
            Get.back();
          }

          // Navigate to family tree screen if person was found
          if (person != null) {
            Get.to(() => FamilyTreeScreen(
                  rootPerson: person,
                  allPersons: allPersons,
                ));
          } else {
            FamilyTreeUtils.showErrorSnackbar(
                'Error', 'Person not found in family tree');
          }
        } else {
          FamilyTreeUtils.showErrorSnackbar(
              'Error', 'Invalid person ID in link');
        }
      }
      // Check if this is a referral deep link (app scheme)
      else if (uri.host == 'referral' && uri.pathSegments.isNotEmpty) {
        final String referralCode = uri.pathSegments.first;
        await _handleReferralCode(referralCode);
      }
      // Check if this is a web referral link (http/https)
      else if ((uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host == 'mynyota.kpro.co.in' &&
          uri.pathSegments.isNotEmpty &&
          uri.pathSegments.first == 'referral' &&
          uri.pathSegments.length > 1) {
        final String referralCode = uri.pathSegments[1];
        await _handleReferralCode(referralCode);
      }
    } catch (e) {
      debugPrint('Error handling deep link: $e');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to process deep link: $e');
    }
  }

  /// Handles storing and displaying referral code
  Future<void> _handleReferralCode(String referralCode) async {
    if (referralCode.isNotEmpty) {
      Get.offAllNamed(AppRoutes.signupScreen);
      debugPrint('Received referral code: $referralCode');

      // Store the referral code in shared preferences
      await PrefUtils.setString(AppConstants.referralCode, referralCode);

      // Show success message
      // Get.snackbar(
      //   'Referral Code Applied',
      //   'Referral code $referralCode has been applied to your account',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.green[800],
      //   colorText: Colors.white,
      //   margin: const EdgeInsets.all(16),
      //   duration: const Duration(seconds: 3),
      // );
    }
  }

  /// Initialize the deep link handler
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    _appLinks = AppLinks();

    // Get initial link
    try {
      // Get the initial link that opened the app
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        debugPrint('Initial link: $initialLink');
        handleDeepLink(initialLink);
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }

    // Listen for new links - using uriLinkStream for app_links 6.4.0
    _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        debugPrint('Got new link: $uri');
        handleDeepLink(uri);
      }
    });
  }

  /// Static method to create and initialize a handler
  static Future<DeepLinkHandler> init() async {
    final handler = DeepLinkHandler();
    await handler.initialize();
    return handler;
  }
}
