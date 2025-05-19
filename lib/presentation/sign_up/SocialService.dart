import 'dart:ui';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:linkedin_login/linkedin_login.dart';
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
      print('Google sign in started');
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return false;

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      print(googleUser.email);
      print(googleUser);

      if (accessToken == null) {
        Get.snackbar('Error', 'Failed to get Google access token');
        return false;
      }

      // Save Google user info to be used in UI
      await PrefUtils.setString(AppConstants.email, googleUser.email);
      await PrefUtils.setString("nname", googleUser.displayName ?? '');
      await PrefUtils.setString("login_type", "google");

      final response = await _apiServices.postApi(
        {
          'access_token': accessToken,
          // 'platform': Platform.isAndroid ? 'android' : 'ios',
        },
        AppUrl.googleLoginUrl,
        '',
      );

      if (response != null) {
        await _storeAuthTokens(response);
        return true;
      }

      Get.snackbar('Error', 'Login failed');
      print('Login failed');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Google sign in failed: ${e.toString()}',
          colorText: Color(0xFF000000), backgroundColor: Color(0xFFFFFFFF));
      print(e);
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

        // Make API call to backend
        final response = await _apiServices.postApi(
          {'access_token': accessToken},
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
      Get.snackbar('Error', 'Facebook sign in failed: ${e.toString()}');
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
              final accessToken = linkedInUser.user.token.accessToken;

              // Make API call to backend
              final response = await _apiServices.postApi(
                {'access_token': accessToken},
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
}

//--------------------------------------------------------------------

// import 'package:get/get.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
// import 'package:linkedin_login/linkedin_login.dart';
// import 'package:nyota_user/data/models/AuthResponse.dart';
// import '../../core/app_constant.dart';
// import '../../core/utils/pref_utils.dart';
// import '../../data/apiClient/app_url.dart';
// import '../../data/apiClient/base_api.dart';
//
//
// class SocialLoginService {
//   final NetworkApiServices _apiServices = NetworkApiServices();
//   static final _googleSignIn = GoogleSignIn();
//
//   /// Handles Google Sign In Process
//   Future<bool> handleGoogleSignIn() async {
//     try {
//       // Sign out from any previous sessions
//       await _googleSignIn.signOut();
//
//       // Initialize Google Sign In
//       final googleUser = await _googleSignIn.signIn();
//       if (googleUser == null) return false;
//
//       // Get Google Authentication
//       final googleAuth = await googleUser.authentication;
//       final accessToken = googleAuth.accessToken;
//
//       if (accessToken == null) {
//         _showError('Failed to get Google access token');
//         return false;
//       }
//
//       // Send token to backend
//       final response = await _apiServices.postApi(
//         {
//           'access_token': accessToken,
//           'email': googleUser.email,
//           'name': googleUser.displayName,
//         },
//         AppUrl.googleLoginUrl,
//         '',
//       );
//
//       if (response != null) {
//         await _storeAuthTokens(response);
//         return true;
//       }
//
//       return false;
//     } catch (e) {
//       _showError('Google sign in failed: ${e.toString()}');
//       return false;
//     }
//   }
//
//   /// Handles Facebook Sign In Process
//   Future<bool> handleFacebookSignIn() async {
//     try {
//       // Log out of any existing session
//       await FacebookAuth.instance.logOut();
//
//       final LoginResult result = await FacebookAuth.instance.login(
//         permissions: ['email', 'public_profile'],
//       );
//
//       if (result.status == LoginStatus.success) {
//         final accessToken = result.accessToken?.token;
//         final userData = await FacebookAuth.instance.getUserData();
//
//         if (accessToken == null) {
//           _showError('Failed to get Facebook access token');
//           return false;
//         }
//
//         // Send token to backend
//         final response = await _apiServices.postApi(
//           {
//             'access_token': accessToken,
//             'email': userData['email'],
//             'name': userData['name'],
//           },
//           AppUrl.facebookLoginUrl,
//           '',
//         );
//
//         if (response != null) {
//           await _storeAuthTokens(response);
//           return true;
//         }
//       }
//
//       return false;
//     } catch (e) {
//       _showError('Facebook sign in failed: ${e.toString()}');
//       return false;
//     }
//   }
//
//   /// Handles LinkedIn Sign In Process
//   Future<bool> handleLinkedInSignIn() async {
//     try {
//       final result = await Get.to(() => LinkedInUserWidget(
//         redirectUrl: AppConstants.linkedInRedirectUrl,
//         clientId: AppConstants.linkedInClientId,
//         clientSecret: AppConstants.linkedInClientSecret,
//         onGetUserProfile: (UserSucceededAction linkedInUser) async {
//           final accessToken = linkedInUser.user.token.accessToken;
//
//           // Send token to backend
//           final response = await _apiServices.postApi(
//             {
//               'access_token': accessToken,
//               'email': linkedInUser.user.email?.elements?.first.elementHandle?.emailAddress,
//               'name': '${linkedInUser.user.givenName} ${linkedInUser.user.familyName}',
//             },
//             AppUrl.linkedinLoginUrl,
//             '',
//           );
//
//           if (response != null) {
//             await _storeAuthTokens(response);
//             Get.back(result: true);
//           } else {
//             Get.back(result: false);
//           }
//         },
//         onError: (UserFailedAction e) {
//           _showError('LinkedIn sign in failed');
//           Get.back(result: false);
//         },
//       ));
//
//       return result ?? false;
//     } catch (e) {
//       _showError('LinkedIn sign in failed: ${e.toString()}');
//       return false;
//     }
//   }
//
//   /// Stores authentication tokens in local storage
//   Future<void> _storeAuthTokens(Map<String, dynamic> response) async {
//     final authResponse = AuthResponse.fromJson(response);
//     await PrefUtils.setString(AppConstants.accessToken, authResponse.access);
//     await PrefUtils.setString(AppConstants.refreshToken, authResponse.refresh);
//     await PrefUtils.setString(AppConstants.id, authResponse.user.id.toString());
//     if (authResponse.user.name != null) {
//       await PrefUtils.setString(AppConstants.name, authResponse.user.name!);
//     }
//   }
//
//   /// Shows error message
//   void _showError(String message) {
//     Get.snackbar(
//       'Error',
//       message,
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: Get.theme.errorColor.withOpacity(0.1),
//       colorText: Get.theme.errorColor,
//     );
//   }
// }
