import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/services/version_service.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    nav();
  }

  Future<void> nav() async {
    Future.delayed(const Duration(seconds: 3), () async {
      try {
        final versionService = VersionService();
        String token = PrefUtils.getString(AppConstants.accessToken);
        String platform = GetPlatform.isAndroid ? 'android' : 'ios';
        
        debugPrint('Checking for updates on platform: $platform');
        
        final latest = await versionService.fetchLatestVersion(platform, token);
        final current = await versionService.getCurrentVersion();
        
        debugPrint('Current version: $current');
        debugPrint('Latest version: ${latest?['version']}');
        
        // Check if update is required
        if (latest != null && 
            latest['version'] != null && 
            latest['version'] != current) {
          
          debugPrint('Update required! Redirecting to update screen...');
          debugPrint('Update link: ${latest['update_link']}');
          
          Get.offAllNamed(AppRoutes.updateRequiredScreen,
              arguments: latest['update_link']);
          return;
        } else if (latest != null) {
          debugPrint('App is up to date. Current: $current, Latest: ${latest['version']}');
        } else {
          debugPrint('Could not fetch version info from server. Proceeding with app...');
        }
        
        // Continue with normal app flow
        debugPrint('Token check - isEmpty: ${token.isEmpty}');
        if (token.isEmpty) {
          Get.offAllNamed(AppRoutes.signupScreen);
        } else {
          await _navigateBasedOnShowcaseStatus();
        }
      } catch (e) {
        debugPrint('Error during version check: $e');
        // On error, continue with normal app flow
        String token = PrefUtils.getString(AppConstants.accessToken);
        if (token.isEmpty) {
          Get.offAllNamed(AppRoutes.signupScreen);
        } else {
          await _navigateBasedOnShowcaseStatus();
        }
      }
    });
  }

  /// Navigate based on feature showcase status
  Future<void> _navigateBasedOnShowcaseStatus() async {
    try {
      // Always navigate to home screen now, as showcase will be shown as overlay
      Get.offAllNamed(AppRoutes.homescreen);
    } catch (e) {
      debugPrint('Error navigating to home screen: $e');
      // Fallback to home screen
      Get.offAllNamed(AppRoutes.homescreen);
    }
  }

  @override
  void dispose() {
    Get.find<SplashController>().dispose();
    super.dispose();
  }
}
