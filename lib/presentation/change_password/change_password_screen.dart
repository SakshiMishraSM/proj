import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import '../../common_widgets/common_button.dart';
import 'change_password_controller.dart';

class ChangePasswordScreen extends GetView<ChangePasswordController> {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeColor = ThemeHelper().primaryColor;

    return Scaffold(
      backgroundColor: themeColor,
      body: Column(
        children: [
          // Gradient app bar
          Container(
            decoration: ThemeHelper().appBarGradient,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                  title: Text(
                    'Change Password',
                    style: ThemeHelper().appBarTitleStyle,
                  ),
                ),
              ),
            ),
          ),

          // Main content
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24.h),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // Current password field
                      _buildPasswordField(
                        title: 'Current Password',
                        controller: controller.currentPasswordController,
                        obscureText: controller.isCurrentPasswordHidden,
                        toggleObscureText: controller.toggleCurrentPasswordVisibility,
                        validator: controller.validateCurrentPassword,
                      ),
                      const SizedBox(height: 24),

                      // New password field
                      _buildPasswordField(
                        title: 'New Password',
                        controller: controller.newPasswordController,
                        obscureText: controller.isNewPasswordHidden,
                        toggleObscureText: controller.toggleNewPasswordVisibility,
                        validator: controller.validateNewPassword,
                      ),
                      const SizedBox(height: 24),

                      // Confirm password field
                      _buildPasswordField(
                        title: 'Confirm Password',
                        controller: controller.confirmPasswordController,
                        obscureText: controller.isConfirmPasswordHidden,
                        toggleObscureText: controller.toggleConfirmPasswordVisibility,
                        validator: controller.validateConfirmPassword,
                      ),
                      const SizedBox(height: 40),

                      // Password requirements
                      Text(
                        'Password Requirements',
                        style: ThemeHelper().sectionTitleStyle,
                      ),
                      const SizedBox(height: 12),

                      _buildRequirementItem('At least 8 characters'),
                      _buildRequirementItem('At least one capital letter'),
                      _buildRequirementItem('At least one number'),
                      _buildRequirementItem('At least one special character'),

                      const SizedBox(height: 40),

                      // Submit button
                      Obx(() => CommonButton(
                        text: 'Update Password',
                        onPressed: controller.isFormValid.value && !controller.isLoading.value
                            ? controller.updatePassword
                            : null,
                        isLoading: controller.isLoading.value,
                        height: 55,
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String title,
    required TextEditingController controller,
    required RxBool obscureText,
    required Function() toggleObscureText,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: ThemeHelper().sectionTitleStyle,
        ),
        const SizedBox(height: 8),
        Obx(() => TextFormField(
          controller: controller,
          obscureText: obscureText.value,
          obscuringCharacter: '•',
          validator: validator,
          onChanged: (_) => this.controller.validateForm(),
          style: ThemeHelper().bodyTextStyle,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: BorderSide(color: Colors.grey[400]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: BorderSide(color: Colors.grey[400]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: BorderSide(color: ThemeHelper().primaryColor),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: const BorderSide(color: Colors.red),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                obscureText.value ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey,
              ),
              onPressed: toggleObscureText,
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildRequirementItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: ThemeHelper().primaryColor,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: ThemeHelper().smallTextStyle,
          ),
        ],
      ),
    );
  }
}