import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../core/theme/theme_helper.dart';
import 'display_settings_controller.dart';

/// Display Settings Screen
/// Allows users to customize app appearance including themes and font sizes
class DisplaySettingsScreen extends GetView<DisplaySettingsController> {
  const DisplaySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get primary color from ThemeHelper for consistent styling
    final themeColor = ThemeHelper().primaryColor;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Calculate if we're on a small screen to adjust padding
    final bool isSmallScreen = screenHeight < 700;

    return Scaffold(
      backgroundColor: themeColor,
      body: SafeArea(
        child: Column(
          children: [
            // Gradient app bar with smooth transition to content
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ThemeHelper().getLighterShade(themeColor),
                    themeColor,
                  ],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: isSmallScreen ? 15 : 25),
                child: AppBar(
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                  title: Text(
                    'Display Settings',
                    style: ThemeHelper().appBarTitleStyle,
                  ),
                ),
              ),
            ),

            // Main content with rounded corners
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: isSmallScreen ? 15 : 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top section with tabs
                          // _buildSettingsTabs(),
                          // SizedBox(height: isSmallScreen ? 15 : 24),

                          // Live preview of settings
                          // _buildPreview(),
                          // SizedBox(height: isSmallScreen ? 15 : 24),

                          // Current settings in use
                          // _buildCurrentSettings(),
                          // SizedBox(height: isSmallScreen ? 15 : 24),

                          // Theme selector section
                          _buildThemeSelector(),
                          SizedBox(height: isSmallScreen ? 15 : 20),

                          // Custom color picker section
                          _buildCustomColorPicker(),
                          SizedBox(height: isSmallScreen ? 15 : 20),

                          // Font size control section
                          _buildFontSizeControl(),
                          SizedBox(height: isSmallScreen ? 20 : 30),

