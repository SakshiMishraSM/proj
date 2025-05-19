import 'package:flutter/material.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAllPressed;
  final String? subtitle;

  const SectionHeader({
    super.key,
    required this.title,
    this.onViewAllPressed,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.fSize,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 12.fSize,
              color: Colors.grey,
            ),
          )
        else if (onViewAllPressed != null)
          TextButton(
            onPressed: onViewAllPressed,
            child: Text(
              'View All',
              style: TextStyle(
                fontSize: ThemeHelper().fontSize,
                color: const Color(0xFF391B82),
              ),
            ),
          ),
      ],
    );
  }
}
