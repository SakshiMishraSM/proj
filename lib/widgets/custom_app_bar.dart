// // Custom app bar widget for consistent header styling across screens
// // lib/widgets/custom_app_bar.dart
//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final String title;
//   final bool showBackButton;
//   final List<Widget>? actions;
//   final double height;
//
//   CustomAppBar({
//     Key? key,
//     required this.title,
//     this.showBackButton = true,
//     this.actions,
//     this.height = 120.0, // Default height including gradient area
//   }) : super(key: key);
//
//   @override
//   Size get preferredSize => Size.fromHeight(height);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: preferredSize.height,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [
//             Color(0xFF8C74EB), // Purple color from your theme
//             Color(0xFF8C74EB).withOpacity(0.9),
//             Colors.white,
//           ],
//           stops: const [0.0, 0.7, 1.0],
//         ),
//       ),
//       child: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   // Back Button Section
//                   Row(
//                     children: [
//                       if (showBackButton)
//                         IconButton(
//                           icon: const Icon(
//                             Icons.arrow_back_ios,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                           onPressed: () => Get.back(),
//                         ),
//                       // Title with specific styling
//                       Text(
//                         title,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 24,
//                           fontWeight: FontWeight.w600,
//                           fontFamily: 'Raleway',
//                         ),
//                       ),
//                     ],
//                   ),
//                   // Actions Section (optional)
//                   if (actions != null)
//                     Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: actions!,
//                     ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
