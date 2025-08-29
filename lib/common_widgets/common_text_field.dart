import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/theme_helper.dart';

class CommonTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final String? Function(String?)? validator;
  final bool enabled;
  final Function(String)? onChanged;

  const CommonTextField({
    super.key,
    this.controller,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.validator,
    this.enabled = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Get font sizes from ThemeHelper
    final TextStyle textStyle = ThemeHelper().bodyTextStyle;
    final TextStyle hintStyle = TextStyle(
      fontFamily: 'Quicksand',
      color: Colors.grey[400],
      fontSize: ThemeHelper().smallTextSize,
      fontWeight: FontWeight.w400,
    );

    return Semantics(
      textField: true,
      enabled: enabled,
      label: hintText ?? 'Text input',
      hint: enabled ? 'Enter ${hintText?.toLowerCase() ?? 'text'}' : 'This field is disabled',
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
      enabled: enabled,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: textStyle,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: hintStyle,
        filled: true,
        fillColor: Colors.white,
        counterText: "",
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide(color: Colors.grey[400]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide(color: Colors.grey[400]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide(color: ThemeHelper().primaryColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
      validator: validator,
      ),
    );
  }
}
