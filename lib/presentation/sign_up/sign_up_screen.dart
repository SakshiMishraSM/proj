import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nyota_user/common_widgets/common_button.dart';
import 'package:nyota_user/common_widgets/common_text_field.dart';
import 'package:nyota_user/core/image_constant.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/presentation/privacy_policy/privacy_policy.dart';
import 'package:nyota_user/presentation/privacy_policy/terms_conditions.dart';
import 'package:nyota_user/presentation/sign_up/sign_up_controller.dart';
import '../../core/theme/theme_helper.dart';
import '../../routes/app_routes.dart';
import 'SocialButtons.dart';
import 'appleSignIn.dart';

class SignUpScreen extends GetView<SignUpController> {
  SignUpScreen({super.key});

  final themeHelper = ThemeHelper();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themeHelper.primaryColor,
      body: Stack(
        children: [
          _buildBackgroundImage(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                _buildMainContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundImage() {
    return Positioned(
      top: 0,
      left: -10.h,
      right: -10.h,
      child: SvgPicture.asset(
        ImageConstant.stackbg,
        width: Get.width + 40.h,
        height: Get.height / 2,
        fit: BoxFit.fill,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset(
                ImageConstant.applogo,
                height: 80,
                width: 90,
              ),
              TextButton(
                onPressed: () => Get.offNamed(AppRoutes.homescreen),
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Quicksand',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(left: 4.0),
            child: const Text(
              'Go ahead and set up your\naccount',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 4.0),
            child: const Text(
              'Sign in to enjoy the best managing experience',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Expanded(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameField("Name"),
              SizedBox(height: 5),
              _buildPhoneField("Phone Number"),
              SizedBox(height: 5),
              // _buildReferralCodeField(), // Add this line
              _buildOtpField(),
              _buildEditPhoneOrResendOtp(),
              _buildTermsAndConditions(),
              _buildActionButton(),
              _buildSocialSignIn(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            // Phone selection button - only show when phone is editable
            // Obx(() => controller.isPhoneEditable.value
            //     ? TextButton.icon(
            //         onPressed: () => controller.requestPhoneNumberHint(),
            //         icon: Icon(
            //           Icons.phone_android,
            //           size: 16,
            //           color: Color(0xFF8C74EB),
            //         ),
            //         label: Text(
            //           'Select',
            //           style: TextStyle(
            //             color: Color(0xFF8C74EB),
            //             fontSize: 12,
            //             fontWeight: FontWeight.w600,
            //           ),
            //         ),
            //         style: TextButton.styleFrom(
            //           padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            //           minimumSize: Size.zero,
            //           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            //         ),
            //       )
            //     : SizedBox.shrink()),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() => CommonTextField(
          controller: controller.phoneController,
          enabled: controller.isPhoneEditable.value,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 10,
          onChanged: (_) => controller.isPhoneValid.value = controller
              .phoneRegex
              .hasMatch(controller.phoneController.text),
        )),
      ],
    );
  }

  Widget _buildEditPhoneOrResendOtp() {
    return Obx(() {
      // Only show this section if OTP has been sent and phone is not editable
      if (controller.isOtpSent.value && !controller.isPhoneEditable.value) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Edit phone number button
              TextButton(
                onPressed: () => controller.enablePhoneEditing(),
                child: const Text(
                  'Edit Number',
                  style: TextStyle(
                    color: Color(0xFF8C74EB),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              // Resend OTP Button with Countdown
              controller.canResendOtp.value
                  ? TextButton(
                onPressed: () => controller.sendOtp(),
                child: const Text(
                  'Resend OTP',
                  style: TextStyle(
                    color: Color(0xFF8C74EB),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
                  : Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Resend OTP in ${controller.remainingTime.value} seconds',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return SizedBox.shrink(); // Return empty widget if OTP not sent yet
    });
  }

  Widget _buildNameField(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        CommonTextField(
          controller: controller.nameController,
          keyboardType: TextInputType.name,
          inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
          onChanged: (_) => controller.update(), // Force UI update when name changes
        )
      ],
    );
  }

  Widget _buildOtpField() {
    return Obx(() => Visibility(
      visible: controller.isOtpSent.value,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'OTP',
            style: TextStyle(
              fontFamily: 'Quicksand',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          // For single field OTP input
          CommonTextField(
            controller: controller.otpController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            onChanged: (value) {
              controller.isOtpValid.value =
                  controller.otpRegex.hasMatch(value);
            },
          ),
        ],
      ),
    ));
  }

  Widget _buildTermsAndConditions() {
    return Row(
      children: [
        Obx(() => Checkbox(
          value: controller.agreedToTerms.value,
          onChanged: (value) => controller.agreedToTerms.value = value!,
        )),
        Expanded(
          child: _buildTermsText(),
        ),
      ],
    );
  }

  Widget _buildTermsText() {
    return RichText(
      text: TextSpan(
        text: 'By continuing you agree to the\n',
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 12,
          height: 1.5,
        ),
        children: [
          TextSpan(
            text: 'Terms and Conditions',
            style: const TextStyle(
              color: Color(0xFF8C74EB),
              fontWeight: FontWeight.bold,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => Get.to(() => const TermsConditionsScreen()),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: const TextStyle(
              color: Color(0xFF8C74EB),
              fontWeight: FontWeight.bold,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => Get.to(() => const PrivacyPolicyScreen()),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return Obx(() {
      final buttonText = controller.isOtpSent.value ? 'Log in' : 'Register';

      return IgnorePointer(
        ignoring: !_canProceed() || controller.isLoading.value,
        child: AbsorbPointer(
          absorbing: !_canProceed() || controller.isLoading.value,
          child: CommonButton(
            text: buttonText,
            onPressed: _canProceed() ? () => _handleButtonPress() : null,
            isLoading: controller.isLoading.value,
            height: 48.v,
          ),
        ),
      );
    });
  }

  void _handleButtonPress() {
    if (!controller.isOtpSent.value) {
      // First step: Send OTP
      controller.sendOtp();
    } else {
      // Second step: Verify OTP
      controller.verifyOtp();
    }
  }

  bool _canProceed() {
    // For initial state (before OTP is sent)
    if (!controller.isOtpSent.value) {
      return controller.agreedToTerms.value &&
          controller.isPhoneValid.value &&
          controller.nameController.text.isNotEmpty;
    }

    // After OTP is sent
    return controller.agreedToTerms.value &&
        controller.isPhoneValid.value &&
        controller.isOtpSent.value &&
        controller.isOtpValid.value;
  }

// Updated _buildSocialSignIn method for your SignUpScreen
  Widget _buildSocialSignIn() {
    return Column(
      children: [
        const SizedBox(height: 24),
        const Text(
          'Or Register with other way',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),

        // Option 1: Show Apple button prominently if on iOS
        if (GetPlatform.isIOS) ...[
          // Full-width Apple Sign in button
          AppleSignInButton(
            onPressed: () => controller.signInWithSocial(SocialLoginType.apple),
            width: double.infinity,
            height: 50,
          ),
          const SizedBox(height: 16),

          // Row of other social buttons
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   children: [
          //     _buildSocialButton(
          //       ImageConstant.google,
          //           () => controller.signInWithSocial(SocialLoginType.google),
          //     ),
          //     const SizedBox(width: 16),
          //     _buildSocialButton(
          //       ImageConstant.facebook,
          //           () => controller.signInWithSocial(SocialLoginType.facebook),
          //     ),
          //     const SizedBox(width: 16),
          //     _buildSocialButton(
          //       ImageConstant.linkedIn,
          //           () => controller.signInWithSocial(SocialLoginType.linkedin),
          //     ),
          //   ],
          // ),
        ] else ...[
          // Option 2: All social buttons in a row (Android)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialButton(
                ImageConstant.google,
                    () => controller.signInWithSocial(SocialLoginType.google),
              ),
              const SizedBox(width: 16),
              _buildSocialButton(
                ImageConstant.facebook,
                    () => controller.signInWithSocial(SocialLoginType.facebook),
              ),
              const SizedBox(width: 16),
              _buildSocialButton(
                ImageConstant.linkedIn,
                    () => controller.signInWithSocial(SocialLoginType.linkedin),
              ),
            ],
          ),
        ],
      ],
    );
  }

// Alternative approach: All buttons in a row including Apple (compact)
  Widget _buildSocialSignInCompact() {
    return Column(
      children: [
        const SizedBox(height: 24),
        const Text(
          'Or Register with other way',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (GetPlatform.isIOS) ...[
              AppleSignInButtonCompact(
                onPressed: () => controller.signInWithSocial(SocialLoginType.apple),
                size: 50,
              ),
              const SizedBox(width: 16),
            ],
            _buildSocialButton(
              ImageConstant.google,
                  () => controller.signInWithSocial(SocialLoginType.google),
            ),
            const SizedBox(width: 16),
            _buildSocialButton(
              ImageConstant.facebook,
                  () => controller.signInWithSocial(SocialLoginType.facebook),
            ),
            const SizedBox(width: 16),
            _buildSocialButton(
              ImageConstant.linkedIn,
                  () => controller.signInWithSocial(SocialLoginType.linkedin),
            ),
          ],
        ),
      ],
    );
  }


  Widget _buildReferralCodeField() {
    return Obx(() {
      return Visibility(
        visible: controller.showReferralCodeField.value,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Referral Code (Optional)',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            CommonTextField(
              controller: controller.referralCodeController,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.singleLineFormatter
              ],
              hintText: 'Enter referral code if you have one',
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    });
  }

  Widget _buildSocialButton(String iconPath, VoidCallback onTap) {
    return SocialButton(
      iconPath: iconPath,
      onTap: onTap,
      size: 24,
    );
  }
}