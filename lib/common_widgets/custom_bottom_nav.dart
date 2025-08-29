// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:nyota_user/core/image_constant.dart';
// import 'package:nyota_user/routes/app_routes.dart';
//
// import 'package:nyota_user/core/theme/theme_helper.dart';
// import 'package:nyota_user/core/utils/size_utils.dart';
// import 'dart:ui'; // Import this for the ImageFilter.blur()
// import 'package:path_provider/path_provider.dart';
// import 'dart:io';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter/rendering.dart';
//
// class CustomBottomNavigationBar extends StatelessWidget {
//   final int currentIndex;
//   final Function(int) onTap;
//
//   const CustomBottomNavigationBar({
//     super.key,
//     required this.currentIndex,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final themeHelper = ThemeHelper();
//
//     return SafeArea(
//       top: false,
//       child: Container(
//         height: 80.v,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withValues(alpha: 0.1),
//               blurRadius: 10,
//               offset: Offset(0, -2),
//             ),
//           ],
//         ),
//         child: Stack(
//           alignment: Alignment.center,
//           clipBehavior: Clip.none,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 // First half of items (Home and Services)
//                 Expanded(
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       _buildNavItem(
//                           0, 'Home', 'assets/icons/home.png', themeHelper),
//                       _buildNavItem(1, 'Services', 'assets/icons/services.png',
//                           themeHelper),
//                     ],
//                   ),
//                 ),
//
//                 // Center space for floating button
//                 Container(width: 70.h),
//
//                 // Second half of items (Favorite and Draft)
//                 Expanded(
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       _buildNavItem(3, 'Favorite',
//                           'assets/icons/favourites.png', themeHelper),
//                       _buildNavItem(
//                           4, 'Draft', 'assets/icons/draft.png', themeHelper),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//
//             // Fixed center button
//             Positioned(
//               top: -25,
//               child: GestureDetector(
//                 onTap: () => _showCreateBottomSheet(context, themeHelper),
//                 child: Container(
//                   width: 60.adaptSize,
//                   height: 80.adaptSize,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     gradient: LinearGradient(
//                       colors: [
//                         themeHelper.getLighterShade(themeHelper.primaryColor),
//                         themeHelper.primaryColor,
//                       ],
//                       begin: Alignment.topRight,
//                       end: Alignment.bottomLeft,
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black12,
//                         spreadRadius: 2,
//                         blurRadius: 10,
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     Icons.add,
//                     color: Colors.white,
//                     size: 28.adaptSize,
//                   ),
//                 ),
//               ),
//             ),
//
//             // Fixed 'Create' text for center button
//             Positioned(
//               bottom: 10.v,
//               child: Text(
//                 'Create',
//                 style: TextStyle(
//                   fontSize: themeHelper.smallTextSize,
//                   color: themeHelper.primaryColor.withValues(alpha: 0.7),
//                   fontWeight: FontWeight.w500,
//                   fontFamily: 'Quicksand',
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Helper method to build nav items
//   Widget _buildNavItem(
//       int index, String title, String iconPath, ThemeHelper themeHelper) {
//     final bool isActive = currentIndex == index;
//     final Color activeColor = Color(0xFF40205A);
//     final Color inactiveColor = themeHelper.primaryColor.withValues(alpha: 0.7);
//
//     return GestureDetector(
//       onTap: () {
//         // For navigation to specific screens directly
//         // if (index == 3) {
//         //   Get.toNamed(AppRoutes.favorites);
//         // } else {
//         onTap(index);
//         // }
//       },
//       behavior: HitTestBehavior.opaque,
//       child: Container(
//         width: 70.h,
//         padding: EdgeInsets.symmetric(vertical: 8.v),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Animated container for selected indicator
//             AnimatedContainer(
//               duration: Duration(milliseconds: 300),
//               curve: Curves.easeInOut,
//               height: 2.v,
//               width: isActive ? 20.h : 0,
//               margin: EdgeInsets.only(bottom: 5.v),
//               decoration: BoxDecoration(
//                 color: activeColor,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//
//             // Icon with gradient
//             ShaderMask(
//               shaderCallback: (Rect bounds) {
//                 return LinearGradient(
//                   colors: [
//                     themeHelper.getLighterShade(themeHelper.primaryColor),
//                     themeHelper.primaryColor,
//                   ],
//                   begin: Alignment.topRight,
//                   end: Alignment.bottomLeft,
//                 ).createShader(bounds);
//               },
//               child: Image.asset(
//                 iconPath,
//                 width: 24.adaptSize,
//                 height: 24.adaptSize,
//                 color: isActive ? activeColor : Colors.white,
//               ),
//             ),
//
//             SizedBox(height: 4.v),
//
//             // Label text
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: themeHelper.smallTextSize,
//                 color: isActive ? activeColor : inactiveColor,
//                 fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
//                 fontFamily: 'Quicksand',
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCreateCard({
//     required String title,
//     required String asset,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Image.asset(
//         asset,
//         height: 160.v,
//         fit: BoxFit.fitWidth,
//       ),
//     );
//   }
//
//   void _showCreateBottomSheet(BuildContext context, ThemeHelper themeHelper) {
//     Get.bottomSheet(
//       Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
//         ),
//         child: Stack(
//           children: [
//             // Apply the background blur and color overlay here
//             Positioned.fill(
//               child: BackdropFilter(
//                 filter: ImageFilter.blur(
//                     sigmaX: 20.0, sigmaY: 20.0), // Adjust blur radius as needed
//                 child: Container(
//                   color: Colors.black
//                       .withValues(alpha: 0), // No solid color here, just the blur
//                 ),
//               ),
//             ),
//             // Color gradient overlay on top of the blurred background
//             Positioned.fill(
//               child: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       Color(0x80D2BFFD), // First color
//                       Color(0x80FEF8FF), // Second color
//                     ],
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                   ),
//                   borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
//                 ),
//               ),
//             ),
//             // Content of the bottom sheet (buttons, etc.)
//             Padding(
//               padding: const EdgeInsets.all(10),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _buildCreateCard(
//                     title: 'Create Poster',
//                     asset: ImageConstant.createPoster,
//                     onTap: () async {
//                       Get.back(); // Close the bottom sheet
//
//                       try {
//                         // Get the temporary directory
//                         final tempDir = await getTemporaryDirectory();
//                         final tempPath =
//                             '${tempDir.path}/transparent_background.png';
//
//                         // Copy the asset to a temporary file
//                         final ByteData data = await rootBundle
//                             .load('assets/images/TransparentBackground.png');
//                         final List<int> bytes = data.buffer.asUint8List();
//                         final File tempFile = File(tempPath);
//                         await tempFile.writeAsBytes(bytes);
//
//                         // Navigate to the image edit page with the local file path
//                         Get.toNamed(AppRoutes.imageEdit, arguments: {
//                           'imageUrl': '', // Empty URL, using local file
//                           'templateName': 'Create Poster',
//                           'localImagePath':
//                               tempPath, // Pass the local file path
//                         });
//                       } catch (e) {
//                         debugPrint('Error preparing image: $e');
//                         Get.snackbar(
//                           'Error',
//                           'Failed to prepare image for editing',
//                           snackPosition: SnackPosition.BOTTOM,
//                         );
//                       }
//                     },
//                   ),
//                   SizedBox(height: 20.v),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       _buildCreateCard(
//                         title: 'Create Invitation',
//                         asset: ImageConstant.createInvitation,
//                         onTap: () async {
//                           Get.back(); // Close the bottom sheet
//
//                           // Show image picker options
//                           final ImagePicker picker = ImagePicker();
//
//                           await showModalBottomSheet(
//                             context: context,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.vertical(
//                                   top: Radius.circular(20)),
//                             ),
//                             builder: (BuildContext context) {
//                               return Container(
//                                 padding: EdgeInsets.all(16),
//                                 height: 180,
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.vertical(
//                                       top: Radius.circular(20)),
//                                 ),
//                                 child: Column(
//                                   children: [
//                                     Text("Select Image",
//                                         style: TextStyle(
//                                           fontSize: 18,
//                                           fontWeight: FontWeight.bold,
//                                           fontFamily: 'Quicksand',
//                                         )),
//                                     SizedBox(height: 16),
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceEvenly,
//                                       children: [
//                                         // Camera option
//                                         GestureDetector(
//                                           onTap: () async {
//                                             Navigator.pop(context);
//                                             final XFile? image =
//                                                 await picker.pickImage(
//                                               source: ImageSource.camera,
//                                               imageQuality: 90,
//                                             );
//
//                                             if (image != null) {
//                                               // Navigate to image edit page with the selected image
//                                               Get.toNamed(AppRoutes.imageEdit,
//                                                   arguments: {
//                                                     'imageUrl':
//                                                         '', // Empty URL, using local file
//                                                     'templateName':
//                                                         'Create Invitation',
//                                                     'localImagePath': image
//                                                         .path, // Pass the local file path
//                                                   });
//                                             }
//                                           },
//                                           child: Column(
//                                             children: [
//                                               CircleAvatar(
//                                                 radius: 30,
//                                                 backgroundColor:
//                                                     themeHelper.primaryColor,
//                                                 child: Icon(Icons.camera_alt,
//                                                     color: Colors.white,
//                                                     size: 30),
//                                               ),
//                                               SizedBox(height: 8),
//                                               Text("Camera",
//                                                   style: TextStyle(
//                                                     fontSize: 16,
//                                                     fontFamily: 'Quicksand',
//                                                   )),
//                                             ],
//                                           ),
//                                         ),
//
//                                         // Gallery option
//                                         GestureDetector(
//                                           onTap: () async {
//                                             Navigator.pop(context);
//                                             final XFile? image =
//                                                 await picker.pickImage(
//                                               source: ImageSource.gallery,
//                                               imageQuality: 90,
//                                             );
//
//                                             if (image != null) {
//                                               // Navigate to image edit page with the selected image
//                                               Get.toNamed(AppRoutes.imageEdit,
//                                                   arguments: {
//                                                     'imageUrl':
//                                                         '', // Empty URL, using local file
//                                                     'templateName':
//                                                         'Create Invitation',
//                                                     'localImagePath': image
//                                                         .path, // Pass the local file path
//                                                   });
//                                             }
//                                           },
//                                           child: Column(
//                                             children: [
//                                               CircleAvatar(
//                                                 radius: 30,
//                                                 backgroundColor:
//                                                     themeHelper.primaryColor,
//                                                 child: Icon(Icons.photo_library,
//                                                     color: Colors.white,
//                                                     size: 30),
//                                               ),
//                                               SizedBox(height: 8),
//                                               Text("Gallery",
//                                                   style: TextStyle(
//                                                     fontSize: 16,
//                                                     fontFamily: 'Quicksand',
//                                                   )),
//                                             ],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             },
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 20.v),
//                   _buildCreateCard(
//                     title: 'Create Video',
//                     asset: ImageConstant.createVideo,
//                     onTap: () async {
//                       Get.back(); // Close the bottom sheet
//
//                       // Show video picker options
//                       final ImagePicker picker = ImagePicker();
//
//                       await showModalBottomSheet(
//                         context: context,
//                         shape: RoundedRectangleBorder(
//                           borderRadius:
//                               BorderRadius.vertical(top: Radius.circular(20)),
//                         ),
//                         builder: (BuildContext context) {
//                           return Container(
//                             padding: EdgeInsets.all(16),
//                             height: 180,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.vertical(
//                                   top: Radius.circular(20)),
//                             ),
//                             child: Column(
//                               children: [
//                                 Text("Select Video",
//                                     style: TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                       fontFamily: 'Quicksand',
//                                     )),
//                                 SizedBox(height: 16),
//                                 Row(
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceEvenly,
//                                   children: [
//                                     // Record video option
//                                     GestureDetector(
//                                       onTap: () async {
//                                         Navigator.pop(context);
//                                         final XFile? video =
//                                             await picker.pickVideo(
//                                           source: ImageSource.camera,
//                                           maxDuration: Duration(minutes: 5),
//                                         );
//
//                                         if (video != null) {
//                                           // Handle the recorded video
//                                           // You would need a video editor page here
//                                           Get.snackbar(
//                                             'Video Recorded',
//                                             'Video editing feature coming soon!',
//                                             snackPosition: SnackPosition.BOTTOM,
//                                             backgroundColor: Colors.green[100],
//                                             colorText: Colors.green[800],
//                                             duration:
//                                                 const Duration(seconds: 2),
//                                           );
//                                         }
//                                       },
//                                       child: Column(
//                                         children: [
//                                           CircleAvatar(
//                                             radius: 30,
//                                             backgroundColor:
//                                                 themeHelper.primaryColor,
//                                             child: Icon(Icons.videocam,
//                                                 color: Colors.white, size: 30),
//                                           ),
//                                           SizedBox(height: 8),
//                                           Text("Record",
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Quicksand',
//                                               )),
//                                         ],
//                                       ),
//                                     ),
//
//                                     // Gallery option
//                                     GestureDetector(
//                                       onTap: () async {
//                                         Navigator.pop(context);
//                                         final XFile? video =
//                                             await picker.pickVideo(
//                                           source: ImageSource.gallery,
//                                           maxDuration: Duration(minutes: 10),
//                                         );
//
//                                         if (video != null) {
//                                           // Handle the selected video
//                                           // You would need a video editor page here
//                                           Get.snackbar(
//                                             'Video Selected',
//                                             'Video editing feature coming soon!',
//                                             snackPosition: SnackPosition.BOTTOM,
//                                             backgroundColor: Colors.green[100],
//                                             colorText: Colors.green[800],
//                                             duration:
//                                                 const Duration(seconds: 2),
//                                           );
//                                         }
//                                       },
//                                       child: Column(
//                                         children: [
//                                           CircleAvatar(
//                                             radius: 30,
//                                             backgroundColor:
//                                                 themeHelper.primaryColor,
//                                             child: Icon(Icons.video_library,
//                                                 color: Colors.white, size: 30),
//                                           ),
//                                           SizedBox(height: 8),
//                                           Text("Gallery",
//                                               style: TextStyle(
//                                                 fontSize: 16,
//                                                 fontFamily: 'Quicksand',
//                                               )),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       );
//                     },
//                   ),
//                   SizedBox(height: 20.v),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       SizedBox(
//                         width: 320.v,
//                         child: _buildCreateCard(
//                           title: 'Create Family tree',
//                           asset: ImageConstant.createFamilyTree,
//                           onTap: () async {
//                             Get.back(); // Close the bottom sheet
//
//                             // Navigate to the family tree creation page
//                             Get.toNamed('/create-tree');
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   SizedBox(height: 20.v),
//
//                   // Added new button for Create Collage
//                   _buildCreateCard(
//                     title: 'Create Collage',
//                     asset: ImageConstant
//                         .createPoster, // Using createPoster image for now
//                     onTap: () async {
//                       Get.back(); // Close the bottom sheet
//
//                       // Navigate to the collage creation page
//                       Get.toNamed(AppRoutes.collage);
//                     },
//                   ),
//                   SizedBox(height: 20.v),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       isScrollControlled: true,
//       enableDrag: true,
//     );
//   }
//
//   // Helper to build each create option
//   // Widget _buildCreateOption({
//   //   required IconData icon,
//   //   required String title,
//   //   required String description,
//   //   required ThemeHelper themeHelper,
//   //   required VoidCallback onTap,
//   // }) {
//   //   return GestureDetector(
//   //     onTap: onTap,
//   //     child: Container(
//   //       padding: EdgeInsets.all(16.h),
//   //       decoration: BoxDecoration(
//   //         borderRadius: BorderRadius.circular(12),
//   //         border: Border.all(
//   //           color: themeHelper.getLighterShade(themeHelper.primaryColor),
//   //           width: 1,
//   //         ),
//   //       ),
//   //       child: Row(
//   //         children: [
//   //           // Option icon
//   //           Container(
//   //             width: 50.adaptSize,
//   //             height: 50.adaptSize,
//   //             decoration: BoxDecoration(
//   //               shape: BoxShape.circle,
//   //               color: themeHelper
//   //                   .getLighterShade(themeHelper.primaryColor)
//   //                   .withValues(alpha: 0.3),
//   //             ),
//   //             child: Center(
//   //               child: Icon(
//   //                 icon,
//   //                 color: themeHelper.primaryColor,
//   //                 size: 24.adaptSize,
//   //               ),
//   //             ),
//   //           ),
//   //
//   //           SizedBox(width: 16.h),
//   //
//   //           // Option text
//   //           Expanded(
//   //             child: Column(
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 Text(
//   //                   title,
//   //                   style: TextStyle(
//   //                     fontSize: 16.fSize,
//   //                     fontFamily: 'Quicksand',
//   //                     fontWeight: FontWeight.bold,
//   //                     color: themeHelper.primaryColor,
//   //                   ),
//   //                 ),
//   //                 SizedBox(height: 4.v),
//   //                 Text(
//   //                   description,
//   //                   style: TextStyle(
//   //                     fontSize: 12.fSize,
//   //                     fontFamily: 'Quicksand',
//   //                     color: Colors.grey[600],
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //
//   //           Icon(
//   //             Icons.arrow_forward_ios,
//   //             size: 16.adaptSize,
//   //             color: themeHelper.primaryColor,
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
// }
// // import 'package:convex_bottom_bar/convex_bottom_bar.dart';
// // import 'package:flutter/material.dart';
// // import 'package:nyota_user/core/theme/theme_helper.dart';
// // import 'package:nyota_user/core/utils/size_utils.dart';
//
// // class CustomBottomNavigationBar extends StatelessWidget {
// //   final int currentIndex;
// //   final Function(int) onTap;
//
// //   const CustomBottomNavigationBar({
// //     super.key,
// //     required this.currentIndex,
// //     required this.onTap,
// //   });
//
// //   @override
// //   Widget build(BuildContext context) {
// //     final themeHelper = ThemeHelper();
//
//
// //     return ConvexAppBar.builder(
// //       backgroundColor: Colors.white,
// //       height: 75.v,
// //       top: -30,
// //       count: 5,
// //       initialActiveIndex: 2,
// //       onTap: onTap,
// //       itemBuilder: CustomAppBarBuilder(
// //         currentIndex: currentIndex,
// //         icons: [
// //           'assets/icons/home.png',
// //           'assets/icons/services.png',
// //           '', // Center button placeholder
// //           'assets/icons/favourites.png',
// //           'assets/icons/draft.png',
// //         ],
// //         titles: ['Home', 'Services', 'Create', 'Favorite', 'Draft'],
// //         themeHelper: themeHelper,
// //       ),
// //     );
// //   }
// // }
//
// // Custom tab builder that provides complete control over the appearance
// // class CustomAppBarBuilder extends DelegateBuilder {
// //   final int currentIndex;
// //   final List<String> icons;
// //   final List<String> titles;
// //   final ThemeHelper themeHelper;
//
// //   CustomAppBarBuilder({
// //     required this.currentIndex,
// //     required this.icons,
// //     required this.titles,
// //     required this.themeHelper,
// //   });
//
// //   @override
// //   Widget build(BuildContext context, int index, bool active) {
// //     // Center button has special styling
// //     if (index == 2) {
// //       return _buildCenterButton(context, active);
// //     }
//
// //     // Get theme colors
// //     final Color activeColor = Color(0xFF40205A);
// //     final Color inactiveColor = themeHelper.primaryColor.withValues(alpha: 0.7);
//
// //     // Regular tab items
// //     return Column(
// //       mainAxisAlignment: MainAxisAlignment.center,
// //       children: [
// //         // Icon with gradient
// //         ShaderMask(
// //           shaderCallback: (Rect bounds) {
// //             return LinearGradient(
// //               colors: [
// //                 themeHelper.getLighterShade(themeHelper.primaryColor),
// //                 themeHelper.primaryColor,
// //               ],
// //               begin: Alignment.topRight,
// //               end: Alignment.bottomLeft,
// //             ).createShader(bounds);
// //           },
// //           child: Image.asset(
// //             icons[index],
// //             width: 24.adaptSize,
// //             height: 24.adaptSize,
// //             color: active ? activeColor : Colors.white,
// //           ),
// //         ),
// //         SizedBox(height: 4.v),
// //         // Label text
// //         Text(
// //           titles[index],
// //           style: TextStyle(
// //             fontSize: themeHelper.smallTextSize,
// //             color: active ? activeColor : inactiveColor,
// //             fontWeight: active ? FontWeight.w600 : FontWeight.w500,
// //             fontFamily: 'Quicksand',
// //           ),
// //         ),
// //       ],
// //     );
// //   }
//
// //   // Custom center button with gradient and white icon
// //   Widget _buildCenterButton(BuildContext context, bool active) {
// //     return Column(
// //       mainAxisAlignment: MainAxisAlignment.center,
// //       children: [
// //         Container(
// //           width: 60.adaptSize,
// //           height: 60.adaptSize,
// //           decoration: BoxDecoration(
// //             shape: BoxShape.circle,
// //             gradient: LinearGradient(
// //               colors: [
// //                 themeHelper.getLighterShade(themeHelper.primaryColor),
// //                 themeHelper.primaryColor,
// //               ],
// //               begin: Alignment.topRight,
// //               end: Alignment.bottomLeft,
// //             ),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: Colors.black12,
// //                 spreadRadius: 2,
// //                 blurRadius: 10,
// //               ),
// //             ],
// //           ),
// //           child: Icon(
// //             Icons.add,
// //             color: Colors.white,
// //             size: 28.adaptSize,
// //           ),
// //         ),
// //         SizedBox(height: 4.v),
// //         Text(
// //           'Create',
// //           style: TextStyle(
// //             fontSize: themeHelper.smallTextSize,
// //             color: themeHelper.primaryColor.withValues(alpha: 0.7),
// //             fontWeight: FontWeight.w500,
// //             fontFamily: 'Quicksand',
// //           ),
// //         ),
// //       ],
// //     );
// //   }
//
// //   @override
// //   Widget buildBackground(int index, bool active) {
// //     // Make the background transparent for custom drawing
// //     return SizedBox();
// //   }
// // }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/image_constant.dart';
import 'package:nyota_user/routes/app_routes.dart';

import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'dart:ui'; // Import this for the ImageFilter.blur()
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();

    return SafeArea(
      top: false,
      child: Container(
        height: 80.v,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // First half of items (Home and Services)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(
                          0, 'Home', 'assets/icons/home.png', themeHelper),
                      _buildNavItem(1, 'Services', 'assets/icons/services.png',
                          themeHelper),
                    ],
                  ),
                ),

                // Center space for floating button
                Container(width: 70.h),

                // Second half of items (Favorite and Draft)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(3, 'Favorite',
                          'assets/icons/favourites.png', themeHelper),
                      _buildNavItem(
                          4, 'Draft', 'assets/icons/draft.png', themeHelper),
                    ],
                  ),
                ),
              ],
            ),

            // Fixed center button
            Positioned(
              top: -25,
              child: GestureDetector(
                onTap: () => _showCreateBottomSheet(context, themeHelper),
                child: Container(
                  width: 60.adaptSize,
                  height: 80.adaptSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        themeHelper.getLighterShade(themeHelper.primaryColor),
                        themeHelper.primaryColor,
                      ],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        spreadRadius: 2,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 28.adaptSize,
                  ),
                ),
              ),
            ),

            // Fixed 'Create' text for center button
            Positioned(
              bottom: 10.v,
              child: Text(
                'Create',
                style: TextStyle(
                  fontSize: themeHelper.smallTextSize,
                  color: themeHelper.primaryColor.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Quicksand',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build nav items
  Widget _buildNavItem(
      int index, String title, String iconPath, ThemeHelper themeHelper) {
    final bool isActive = currentIndex == index;
    final Color activeColor = Color(0xFF40205A);
    final Color inactiveColor = themeHelper.primaryColor.withValues(alpha: 0.7);

    return GestureDetector(
      onTap: () {
        // For navigation to specific screens directly
        // if (index == 3) {
        //   Get.toNamed(AppRoutes.favorites);
        // } else {
        onTap(index);
        // }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 70.h,
        padding: EdgeInsets.symmetric(vertical: 8.v),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated container for selected indicator
            AnimatedContainer(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              height: 2.v,
              width: isActive ? 20.h : 0,
              margin: EdgeInsets.only(bottom: 5.v),
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            // Icon with gradient
            ShaderMask(
              shaderCallback: (Rect bounds) {
                return LinearGradient(
                  colors: [
                    themeHelper.getLighterShade(themeHelper.primaryColor),
                    themeHelper.primaryColor,
                  ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ).createShader(bounds);
              },
              child: Image.asset(
                iconPath,
                width: 24.adaptSize,
                height: 24.adaptSize,
                color: isActive ? activeColor : Colors.white,
              ),
            ),

            SizedBox(height: 4.v),

            // Label text
            Text(
              title,
              style: TextStyle(
                fontSize: themeHelper.smallTextSize,
                color: isActive ? activeColor : inactiveColor,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                fontFamily: 'Quicksand',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateCard({
    required String title,
    required String asset,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Image.asset(
        asset,
        height: 160.v,
        fit: BoxFit.fitWidth,
      ),
    );
  }

  // Method to show poster creation options
  void _showPosterOptionsBottomSheet(
      BuildContext context, ThemeHelper themeHelper) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
        ),
        child: Stack(
          children: [
            // Apply the background blur and color overlay here
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                child: Container(
                  color: Colors.black.withValues(alpha: 0),
                ),
              ),
            ),
            // Color gradient overlay on top of the blurred background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x80D2BFFD),
                      Color(0x80FEF8FF),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
                ),
              ),
            ),
            // Content of the bottom sheet
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    width: 40.h,
                    height: 4.v,
                    margin: EdgeInsets.only(bottom: 20.v),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    'Create Poster Options',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Quicksand',
                      color: themeHelper.gradientStartColor,
                    ),
                  ),
                  SizedBox(height: 30.v),

                  // Option 1: Create Frames
                  // _buildPosterOptionCard(
                  //   title: 'Create Frames',
                  //   subtitle: 'Design beautiful photo frames',
                  //   icon: Icons.photo_size_select_actual,
                  //   themeHelper: themeHelper,
                  //   onTap: () async {
                  //     Get.toNamed(AppRoutes.frameEditor, arguments: {
                  //       'initialFrame': 'assets/frames/frame1.png',
                  //       'allowFrameToggle': true,
                  //     });
                  //
                  //     // Get.back(); // Close options sheet
                  //     // // Add your frames creation logic here
                  //     // Get.snackbar(
                  //     //   'Create Frames',
                  //     //   'Frames creation feature coming soon!',
                  //     //   snackPosition: SnackPosition.BOTTOM,
                  //     //   backgroundColor: Colors.blue[100],
                  //     //   colorText: Colors.blue[800],
                  //     //   duration: const Duration(seconds: 2),
                  //     // );
                  //   },
                  // ),

                  // SizedBox(height: 15.v),

                  // Option 2: Create Collage
                  _buildPosterOptionCard(
                    title: 'Create Collage',
                    subtitle: 'Combine multiple photos',
                    icon: Icons.collections,
                    themeHelper: themeHelper,
                    onTap: () {
                      Get.back(); // Close options sheet
                      Get.toNamed(AppRoutes.collage);
                    },
                  ),

                  SizedBox(height: 15.v),

                  // Option 3: Create Poster
                  _buildPosterOptionCard(
                    title: 'Create Poster',
                    subtitle: 'Design custom posters',
                    icon: Icons.article,
                    themeHelper: themeHelper,
                    onTap: () async {
                      Get.back(); // Close options sheet

                      try {
                        // Get the temporary directory
                        final tempDir = await getTemporaryDirectory();
                        final tempPath =
                            '${tempDir.path}/transparent_background.png';

                        // Copy the asset to a temporary file
                        final ByteData data = await rootBundle
                            .load('assets/images/TransparentBackground.png');
                        final List<int> bytes = data.buffer.asUint8List();
                        final File tempFile = File(tempPath);
                        await tempFile.writeAsBytes(bytes);

                        // Navigate to the image edit page with the local file path
                        Get.toNamed(AppRoutes.imageEdit, arguments: {
                          'imageUrl': '',
                          'templateName': 'Create Poster',
                          'localImagePath': tempPath,
                        });
                      } catch (e) {
                        debugPrint('Error preparing image: $e');
                        Get.snackbar(
                          'Error',
                          'Failed to prepare image for editing',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                    },
                  ),

                  SizedBox(height: 30.v),
                ],
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
    );
  }

  // Widget for poster option cards
  Widget _buildPosterOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeHelper themeHelper,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    themeHelper.getLighterShade(themeHelper.primaryColor),
                    themeHelper.primaryColor,
                  ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Quicksand',
                      color: themeHelper.primaryColor,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Quicksand',
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: themeHelper.primaryColor.withValues(alpha: 0.7),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateBottomSheet(BuildContext context, ThemeHelper themeHelper) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
        ),
        child: Stack(
          children: [
            // Apply the background blur and color overlay here
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                child: Container(
                  color: Colors.black.withValues(alpha: 0),
                ),
              ),
            ),
            // Color gradient overlay on top of the blurred background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x80D2BFFD),
                      Color(0x80FEF8FF),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
                ),
              ),
            ),
            // Content of the bottom sheet (buttons, etc.)
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Updated Create Poster button - now shows options
                  _buildCreateCard(
                    title: 'Create Poster',
                    asset: ImageConstant.createPoster,
                    onTap: () {
                      Get.back(); // Close main bottom sheet
                      _showPosterOptionsBottomSheet(
                          context, themeHelper); // Show poster options
                    },
                  ),
                  SizedBox(height: 20.v),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildCreateCard(
                        title: 'Create Invitation',
                        asset: ImageConstant.createInvitation,
                        onTap: () async {
                          Get.back(); // Close the bottom sheet

                          // Show image picker options
                          final ImagePicker picker = ImagePicker();

                          await showModalBottomSheet(
                            context: context,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20)),
                            ),
                            builder: (BuildContext context) {
                              return Container(
                                padding: EdgeInsets.all(16),
                                height: 180,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                ),
                                child: Column(
                                  children: [
                                    Text("Select Image",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Quicksand',
                                        )),
                                    SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        // Camera option
                                        GestureDetector(
                                          onTap: () async {
                                            Navigator.pop(context);
                                            final XFile? image =
                                                await picker.pickImage(
                                              source: ImageSource.camera,
                                              imageQuality: 90,
                                            );

                                            if (image != null) {
                                              // Navigate to image edit page with the selected image
                                              Get.toNamed(AppRoutes.imageEdit,
                                                  arguments: {
                                                    'imageUrl': '',
                                                    'templateName':
                                                        'Create Invitation',
                                                    'localImagePath':
                                                        image.path,
                                                  });
                                            }
                                          },
                                          child: Column(
                                            children: [
                                              CircleAvatar(
                                                radius: 30,
                                                backgroundColor:
                                                    themeHelper.primaryColor,
                                                child: Icon(Icons.camera_alt,
                                                    color: Colors.white,
                                                    size: 30),
                                              ),
                                              SizedBox(height: 8),
                                              Text("Camera",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontFamily: 'Quicksand',
                                                  )),
                                            ],
                                          ),
                                        ),

                                        // Gallery option
                                        GestureDetector(
                                          onTap: () async {
                                            Navigator.pop(context);
                                            final XFile? image =
                                                await picker.pickImage(
                                              source: ImageSource.gallery,
                                              imageQuality: 90,
                                            );

                                            if (image != null) {
                                              // Navigate to image edit page with the selected image
                                              Get.toNamed(AppRoutes.imageEdit,
                                                  arguments: {
                                                    'imageUrl': '',
                                                    'templateName':
                                                        'Create Invitation',
                                                    'localImagePath':
                                                        image.path,
                                                  });
                                            }
                                          },
                                          child: Column(
                                            children: [
                                              CircleAvatar(
                                                radius: 30,
                                                backgroundColor:
                                                    themeHelper.primaryColor,
                                                child: Icon(Icons.photo_library,
                                                    color: Colors.white,
                                                    size: 30),
                                              ),
                                              SizedBox(height: 8),
                                              Text("Gallery",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontFamily: 'Quicksand',
                                                  )),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 20.v),

                  // Replaced Create Video with Create Family Tree
                  _buildCreateCard(
                    title: 'Create Family Tree',
                    asset: ImageConstant.createFamilyTree,
                    onTap: () async {
                      Get.back(); // Close the bottom sheet
                      // Navigate to the family tree creation page
                      Get.toNamed('/create-tree');
                    },
                  ),
                  SizedBox(height: 20.v),
                ],
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
    );
  }
}
