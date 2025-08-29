import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nyota_user/common_widgets/common_button.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/presentation/edit_profile/textfieldWidget.dart';

class EditProfileScreen extends GetView<EditProfileController> {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeHelper().primaryColor,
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
                    'Profile',
                    style: ThemeHelper().appBarTitleStyle,
                  ),
                  actions: [
                    // Edit/Save button
                    Obx(() => controller.isEditing.value
                        ? IconButton(
                      icon: const Icon(Icons.save, color: Colors.white),
                      tooltip: 'Save Changes',
                      onPressed: controller.updateProfile,
                    )
                        : IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      tooltip: 'Edit Profile',
                      onPressed: controller.toggleEditingMode,
                    )),
                    // Location button removed from here
                  ],
                ),
              ),
            ),
          ),

          // Main content with rounded corners
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Obx(() {
                // Show loading indicator during initial API call
                if (controller.isInitialLoading.value) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading profile...'),
                      ],
                    ),
                  );
                }

                // Show loading indicator while API call is in progress
                if (controller.isAPICallInProgress.value) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Updating profile...'),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.all(16.h),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Profile image
                        _buildProfileImage(),
                        SizedBox(height: 24.v),

                        // Show any API error message
                        if (controller.apiErrorMessage.value.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red[200]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline,
                                    color: Colors.red[700]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    controller.apiErrorMessage.value,
                                    style: TextStyle(color: Colors.red[700]),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Form fields - Name split into first and last name
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                context: context,
                                labelText: 'First Name',
                                controller:
                                controller.firstNameController.value,
                                readOnly: !controller.isEditing.value,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'First name is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(width: 12.h),
                            Expanded(
                              child: _buildTextField(
                                context: context,
                                labelText: 'Last Name',
                                controller: controller.lastNameController,
                                readOnly: !controller.isEditing.value,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Last name is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),

                        _buildTextField(
                          context: context,
                          labelText: 'Phone number',
                          controller: controller.phoneController.value,
                          keyboardType: TextInputType.phone,
                          readOnly: !controller.isEditing.value ||
                              !controller.isPhoneNumberEditable.value,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9+]')),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Phone number is required';
                            }
                            if (!RegExp(r'^\+?[0-9]{10,12}$').hasMatch(value)) {
                              return 'Enter a valid phone number';
                            }
                            return null;
                          },
                        ),

                        // _buildTextField(
                        //   context: context,
                        //   labelText: 'Email',
                        //   controller: controller.emailController,
                        //   keyboardType: TextInputType.emailAddress,
                        //   readOnly: !controller.isEditing.value ||
                        //       !controller.isEmailEditable.value,
                        //   validator: (value) {
                        //     if (value != null && value.isNotEmpty) {
                        //       if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        //           .hasMatch(value)) {
                        //         return 'Enter a valid email address';
                        //       }
                        //     }
                        //     return null;
                        //   },
                        // ),

// Birthday date field with clear button
                        _buildDateFieldWithClearOption(
                          context: context,
                          labelText: 'Birthday',
                          controller: controller.birthdayController,
                          readOnly: !controller.isEditing.value,
                          onClear: controller.clearBirthdayDate,
                          validator: (value) {
                            if (value != null && value.isNotEmpty) {
                              try {
                                DateFormat('yyyy-MM-dd').parse(value);
                                return null;
                              } catch (e) {
                                return 'Enter a valid date (yyyy-MM-dd)';
                              }
                            }
                            return null; // Birthday is optional
                          },
                        ),

