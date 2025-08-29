// import 'package:flutter/material.dart';
// import 'package:nyota_user/core/utils/size_utils.dart';
//
// /// A customizable, responsive button widget that adapts to different screen sizes.
// ///
// /// This button supports loading states, gradients, custom colors, and disabled states.
// /// It uses the SizeUtils for responsive measurements across different device sizes.
// class CustomButton extends StatelessWidget {
//   /// The text to display on the button
//   final String text;
//
//   /// Callback function when button is pressed
//   final VoidCallback? onPressed;
//
//   /// Controls the loading state of the button
//   final bool isLoading;
//
//   /// Custom width of the button (optional)
//   final double? width;
//
//   /// Custom background color (optional)
//   final Color? backgroundColor;
//
//   /// Custom text color (optional)
//   final Color? textColor;
//
//   /// Custom height of the button (optional)
//   final double? height;
//
//   /// Controls whether the button is enabled
//   final bool isEnabled;
//
//   /// Default gradient colors
//   static const _defaultPrimaryColor = Color(0xFF8C74EB);
//
//   const CustomButton({
//     super.key,
//     required this.text,
//     this.onPressed,
//     this.isLoading = false,
//     this.width,
//     this.backgroundColor,
//     this.textColor,
//     this.height,
//     this.isEnabled = true,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     // Calculate responsive dimensions
//     final buttonHeight = height?.v ?? 56.v;
//     final buttonWidth = width?.h ?? double.infinity;
//     final borderRadius = 13.adaptSize;
//     final fontSize = 20.fSize;
//     final shadowBlur = 12.adaptSize;
//     final shadowOffset = 4.adaptSize;
//
//     return Container(
//       width: buttonWidth,
//       height: buttonHeight,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(borderRadius),
//         gradient: LinearGradient(
//           colors: isEnabled
//               ? [
//                   backgroundColor ?? _defaultPrimaryColor,
//                   (backgroundColor ?? _defaultPrimaryColor).withValues(alpha: 0.9),
//                 ]
//               : [
//                   Colors.grey[400]!,
//                   Colors.grey[400]!.withValues(alpha: 0.9),
//                 ],
//           begin: Alignment.centerLeft,
//           end: Alignment.centerRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: (backgroundColor ?? _defaultPrimaryColor).withValues(alpha: 0.25),
//             offset: Offset(0, shadowOffset),
//             blurRadius: shadowBlur,
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: isEnabled ? onPressed : null,
//           borderRadius: BorderRadius.circular(borderRadius),
//           child: Center(
//             child: isLoading
//                 ? SizedBox(
//                     height: 20.adaptSize,
//                     width: 20.adaptSize,
//                     child: CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         textColor ?? Colors.white,
//                       ),
//                       strokeWidth: 2.5.adaptSize,
//                     ),
//                   )
//                 : Text(
//                     text,
//                     style: TextStyle(
//                       color: textColor ?? Colors.white,
//                       fontSize: fontSize,
//                       fontWeight: FontWeight.w600,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//           ),
//         ),
//       ),
//     );
//   }
// }
