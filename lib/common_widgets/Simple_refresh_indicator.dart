// lib/common_widgets/simple_refresh_indicator.dart
import 'package:flutter/material.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';

class SimpleRefreshIndicator extends StatelessWidget {
  final Widget child;
  final RefreshCallback onRefresh;
  final String? lastRefreshedText;

  const SimpleRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.lastRefreshedText,
  });

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();

    return Column(
      children: [
        // Last refreshed text if provided
        if (lastRefreshedText != null && lastRefreshedText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
            child: Center(
              child: Text(
                '',
                style: TextStyle(
                  fontSize: 1,
                  color: Colors.grey[600],
                  fontFamily: 'Quicksand',
                ),
              ),
            ),
          ),
        // Main content with standard RefreshIndicator
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            color: themeHelper.primaryColor,
            backgroundColor: Colors.white,
            // Custom decoration for the refresh indicator
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}