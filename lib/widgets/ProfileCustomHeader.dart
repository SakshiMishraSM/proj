// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
//
// class CustomHeaderClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     final path = Path();
//     path.lineTo(0, size.height - 30);
//
//     path.quadraticBezierTo(
//       15,
//       size.height,
//       40,
//       size.height,
//     );
//
//     path.lineTo(size.width - 40, size.height);
//
//     path.quadraticBezierTo(
//       size.width - 15,
//       size.height,
//       size.width,
//       size.height - 30,
//     );
//
//     path.lineTo(size.width, 0);
//     path.close();
//
//     return path;
//   }
//
//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }
//
// class CustomHeader extends StatelessWidget {
//   final String title;
//   final Color backgroundColor;
//   final double height;
//   final TextStyle? titleStyle;
//   final EdgeInsetsGeometry padding;
//   final CrossAxisAlignment crossAxisAlignment;
//   final List<Widget>? additionalContent;
//
//   const CustomHeader({
//     Key? key,
//     required this.title,
//     this.backgroundColor = const Color(0xFFa787f3),
//     this.height = 240,
//     this.titleStyle,
//     this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 20),
//     this.crossAxisAlignment = CrossAxisAlignment.start,
//     this.additionalContent,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return ClipPath(
//       clipper: CustomHeaderClipper(),
//       child: Container(
//         height: height,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: backgroundColor,
//         ),
//         child: SafeArea(
//           bottom: false,
//           child: Padding(
//             padding: padding,
//             child: Column(
//               crossAxisAlignment: crossAxisAlignment,
//               children: [
//                 Text(
//                   title,
//                   style: titleStyle ??
//                       const TextStyle(
//                         fontSize: 34,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                         height: 1.2,
//                       ),
//                 ),
//                 if (additionalContent != null) ...additionalContent!,
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
