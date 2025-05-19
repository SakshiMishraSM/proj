import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/theme/theme_helper.dart'; // Import ThemeHelper
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_state.dart';

import '../utils/date_input_field.dart';

class AddPersonView extends GetView<AddPersonLogic> {
  const AddPersonView({Key? key}) : super(key: key);

  BorderSide _buildDashBorder(ThemeHelper themeHelper) {
    return BorderSide(
      color: themeHelper.primaryColor,
      width: 1,
      style: BorderStyle.solid,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AddPersonLogic logic = Get.put(AddPersonLogic());
    final AddPersonState state = Get.find<AddPersonLogic>().state;
    final ThemeHelper themeHelper = ThemeHelper();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: themeHelper.primaryColor),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Add Me',
          style: GoogleFonts.quicksand(
            color: themeHelper.primaryColor,
            fontSize: themeHelper.appBarTitleSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture and Gender Selection
              Row(
                children: [
                  // Gender Selection Radio Buttons
                  Expanded(
                    child: Row(
                      children: [
                        Obx(() => Theme(
                              data: ThemeData(
                                unselectedWidgetColor: themeHelper.primaryColor,
                              ),
                              child: Radio<bool>(
                                value: true,
                                groupValue: controller.state.isMale.value,
                                onChanged: controller.state.prefix.value ==
                                            'Late' ||
                                        controller.state.canChangeGender.value
                                    ? (value) =>
                                        controller.updateGender(value ?? true)
                                    : null,
                                activeColor: themeHelper.primaryColor,
                              ),
                            )),
                        Text(
                          'Male',
                          style: GoogleFonts.quicksand(
                            color: themeHelper.primaryColor,
                            fontSize: themeHelper.bodyTextSize,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Obx(() => Theme(
                              data: ThemeData(
                                unselectedWidgetColor: themeHelper.primaryColor,
                              ),
                              child: Radio<bool>(
                                value: false,
                                groupValue: controller.state.isMale.value,
                                onChanged: controller.state.prefix.value ==
                                            'Late' ||
                                        controller.state.canChangeGender.value
                                    ? (value) =>
                                        controller.updateGender(value ?? false)
                                    : null,
                                activeColor: themeHelper.primaryColor,
                              ),
                            )),
                        Text(
                          'Female',
                          style: GoogleFonts.quicksand(
                            color: themeHelper.primaryColor,
                            fontSize: themeHelper.bodyTextSize,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Enhanced Profile Picture Selection with shadow and border
                  GestureDetector(
                    onTap: controller.showImageSourceDialog,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        // Profile image container with shadow
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.3),
                                spreadRadius: 2,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: Obx(() => Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  color: const Color(0xFFFFE5D3),
                                ),
                                child: ClipOval(
                                  child: controller.state.hasProfileImage.value
                                      ? Image.file(
                                          File(controller
                                              .state.profileImagePath.value),
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          controller.state.isMale.value
                                              ? 'assets/icons/male.png'
                                              : 'assets/icons/female.png',
                                          fit: BoxFit.contain,
                                        ),
                                ),
                              )),
                        ),
                        // Camera icon
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: themeHelper.primaryColor,
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.3),
                                spreadRadius: 1,
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Name Fields
              Text(
                'Name (Nick Name)',
                style: GoogleFonts.quicksand(
                  color: themeHelper.primaryColor,
                  fontSize: themeHelper.sectionTitleSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Prefix Dropdown
                  Container(
                    width: 80, // Increased width to accommodate longer prefixes
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Obx(() {
                      final prefixValue = controller.state.prefix.value;
                      final allPrefixes = controller.allPrefixes;
                      final selectedValue = allPrefixes.contains(prefixValue)
                          ? prefixValue
                          : 'Mr.';

                      return DropdownButton<String>(
                        value: selectedValue,
                        onChanged: (value) {
                          if (value != null) {
                            controller.updatePrefix(value);
                          }
                        },
                        items: allPrefixes
                            .map((prefix) => DropdownMenuItem(
                                  value: prefix,
                                  child: Text(
                                    prefix,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.black87,
                                      fontSize: themeHelper.smallTextSize,
                                    ),
                                  ),
                                ))
                            .toList(),
                        underline: const SizedBox(),
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        icon: Icon(
                          Icons.arrow_drop_down,
                          color: themeHelper.primaryColor,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(width: 8),

                  // Full Name Field
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Full Name',
                        hintStyle: GoogleFonts.quicksand(
                          color: Colors.black87,
                          fontSize: themeHelper.bodyTextSize,
                        ),
                        border: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: themeHelper.primaryColor),
                        ),
                      ),
                      onChanged: controller.updateNickName,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Birth Date
              Text(
                'Birth Date',
                style: GoogleFonts.quicksand(
                  color: themeHelper.primaryColor,
                  fontSize: themeHelper.sectionTitleSize,
                  fontWeight: FontWeight.w600,
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: DateInputField(
                      controller: controller.birthDayController,
                      hint: 'DD',
                      validator: controller.validateDay,
                      maxLength: 2,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DateInputField(
                      controller: controller.birthMonthController,
                      hint: 'MM',
                      validator: controller.validateMonth,
                      maxLength: 2,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DateInputField(
                      controller: controller.birthYearController,
                      hint: 'YYYY',
                      validator: controller.validateYear,
                      maxLength: 4,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Marriage Date
              Obx(() => Text(
                    controller.state.showDeathAnniversary.value
                        ? 'Death Anniversary (Optional)'
                        : 'Date of Marriage (Optional)',
                    style: GoogleFonts.quicksand(
                      color: themeHelper.primaryColor,
                      fontSize: themeHelper.sectionTitleSize,
                      fontWeight: FontWeight.w600,
                    ),
                  )),

              const SizedBox(height: 10),

              // Marriage Date
              Row(
                children: [
                  Expanded(
                    child: DateInputField(
                      controller: controller.marriageDayController,
                      hint: 'DD',
                      validator: controller.validateDay,
                      maxLength: 2,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DateInputField(
                      controller: controller.marriageMonthController,
                      hint: 'MM',
                      validator: controller.validateMonth,
                      maxLength: 2,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DateInputField(
                      controller: controller.marriageYearController,
                      hint: 'YYYY',
                      validator: controller.validateYear,
                      maxLength: 4,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Phone Number Field
              Text(
                'Phone Number',
                style: GoogleFonts.quicksand(
                  color: themeHelper.primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: controller.phoneController,
                decoration: InputDecoration(
                  hintText: 'Enter phone number',
                  hintStyle: GoogleFonts.quicksand(
                    color: Colors.black87,
                    fontSize: 16,
                  ),
                  border: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: themeHelper.primaryColor,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.contacts,
                      color: themeHelper.primaryColor,
                    ),
                    onPressed: () => controller.pickContact(),
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 10),

              // Add Photos
              Text(
                'Add Photos',
                style: GoogleFonts.quicksand(
                  color: themeHelper.primaryColor,
                  fontSize: themeHelper.sectionTitleSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              Obx(() {
                return DottedBorder(
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  color: themeHelper.primaryColor,
                  strokeWidth: 1,
                  dashPattern: [5, 3],
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        // Upload button
                        Center(
                          child: Container(
                            width: 159.96,
                            height: 36.26,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border(
                                top: _buildDashBorder(themeHelper),
                                bottom: _buildDashBorder(themeHelper),
                                left: _buildDashBorder(themeHelper),
                                right: _buildDashBorder(themeHelper),
                              ),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: controller.pickImage,
                                borderRadius: BorderRadius.circular(8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.camera_alt,
                                      color: themeHelper.primaryColor,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          controller.state.photos.isEmpty
                                              ? 'Upload Photos'
                                              : 'Upload more Photos',
                                          style: GoogleFonts.quicksand(
                                            color: themeHelper.primaryColor,
                                            fontSize: themeHelper.bodyTextSize,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Photo grid
                        if (controller.state.photos.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 1,
                              ),
                              itemCount: controller.state.photos.length,
                              itemBuilder: (context, index) {
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.file(
                                        File(controller.state.photos[index]),
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      right: 4,
                                      top: 4,
                                      child: GestureDetector(
                                        onTap: () => controller.removePhoto(
                                          controller.state.photos[index],
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            size: 12,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              //Note
              Text(
                'Note',
                style: GoogleFonts.quicksand(
                  color: themeHelper.primaryColor,
                  fontSize: themeHelper.sectionTitleSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  maxLines: 1,
                  controller:
                      TextEditingController(text: controller.state.note.value),
                  decoration: InputDecoration(
                    hintText: 'Add Note',
                    hintStyle: GoogleFonts.quicksand(
                      color: Colors.black87,
                      fontSize: themeHelper.bodyTextSize,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    border: InputBorder.none,
                  ),
                  onChanged: controller.updateNote,
                ),
              ),

              // Save Button
              Center(
                child: Container(
                  width: 163,
                  height: 44,
                  margin: const EdgeInsets.symmetric(vertical: 18),
                  child: Obx(() {
                    final bool isNameValid =
                        controller.state.nickName.value.trim().isNotEmpty;

                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: themeHelper.primaryColor.withOpacity(0.3),
                            offset: const Offset(0, 2),
                            blurRadius: 6,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: isNameValid ? controller.savePerson : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isNameValid
                              ? themeHelper.primaryColor
                              : themeHelper.primaryColor.withOpacity(0.5),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              themeHelper.primaryColor.withOpacity(0.3),
                          disabledForegroundColor:
                              Colors.white.withOpacity(0.7),
                          elevation: isNameValid ? 0 : 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.fromLTRB(43, 7, 43, 7),
                        ),
                        child: Text(
                          'Save',
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: themeHelper.buttonTextSize,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
