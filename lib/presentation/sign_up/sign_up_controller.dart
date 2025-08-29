import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/services/user_data_service.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_controller.dart';
import 'package:nyota_user/data/models/AuthResponse.dart';
import 'package:nyota_user/presentation/sign_up/SocialService.dart';
// import 'package:sms_autofill/sms_autofill.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:smart_auth/smart_auth.dart';
import '../../core/app_constant.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/pref_utils.dart';
import '../../data/apiClient/app_url.dart';
import '../../data/apiClient/base_api.dart';
import '../../routes/app_routes.dart';

/// Controller responsible for managing sign up screen state and business logic
class SignUpController extends GetxController {
  // Service instances
  // final _smsAutoFill = SmsAutoFill();
  final _apiService = NetworkApiServices();
  final _smartAuth = SmartAuth();

  // OTP AutoFill
  OTPTextEditController otpTextController =
      OTPTextEditController(codeLength: 6);
  OTPInteractor _otpInteractor = OTPInteractor();
  // Text controllers
  final phoneController = TextEditingController();
  final nameController = TextEditingController();
  final referralCodeController = TextEditingController();

  TextEditingController get otpController => otpTextController;

  // OTP Resend Functionality
  final canResendOtp = true.obs;
  final remainingTime = 60.obs; // 60 seconds countdown
  Timer? _resendTimer;

  // Observable states
  final isLoading = false.obs;
  final isOtpSent = false.obs;
  final isPhoneValid = false.obs;
  final isOtpValid = false.obs;
  final agreedToTerms = true.obs;
  final errorMessage = ''.obs;

  final showReferralCodeField = false.obs;

  // Phone editability state
  final isPhoneEditable = true.obs;

  // OTP digits for individual field handling
  final otpDigits = List.filled(6, '').obs;
  List<TextEditingController>? otpFieldControllers;

  // Validation regexes
  final phoneRegex = RegExp(r'^\d{10}$');
  final otpRegex = RegExp(r'^\d{6}$');

  @override
  void onInit() {
    super.onInit();
    setupPhoneListener();
    // getPhoneHint();
    initOtpAutoFill();
  }

  /// Initialize OTP AutoFill functionality
  Future<void> initOtpAutoFill() async {
    try {
      _otpInteractor = OTPInteractor();
      await _otpInteractor
          .getAppSignature()
          .then((value) => debugPrint('App Signature: $value'));

      otpTextController = OTPTextEditController(
        codeLength: 6,
        onCodeReceive: (code) {
          debugPrint('Received OTP code: $code');
          if (code.length == 6) {
            // Update the OTP field
            otpTextController.text = code;
            // Validate OTP
            isOtpValid.value = otpRegex.hasMatch(code);

            // Update individual digits if using separate fields
            if (otpFieldControllers != null) {
              for (int i = 0; i < 6 && i < code.length; i++) {
                otpDigits[i] = code[i];
                otpFieldControllers![i].text = code[i];
              }
            }
          }
        },
        otpInteractor: _otpInteractor,
      );
    } catch (e) {
      debugPrint('Error initializing OTP AutoFill: $e');
    }
  }

  /// Set the list of controllers for individual OTP input fields if using separate fields
  void setOtpFieldControllers(List<TextEditingController> controllers) {
    otpFieldControllers = controllers;
  }

  /// Sets up listener for phone number validation
  void setupPhoneListener() {
    phoneController.addListener(() {
      isPhoneValid.value = phoneRegex.hasMatch(phoneController.text);
    });
  }

