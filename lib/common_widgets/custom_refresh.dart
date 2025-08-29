// lib/common_widgets/custom_refresh_indicator.dart
// ignore_for_file: unused_import

import 'package:flutter/material.dart' hide RefreshCallback;
import 'package:flutter/cupertino.dart';
import 'dart:math' as math;
import 'package:nyota_user/core/theme/theme_helper.dart';

class NyotaRefreshIndicator extends StatefulWidget {
  final Widget child;
  final RefreshCallback onRefresh;
  final Color? color;
  final double displacement;
  final String? lastRefreshedText;

  const NyotaRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
    this.displacement = 40.0,
    this.lastRefreshedText,
  });

  @override
  State<NyotaRefreshIndicator> createState() => _NyotaRefreshIndicatorState();
}

class _NyotaRefreshIndicatorState extends State<NyotaRefreshIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final themeHelper = ThemeHelper();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use Flutter's standard RefreshIndicator instead of a custom implementation
    // This is more stable and less likely to cause rendering errors
    return RefreshIndicator(
      onRefresh: () async {
        // Start animation during refresh
        _controller.repeat();

        try {
          // Perform the actual refresh operation
          await widget.onRefresh();
        } finally {
          // Stop animation when complete
          _controller.stop();
          _controller.reset();
        }
      },
      displacement: widget.displacement,
      backgroundColor: Colors.white,
      color: themeHelper.primaryColor,
      strokeWidth: 2.0,
      triggerMode: RefreshIndicatorTriggerMode.onEdge,
      child: Column(
        children: [
          // Last refreshed text if provided
          if (widget.lastRefreshedText != null && widget.lastRefreshedText!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
              child: Center(
                child: Text(
                  widget.lastRefreshedText!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontFamily: 'Quicksand',
                  ),
                ),
              ),
            ),
          // Main content
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}