// Anniversary date field with clear button
                        _buildDateFieldWithClearOption(
                          context: context,
                          labelText: 'Anniversary',
                          controller: controller.anniversaryController,
                          readOnly: !controller.isEditing.value,
                          onClear: controller.clearAnniversaryDate,
                          validator: (value) {
                            if (value != null && value.isNotEmpty) {
                              try {
                                DateFormat('yyyy-MM-dd').parse(value);
                                return null;
                              } catch (e) {
                                return 'Enter a valid date (yyyy-MM-dd)';
                              }
                            }
                            return null; // Anniversary is optional
                          },
                        ),

                        // Gender dropdown field
                        _buildGenderDropdown(context),

                        // Address fields section with header and location button
                        _buildAddressSectionWithLocationButton(),

                        _buildTextField(
                          context: context,
                          labelText: 'Address',
                          controller: controller.addressController.value,
                          readOnly: !controller.isEditing.value,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Address is required';
                            }
                            return null;
                          },
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                context: context,
                                labelText: 'City',
                                controller: controller.cityController.value,
                                readOnly: !controller.isEditing.value,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'City is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(width: 12.h),
                            Expanded(
                              child: _buildTextField(
                                context: context,
                                labelText: 'State',
                                controller: controller.stateController.value,
                                readOnly: !controller.isEditing.value,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'State is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),

                        _buildTextField(
                          context: context,
                          labelText: 'Zip Code',
                          controller: controller.zipCodeController.value,
                          keyboardType: TextInputType.number,
                          readOnly: !controller.isEditing.value,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Zip code is required';
                            }
                            if (value.length < 5) {
                              return 'Enter a valid zip code';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 32.v),

                        // Update button (only shown in edit mode)
                        if (controller.isEditing.value)
                          CommonButton(
                            text: 'Update Profile',
                            onPressed: controller.hasChanges.value &&
                                !controller.isSavingToServer.value
                                ? controller.updateProfile
                                : null,
                            isLoading: controller.isSavingToServer.value,
                            height: 55,
                          ),

                        SizedBox(height: 24.v),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // New method to build the Address section header with the location button
  Widget _buildAddressSectionWithLocationButton() {
    return Container(
      margin: EdgeInsets.only(top: 16.v, bottom: 8.v),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Address Information',
                  style: TextStyle(
                    fontSize: ThemeHelper().bodyTextSize,
                    fontWeight: FontWeight.bold,
                    color: ThemeHelper().primaryColor,
                  ),
                ),
                const Divider(),
              ],
            ),
          ),
          // Location button (only shown in edit mode)
          Obx(() => controller.isEditing.value
              ? Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ElevatedButton.icon(
              icon: controller.isLocationLoading.value
                  ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Icon(Icons.location_on, size: 16),
              label: Text('Use Current Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeHelper().primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: TextStyle(fontSize: 12),
              ),
              onPressed: controller.isLocationLoading.value
                  ? null
                  : () => controller.fetchLocation(),
            ),
          )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      margin: EdgeInsets.only(top: 16.v, bottom: 8.v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: ThemeHelper().bodyTextSize,
              fontWeight: FontWeight.bold,
              color: ThemeHelper().primaryColor,
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    return Obx(() {
      return Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: 120.adaptSize,
            height: 120.adaptSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[200],
              border: Border.all(
                color: Colors.white,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.3),
                  spreadRadius: 2,
                  blurRadius: 5,
                ),
              ],
            ),
            child: _buildProfileImageContent(),
          ),
          // Only show edit button in edit mode
          if (controller.isEditing.value)
            GestureDetector(
              onTap: controller.showImageSourceDialog,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ThemeHelper().primaryColor,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildProfileImageContent() {
    // First check for local file
    if (controller.profileImage.value != null &&
        controller.profileImage.value!.existsSync()) {
      return ClipOval(
        child: Image.file(
          controller.profileImage.value!,
          width: 120.adaptSize,
          height: 120.adaptSize,
          fit: BoxFit.contain,
        ),
      );
    }

    // Then check for remote URL
    else if (controller.profileImageUrl.value != null &&
        controller.profileImageUrl.value!.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: controller.profileImageUrl.value!,
          width: 120.adaptSize,
          height: 120.adaptSize,
          fit: BoxFit.cover,
          placeholder: (context, url) => Center(
            child: CircularProgressIndicator(
              color: ThemeHelper().primaryColor,
            ),
          ),
          errorWidget: (context, url, error) => Icon(
            Icons.person,
            size: 60,
            color: ThemeHelper().primaryColor,
          ),
        ),
      );
    }

    // Default placeholder
    else {
      return Icon(
        Icons.person,
        size: 60,
        color: ThemeHelper().primaryColor,
      );
    }
  }

  Widget _buildTextField({
    required BuildContext context,
    required String labelText,
    required TextEditingController controller,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    bool readOnly = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labelText,
            style: TextStyle(
              fontSize: ThemeHelper().smallTextSize,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8.v),
          ProfileTextField(
            controller: controller,
            hintText: labelText,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            validator: validator,
            readOnly: readOnly,
            // Visual indicator for read-only state
            fillColor: readOnly ? Colors.grey[100] : Colors.white,
            // Enable tap-to-edit functionality
            onTap: readOnly ? () => this.controller.toggleEditingMode() : null,
          ),
        ],
      ),
    );
  }

  Widget _buildDateField({
    required BuildContext context,
    required String labelText,
    required TextEditingController controller,
    String? Function(String?)? validator,
    bool readOnly = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labelText,
            style: TextStyle(
              fontSize: ThemeHelper().smallTextSize,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8.v),
          GestureDetector(
            onTap: readOnly
                ? () => this.controller.toggleEditingMode()
                : () => _selectDate(context, controller),
            child: AbsorbPointer(
              absorbing: true, // Prevent keyboard from showing
              child: ProfileTextField(
                controller: controller,
                hintText: 'YYYY-MM-DD',
                validator: validator,
                readOnly: true, // Always readonly for date fields
                // Visual indicator for read-only state
                fillColor: readOnly ? Colors.grey[100] : Colors.white,
                // Add calendar icon to indicate this is a date field
                suffixIcon: Icon(
                  Icons.calendar_today,
                  color: readOnly ? Colors.grey : ThemeHelper().primaryColor,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    // Only proceed if in edit mode
    if (!this.controller.isEditing.value) {
      return;
    }

    DateTime initialDate;
    if (controller.text.isNotEmpty) {
      try {
        initialDate = DateFormat('yyyy-MM-dd').parse(controller.text);
      } catch (e) {
        initialDate = DateTime.now();
      }
    } else {
      initialDate = DateTime.now();
    }

    // Ensure initialDate is not after current date
    if (initialDate.isAfter(DateTime.now())) {
      initialDate = DateTime.now();
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: ThemeHelper().primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: ThemeHelper().primaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
      // Trigger form validation
      controller.notifyListeners();
      // Trigger changes detection
      this.controller.checkChanges();
    }
  }




  // New widget for date fields with a clear button
  Widget _buildDateFieldWithClearOption({
    required BuildContext context,
    required String labelText,
    required TextEditingController controller,
    VoidCallback? onClear,
    String? Function(String?)? validator,
    bool readOnly = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labelText,
            style: TextStyle(
              fontSize: ThemeHelper().smallTextSize,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8.v),
          Stack(
            alignment: Alignment.centerRight,
            children: [
              GestureDetector(
                onTap: readOnly
                    ? () => this.controller.toggleEditingMode()
                    : () => _selectDate(context, controller),
                child: AbsorbPointer(
                  absorbing: true, // Prevent keyboard from showing
                  child: ProfileTextField(
                    controller: controller,
                    hintText: 'YYYY-MM-DD',
                    validator: validator,
                    readOnly: true, // Always readonly for date fields
                    // Visual indicator for read-only state
                    fillColor: readOnly ? Colors.grey[100] : Colors.white,
                    // Add calendar icon to indicate this is a date field
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: readOnly ? Colors.grey : ThemeHelper().primaryColor,
                          size: 20,
                        ),
                        SizedBox(width: 45), // Space for the clear button
                      ],
                    ),
                  ),
                ),
              ),
              // Clear button - only show when in edit mode and there's text
              if (this.controller.isEditing.value && controller.text.isNotEmpty && onClear != null)
                Positioned(
                  right: 8,
                  child: InkWell(
                    onTap: onClear,
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Gender dropdown field
  Widget _buildGenderDropdown(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gender',
            style: TextStyle(
              fontSize: ThemeHelper().smallTextSize,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8.v),
          Obx(() {
            // Get current value and ensure it matches available options
            final genderText = controller.genderController.text.trim();
            final currentValue = genderText.isEmpty ? null : genderText;
            
            // Debug logging to help troubleshoot
            debugPrint('🔍 Gender dropdown debug - Text: "$genderText", Value: $currentValue, IsEditing: ${controller.isEditing.value}');
            
            // Define available options
            final genderOptions = [
              const DropdownMenuItem<String>(
                value: 'Male',
                child: Text('Male'),
              ),
              const DropdownMenuItem<String>(
                value: 'Female', 
                child: Text('Female'),
              ),
              const DropdownMenuItem<String>(
                value: 'Other',
                child: Text('Other'),
              ),
              const DropdownMenuItem<String>(
                value: 'Prefer not to say',
                child: Text('Prefer not to say'),
              ),
            ];
            
            return DropdownButtonFormField<String>(
              value: currentValue,
              decoration: InputDecoration(
                hintText: 'Select Gender',
                filled: true,
                fillColor: !controller.isEditing.value ? Colors.grey[100] : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: ThemeHelper().primaryColor, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              // Always provide items so dropdown can display current value
              items: genderOptions,
              onChanged: controller.isEditing.value 
                  ? (String? newValue) {
                      if (newValue != null) {
                        controller.genderController.text = newValue;
                        controller.checkChanges();
                        debugPrint('🔄 Gender changed to: $newValue');
                      }
                    }
                  : null,
              onTap: !controller.isEditing.value 
                  ? () => controller.toggleEditingMode()
                  : null,
              // Make dropdown non-interactive in view mode by disabling it
              disabledHint: currentValue != null 
                  ? Text(
                      currentValue,
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                      ),
                    )
                  : Text(
                      'Not specified',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
              validator: (value) {
                // Gender is optional, so no validation needed
                return null;
              },
            );
          }),
        ],
      ),
    );
  }
}