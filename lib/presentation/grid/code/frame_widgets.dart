import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/theme_helper.dart';
import '../controller.dart';


class BasicFramesGrid extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;
  final bool isMobile;
  final bool isTablet;

  const BasicFramesGrid({
    super.key,
    required this.controller,
    required this.themeHelper,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final frames = ['None', 'Classic', 'Modern', 'Polaroid'];
    final crossAxisCount = isMobile ? 2 : isTablet ? 3 : 4;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: isMobile ? 3 : 4,
        mainAxisSpacing: isMobile ? 3 : 4,
        childAspectRatio: isMobile ? 2.2 : isTablet ? 2.4 : 2.6,
      ),
      itemCount: frames.length,
      itemBuilder: (context, index) {
        return FrameButton(
          frameType: frames[index],
          controller: controller,
          themeHelper: themeHelper,
          isMobile: isMobile,
          isTablet: isTablet,
        );
      },
    );
  }
}

class ProfessionalFramesGrid extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;
  final bool isMobile;
  final bool isTablet;

  const ProfessionalFramesGrid({
    super.key,
    required this.controller,
    required this.themeHelper,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final frames = ['Gold Luxury', 'Metal Chrome', 'Wood Texture', 'Minimalist'];
    final crossAxisCount = isMobile ? 2 : isTablet ? 3 : 4;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: isMobile ? 3 : 4,
        mainAxisSpacing: isMobile ? 3 : 4,
        childAspectRatio: isMobile ? 2.2 : isTablet ? 2.4 : 2.6,
      ),
      itemCount: frames.length,
      itemBuilder: (context, index) {
        return FrameButton(
          frameType: frames[index],
          controller: controller,
          themeHelper: themeHelper,
          isMobile: isMobile,
          isTablet: isTablet,
        );
      },
    );
  }
}

class ArtisticFramesGrid extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;
  final bool isMobile;
  final bool isTablet;

  const ArtisticFramesGrid({
    super.key,
    required this.controller,
    required this.themeHelper,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final frames = ['Vintage', 'Film Strip', 'Sketch', 'Neon Glow', 'Art Deco'];
    final crossAxisCount = isMobile ? 2 : isTablet ? 3 : 4;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: isMobile ? 3 : 4,
        mainAxisSpacing: isMobile ? 3 : 4,
        childAspectRatio: isMobile ? 2.2 : isTablet ? 2.4 : 2.6,
      ),
      itemCount: frames.length,
      itemBuilder: (context, index) {
        return FrameButton(
          frameType: frames[index],
          controller: controller,
          themeHelper: themeHelper,
          isMobile: isMobile,
          isTablet: isTablet,
        );
      },
    );
  }
}

class FrameButton extends StatelessWidget {
  final String frameType;
  final NyotaGridController controller;
  final ThemeHelper themeHelper;
  final bool isMobile;
  final bool isTablet;

