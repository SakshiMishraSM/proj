// import 'package:flutter/material.dart';
// import 'package:flutter/material.dart';
//
// class GradientHeader extends StatelessWidget {
//   final double height;
//   final String? backgroundImage;
//   final List<Color> gradientColors;
//   final String? userName;
//   final String? currentDate;
//   final int notificationCount;
//   final VoidCallback? onSupportTap;
//   final VoidCallback? onNotificationTap;
//   final Widget? customContent;
//   final EdgeInsetsGeometry contentPadding;
//   final bool showDefaultActions;
//
//   const GradientHeader({
//     Key? key,
//     this.height = 140,
//     this.backgroundImage,
//     this.gradientColors = const [
//       Color(0xFF8860D0),
//       Color(0xFF8860D0),
//     ],
//     this.userName,
//     this.currentDate,
//     this.notificationCount = 0,
//     this.onSupportTap,
//     this.onNotificationTap,
//     this.customContent,
//     this.contentPadding = const EdgeInsets.symmetric(horizontal: 20),
//     this.showDefaultActions = true,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: height,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.centerLeft,
//           end: Alignment.centerRight,
//           colors: [
//             gradientColors[0],
//             gradientColors[1].withOpacity(0.8),
//           ],
//         ),
//         image: backgroundImage != null
//             ? DecorationImage(
//                 image: AssetImage(backgroundImage!),
//                 fit: BoxFit.cover,
//               )
//             : null,
//       ),
//       child: SafeArea(
//         bottom: false,
//         child: Padding(
//           padding: contentPadding,
//           child: customContent ?? _buildDefaultContent(),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDefaultContent() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // User info section
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             if (userName != null)
//               Text(
//                 'Hi, $userName',
//                 style: const TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//             if (currentDate != null)
//               Text(
//                 currentDate!,
//                 style: const TextStyle(
//                   fontSize: 19,
//                   color: Colors.white70,
//                 ),
//               ),
//           ],
//         ),
//
//         // Action buttons
//         if (showDefaultActions)
//           Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildActionButton(
//                 icon: Icons.headset_mic,
//                 onTap: onSupportTap,
//               ),
//               const SizedBox(width: 15),
//               _buildActionButton(
//                 icon: Icons.notifications,
//                 onTap: onNotificationTap,
//                 badgeCount: notificationCount,
//               ),
//             ],
//           ),
//       ],
//     );
//   }
//
//   Widget _buildActionButton({
//     required IconData icon,
//     VoidCallback? onTap,
//     int badgeCount = 0,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.2),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Stack(
//           children: [
//             Icon(icon, color: Colors.white, size: 20),
//             if (badgeCount > 0)
//               Positioned(
//                 right: -2,
//                 top: -2,
//                 child: Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: const BoxDecoration(
//                     color: Colors.red,
//                     shape: BoxShape.circle,
//                   ),
//                   constraints: const BoxConstraints(
//                     minWidth: 16,
//                     minHeight: 16,
//                   ),
//                   child: Text(
//                     '$badgeCount',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