                          // Reset button at bottom
                          _buildResetButton(),
                          SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Settings tabs at the top
  Widget _buildSettingsTabs() {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: ThemeHelper().primaryColor,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: ThemeHelper().primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'Appearance',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Display',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Live preview of current theme settings
  Widget _buildPreview() {
    return Obx(() {
      // Get the color for the preview
      Color previewColor = controller.isUsingCustomColor.value
          ? controller.customColor.value
          : controller.themeColors[controller.selectedColorIndex.value].color;

      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ThemeHelper().getLighterShade(previewColor),
              previewColor,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: previewColor.withValues(alpha: 0.2),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Preview',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Nyota Invite',
              style: TextStyle(
                fontSize: controller.previewFontSize.value,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Display current settings in use
  Widget _buildCurrentSettings() {
    return Obx(() {
      String currentTheme = controller.isUsingCustomColor.value
          ? 'Custom Color'
          : controller.themeColors[controller.selectedColorIndex.value].name;

      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Settings',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Theme: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  currentTheme,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: controller.isUsingCustomColor.value
                        ? controller.customColor.value
                        : controller.themeColors[controller.selectedColorIndex.value].color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  'Font Size: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '${controller.previewFontSize.value.toStringAsFixed(0)}pt',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  /// Button to reset all display settings to default values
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
            fontSize: 14,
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

  /// Theme selector with predefined color options
  Widget _buildThemeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Theme section header with dropdown toggle
          InkWell(
            onTap: controller.toggleThemeDropdown,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.palette_outlined,
                        color: ThemeHelper().primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Predefined Themes',
                        style: TextStyle(
                          fontFamily: 'Quicksand',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  Obx(() => AnimatedRotation(
                    turns: controller.isThemeDropdownOpen.value ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey[600],
                    ),
                  )),
                ],
              ),
            ),
          ),

          // Divider
          Obx(() => Visibility(
            visible: controller.isThemeDropdownOpen.value,
            child: Divider(height: 1, color: Colors.grey[200]),
          )),

          // Expandable theme options grid
          Obx(() => AnimatedCrossFade(
            firstChild: const SizedBox(height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Grid of theme color options
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: controller.themeColors.length,
                    itemBuilder: (context, index) {
                      final theme = controller.themeColors[index];
                      return ColorOptionCard(
                        color: theme.color,
                        name: theme.name,
                        isSelected: controller.selectedColorIndex.value == index && !controller.isUsingCustomColor.value,
                        onTap: () => controller.changeTheme(index),
                      );
                    },
                  );
                },
              ),
            ),
            crossFadeState: controller.isThemeDropdownOpen.value
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          )),
        ],
      ),
    );
  }

  /// Custom color picker section
  Widget _buildCustomColorPicker() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Custom color section header
          InkWell(
            onTap: controller.toggleColorPickerDropdown,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.colorize,
                        color: ThemeHelper().primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Custom Theme Color',
                        style: TextStyle(
                          fontFamily: 'Quicksand',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  Obx(() => AnimatedRotation(
                    turns: controller.isColorPickerOpen.value ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey[600],
                    ),
                  )),
                ],
              ),
            ),
          ),

          // Divider
          Obx(() => Visibility(
            visible: controller.isColorPickerOpen.value,
            child: Divider(height: 1, color: Colors.grey[200]),
          )),

          // Expandable color picker
          Obx(() => AnimatedCrossFade(
            firstChild: const SizedBox(height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Currently selected custom color preview
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: controller.customColor.value,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade300),
                            boxShadow: [
                              BoxShadow(
                                color: controller.customColor.value.withValues(alpha: 0.3),
                                blurRadius: 6,
                                spreadRadius: 1,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selected Color',
                                style: TextStyle(
                                  fontFamily: 'Quicksand',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                colorToHex(controller.customColor.value, includeHashSign: true),
                                style: TextStyle(
                                  fontFamily: 'Quicksand',
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Apply custom color button
                        ElevatedButton(
                          onPressed: controller.applyCustomColor,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.customColor.value,
                            foregroundColor: ThemeHelper().getContrastColor(controller.customColor.value),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            elevation: 0,
                          ),
                          child: const Text('Apply'),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Color picker widget
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: ColorPicker(
                      pickerColor: controller.customColor.value,
                      onColorChanged: controller.updateCustomColor,
                      enableAlpha: false,
                      labelTypes: const [],
                      pickerAreaHeightPercent: 0.85,
                      displayThumbColor: true,
                      portraitOnly: true,
                      hexInputBar: true,
                      pickerAreaBorderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: controller.isColorPickerOpen.value
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          )),
        ],
      ),
    );
  }

  /// Font size control section with preview
  Widget _buildFontSizeControl() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Font size header
            Row(
              children: [
                Icon(
                  Icons.text_fields,
                  color: ThemeHelper().primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Font Size',
                  style: TextStyle(
                    fontFamily: 'Quicksand',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                // Current font size display
                Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Text(
                    '${controller.previewFontSize.value.toStringAsFixed(0)}pt',
                    style: TextStyle(
                      fontFamily: 'Quicksand',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ThemeHelper().primaryColor,
                    ),
                  ),
                )),
              ],
            ),
            const SizedBox(height: 20),

            // Custom slider for font size with labels
            Row(
              children: [
                Text(
                  'Small',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomFontSlider(
                    value: controller.previewFontSize,
                    onChanged: controller.updatePreviewFontSize,
                    onChangeEnd: (value) => controller.applyFontSizeChanges(),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Large',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),

            // const SizedBox(height: 12),

            // Font size samples with different sizes
            // Center(
            //   child: Wrap(
            //     spacing: 16,
            //     runSpacing: 12,
            //     alignment: WrapAlignment.center,
            //     children: [
            //       _buildFontSizeExample(12, 'Small'),
            //       _buildFontSizeExample(16, 'Medium'),
            //       _buildFontSizeExample(20, 'Large'),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  // Font size example item
  // Widget _buildFontSizeExample(double size, String label) {
  //   return Obx(() {
  //     // Get current selected color
  //     Color textColor = controller.isUsingCustomColor.value
  //         ? controller.customColor.value
  //         : controller.themeColors[controller.selectedColorIndex.value].color;
  //
  //     // Determine if this size is closest to current selection
  //     bool isHighlighted = (controller.previewFontSize.value - size).abs() < 2;
  //
  //     return Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //       decoration: BoxDecoration(
  //         color: isHighlighted ? textColor.withValues(alpha: 0.1) : Colors.transparent,
  //         borderRadius: BorderRadius.circular(8),
  //         border: isHighlighted ? Border.all(color: textColor) : null,
  //       ),
  //       child: Column(
  //         children: [
  //           Text(
  //             'Aa',
  //             style: TextStyle(
  //               fontSize: size,
  //               fontFamily: 'Quicksand',
  //               fontWeight: FontWeight.w600,
  //               color: textColor,
  //             ),
  //           ),
  //           const SizedBox(height: 4),
  //           Text(
  //             label,
  //             style: TextStyle(
  //               fontSize: 10,
  //               color: isHighlighted ? textColor : Colors.grey[600],
  //               fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.normal,
  //             ),
  //           ),
  //         ],
  //       ),
  //     );
  //   });
  // }
}

/// Widget to display a theme color option
class ColorOptionCard extends StatelessWidget {
  final Color color;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const ColorOptionCard({
    super.key,
    required this.color,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Color swatch
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                border: isSelected
                    ? Border.all(color: Colors.black, width: 2)
                    : Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: isSelected
                  ? Center(
                child: Icon(
                  Icons.check,
                  color: ThemeHelper().getContrastColor(color),
                  size: 24,
                ),
              )
                  : null,
            ),
            const SizedBox(height: 6),
            // Theme name
            SizedBox(
              width: 70,
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Quicksand',
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? color : Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom font size slider with interactive thumb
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
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(241, 235, 255, 1),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Obx(() => SliderTheme(
            data: SliderThemeData(
              trackHeight: 8,
              activeTrackColor: ThemeHelper().primaryColor.withValues(alpha: 0.5),
              inactiveTrackColor: const Color.fromRGBO(241, 235, 255, 1),
              thumbColor: Colors.white,
              overlayColor: ThemeHelper().primaryColor.withValues(alpha: 0.2),
              thumbShape: CustomSliderThumbShape(
                fontSize: value.value,
                themeColor: ThemeHelper().primaryColor,
              ),
            ),
            child: Slider(
              value: value.value,
              min: 10.0,
              max: 20.0,
              divisions: 8, // More precise control
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          )),
        ],
      ),
    );
  }
}

/// Custom thumb shape for font size slider
class CustomSliderThumbShape extends SliderComponentShape {
  final double fontSize;
  final Color themeColor;

  CustomSliderThumbShape({required this.fontSize, required this.themeColor});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(28, 28);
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

    // Draw shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(center.translate(0, 1), 14, shadowPaint);

    // Draw outer glow
    final glowPaint = Paint()
      ..color = themeColor.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center, 16, glowPaint);

    // Draw the circular thumb container
    final paint = Paint()
      ..color = themeColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 14, paint);

    // Draw white inner circle
    final innerCirclePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 10, innerCirclePaint);

    // Draw the font size text
    final textSpan = TextSpan(
      text: fontSize.toStringAsFixed(0),
      style: TextStyle(
        color: themeColor,
        fontSize: 11,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w700,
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