  const FrameButton({
    super.key,
    required this.frameType,
    required this.controller,
    required this.themeHelper,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.frameType.value == frameType;
      return GestureDetector(
        onTap: () => controller.applyFrame(frameType),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? themeHelper.primaryColor
                : themeHelper.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(isMobile ? 4 : 6),
            border: Border.all(
              color: isSelected ? themeHelper.primaryColor : Colors.grey,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Container(
                width: isMobile ? 20 : isTablet ? 22 : 24,
                height: isMobile ? 12 : isTablet ? 14 : 16,
                decoration: BoxDecoration(
                  border: _getFramePreviewBorder(frameType),
                  borderRadius: BorderRadius.circular(1),
                ),
                child: _getFramePreviewContent(frameType),
              ),
              
              SizedBox(height: isMobile ? 2 : 3),
              

              Text(
                frameType,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey,
                  fontSize: isMobile ? 6 : isTablet ? 7 : 8,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    });
  }

  Border? _getFramePreviewBorder(String frameType) {
    switch (frameType) {
      case 'Classic':
        return Border.all(color: Colors.brown, width: 1.5);
      case 'Modern':
        return Border.all(color: Colors.grey, width: 1);
      case 'Vintage':
        return Border.all(color: const Color(0xFFD4AF37), width: 1.5);
      case 'Film Strip':
        return Border.all(color: Colors.black, width: 1.5);
      case 'Gold Luxury':
        return Border.all(color: const Color(0xFFFFD700), width: 1.5);
      case 'Neon Glow':
        return Border.all(color: Colors.cyan, width: 1);
      default:
        return null;
    }
  }

  Widget _getFramePreviewContent(String frameType) {
    switch (frameType) {
      case 'None':
        return Container(color: Colors.grey[600]);
      case 'Polaroid':
        return Container(
          color: Colors.white,
          child: Column(
            children: [
              Expanded(flex: 3, child: Container(color: Colors.grey[300])),
              Expanded(flex: 1, child: Container(color: Colors.white)),
            ],
          ),
        );
      case 'Film Strip':
        return Container(
          color: Colors.black,
          child: Column(
            children: [
              Container(height: 1, color: Colors.black),
              Expanded(child: Container(color: Colors.grey[700])),
              Container(height: 1, color: Colors.black),
            ],
          ),
        );
      default:
        return Container(color: Colors.grey[400]);
    }
  }
}






































































































































































class ResponsiveFrameButton extends StatelessWidget {
  final String frameType;
  final NyotaGridController controller;
  final ThemeHelper themeHelper;
  final bool isMobile;
  final bool isTablet;

  const ResponsiveFrameButton({
    super.key,
    required this.frameType,
    required this.controller,
    required this.themeHelper,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.frameType.value == frameType;
      return GestureDetector(
        onTap: () => controller.applyFrame(frameType),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? themeHelper.primaryColor
                : themeHelper.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
            border: Border.all(
              color: isSelected ? themeHelper.primaryColor : Colors.grey,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isMobile
                    ? 30
                    : isTablet
                        ? 35
                        : 40,
                height: isMobile
                    ? 20
                    : isTablet
                        ? 24
                        : 28,
                decoration: BoxDecoration(
                  border: _getFramePreviewBorder(frameType),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: _getFramePreviewContent(frameType, isMobile),
              ),
              SizedBox(height: isMobile ? 4 : 6),
              Text(
                frameType,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey,
                  fontSize: isMobile
                      ? 8
                      : isTablet
                          ? 9
                          : 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    });
  }


  Border? _getFramePreviewBorder(String frameType) {
    switch (frameType) {
      case 'Classic':
        return Border.all(color: Colors.brown, width: 2);
      case 'Modern':
        return Border.all(color: Colors.grey, width: 1);
      case 'Vintage':
        return Border.all(color: const Color(0xFFD4AF37), width: 3);
      case 'Film Strip':
        return Border.all(color: Colors.black, width: 2);
      case 'Gold Luxury':
        return Border.all(color: const Color(0xFFFFD700), width: 2);
      case 'Neon Glow':
        return Border.all(color: Colors.cyan, width: 1);
      default:
        return null;
    }
  }


  Widget _getFramePreviewContent(String frameType, bool isMobile) {
    switch (frameType) {
      case 'None':
        return Container(color: Colors.grey[600]);
      case 'Polaroid':
        return Container(
          color: Colors.white,
          child: Column(
            children: [
              Expanded(flex: 3, child: Container(color: Colors.grey[300])),
              Expanded(flex: 1, child: Container(color: Colors.white)),
            ],
          ),
        );
      case 'Film Strip':
        return Container(
          color: Colors.black,
          child: Column(
            children: [
              Container(height: 2, color: Colors.black),
              Expanded(child: Container(color: Colors.grey[700])),
              Container(height: 2, color: Colors.black),
            ],
          ),
        );
      default:
        return Container(color: Colors.grey[400]);
    }
  }
}



















































































































































































class ResponsiveFrameControls extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;
  final bool isMobile;
  final bool isTablet;

  const ResponsiveFrameControls({
    super.key,
    required this.controller,
    required this.themeHelper,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => controller.frameType.value != 'None'
          ? Container(
              padding: EdgeInsets.all(isMobile ? 8 : 12),
              decoration: BoxDecoration(
                color: themeHelper.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildResponsiveSlider(
                    'Frame Thickness',
                    controller.frameThickness.value,
                    5.0,
                    50.0,
                    (value) => controller.updateFrameThickness(value),
                    isMobile,
                    isTablet,
                  ),
                  SizedBox(height: isMobile ? 6 : 8),
                  _buildResponsiveSlider(
                    'Frame Opacity',
                    controller.frameOpacity.value,
                    0.0,
                    1.0,
                    (value) => controller.updateFrameOpacity(value),
                    isMobile,
                    isTablet,
                    showPercentage: true,
                  ),
                  SizedBox(height: isMobile ? 8 : 10),
                  Text(
                    'Frame Color',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 10 : 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isMobile ? 4 : 6),
                  Wrap(
                    spacing: isMobile ? 3 : 4,
                    runSpacing: isMobile ? 3 : 4,
                    children: [
                      Colors.brown,
                      Colors.black,
                      Colors.white,
                      Colors.grey,
                      Colors.amber,
                      Colors.orange,
                      themeHelper.primaryColor,
                      Colors.red,
                      Colors.blue,
                      Colors.green,
                      Colors.purple,
                      Colors.pink,
                    ].map((color) {
                      return GestureDetector(
                        onTap: () => controller.updateFrameColor(color),
                        child: Container(
                          width: isMobile ? 18 : isTablet ? 20 : 22,
                          height: isMobile ? 18 : isTablet ? 20 : 22,
                          decoration: BoxDecoration(
                            color: color,
                            border: Border.all(
                              color: controller.frameColor.value == color
                                  ? themeHelper.primaryColor
                                  : Colors.grey,
                              width: controller.frameColor.value == color ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(
                              isMobile ? 9 : isTablet ? 10 : 11,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            )
          : Container(
              padding: EdgeInsets.all(isMobile ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_frames,
                    color: Colors.grey,
                    size: isMobile ? 20 : 24,
                  ),
                  SizedBox(height: isMobile ? 4 : 6),
                  Text(
                    'Select a frame from the tabs above to customize its appearance',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: isMobile ? 8 : 9,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildResponsiveSlider(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
    bool isMobile,
    bool isTablet, {
    bool showPercentage = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 9 : 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: themeHelper.primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                showPercentage
                    ? '${(value * 100).round()}%'
                    : value.toStringAsFixed(1),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 7 : 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 2 : 3),
        SizedBox(
          height: isMobile ? 18 : 22,
          child: SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: themeHelper.primaryColor,
              inactiveTrackColor: Colors.grey[700],
              thumbColor: themeHelper.primaryColor,
              overlayColor: themeHelper.primaryColor.withValues(alpha: 0.2),
              trackHeight: isMobile ? 2.0 : 3.0,
              thumbShape: RoundSliderThumbShape(
                enabledThumbRadius: isMobile ? 5.0 : 6.0,
              ),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}