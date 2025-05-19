import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DateInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final Function(String) validator;
  final int maxLength;

  const DateInputField({
    Key? key,
    required this.controller,
    required this.hint,
    required this.validator,
    required this.maxLength,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      maxLength: maxLength,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        // Hide the character counter
        hintStyle: GoogleFonts.quicksand(
          color: Colors.black87,
          fontSize: 15,
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
      ),
      onChanged: (value) {
        final error = validator(value);
        if (error != null) {
          controller.text =
              controller.text.substring(0, controller.text.length - 1);
        }
      },
    );
  }
}