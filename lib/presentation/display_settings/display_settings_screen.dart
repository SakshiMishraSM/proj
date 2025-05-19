import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import 'display_settings_controller.dart';

class DisplaySettingsScreen extends GetView<DisplaySettingsController> {
  const DisplaySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeColor = ThemeHelper().primaryColor;

    return Scaffold(
      backgroundColor: themeColor,
      body: Column(
        children: [
          // Gradient app bar
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFDFD3FE),
                  themeColor,
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: AppBar(
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                  title: Text(
                    'Display Setting',
                    style: ThemeHelper().appBarTitleStyle,
                  ),
                  actions: [
                    // Reset to defaults button in app bar
                    IconButton(
                      icon: const Icon(Icons.settings_backup_restore, color: Colors.white),
                      onPressed: controller.resetToDefaults,
                      tooltip: "Reset to defaults",
                    ),
                    // No longer need the Apply changes button since changes apply immediately
                  ],
                ),
              ),
            ),
          ),

          // Main content with rounded corners
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.all(20.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Theme selector (first as requested)
                            _buildThemeSelector(),

                            SizedBox(height: 24.v),

                            // Font size control
                            _buildFontSizeControl(),

                            SizedBox(height: 40.v),

                            // Alternative reset button at bottom
                            _buildResetButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return Center(
      child: TextButton.icon(
        onPressed: controller.resetToDefaults,
        icon: Icon(
          Icons.restart_alt,
          size: 18,
          color: ThemeHelper().primaryColor,
        ),
        label: Text(
          'Reset to Defaults',
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontSize: ThemeHelper().smallTextSize,
            fontWeight: FontWeight.w600,
            color: ThemeHelper().primaryColor,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: ThemeHelper().primaryColor),
          ),
          backgroundColor: Colors.transparent,
        ),
      ),
    );
  }

  Widget _buildThemeSelector() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: controller.toggleDropdown,
          child: Container(
            padding: EdgeInsets.all(16.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Change Themes',
                  style: TextStyle(
                    fontFamily: 'Quicksand',
                    fontSize: ThemeHelper().fontSize,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Obx(() => AnimatedRotation(
                  turns: controller.isDropdownOpen.value ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_down),
                )),
              ],
            ),
          ),
        ),
        Obx(() => AnimatedCrossFade(
          firstChild: Container(height: 0),
          secondChild: SizedBox(
            height: 120.v,
            child: SingleChildScrollView(
              controller: controller.colorScrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  ...controller.themeColors.asMap().entries.map((entry) {
                    int idx = entry.key;
                    ThemeOption theme = entry.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ColorOption(
                        color: theme.color,
                        name: theme.name,
                        isSelected: controller.selectedColorIndex.value == idx,
                        onTap: () => controller.changeTheme(idx),
                      ),
                    );
                  }),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
          crossFadeState: controller.isDropdownOpen.value
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        )),
      ],
    );
  }

  Widget _buildFontSizeControl() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Font Size',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: ThemeHelper().fontSize,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            // Show current font size
            Obx(() => Text(
              'Current: ${controller.previewFontSize.value.toStringAsFixed(0)}pt',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: ThemeHelper().smallTextSize,
                color: Colors.grey[600],
              ),
            )),
          ],
        ),
        SizedBox(height: 20.v),
        CustomFontSlider(
          value: controller.previewFontSize,
          onChanged: controller.updatePreviewFontSize,
          onChangeEnd: (value) => controller.applyFontSizeChanges(),
        ),
        SizedBox(height: 40.v),
        Center(
          child: Obx(() => Text(
            'Nyota Invite',
            style: TextStyle(
              fontSize: controller.previewFontSize.value,
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.w600,
              color: controller.themeColors[controller.selectedColorIndex.value].color,
            ),
          )),
        ),
      ],
    );
  }
}

class ColorOption extends StatelessWidget {
  final Color color;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const ColorOption({
    super.key,
    required this.color,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: isSelected
                  ? Border.all(color: Colors.black, width: 2)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 50,
          child: Text(
            name,
            style: TextStyle(
              fontSize: ThemeHelper().smallTextSize,
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class CustomFontSlider extends StatelessWidget {
  final RxDouble value;
  final Function(double) onChanged;
  final Function(double)? onChangeEnd;

  const CustomFontSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 11.5,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(241, 235, 255, 1),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Obx(() => SliderTheme(
            data: SliderThemeData(
              trackHeight: 11.5,
              activeTrackColor: const Color.fromRGBO(241, 235, 255, 1),
              inactiveTrackColor: const Color.fromRGBO(241, 235, 255, 1),
              thumbColor: Colors.white,
              overlayColor: ThemeHelper().primaryColor.withOpacity(0.2),
              thumbShape: CustomSliderThumbShape(
                fontSize: value.value,
                themeColor: ThemeHelper().primaryColor,
              ),
            ),
            child: Slider(
              value: value.value,
              min: 10.0,
              max: 36.0,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          )),
        ],
      ),
    );
  }
}

class CustomSliderThumbShape extends SliderComponentShape {
  final double fontSize;
  final Color themeColor;

  CustomSliderThumbShape({required this.fontSize, required this.themeColor});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(24.77, 24);
  }

  @override
  void paint(
      PaintingContext context,
      Offset center, {
        required Animation<double> activationAnimation,
        required Animation<double> enableAnimation,
        required bool isDiscrete,
        required TextPainter labelPainter,
        required RenderBox parentBox,
        required SliderThemeData sliderTheme,
        required TextDirection textDirection,
        required double textScaleFactor,
        required double value,
        required Size sizeWithOverflow,
      }) {
    final Canvas canvas = context.canvas;

    // Draw the circular thumb container
    final paint = Paint()
      ..color = themeColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 12.39, paint); // Radius set to 12.39px

    // Draw the font size text
    final textSpan = TextSpan(
      text: fontSize.toStringAsFixed(0),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w600,
      ),
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    textPainter.layout();
    final textCenter = Offset(
      center.dx - textPainter.width / 2,
      center.dy - textPainter.height / 2,
    );
    textPainter.paint(canvas, textCenter);
  }
}