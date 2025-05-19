// import 'package:flutter/material.dart';
// import 'package:nyota_user/core/utils/size_utils.dart';
// import '../core/theme/theme_helper.dart';
//
// /// A reusable custom text field widget that can be used throughout the app
// class CustomTextField extends StatelessWidget {
//   final String label;
//   final String? hintText;
//   final String? errorText;
//   final TextEditingController controller;
//   final bool isRequired;
//   final TextInputType keyboardType;
//   final bool readOnly;
//   final VoidCallback? onTap;
//   final Widget? suffixIcon;
//   final Function(String)? onChanged;
//   final String? Function(String?)? validator;
//   final bool obsecure;
//
//   const CustomTextField({
//     Key? key,
//     required this.label,
//     required this.controller,
//     this.hintText,
//     this.errorText,
//     this.isRequired = true,
//     this.keyboardType = TextInputType.text,
//     this.readOnly = false,
//     this.onTap,
//     this.suffixIcon,
//     this.onChanged,
//     this.validator,
//     this.obsecure = false,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text.rich(
//           TextSpan(
//             text: label,
//             style: TextStyle(
//               fontSize: 16.fSize,
//               color: appTheme.gray900,
//               fontFamily: 'Raleway',
//               fontWeight: FontWeight.w500,
//             ),
//             children: [
//               if (isRequired)
//                 TextSpan(
//                   text: ' *',
//                   style: TextStyle(color: appTheme.accentRed),
//                 ),
//             ],
//           ),
//         ),
//         SizedBox(height: 8.v),
//         TextFormField(
//           obscureText: obsecure,
//           controller: controller,
//           keyboardType: keyboardType,
//           readOnly: readOnly,
//           onTap: onTap,
//           onChanged: onChanged,
//           validator: validator,
//           style: TextStyle(
//             fontSize: 16.fSize,
//             color: appTheme.gray900,
//             fontFamily: 'Nunito Sans',
//           ),
//           decoration: InputDecoration(
//             hintText: hintText,
//             hintStyle: TextStyle(
//               color: appTheme.gray400,
//               fontSize: 16.fSize,
//               fontFamily: 'Nunito Sans',
//             ),
//             errorText: errorText,
//             suffixIcon: suffixIcon,
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 16.h,
//               vertical: 12.v,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8.h),
//               borderSide: BorderSide(color: Color(0xFFD6C6FB)),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8.h),
//               borderSide: BorderSide(color: Color(0xFFD6C6FB)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8.h),
//               borderSide: BorderSide(color: Color(0xFFD6C6FB)),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8.h),
//               borderSide: BorderSide(color: appTheme.accentRed),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
