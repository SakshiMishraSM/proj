import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/data/models/AuthResponse.dart';
import 'package:nyota_user/presentation/sign_up/SocialService.dart';
// import 'package:sms_autofill/sms_autofill.dart';
import 'package:otp_autofill/otp_autofill.dart';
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

  // OTP AutoFill
  OTPTextEditController otpTextController =
  OTPTextEditController(codeLength: 6);
  OTPInteractor _otpInteractor = OTPInteractor();
  // Text controllers
  final phoneController = TextEditingController();
  final nameController = TextEditingController();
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

      final response = await _apiService.postApi(
        {'phone': phoneController.text},
        AppUrl.SendOtpUrl,
        '',
      );

      if (response != null) {
        final otpResponse = OtpResponse.fromJson(response);
        if (otpResponse.message == 'OTP sent successfully.') {
          isOtpSent.value = true;
          // Lock the phone field after successful OTP send
          isPhoneEditable.value = false;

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
          showError(otpResponse.message);
        }
      }
    } catch (e) {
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
  Future<void> verifyOtp() async {
    // Get OTP from controller or combined digits
    final otp = otpTextController.text.isEmpty
        ? otpDigits.join()
        : otpTextController.text;

    if (!otpRegex.hasMatch(otp)) {
      showError('Please enter a valid 6-digit OTP');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.postApi(
        {
          'phone': phoneController.text,
          'otp': otp,
        },
        AppUrl.VerifyOtpUrl,
        '',
      );

      if (response != null) {
        await PrefUtils.setString(AppConstants.phone, phoneController.text);
        await _handleSuccessfulVerification(response);
        Get.offAllNamed(AppRoutes.Homescreen);
      }
    } catch (e) {
      handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles social sign-in methods
  Future<void> signInWithSocial(SocialLoginType type) async {
    final socialLoginService = SocialLoginService();
    try {
      isLoading.value = true;
      bool success = false;

      switch (type) {
        case SocialLoginType.google:
          success = await socialLoginService.handleGoogleSignIn();
          print("------$success");
          break;
        case SocialLoginType.facebook:
          success = await socialLoginService.handleFacebookSignIn();
          break;
        case SocialLoginType.linkedin:
          success = await socialLoginService.handleLinkedInSignIn();
          break;
      }

      if (success) {
        Get.offAllNamed(AppRoutes.Homescreen);
      }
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

    // Save auth tokens
    await PrefUtils.setString(AppConstants.accessToken, authResponse.access);
    await PrefUtils.setString(AppConstants.refreshToken, authResponse.refresh);
    await PrefUtils.setString(AppConstants.id, authResponse.user.id.toString());

    // Print for debugging
    print('Saved name to SharedPreferences: ${nameController.text}');
    print('Saved phone to SharedPreferences: ${phoneController.text}');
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

  @override
  void onClose() {
    phoneController.dispose();
    otpTextController.stopListen();
    // _smsAutoFill.unregisterListener();
    _resendTimer?.cancel(); // Cancel the timer to prevent memory leaks
    super.onClose();
  }
}

class OtpResponse {
  final String message;
  final bool success;

  OtpResponse({required this.message, required this.success});

  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    return OtpResponse(
      message: json['message'] ?? '',
      success: json['success'] ?? false,
    );
  }
}

enum SocialLoginType { google, facebook, linkedin }