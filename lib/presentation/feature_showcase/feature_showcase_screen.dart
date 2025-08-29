import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nyota_user/common_widgets/feature_showcase_carousel.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'feature_showcase_controller.dart';

class FeatureShowcaseScreen extends GetView<FeatureShowcaseController> {
  const FeatureShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeHelper themeHelper = ThemeHelper();

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: FeatureShowcaseCarousel(
              autoPlay: true,
              autoPlayInterval: 3000, // 3 seconds
              onSkip: () {
                controller.onSkipTapped();
              },
              onPageChanged: (index) {
                controller.onPageChanged(index);
              },
            ),
          ),
        ),
      ),
    );
  }
}