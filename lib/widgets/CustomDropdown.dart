// import 'package:flutter/material.dart';
// import 'package:nyota_user/core/utils/size_utils.dart';
// import '../core/theme/theme_helper.dart';
//
// /// A reusable custom dropdown widget for selection fields
// class CustomDropdown extends StatelessWidget {
//   final String label;
//   final String hint;
//   final bool isRequired;
//   final List<String> items;
//   final String? value;
//   final Function(String?) onChanged;
//   final String? errorText;
//
//   const CustomDropdown({
//     Key? key,
//     required this.label,
//     required this.hint,
//     required this.items,
//     required this.onChanged,
//     this.value,
//     this.isRequired = true,
//     this.errorText,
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
//               fontSize: 14.fSize,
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
//         DropdownButtonFormField<String>(
//           value: value,
//           hint: Text(
//             hint,
//             style: TextStyle(
//               color: appTheme.gray400,
//               fontSize: 16.fSize,
//               fontFamily: 'Nunito Sans',
//             ),
//           ),
//           items: items.map((String item) {
//             return DropdownMenuItem(
//               value: item,
//               child: Text(
//                 item,
//                 style: TextStyle(
//                   fontSize: 16.fSize,
//                   color: appTheme.gray900,
//                   fontFamily: 'Nunito Sans',
//                 ),
//               ),
//             );
//           }).toList(),
//           onChanged: onChanged,
//           decoration: InputDecoration(
//             errorText: errorText,
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 16.h,
//               vertical: 12.v,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8.h),
//               borderSide: BorderSide(color: appTheme.gray300),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8.h),
//               borderSide: BorderSide(color: appTheme.gray300),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8.h),
//               borderSide: BorderSide(color: theme.primaryColor),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
