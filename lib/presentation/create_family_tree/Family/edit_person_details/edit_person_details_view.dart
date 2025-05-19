import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/edit_person_details/edit_person_details_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';
import 'package:nyota_user/presentation/create_family_tree/utils/date_input_field.dart';
import 'package:dotted_border/dotted_border.dart';

class EditPersonDetailsView extends GetView<EditPersonDetailsLogic> {
  final Person person;
  final Function onUpdateComplete;

  const EditPersonDetailsView({
    Key? key,
    required this.person,
    required this.onUpdateComplete,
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
    final ThemeHelper themeHelper = ThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: primaryColor),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Edit Person Details',
          style: GoogleFonts.quicksand(
            color: primaryColor,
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
                      // Gender Selection
                      Expanded(
                        child: Row(
                          children: [
                            Obx(() => Theme(
                                  data: ThemeData(
                                    unselectedWidgetColor: primaryColor,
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
                                    activeColor: primaryColor,
                                  ),
                                )),
                            Text(
                              'Male',
                              style: GoogleFonts.quicksand(
                                color: primaryColor,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Obx(() => Theme(
                                  data: ThemeData(
                                    unselectedWidgetColor: primaryColor,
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
                                    activeColor: primaryColor,
                                  ),
                                )),
                            Text(
                              'Female',
                              style: GoogleFonts.quicksand(
                                color: primaryColor,
                                fontSize: 16,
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
                                    child: controller
                                                .state.hasProfileImage.value &&
                                            controller.state.profileImagePath
                                                .value.isNotEmpty
                                        ? controller
                                                .state.profileImagePath.value
                                                .startsWith('http')
                                            ? Image.network(
                                                controller.state
                                                    .profileImagePath.value,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Image.asset(
                                                    controller
                                                            .state.isMale.value
                                                        ? 'assets/icons/male.png'
                                                        : 'assets/icons/female.png',
                                                    fit: BoxFit.contain,
                                                  );
                                                },
                                              )
                                            : Image.file(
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
                                    color: primaryColor,
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  size: 16,
                                  color: primaryColor,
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
              const SizedBox(height: 16),

              // Name Fields
              Text(
                'Name',
                style: GoogleFonts.quicksand(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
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
                        icon: Icon(
                          Icons.arrow_drop_down,
                          color: primaryColor,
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
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: primaryColor,
                          ),
                        ),
                      ),
                      onChanged: controller.updateNickName,
                      controller: controller
                          .nameController, // Use a dedicated controller from EditPersonDetailsLogic
                    ),
                  )
                ],
              ),

              const SizedBox(height: 16),

              // Birth Date
              Text(
                'Birth Date',
                style: GoogleFonts.quicksand(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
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

              const SizedBox(height: 16),

              // Marriage or Death Date
              Obx(() => Text(
                    controller.state.showDeathAnniversary.value
                        ? 'Death Anniversary (Optional)'
                        : 'Date of Marriage (Optional)',
                    style: GoogleFonts.quicksand(
                      color: primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
              const SizedBox(height: 8),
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

              const SizedBox(height: 16),

              // Phone Number Field
              Text(
                'Phone Number',
                style: GoogleFonts.quicksand(
                  color: primaryColor,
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
                      color: primaryColor,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.contacts,
                      color: primaryColor,
                    ),
                    onPressed: () => controller.pickContact(),
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 16),

              // // Add Photos
              // Text(
              //   'Photos',
              //   style: GoogleFonts.quicksand(
              //     color: primaryColor,
              //     fontSize: 16,
              //     fontWeight: FontWeight.w600,
              //   ),
              // ),
              // const SizedBox(height: 8),
              //
              // Obx(() => DottedBorder(
              //       borderType: BorderType.RRect,
              //       radius: const Radius.circular(8),
              //       padding: const EdgeInsets.symmetric(vertical: 12),
              //       color: primaryColor,
              //       strokeWidth: 1,
              //       dashPattern: [5, 3],
              //       child: Container(
              //         width: double.infinity,
              //         decoration: BoxDecoration(
              //           borderRadius: BorderRadius.circular(30),
              //         ),
              //         padding: const EdgeInsets.symmetric(vertical: 12),
              //         child: Column(
              //           children: [
              //             // Upload button
              //             Center(
              //               child: Container(
              //                 width: 160,
              //                 height: 36,
              //                 padding:
              //                     const EdgeInsets.symmetric(horizontal: 10),
              //                 decoration: BoxDecoration(
              //                   borderRadius: BorderRadius.circular(8),
              //                   border: Border(
              //                     top: _buildDashBorder(),
              //                     bottom: _buildDashBorder(),
              //                     left: _buildDashBorder(),
              //                     right: _buildDashBorder(),
              //                   ),
              //                 ),
              //                 child: Material(
              //                   color: Colors.transparent,
              //                   child: InkWell(
              //                     onTap: controller.pickImage,
              //                     borderRadius: BorderRadius.circular(8),
              //                     child: Row(
              //                       mainAxisAlignment: MainAxisAlignment.center,
              //                       children: [
              //                         Icon(
              //                           Icons.camera_alt,
              //                           color: primaryColor,
              //                           size: 20,
              //                         ),
              //                         const SizedBox(width: 8),
              //                         Expanded(
              //                           child: FittedBox(
              //                             fit: BoxFit.scaleDown,
              //                             child: Text(
              //                               controller.state.photos.isEmpty
              //                                   ? 'Upload Photos'
              //                                   : 'Upload more Photos',
              //                               style: GoogleFonts.quicksand(
              //                                 color: primaryColor,
              //                                 fontSize: 15,
              //                                 fontWeight: FontWeight.w600,
              //                               ),
              //                               overflow: TextOverflow.ellipsis,
              //                             ),
              //                           ),
              //                         ),
              //                       ],
              //                     ),
              //                   ),
              //                 ),
              //               ),
              //             ),
              //
              //             // Photo grid
              //             if (controller.state.photos.isNotEmpty)
              //               Padding(
              //                 padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              //                 child: GridView.builder(
              //                   shrinkWrap: true,
              //                   physics: const NeverScrollableScrollPhysics(),
              //                   gridDelegate:
              //                       const SliverGridDelegateWithFixedCrossAxisCount(
              //                     crossAxisCount: 3,
              //                     crossAxisSpacing: 8,
              //                     mainAxisSpacing: 8,
              //                     childAspectRatio: 1,
              //                   ),
              //                   itemCount: controller.state.photos.length,
              //                   itemBuilder: (context, index) {
              //                     return Stack(
              //                       children: [
              //                         ClipRRect(
              //                           borderRadius: BorderRadius.circular(4),
              //                           child: Image.file(
              //                             File(controller.state.photos[index]),
              //                             width: double.infinity,
              //                             height: double.infinity,
              //                             fit: BoxFit.cover,
              //                           ),
              //                         ),
              //                         Positioned(
              //                           right: 4,
              //                           top: 4,
              //                           child: GestureDetector(
              //                             onTap: () => controller.removePhoto(
              //                               controller.state.photos[index],
              //                             ),
              //                             child: Container(
              //                               padding: const EdgeInsets.all(4),
              //                               decoration: const BoxDecoration(
              //                                 color: Colors.white,
              //                                 shape: BoxShape.circle,
              //                               ),
              //                               child: const Icon(
              //                                 Icons.close,
              //                                 size: 12,
              //                                 color: Colors.red,
              //                               ),
              //                             ),
              //                           ),
              //                         ),
              //                       ],
              //                     );
              //                   },
              //                 ),
              //               ),
              //           ],
              //         ),
              //       ),
              //     )),
              //
              // const SizedBox(height: 16),

              // Add Photos Section
              Text(
                'Photos',
                style: GoogleFonts.quicksand(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              Obx(() => DottedBorder(
                    borderType: BorderType.RRect,
                    radius: const Radius.circular(8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: primaryColor,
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
                              width: 160,
                              height: 36,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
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
                                      Icon(
                                        Icons.camera_alt,
                                        color: primaryColor,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            'Add More Photos',
                                            style: GoogleFonts.quicksand(
                                              color: primaryColor,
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

                          // Existing photos from server
                          if (controller.state.existingPhotos.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.image,
                                    color: primaryColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Existing Photos',
                                    style: GoogleFonts.quicksand(
                                      color: primaryColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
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
                                itemCount:
                                    controller.state.existingPhotos.length,
                                itemBuilder: (context, index) {
                                  final photoUrl =
                                      controller.state.existingPhotos[index];
                                  return Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Image.network(
                                          photoUrl.startsWith('http')
                                              ? photoUrl
                                              : ApiConfig.imageBaseUrl +
                                                  photoUrl,
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: Icon(
                                                Icons.error_outline,
                                                color: Colors.red,
                                                size: 24,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      Positioned(
                                        right: 4,
                                        top: 4,
                                        child: GestureDetector(
                                          onTap: () => controller
                                              .deleteExistingPhoto(photoUrl),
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

                          // Newly added local photos
                          if (controller.state.photos.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate,
                                    color: primaryColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'New Photos',
                                    style: GoogleFonts.quicksand(
                                      color: primaryColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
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

                          // Show a message if no photos
                          if (controller.state.existingPhotos.isEmpty &&
                              controller.state.photos.isEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              'No photos added yet',
                              style: GoogleFonts.quicksand(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )),

              const SizedBox(height: 16),

              // Note
              Text(
                'Note',
                style: GoogleFonts.quicksand(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: controller.noteController,
                  maxLines: 3,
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

              // Update Button
              Center(
                child: Container(
                  width: 163,
                  height: 44,
                  margin: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        offset: const Offset(0, 2),
                        blurRadius: 6,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Obx(() => ElevatedButton(
                        onPressed:
                            controller.state.nickName.value.trim().isNotEmpty
                                ? controller.updatePerson
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              primaryColor.withOpacity(0.5),
                          disabledForegroundColor:
                              Colors.white.withOpacity(0.7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.fromLTRB(43, 7, 43, 7),
                        ),
                        child: Text(
                          'Update',
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
