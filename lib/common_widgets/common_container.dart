// CustomTitleContainer.dart
import 'package:flutter/material.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';

class CustomTitleContainer extends StatelessWidget {
  final String text;
  final Color? startColor;
  final Color? endColor;
  final bool isLeftSided;
  final bool isSearchContainer;

  const CustomTitleContainer({
    super.key,
    required this.text,
    this.startColor,
    this.endColor,
    this.isLeftSided = true,
    this.isSearchContainer = false,
  });

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();

    return Container(
      height: 35.adaptSize,
      padding: EdgeInsets.symmetric(horizontal: 08, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            startColor?? const Color(0x90AFF5FA),
            endColor ?? const Color(0x90FCF1FA),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: isLeftSided
            ? BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              )
            : BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSearchContainer) SizedBox(width: 1),
            Text(
              text,
              style: TextStyle(
                color: themeHelper.primaryColor,
                fontSize: ThemeHelper().fontSize,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),

            if(isSearchContainer)
              SizedBox(width: 5,),
            if (isSearchContainer)
              Icon(
                Icons.search,
                color: themeHelper.primaryColor,
                size: 24.adaptSize,
              ),
          ],
        ),
      ),
    );
  }
}
