import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/add_colleague/add_colleague_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/add_colleague/add_colleague_state.dart';

class AddColleagueView extends GetView<AddColleagueLogic> {
  const AddColleagueView({Key? key}) : super(key: key);

  BorderSide _buildDashBorder() {
    return BorderSide(
      color: ThemeHelper().primaryColor,
      width: 1,
      style: BorderStyle.solid,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AddColleagueLogic logic = Get.put(AddColleagueLogic());
    final AddColleagueState state = Get.find<AddColleagueLogic>().state;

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
          'Add',
          style: TextStyle(
            fontFamily: 'Quicksand',
            color: ThemeHelper().primaryColor,
            fontSize: ThemeHelper().sectionTitleSize,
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
                                    ThemeHelper().primaryColor,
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
                                    activeColor:  ThemeHelper().primaryColor,
                                  ),
                                )),
                            Text(
                              'Male',
                              style: TextStyle(
                                fontFamily: 'Quicksand',
                                color: ThemeHelper().primaryColor,
                                fontSize: ThemeHelper().bodyTextSize,

                              ),
                            ),
                            const SizedBox(width: 16),
                            Obx(() => Theme(
                                  data: ThemeData(
                                    unselectedWidgetColor:
                                    ThemeHelper().primaryColor,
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
                                    activeColor: ThemeHelper().primaryColor,
                                  ),
                                )),
                            Text(
                              'Female',
                              style: TextStyle(
                                fontFamily: 'Quicksand',
                                color: ThemeHelper().primaryColor,
                                fontSize: ThemeHelper().bodyTextSize,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Profile Picture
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
                                    color: ThemeHelper().primaryColor,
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
              //const SizedBox(height: 10),

              // Prefix Dropdown and Name Fields
              Text(
                'Name (Nick Name)',
                style: TextStyle(
                  fontFamily: 'Quicksand',
                  color: ThemeHelper().primaryColor,
                  fontSize: ThemeHelper().bodyTextSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Prefix Dropdown
                  // Prefix Dropdown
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
                  // Full Name Field
                  Expanded(
                    child: TextField(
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

              // Company Name Field
              Text(
                'Company Name',
                style: GoogleFonts.quicksand(
                  color: ThemeHelper().primaryColor,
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
                'Title',
                style: GoogleFonts.quicksand(
                  color: ThemeHelper().primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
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

              const SizedBox(height: 10),

              // Date of Joining (Optional)
              Text(
                'Date of Joining (Optional)',
                style: GoogleFonts.quicksand(
                  color: ThemeHelper().primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'DD',
                        hintStyle: GoogleFonts.quicksand(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'MM',
                        hintStyle: GoogleFonts.quicksand(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'YYYY',
                        hintStyle: GoogleFonts.quicksand(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Birth Date
              Text(
                'Birth Date',
                style: GoogleFonts.quicksand(
                  color: ThemeHelper().primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'DD',
                        hintStyle: GoogleFonts.quicksand(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'MM',
                        hintStyle: GoogleFonts.quicksand(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'YYYY',
                        hintStyle: GoogleFonts.quicksand(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

// Death Anniversary Fields (Only show when prefix is 'Late')
              Obx(() {
                if (!controller.state.showDeathAnniversary.value)
                  return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'Death Anniversary',
                      style: GoogleFonts.quicksand(
                        color: ThemeHelper().primaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            textAlign: TextAlign.center,
                            maxLength: 2,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'DD',
                              counterText: '',
                              hintStyle: GoogleFonts.quicksand(
                                color: Colors.black87,
                                fontSize: 15,
                              ),
                              enabledBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey),
                              ),
                            ),
                            onChanged: (value) {
                              controller.state.deathDay.value = value;
                              controller.validateDay(value);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            textAlign: TextAlign.center,
                            maxLength: 2,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'MM',
                              counterText: '',
                              hintStyle: GoogleFonts.quicksand(
                                color: Colors.black87,
                                fontSize: 15,
                              ),
                              enabledBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey),
                              ),
                            ),
                            onChanged: (value) {
                              controller.state.deathMonth.value = value;
                              controller.validateMonth(value);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            textAlign: TextAlign.center,
                            maxLength: 4,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'YYYY',
                              counterText: '',
                              hintStyle: GoogleFonts.quicksand(
                                color: Colors.black87,
                                fontSize: 15,
                              ),
                              enabledBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey),
                              ),
                            ),
                            onChanged: (value) {
                              controller.state.deathYear.value = value;
                              controller.validateYear(value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),

              //const SizedBox(height: 15),

              // // Marriage Date
              // Text(
              //   'Date of Marriage (Optional)',
              //   style: GoogleFonts.quicksand(
              //     color: const Color(0xFF865AEE),
              //     fontSize: 16,
              //     fontWeight: FontWeight.w600,
              //   ),
              // ),
              // Row(
              //   children: [
              //     Expanded(
              //       child: TextField(
              //         textAlign: TextAlign.center,
              //         decoration: InputDecoration(
              //           hintText: 'DD',
              //           hintStyle: GoogleFonts.quicksand(
              //             color: Colors.black87,
              //             fontSize: 15,
              //           ),
              //           enabledBorder: const UnderlineInputBorder(
              //             borderSide: BorderSide(color: Colors.grey),
              //           ),
              //         ),
              //       ),
              //     ),
              //     const SizedBox(width: 16),
              //     Expanded(
              //       child: TextField(
              //         textAlign: TextAlign.center,
              //         decoration: InputDecoration(
              //           hintText: 'MM',
              //           hintStyle: GoogleFonts.quicksand(
              //             color: Colors.black87,
              //             fontSize: 15,
              //           ),
              //           enabledBorder: const UnderlineInputBorder(
              //             borderSide: BorderSide(color: Colors.grey),
              //           ),
              //         ),
              //       ),
              //     ),
              //     const SizedBox(width: 16),
              //     Expanded(
              //       child: TextField(
              //         textAlign: TextAlign.center,
              //         decoration: InputDecoration(
              //           hintText: 'YYYY',
              //           hintStyle: GoogleFonts.quicksand(
              //             color: Colors.black87,
              //             fontSize: 15,
              //           ),
              //           enabledBorder: const UnderlineInputBorder(
              //             borderSide: BorderSide(color: Colors.grey),
              //           ),
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
              //const SizedBox(height: 10),

              // // Is The Person Alive
              // Text(
              //   'If The Person Is Alive',
              //   style: GoogleFonts.quicksand(
              //     color: const Color(0xFF865AEE),
              //     fontSize: 16,
              //     fontWeight: FontWeight.w600,
              //   ),
              // ),
              // Row(
              //   children: [
              //     Obx(() => Theme(
              //       data: ThemeData(
              //         unselectedWidgetColor: const Color(0xFF865AEE),
              //       ),
              //       child: Radio<bool>(
              //         value: true,
              //         groupValue: controller.state.isAlive.value,
              //         onChanged: (value) => controller.updateIsAlive(value ?? true),
              //         activeColor: const Color(0xFF865AEE),
              //       ),
              //     )),
              //     Text(
              //       'Alive',
              //       style: GoogleFonts.quicksand(
              //         color: Color(0xFF865AEE),
              //         fontSize: 15,
              //       ),
              //     ),
              //     const SizedBox(width: 16),
              //     Obx(() => Theme(
              //       data: ThemeData(
              //         unselectedWidgetColor: const Color(0xFF865AEE),
              //       ),
              //       child: Radio<bool>(
              //         value: false,
              //         groupValue: controller.state.isAlive.value,
              //         onChanged: (value) => controller.updateIsAlive(value ?? false),
              //         activeColor: const Color(0xFF865AEE),
              //       ),
              //     )),
              //     Text(
              //       'Deceased',
              //       style: GoogleFonts.quicksand(
              //         color: Color(0xFF865AEE),
              //         fontSize: 15,
              //       ),
              //     ),
              //   ],
              // ),
              //const SizedBox(height: 10),
              //
              // // Add Photos

              Text(
                'Add Photos',
                style: GoogleFonts.quicksand(
                  color: ThemeHelper().primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                return DottedBorder(
                  borderType: BorderType.RRect,
                  radius: Radius.circular(8),
                  padding: EdgeInsets.symmetric(vertical: 12),
                  color: ThemeHelper().primaryColor,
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
                        // Original centered upload button
                        Center(
                          child: Container(
                            width: 159.96,
                            height: 36.26,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            // Add horizontal padding
                            //height: 36.26,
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
                                            color: ThemeHelper().primaryColor,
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
                        // Photo grid if photos exist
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

              const SizedBox(height: 08),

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
              // const SizedBox(height: 08),

              // Save Button
              Center(
                child: Container(
                  width: 163,
                  height: 44,
                  margin: const EdgeInsets.symmetric(vertical: 18),
                  child: Obx(() {
                    final bool isFormValid = controller.isValid.value;

                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: ThemeHelper().primaryColor.withOpacity(0.3),
                            offset: const Offset(0, 2),
                            blurRadius: 6,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: isFormValid ? controller.savePerson : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFormValid
                              ? ThemeHelper().primaryColor
                              : ThemeHelper().primaryColor.withOpacity(0.5),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                          ThemeHelper().primaryColor.withOpacity(0.3),
                          disabledForegroundColor:
                              Colors.white.withOpacity(0.7),
                          elevation: isFormValid ? 0 : 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.fromLTRB(43, 7, 43, 7),
                        ),
                        child: Text(
                          'Save',
                          style: TextStyle(
                            fontFamily: 'Quicksand',
                            color: Colors.white,
                            fontSize: ThemeHelper().buttonTextSize,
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
