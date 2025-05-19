// // personal_information_widgets.dart
//
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../../core/utils/size_utils.dart';
// import '../../../core/theme/theme_helper.dart';
//
// /// Custom widget for displaying profile image with upload functionality
// class ProfileImageSection extends StatelessWidget {
//   final File? currentImage;
//   final VoidCallback onUpload;
//   final VoidCallback onRemove;
//
//   const ProfileImageSection({
//     Key? key,
//     this.currentImage,
//     required this.onUpload,
//     required this.onRemove,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(16.h),
//       decoration: BoxDecoration(
//         border: Border.all(color: appTheme.gray300),
//         borderRadius: BorderRadius.circular(8.h),
//       ),
//       child: Row(
//         children: [
//           // Profile Image Preview
//           GestureDetector(
//             onTap: currentImage != null ? onRemove : onUpload,
//             child: Container(
//               width: 60.h,
//               height: 60.h,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: appTheme.gray200,
//                 image: currentImage != null
//                     ? DecorationImage(
//                         image: FileImage(currentImage!),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: currentImage == null
//                   ? Icon(Icons.person, size: 40.h, color: appTheme.gray400)
//                   : null,
//             ),
//           ),
//           SizedBox(width: 16.h),
//           // Upload Button
//           TextButton.icon(
//             onPressed: onUpload,
//             icon: Icon(Icons.camera_alt, color: Color(0xFF4D23B1)),
//             label: Text(
//               'Upload Photo',
//               style: TextStyle(color: Color(0xFF4D23B1)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// /// Custom widget for displaying certificate previews with upload functionality
// class CertificatesSection extends StatelessWidget {
//   final List<File> certificates;
//   final VoidCallback onUpload;
//   final Function(int) onRemove;
//   final int maxCertificates;
//
//   const CertificatesSection({
//     Key? key,
//     required this.certificates,
//     required this.onUpload,
//     required this.onRemove,
//     required this.maxCertificates,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Upload Button
//         if (certificates.length < maxCertificates)
//           InkWell(
//             onTap: onUpload,
//             child: Container(
//               width: double.infinity,
//               padding: EdgeInsets.symmetric(vertical: 12.v),
//               decoration: BoxDecoration(
//                 border: Border.all(color: appTheme.gray300),
//                 borderRadius: BorderRadius.circular(8.h),
//               ),
//               child: Center(
//                 child: Text(
//                   'Upload Certificate',
//                   style: TextStyle(
//                     color: appTheme.gray600,
//                     fontSize: 14.fSize,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         SizedBox(height: 16.v),
//         // Certificate Previews
//         if (certificates.isNotEmpty)
//           Wrap(
//             spacing: 16.h,
//             runSpacing: 16.v,
//             children: List.generate(
//               certificates.length,
//               (index) => CertificatePreview(
//                 certificate: certificates[index],
//                 onRemove: () => onRemove(index),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }
//
// /// Widget for displaying individual certificate preview
// class CertificatePreview extends StatelessWidget {
//   final File certificate;
//   final VoidCallback onRemove;
//
//   const CertificatePreview({
//     Key? key,
//     required this.certificate,
//     required this.onRemove,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Container(
//           width: 160.h,
//           height: 100.h,
//           decoration: BoxDecoration(
//             border: Border.all(color: appTheme.gray300),
//             borderRadius: BorderRadius.circular(8.h),
//             image: DecorationImage(
//               image: FileImage(certificate),
//               fit: BoxFit.cover,
//             ),
//           ),
//         ),
//         Positioned(
//           top: 4.v,
//           right: 4.h,
//           child: GestureDetector(
//             onTap: onRemove,
//             child: Container(
//               padding: EdgeInsets.all(4.h),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 shape: BoxShape.circle,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 4,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Icon(Icons.close, size: 16.h, color: Colors.red),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
