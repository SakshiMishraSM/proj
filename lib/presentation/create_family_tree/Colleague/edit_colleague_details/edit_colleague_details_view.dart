import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/edit_colleague_details/edit_colleague_details_logic.dart';

class EditColleagueDetailsView extends StatelessWidget {
  final String existingName;
  final String existingImagePath;
  final String existingDescription;
  final Function(Map<String, dynamic>) onSave;

  const EditColleagueDetailsView({
    Key? key,
    required this.existingName,
    required this.existingImagePath,
    required this.existingDescription,
    required this.onSave,
  }) : super(key: key);

  BorderSide _buildDashBorder() {
    return BorderSide(
      color: const Color(0xFF865AEE),
      width: 1,
      style: BorderStyle.solid,
    );
  }

  @override
  Widget build(BuildContext context) {
    final EditColleagueDetailsLogic controller =
        Get.put(EditColleagueDetailsLogic(
      initialName: existingName,
      initialImagePath: existingImagePath,
      initialDescription: existingDescription,
    ));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Edit Details',
          style: GoogleFonts.quicksand(
            color: const Color(0xFF865AEE),
            fontSize: 20,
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
              Stack(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Obx(() => Theme(
                                  data: ThemeData(
                                    unselectedWidgetColor:
                                        const Color(0xFF865AEE),
                                  ),
                                  child: Radio<bool>(
                                    value: true,
                                    groupValue: controller.state.isMale.value,
                                    onChanged: controller.state.prefix.value ==
                                                'Late' ||
                                            controller
                                                .state.canChangeGender.value
                                        ? (value) => controller
                                            .updateGender(value ?? true)
                                        : null,
                                    activeColor: const Color(0xFF865AEE),
                                  ),
                                )),
                            Text(
                              'Male',
                              style: GoogleFonts.quicksand(
                                color: const Color(0xFF865AEE),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Obx(() => Theme(
                                  data: ThemeData(
                                    unselectedWidgetColor:
                                        const Color(0xFF865AEE),
                                  ),
                                  child: Radio<bool>(
                                    value: false,
                                    groupValue: controller.state.isMale.value,
                                    onChanged: controller.state.prefix.value ==
                                                'Late' ||
                                            controller
                                                .state.canChangeGender.value
                                        ? (value) => controller
                                            .updateGender(value ?? false)
                                        : null,
                                    activeColor: const Color(0xFF865AEE),
                                  ),
                                )),
                            Text(
                              'Female',
                              style: GoogleFonts.quicksand(
                                color: const Color(0xFF865AEE),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: controller.showImageSourceDialog,
                        child: Stack(
                          children: [
                            Obx(() => Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFFFE5D3),
                                  ),
                                  child: ClipOval(
                                    child:
                                        controller.state.hasProfileImage.value
                                            ? Image.file(
                                                File(controller.state
                                                    .profileImagePath.value),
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
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF865AEE),
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 16,
                                  color: Color(0xFF865AEE),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Name Fields
              Text(
                'Name (Nick Name)',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 80,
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
                                      fontSize: 14,
                                    ),
                                  ),
                                ))
                            .toList(),
                        underline: const SizedBox(),
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Color(0xFF865AEE),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(text: existingName),
                      decoration: InputDecoration(
                        hintText: 'Full Name',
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
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF865AEE)),
                        ),
                      ),
                      onChanged: controller.updateNickName,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title Field
              Text(
                'Title *',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: TextEditingController(text: existingDescription),
                // Use description as title
                decoration: InputDecoration(
                  hintText: 'Enter Title (e.g. CEO, Manager)',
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
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF865AEE)),
                  ),
                ),
                onChanged: controller.updateTitle,
              ),
              const SizedBox(height: 12),

// Company Name Field
              Text(
                'Company Name *',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Add a company',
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
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF865AEE)),
                  ),
                ),
                onChanged: controller.updateCompanyName,
              ),
              const SizedBox(height: 12),

              Text(
                'Date of Joining (Optional)',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DateInputField(
                      controller: controller.joiningDayController,
                      hint: 'DD',
                      validator: controller.validateDay,
                      maxLength: 2,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DateInputField(
                      controller: controller.joiningMonthController,
                      hint: 'MM',
                      validator: controller.validateMonth,
                      maxLength: 2,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DateInputField(
                      controller: controller.joiningYearController,
                      hint: 'YYYY',
                      validator: controller.validateYear,
                      maxLength: 4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Birth Date
              Text(
                'Birth Date',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 16,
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

              // Marriage/Death Anniversary Date
              Obx(() => Text(
                    controller.state.showDeathAnniversary.value
                        ? 'Death Anniversary (Optional)'
                        : 'Date of Marriage (Optional)',
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFF865AEE),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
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

              // Add Photos
              Text(
                'Add Photos',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              Obx(() {
                return DottedBorder(
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  color: const Color(0xFF865AEE),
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
                                top: _buildDashBorder(),
                                bottom: _buildDashBorder(),
                                left: _buildDashBorder(),
                                right: _buildDashBorder(),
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
                                    const Icon(
                                      Icons.camera_alt,
                                      color: Color(0xFF865AEE),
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
                                            color: const Color(0xFF865AEE),
                                            fontSize: 15,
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

              // Note
              Text(
                'Note',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 16,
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
                      fontSize: 16,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    border: InputBorder.none,
                  ),
                  onChanged: controller.updateNote,
                ),
              ),

              // Save/Edit Button
              Center(
                child: Container(
                  width: 163,
                  height: 44,
                  margin: const EdgeInsets.symmetric(vertical: 18),
                  child: Obx(() {
                    final bool isNameValid =
                        controller.state.nickname.value.trim().isNotEmpty;
                    final bool hasChanges = controller.hasChanges.value;

                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF865AEE).withOpacity(0.3),
                            offset: const Offset(0, 2),
                            blurRadius: 6,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: isNameValid ? controller.saveChanges : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isNameValid
                              ? const Color(0xFF865AEE)
                              : const Color(0xFF865AEE).withOpacity(0.5),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              const Color(0xFF865AEE).withOpacity(0.3),
                          disabledForegroundColor:
                              Colors.white.withOpacity(0.7),
                          elevation: isNameValid ? 0 : 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.fromLTRB(43, 7, 43, 7),
                        ),
                        child: Text(
                          hasChanges ? 'Save' : 'Edit',
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 20,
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

// DateInputField Widget
class DateInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;
  final int maxLength;

  const DateInputField({
    Key? key,
    required this.controller,
    required this.hint,
    this.validator,
    required this.maxLength,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      maxLength: maxLength,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        hintStyle: GoogleFonts.quicksand(
          color: Colors.black87,
          fontSize: 15,
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF865AEE)),
        ),
      ),
      onChanged: (value) {
        if (validator != null) {
          validator!(value);
        }
      },
    );
  }
}
