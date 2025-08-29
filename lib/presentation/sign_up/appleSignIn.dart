import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyota_user/core/image_constant.dart';

class AppleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final String? customText;
  final double? borderRadius;
  final bool isLoading;
  final double? fontSize;
  final FontWeight? fontWeight;

  const AppleSignInButton({
    super.key,
    required this.onPressed,
    this.width,
    this.height = 50.0,
    this.backgroundColor = Colors.white,
    this.textColor = Colors.black,
    this.customText,
    this.borderRadius = 12.0,
    this.isLoading = false,
    this.fontSize = 16.0,
    this.fontWeight = FontWeight.w600,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius!),
        border: Border(
        top: BorderSide(
          color: Colors.black,
          width: 1,
        ),
        bottom: BorderSide(
          color: Colors.black,
          width: 1,
        ),
        left: BorderSide(
          color: Colors.black,
          width: 1,
        ),
        right: BorderSide(
          color: Colors.black,
          width: 1,
        ),
      ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2), // changes position of shadow
          ),
        ],
      ),
      width: width ?? MediaQuery.of(context).size.width * 0.8,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius!),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(textColor!),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Apple logo
                  SvgPicture.asset(
                    ImageConstant.apple,
                    height: 20,
                    width: 20,
                    colorFilter: ColorFilter.mode(
                      textColor!,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Text
                  Text(
                    customText ?? 'Sign in with Apple',
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: fontWeight,
                      fontFamily: 'Quicksand',
                      color: textColor,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// Alternative compact version for social login row
class AppleSignInButtonCompact extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool isLoading;

  const AppleSignInButtonCompact({
    super.key,
    required this.onPressed,
    this.size = 50.0,
    this.backgroundColor = Colors.black,
    this.iconColor = Colors.white,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.zero,
        ),
        child: isLoading
            ? SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(iconColor!),
                ),
              )
            : SvgPicture.asset(
                ImageConstant.apple,
                height: 24,
                width: 24,
                colorFilter: ColorFilter.mode(
                  iconColor!,
                  BlendMode.srcIn,
                ),
              ),
      ),
    );
  }
}

// // Usage examples:
//
// // 1. Full-width button for main auth screen
// Widget buildFullAppleSignIn() {
//   return AppleSignInButton(
//     onPressed: () {
//       // Handle Apple Sign In
//     },
//     width: double.infinity,
//     height: 50,
//   );
// }
//
// // 2. Compact button for social login row (like in your existing code)
// Widget buildCompactAppleSignIn() {
//   return AppleSignInButtonCompact(
//     onPressed: () {
//       // Handle Apple Sign In
//     },
//     size: 50,
//   );
// }
//
// // 3. Custom styled button
// Widget buildCustomAppleSignIn() {
//   return AppleSignInButton(
//     onPressed: () {
//       // Handle Apple Sign In
//     },
//     backgroundColor: Colors.white,
//     textColor: Colors.black,
//     customText: 'Continue with Apple',
//     borderRadius: 25,
//     fontSize: 14,
//     fontWeight: FontWeight.w500,
//   );
// }
