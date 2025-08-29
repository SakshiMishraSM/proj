import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/theme_helper.dart';
import '../controller.dart';

class ModeSelectionUtils {
  static void showComingSoon(String feature, ThemeHelper themeHelper) {
    Get.snackbar(
      'Coming Soon',
      '$feature mode will be available in the next update!',
      backgroundColor: themeHelper.primaryColor,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.schedule, color: Colors.white),
      snackPosition: SnackPosition.TOP,
    );
  }
}

class ModeSelectionWidget extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;

  const ModeSelectionWidget({
    super.key,
    required this.controller,
    required this.themeHelper,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [themeHelper.gradientStartColor, themeHelper.primaryColor],
        ),
      ),
      child: SafeArea(
        child: Obx(
          () => controller.isMobile.value
              ? MobileModeSelectionWidget(
                  controller: controller,
                  themeHelper: themeHelper,
                )
              : DesktopModeSelectionWidget(
                  controller: controller,
                  themeHelper: themeHelper,
                ),
        ),
      ),
    );
  }
}

class MobileModeSelectionWidget extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;

  const MobileModeSelectionWidget({
    super.key,
    required this.controller,
    required this.themeHelper,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              GestureDetector(
                  onTap: (){
                    Get.back();
                  },child: Align(
                child: Icon(Icons.arrow_back),
                alignment: Alignment.centerLeft,
              )),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      themeHelper.primaryColor,
                      themeHelper.getLighterShade(themeHelper.primaryColor)
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.grid_view,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Collage',
                style: TextStyle(
                  fontSize: themeHelper.headlineSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontFamily: 'Quicksand',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Create stunning photo collages',
                style: TextStyle(
                  fontSize: themeHelper.bodyTextSize,
                  color: Colors.black,
                  fontFamily: 'Quicksand',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ModeCardWidget(
                  title: 'Grid',
                  subtitle: 'Classic collage with smart layouts',
                  icon: Icons.grid_view,
                  gradient: LinearGradient(
                    colors: [
                      themeHelper.primaryColor,
                      themeHelper.getLighterShade(themeHelper.primaryColor)
                    ],
                  ),
                  onTap: controller.selectGridMode,
                  isMobile: true,
                  themeHelper: themeHelper,
                ),
                const SizedBox(height: 12),
                ModeCardWidget(
                  title: 'AI Blend',
                  subtitle: 'Seamless photo blending with AI',
                  icon: Icons.auto_awesome,
                  gradient: LinearGradient(
                    colors: [
                      themeHelper.primaryColor.withValues(alpha: 0.8),
                      themeHelper.primaryColor
                    ],
                  ),







                  onTap: () => ModeSelectionUtils.showComingSoon(
                      'AI Blend', themeHelper),

                  isMobile: true,
                  themeHelper: themeHelper,
                ),
                const SizedBox(height: 12),
                ModeCardWidget(
                  title: 'Stitch',
                  subtitle: 'Scroll-like arrangements',
                  icon: Icons.view_column,
                  gradient: LinearGradient(
                    colors: [
                      themeHelper.primaryColor.withValues(alpha: 0.6),
                      themeHelper.primaryColor.withValues(alpha: 0.8)
                    ],
                  ),
                  onTap: () =>
                      ModeSelectionUtils.showComingSoon('Stitch', themeHelper),
                  isMobile: true,
                  themeHelper: themeHelper,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DesktopModeSelectionWidget extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;

  const DesktopModeSelectionWidget({
    super.key,
    required this.controller,
    required this.themeHelper,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isCompact = constraints.maxWidth < 900;
        bool isVeryCompact = constraints.maxWidth < 600;

        return Column(
          children: [
            Container(
              padding: EdgeInsets.all(isVeryCompact ? 16 : 20),
              child: Column(
                children: [
                  Container(
                    width: isVeryCompact ? 60 : 80,
                    height: isVeryCompact ? 60 : 80,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          themeHelper.primaryColor,
                          themeHelper.getLighterShade(themeHelper.primaryColor)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(
                        isVeryCompact ? 15 : 20,
                      ),
                    ),
                    child: Icon(
                      Icons.grid_view,
                      color: Colors.white,
                      size: isVeryCompact ? 30 : 40,
                    ),
                  ),
                  SizedBox(height: isVeryCompact ? 12 : 16),
                  Text(
                    'Collage Maker',
                    style: TextStyle(
                      fontSize: isVeryCompact
                          ? themeHelper.headlineSize
                          : themeHelper.headlineSize * 1.3,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Quicksand',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: isVeryCompact ? 6 : 8),
                  Text(
                    'Professional photo collages with advanced editing tools',
                    style: TextStyle(
                      fontSize: isVeryCompact
                          ? themeHelper.bodyTextSize
                          : themeHelper.sectionTitleSize,
                      color: Colors.white70,
                      fontFamily: 'Quicksand',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.all(isVeryCompact ? 12 : 20),
                child: isCompact
                    ? CompactLayoutWidget(
                        controller: controller,
                        themeHelper: themeHelper,
                        isVeryCompact: isVeryCompact,
                      )
                    : WideLayoutWidget(
                        controller: controller,
                        themeHelper: themeHelper,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class WideLayoutWidget extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;

  const WideLayoutWidget({
    super.key,
    required this.controller,
    required this.themeHelper,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: ModeCardWidget(
            title: 'Grid',
            subtitle:
                'Classic collage with square/rectangular layout\n• Smart template switching\n• Advanced border controls\n• Professional layouts',
            icon: Icons.grid_view,
            gradient: LinearGradient(
              colors: [
                themeHelper.primaryColor,
                themeHelper.getLighterShade(themeHelper.primaryColor)
              ],
            ),
            onTap: controller.selectGridMode,
            isMobile: false,
            themeHelper: themeHelper,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: ModeCardWidget(
            title: 'AI Blend',
            subtitle: 'Seamless photo blending with AI',
            icon: Icons.auto_awesome,
            gradient: LinearGradient(
              colors: [
                themeHelper.primaryColor.withValues(alpha: 0.8),
                themeHelper.primaryColor
              ],
            ),





            onTap: () =>
                ModeSelectionUtils.showComingSoon('AI Blend', themeHelper),

            isMobile: false,
            themeHelper: themeHelper,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: ModeCardWidget(
            title: 'Stitch',
            subtitle:
                'Vertical or horizontal scroll layouts\n• Filmstrip style\n• Story telling\n• Social media ready',
            icon: Icons.view_column,
            gradient: LinearGradient(
              colors: [
                themeHelper.primaryColor.withValues(alpha: 0.6),
                themeHelper.primaryColor.withValues(alpha: 0.8)
              ],
            ),
            onTap: () =>
                ModeSelectionUtils.showComingSoon('Stitch', themeHelper),
            isMobile: false,
            themeHelper: themeHelper,
          ),
        ),
      ],
    );
  }
}

class CompactLayoutWidget extends StatelessWidget {
  final NyotaGridController controller;
  final ThemeHelper themeHelper;
  final bool isVeryCompact;

  const CompactLayoutWidget({
    super.key,
    required this.controller,
    required this.themeHelper,
    required this.isVeryCompact,
  });

  @override
  Widget build(BuildContext context) {
    if (isVeryCompact) {
      return SingleChildScrollView(
        child: Column(
          children: [
            ModeCardWidget(
              title: 'Grid',
              subtitle:
                  'Classic collage with square/rectangular layout\n• Smart template switching\n• Advanced border controls\n• Professional layouts',
              icon: Icons.grid_view,
              gradient: LinearGradient(
                colors: [
                  themeHelper.primaryColor,
                  themeHelper.getLighterShade(themeHelper.primaryColor)
                ],
              ),
              onTap: controller.selectGridMode,
              isMobile: true,
              themeHelper: themeHelper,
            ),
            const SizedBox(height: 16),
            ModeCardWidget(
              title: 'AI Blend',
              subtitle: 'Seamless photo blending with AI',
              icon: Icons.auto_awesome,
              gradient: LinearGradient(
                colors: [
                  themeHelper.primaryColor.withValues(alpha: 0.8),
                  themeHelper.primaryColor
                ],
              ),







              onTap: () =>
                  ModeSelectionUtils.showComingSoon('AI Blend', themeHelper),

              isMobile: true,
              themeHelper: themeHelper,
            ),
            const SizedBox(height: 16),
            ModeCardWidget(
              title: 'Stitch',
              subtitle:
                  'Vertical or horizontal scroll layouts\n• Filmstrip style\n• Story telling\n• Social media ready',
              icon: Icons.view_column,
              gradient: LinearGradient(
                colors: [
                  themeHelper.primaryColor.withValues(alpha: 0.6),
                  themeHelper.primaryColor.withValues(alpha: 0.8)
                ],
              ),
              onTap: () =>
                  ModeSelectionUtils.showComingSoon('Stitch', themeHelper),
              isMobile: true,
              themeHelper: themeHelper,
            ),
          ],
        ),
      );
    } else {
      return SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ModeCardWidget(
                    title: 'Grid',
                    subtitle:
                        'Classic collage with square/rectangular layout\n• Smart template switching\n• Advanced border controls\n• Professional layouts',
                    icon: Icons.grid_view,
                    gradient: LinearGradient(
                      colors: [
                        themeHelper.primaryColor,
                        themeHelper.getLighterShade(themeHelper.primaryColor)
                      ],
                    ),
                    onTap: controller.selectGridMode,
                    isMobile: false,
                    themeHelper: themeHelper,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ModeCardWidget(
                    title: 'AI Blend',
                    subtitle: 'Seamless photo blending with AI',
                    icon: Icons.auto_awesome,
                    gradient: LinearGradient(
                      colors: [
                        themeHelper.primaryColor.withValues(alpha: 0.8),
                        themeHelper.primaryColor
                      ],
                    ),







                    onTap: () => ModeSelectionUtils.showComingSoon(
                        'AI Blend', themeHelper),
                    isMobile: false,
                    themeHelper: themeHelper,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ModeCardWidget(
                    title: 'Stitch',
                    subtitle:
                        'Vertical or horizontal scroll layouts\n• Filmstrip style\n• Story telling\n• Social media ready',
                    icon: Icons.view_column,
                    gradient: LinearGradient(
                      colors: [
                        themeHelper.primaryColor.withValues(alpha: 0.6),
                        themeHelper.primaryColor.withValues(alpha: 0.8)
                      ],
                    ),
                    onTap: () => ModeSelectionUtils.showComingSoon(
                        'Stitch', themeHelper),
                    isMobile: false,
                    themeHelper: themeHelper,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(child: SizedBox()), // Empty space for alignment
              ],
            ),
          ],
        ),
      );
    }
  }
}

class ModeCardWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;
  final bool isMobile;
  final ThemeHelper themeHelper;

  const ModeCardWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
    required this.isMobile,
    required this.themeHelper,
  });

  @override
  Widget build(BuildContext context) {
    final cardWidth = isMobile ? double.infinity : 300.0;
    final cardHeight = isMobile ? 80.0 : 200.0;

    return SizedBox(
      width: cardWidth,
      height: cardHeight,
      child: Card(
        elevation: 8,
        color: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 12 : 20),
                child: isMobile
                    ? Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, color: Colors.white, size: 25),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: themeHelper.sectionTitleSize,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: 'Quicksand',
                                  ),
                                ),
                                Text(
                                  subtitle.split('\n')[0],
                                  style: TextStyle(
                                    fontSize: themeHelper.smallTextSize,
                                    color: Colors.white70,
                                    fontFamily: 'Quicksand',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: Colors.white, size: 30),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: themeHelper.headlineSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'Quicksand',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: themeHelper.smallTextSize,
                                color: Colors.white70,
                                height: 1.4,
                                fontFamily: 'Quicksand',
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