  /// Starts a countdown timer for OTP resend
  void startResendTimer() {
    canResendOtp.value = false;
    remainingTime.value = 60;

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime.value > 0) {
        remainingTime.value--;
      } else {
        canResendOtp.value = true;
        timer.cancel();
      }
    });
  }

  /// Allows the user to edit their phone number
  void enablePhoneEditing() {
    isPhoneEditable.value = true;
    isOtpSent.value = false;
    isOtpValid.value = false;
    otpTextController.text = '';

    // Reset OTP digits if using individual fields
    for (int i = 0; i < otpDigits.length; i++) {
      otpDigits[i] = '';
      if (otpFieldControllers != null && i < otpFieldControllers!.length) {
        otpFieldControllers![i].text = '';
      }
    }

    // Cancel any active resend timer
    _resendTimer?.cancel();
  }

  /// Requests phone number hint from device using Smart Auth
  Future<void> requestPhoneNumberHint() async {
    try {
      // Request phone number hint using SmartAuth
      final credential = await _smartAuth.requestHint(
        isPhoneNumberIdentifierSupported: true,
        isEmailAddressIdentifierSupported: false,
        showCancelButton: true,
      );
      
      if (credential != null && credential.id.isNotEmpty) {
        // Phone number was selected, populate the field
        final phoneNumber = credential.id;
        // Remove any formatting and keep only digits
        final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
        
        // Update the controller with the selected phone number
        phoneController.text = cleanPhone.length > 10 ? cleanPhone.substring(cleanPhone.length - 10) : cleanPhone;
        
        // Validate the phone number
        isPhoneValid.value = phoneRegex.hasMatch(phoneController.text);
        
        // Track phone hint usage
        debugPrint('Phone hint selected successfully: $phoneNumber');
        
        Get.snackbar(
          'Phone Selected',
          'Phone number auto-filled successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[900],
          duration: const Duration(seconds: 2),
        );
        
      } else {
        // User cancelled or no phone numbers available
        debugPrint('Phone hint cancelled or no phone numbers available');
        
        Get.snackbar(
          'Phone Selection',
          'Please enter your phone number manually',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.orange[100],
          colorText: Colors.orange[900],
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      // Handle error
      debugPrint('Error requesting phone number hint: $e');
      
      await AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeUnknown,
        'Phone hint request error: $e',
        context: 'requestPhoneNumberHint',
      );
      
      Get.snackbar(
        'Phone Selection Unavailable',
        'Please enter your phone number manually',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange[100],
        colorText: Colors.orange[900],
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Sends OTP to provided phone number
  Future<void> sendOtp() async {
    if (!isPhoneValid.value) {
      showError('Please enter a valid 10-digit phone number');
      return;
    }

    if (nameController.text.isEmpty) {
      showError('Please enter your name');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      // Track sign up attempt
      await AnalyticsService.to.trackSignUpAttempt(AnalyticsConstants.methodPhone);

      final response = await _apiService.postApi(
        {'phone': phoneController.text},
        AppUrl.SendOtpUrl,
        '',
      );

      if (response != null) {
        final otpResponse = OtpResponse.fromJson(response);
        if (otpResponse.message == 'OTP sent successfully.') {
          // Track successful OTP request
          await AnalyticsService.to.trackOtpRequested(phoneController.text);
          
          isOtpSent.value = true;
          // Lock the phone field after successful OTP send
          isPhoneEditable.value = false;
          showReferralCodeField.value = otpResponse.new_user;

          // Start OTP AutoFill listening
          otpTextController.startListenUserConsent(
            (code) {
              final exp = RegExp(r'(\d{6})');
              return exp.stringMatch(code ?? '') ?? '';
            },
          );

          // Start the resend timer
          startResendTimer();

          Get.snackbar(
            'Success',
            'OTP sent successfully',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green[100],
            colorText: Colors.green[900],
          );
        } else {
          // Track OTP request failure
          await AnalyticsService.to.trackError(
            AnalyticsConstants.errorTypeApi,
            'OTP request failed: ${otpResponse.message}',
            context: 'sendOtp',
          );
          showError(otpResponse.message);
        }
      }
    } catch (e) {
      // Track OTP request error
      await AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeNetwork,
        'OTP request error: $e',
        context: 'sendOtp',
      );
      handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Updates individual OTP digit
  void updateOtpDigit(int index, String value) {
    if (index >= 0 && index < 6) {
      otpDigits[index] = value;

      // Update the main OTP controller with combined value
      final combinedOtp = otpDigits.join();
      otpTextController.text = combinedOtp;

      // Validate the combined OTP
      isOtpValid.value = otpRegex.hasMatch(combinedOtp);
    }
  }

  /// Verifies the entered OTP
// Modify the verifyOtp method to include referral code
  Future<void> verifyOtp() async {
    final referralC = PrefUtils.getString(AppConstants.referralCode);
    // Get OTP from controller or combined digits
    final otp = otpTextController.text.isEmpty
        ? otpDigits.join()
        : otpTextController.text;

    if (!otpRegex.hasMatch(otp)) {
      showError('Please enter a valid 6-digit OTP');
      await AnalyticsService.to.trackOtpVerification(false, errorReason: 'invalid_otp_format');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Create the request body
      final requestBody = {
        'phone': phoneController.text,
        'otp': otp,
      };

      // Add referral code to request only if it's not empty
      if (referralC.isNotEmpty && referralC != '') {
        requestBody['referral_code'] = referralC;
      }

      final response = await _apiService.postApi(
        requestBody,
        AppUrl.VerifyOtpUrl,
        '',
      );
      debugPrint(requestBody.toString());

      if (response != null) {
        // Track successful OTP verification
        await AnalyticsService.to.trackOtpVerification(true);
        
        await PrefUtils.setString(AppConstants.phone, phoneController.text);
        final authResponse = AuthResponse.fromJson(response);
        await _handleSuccessfulVerification(response);
        
        // Track successful login
        await AnalyticsService.to.trackLogin(
          AnalyticsConstants.methodPhone,
          showReferralCodeField.value, // This indicates if user is new
        );
        
        Get.offAllNamed(AppRoutes.homescreen);
      }
    } catch (e) {
      // Track OTP verification failure
      await AnalyticsService.to.trackOtpVerification(false, errorReason: 'verification_failed');
      await AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeAuth,
        'OTP verification error: $e',
        context: 'verifyOtp',
      );
      handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles social sign-in methods
  Future<void> signInWithSocial(SocialLoginType type) async {
    final socialLoginService = SocialLoginService();
    String method = '';
    
    // Map social login type to analytics method
    switch (type) {
      case SocialLoginType.google:
        method = AnalyticsConstants.methodGoogle;
        break;
      case SocialLoginType.facebook:
        method = AnalyticsConstants.methodFacebook;
        break;
      case SocialLoginType.linkedin:
        method = AnalyticsConstants.methodLinkedin;
        break;
      case SocialLoginType.apple:
        method = AnalyticsConstants.methodApple;
        break;
    }
    
    try {
      isLoading.value = true;
      
      // Track social sign-in attempt
      await AnalyticsService.to.trackSignUpAttempt(method);
      
      bool success = false;

      switch (type) {
        case SocialLoginType.google:
          success = await socialLoginService.handleGoogleSignIn();
          break;
        case SocialLoginType.facebook:
          success = await socialLoginService.handleFacebookSignIn();
          break;
        case SocialLoginType.linkedin:
          success = await socialLoginService.handleLinkedInSignIn();
          break;
        case SocialLoginType.apple:
          success = await socialLoginService.handleAppleSignIn();
          break;
      }

      if (success) {
        // Track successful social login
        await AnalyticsService.to.trackLogin(method, false); // Assuming social users are not new for simplicity
        
        // Refresh user data service and profile settings controller after social login
        await UserDataService.to.refreshUserData();
        if (Get.isRegistered<ProfileSettingsController>()) {
          await Get.find<ProfileSettingsController>().refreshUserProfile();
        }
        Get.offAllNamed(AppRoutes.homescreen);
      } else {
        // Track social login failure
        await AnalyticsService.to.trackError(
          AnalyticsConstants.errorTypeAuth,
          'Social login failed for method: $method',
          context: 'signInWithSocial',
        );
      }
    } catch (e) {
      // Track social login error
      await AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeAuth,
        'Social login error for $method: $e',
        context: 'signInWithSocial',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles successful OTP verification
  Future<void> _handleSuccessfulVerification(
      Map<String, dynamic> response) async {
    final authResponse = AuthResponse.fromJson(response);

    // Save user data to SharedPreferences
    await PrefUtils.setString("nname", nameController.text);
    await PrefUtils.setString(AppConstants.phone, phoneController.text);

    // Save referral code if provided
    if (referralCodeController.text.isNotEmpty) {
      await PrefUtils.setString(
          AppConstants.referralCode, referralCodeController.text);
    }

    // Save auth tokens
    await PrefUtils.setString(AppConstants.accessToken, authResponse.access);
    await PrefUtils.setString(AppConstants.refreshToken, authResponse.refresh);
    await PrefUtils.setString(AppConstants.id, authResponse.user.id.toString());

    // Print for debugging
    debugPrint('Saved name to SharedPreferences: ${nameController.text}');
    debugPrint('Saved phone to SharedPreferences: ${phoneController.text}');
    if (referralCodeController.text.isNotEmpty) {
      debugPrint(
          'Saved referral code to SharedPreferences: ${referralCodeController.text}');
    }
  }

  /// Shows error message to user
  void showError(String message) {
    errorMessage.value = message;
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[900],
      duration: const Duration(seconds: 3),
    );
  }

  /// Handles different types of errors
  void handleError(dynamic error) {
    if (error is InternetException) {
      showError('Please check your internet connection');
    } else if (error is RequestTimeoutException) {
      showError('Request timed out. Please try again');
    } else {
      showError('Something went wrong. Please try again later');

      // If there's an error with the phone number or OTP verification,
      // allow the user to edit their phone number
      enablePhoneEditing();
    }
  }

// Add a dispose method for the referral code controller
  @override
  void onClose() {
    phoneController.dispose();
    referralCodeController.dispose(); // Add this line
    otpTextController.stopListen();
    _resendTimer?.cancel(); // Cancel the timer to prevent memory leaks
    super.onClose();
  }
}

class OtpResponse {
  final String message;
  final bool new_user;

  OtpResponse({required this.message, required this.new_user});

  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    return OtpResponse(
      message: json['message'] ?? '',
      new_user: json['new_user'] ?? false,
    );
  }
}

enum SocialLoginType { google, facebook, linkedin, apple }
