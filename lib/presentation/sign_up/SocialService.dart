import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:linkedin_login/linkedin_login.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../core/app_constant.dart';
import '../../core/utils/pref_utils.dart';
import '../../data/apiClient/app_url.dart';
import '../../data/apiClient/base_api.dart';
import '../../data/models/AuthResponse.dart';

class SocialLoginService {
  // Initialize network service
  final NetworkApiServices _apiServices = NetworkApiServices();

  // Google Sign In Instance
  /// Platform-specific GoogleSignIn instance
  GoogleSignIn get _googleSignIn => GoogleSignIn();

  /// Handles Google Sign In Process
  Future<bool> handleGoogleSignIn() async {
    try {
      debugPrint('Google sign in started');
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return false;

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      debugPrint(googleUser.email);
      // debugPrint(googleUser);

      if (accessToken == null) {
        Get.snackbar('Error', 'Failed to get Google access token');
        return false;
      }

      // Save Google user info to be used in UI
      await PrefUtils.setString(AppConstants.email, googleUser.email);
      await PrefUtils.setString("nname", googleUser.displayName ?? '');
      await PrefUtils.setString("login_type", "google");

      // Prepare request body with referral code if available
      final Map<String, dynamic> requestBody = {
        'access_token': accessToken,
        // 'platform': Platform.isAndroid ? 'android' : 'ios',
      };

      // Add referral code to request if available
      final referralCode = _getReferralCode();
      if (referralCode.isNotEmpty) {
        requestBody['referral_code'] = referralCode;
        debugPrint('Including referral code in Google login: $referralCode');
      }

      final response = await _apiServices.postApi(
        requestBody,
        AppUrl.googleLoginUrl,
        '',
      );

      if (response != null) {
        await _storeAuthTokens(response);
        return true;
      }

      Get.snackbar('Error', 'Login failed');
      debugPrint('Login failed');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Google sign in failed: ${e.toString()}',
          colorText: Color(0xFF000000), backgroundColor: Color(0xFFFFFFFF));
      debugPrint(e.toString());
      return false;
    }
  }

  /// Handles Facebook Sign In Process
  /// Returns true if login is successful, false otherwise
  Future<bool> handleFacebookSignIn() async {
    try {
      // Initialize Facebook Login
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken?.tokenString;

        if (accessToken == null) {
          Get.snackbar('Error', 'Failed to get Facebook access token');
          return false;
        }

        // Get user profile from Facebook
        final userData =
            await FacebookAuth.instance.getUserData(fields: "name,email");
        final String? fbName = userData["name"];
        final String? fbEmail = userData["email"];
        if (fbName != null) {
          await PrefUtils.setString("nname", fbName);
        }
        if (fbEmail != null) {
          await PrefUtils.setString(AppConstants.email, fbEmail);
        }
        await PrefUtils.setString("login_type", "facebook");

        // Prepare request body with referral code if available
        final Map<String, dynamic> requestBody = {
          'access_token': accessToken,
        };

        // Add referral code to request if available
        final referralCode = _getReferralCode();
        if (referralCode.isNotEmpty) {
          requestBody['referral_code'] = referralCode;
          debugPrint('Including referral code in Facebook login: $referralCode');
        }

        // Make API call to backend
        final response = await _apiServices.postApi(
          requestBody,
          AppUrl.facebookLoginUrl,
          '',
        );

        if (response != null) {
          // Store authentication tokens
          await _storeAuthTokens(response);
          return true;
        }
      }

      return false;
    } catch (e) {
      Get.snackbar('Error', 'Facebook sign in failed: [${e.toString()}]');
      return false;
    }
  }

  /// Handles LinkedIn Sign In Process
  /// Returns true if login is successful, false otherwise
  Future<bool> handleLinkedInSignIn() async {
    try {
      final result = await Get.to(() => LinkedInUserWidget(
            redirectUrl: AppConstants.linkedInRedirectUrl,
            clientId: AppConstants.linkedInClientId,
            clientSecret: AppConstants.linkedInClientSecret,
            onGetUserProfile: (UserSucceededAction linkedInUser) async {
              // Use new API fields for name and email
              final String? liName = linkedInUser.user.name;
              final String? liEmail = linkedInUser.user.email;
              if (liName != null && liName.isNotEmpty) {
                await PrefUtils.setString("nname", liName);
              }
              if (liEmail != null && liEmail.isNotEmpty) {
                await PrefUtils.setString(AppConstants.email, liEmail);
              }
              await PrefUtils.setString("login_type", "linkedin");

              // Prepare request body with referral code if available
              final Map<String, dynamic> requestBody = {
                'access_token': linkedInUser.user.token.accessToken,
              };

              // Add referral code to request if available
              final referralCode = _getReferralCode();
              if (referralCode.isNotEmpty) {
                requestBody['referral_code'] = referralCode;
                debugPrint('Including referral code in LinkedIn login: $referralCode');
              }

              // Make API call to backend
              final response = await _apiServices.postApi(
                requestBody,
                AppUrl.linkedinLoginUrl,
                '',
              );

              if (response != null) {
                // Store authentication tokens
                await _storeAuthTokens(response);
                Get.back(result: true);
              } else {
                Get.back(result: false);
              }
            },
            onError: (UserFailedAction e) {
              Get.snackbar('Error', 'LinkedIn sign in failed');
              Get.back(result: false);
            },
          ));

      return result ?? false;
    } catch (e) {
      Get.snackbar('Error', 'LinkedIn sign in failed: ${e.toString()}');
      return false;
    }
  }

  /// Stores authentication tokens in local storage
  Future<void> _storeAuthTokens(Map<String, dynamic> response) async {
    final authResponse = AuthResponse.fromJson(response);
    await PrefUtils.setString(AppConstants.accessToken, authResponse.access);
    await PrefUtils.setString(AppConstants.refreshToken, authResponse.refresh);
    await PrefUtils.setString(AppConstants.id, authResponse.user.id.toString());

    // If user has email from auth response, store it
    if (authResponse.user.email != null &&
        authResponse.user.email!.isNotEmpty) {
      await PrefUtils.setString(AppConstants.email, authResponse.user.email!);
    }
  }

  /// Handles Apple Sign In Process
  /// Returns true if login is successful, false otherwise
  Future<bool> handleAppleSignIn() async {
    try {
      // Use the Apple Sign In service to handle the sign in process
      final success = await signInWithApple();

      if (success) {
        debugPrint('Apple sign in successful');
      } else {
        debugPrint('Apple sign in failed');
      }

      return success;
    } catch (e) {
      Get.snackbar('Error', 'Apple sign in failed: [${e.toString()}]',
          colorText: Color(0xFF000000), backgroundColor: Color(0xFFFFFFFF));
      debugPrint('Apple sign in error: $e');
      return false;
    }
  }

  Future<bool> signInWithApple() async {
    try {
      // Request credentials
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      debugPrint('Apple sign in credential: $credential');
      debugPrint('Apple sign in user identifier: [${credential.userIdentifier}]');
      debugPrint('Apple sign in email: [${credential.email}]');
      // Get.snackbar(
      //   'Apple Sign In',
      //   'Apple sign in successful ${credential.userIdentifier}  ${credential.email} ${credential.givenName} ${credential.familyName} ${credential.identityToken}',
      //   duration: Duration(seconds: 2),
      //   snackPosition: SnackPosition.BOTTOM,
      // );

      // Extract data from the credential
      final identityToken = credential.identityToken;

      if (identityToken == null) {
        Get.snackbar('Error', 'Apple sign in failed: No identity token');
        return false;
      }

      // Save user info if available
      String displayName = '';
      if (credential.givenName != null && credential.familyName != null) {
        displayName = '${credential.givenName} ${credential.familyName}';
        await PrefUtils.setString("nname", displayName);
      }

      if (credential.email != null) {
        await PrefUtils.setString(AppConstants.email, credential.email!);
      }

      await PrefUtils.setString("login_type", "apple");

      // Prepare request body with referral code if available
      final Map<String, dynamic> requestBody = {
        'access_token': identityToken,
        'user_identifier': credential.userIdentifier,
      };

      // Add referral code to request if available
      final referralCode = _getReferralCode();
      if (referralCode.isNotEmpty) {
        requestBody['referral_code'] = referralCode;
        debugPrint('Including referral code in Apple login: $referralCode');
      }

      // Make the API request to your backend
      final response = await _apiServices.postApi(
        requestBody,
        AppUrl.appleLoginUrl,'',
      );

      // Handle the response
      if (response != null) {
        await _storeAuthTokens(response);
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('Apple sign in error: $e');
      Get.snackbar(
        'Error',
        'Apple sign in failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  /// Helper method to retrieve stored referral code from SharedPreferences
  String _getReferralCode() {
    try {
      final referralCode = PrefUtils.getString(AppConstants.referralCode, '');
      if (referralCode.isNotEmpty) {
        debugPrint('Found stored referral code: $referralCode');
        return referralCode;
      }
      return '';
    } catch (e) {
      debugPrint('Error retrieving referral code: $e');
      return '';
    }
  }
}
