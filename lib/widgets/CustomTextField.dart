// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
//
// class CustomTextField extends StatelessWidget {
//   final String? hintText;
//   final TextEditingController? controller;
//   final String? Function(String?)? validator;
//   final TextInputType? keyboardType;
//   final List<TextInputFormatter>? inputFormatters;
//   final bool isEnabled;
//   final Function(String)? onChanged;
//   final FocusNode? focusNode;
//   final VoidCallback? onTap;
//   final bool readOnly;
//   final int? maxLength;
//   final Widget? suffixIcon;
//   final Widget? prefixIcon;
//   final TextCapitalization textCapitalization;
//   final TextInputAction? textInputAction;
//   final Function(String)? onFieldSubmitted;
//   final bool obscureText;
//
//   const CustomTextField({
//     Key? key,
//     this.hintText,
//     this.controller,
//     this.validator,
//     this.keyboardType,
//     this.inputFormatters,
//     this.isEnabled = true,
//     this.onChanged,
//     this.focusNode,
//     this.onTap,
//     this.readOnly = false,
//     this.maxLength,
//     this.suffixIcon,
//     this.prefixIcon,
//     this.textCapitalization = TextCapitalization.none,
//     this.textInputAction,
//     this.onFieldSubmitted,
//     this.obscureText = false,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       obscureText: obscureText,
//       controller: controller,
//       validator: validator,
//       keyboardType: keyboardType,
//       inputFormatters: inputFormatters,
//       enabled: isEnabled,
//       onChanged: onChanged,
//       focusNode: focusNode,
//       onTap: onTap,
//       readOnly: readOnly,
//       maxLength: maxLength,
//       textCapitalization: textCapitalization,
//       textInputAction: textInputAction,
//       onFieldSubmitted: onFieldSubmitted,
//       style: const TextStyle(
//         fontSize: 16,
//         color: Colors.black,
//         fontWeight: FontWeight.w400,
//         letterSpacing: 0.5,
//       ),
//       decoration: InputDecoration(
//         hintText: hintText,
//         hintStyle: TextStyle(
//           color: Colors.grey[400],
//           fontSize: 16,
//           fontWeight: FontWeight.w400,
//           letterSpacing: 0.5,
//         ),
//         suffixIcon: suffixIcon,
//         prefixIcon: prefixIcon,
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 20,
//           vertical: 18,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide(
//             color: Colors.grey[300]!,
//             width: 1,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide(
//             color: Colors.grey[400]!,
//             width: 1.5,
//           ),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide(
//             color: Colors.red[300]!,
//             width: 1,
//           ),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide(
//             color: Colors.red[400]!,
//             width: 1.5,
//           ),
//         ),
//         disabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide(
//             color: Colors.grey[200]!,
//             width: 1,
//           ),
//         ),
//         counterText: "", // Hides the character counter
//         errorStyle: TextStyle(
//           color: Colors.red[400],
//           fontSize: 12,
//         ),
//       ),
//     );
//   }
// }
//
// // Example usage with phone number implementation
// class PhoneNumberField extends StatelessWidget {
//   final TextEditingController controller;
//   final Function(String)? onChanged;
//   final String? Function(String?)? validator;
//
//   const PhoneNumberField({
//     super.key,
//     required this.controller,
//     this.onChanged,
//     this.validator,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return CustomTextField(
//       controller: controller,
//       hintText: "e.g. 9999988888",
//       keyboardType: TextInputType.phone,
//       maxLength: 10,
//       inputFormatters: [
//         FilteringTextInputFormatter.digitsOnly,
//         LengthLimitingTextInputFormatter(10),
//       ],
//       validator: validator ??
//           (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter a phone number';
//             }
//             if (value.length != 10) {
//               return 'Please enter a valid 10-digit phone number';
//             }
//             return null;
//           },
//       onChanged: onChanged,
//     );
//   }
// }
