import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';

class DisplaySettingsController extends GetxController {
  final ScrollController colorScrollController = ScrollController();

  // Default values
  static const double DEFAULT_FONT_SIZE = 16.0;
  static const String DEFAULT_THEME_KEY = 'default_purple';
  static const int DEFAULT_COLOR_INDEX = 0; // Assuming the first theme is default

  // Observable states
  final RxDouble previewFontSize = 16.0.obs;
  final RxDouble savedFontSize = 16.0.obs;
  final RxBool isDropdownOpen = true.obs;
  final RxInt selectedColorIndex = 0.obs;
  final RxInt savedColorIndex = 0.obs;
  final RxBool hasChanges = false.obs;
  final RxBool isProcessing = false.obs;

  // Theme options
  final List<ThemeOption> themeColors = [
    ThemeOption(name: 'Nyota Purple', color: const Color(0xFF8C74EB), themeKey: 'nyota_purple'),
    ThemeOption(name: 'Bright Green', color: const Color(0xFF3BAB2E), themeKey: 'bright_green'),
    ThemeOption(name: 'Bright Orange', color: const Color(0xFFFF9533), themeKey: 'bright_orange'),
    ThemeOption(name: 'Deep Blue', color: const Color(0xFF0047AB), themeKey: 'deep_blue'),
    ThemeOption(name: 'Soft Purple', color: const Color(0xFFB89CF8), themeKey: 'soft_purple_accent'),
    ThemeOption(name: 'Vibrant Red' , color: const Color(0xFFE63946), themeKey: 'vibrant_red'),
    ThemeOption(name: 'Vibrant Purple', color: const Color(0xFF865AEE), themeKey: 'vibrant_purple'),
    ThemeOption(name: 'Tangy Orange' , color: const Color(0xFFFFA500), themeKey: 'tangy_orange'),
    ThemeOption(name: 'Midnight Black', color: const Color(0xFF1B1B1B), themeKey: 'midnight_black'),
    ThemeOption(name: 'Golden Yellow' , color: const Color(0xFFFFD700), themeKey: 'golden_yellow'),
    ThemeOption(name: 'Teal Blue' , color: const Color(0xFF008080), themeKey: 'teal_blue'),
    ThemeOption(name: 'Lime Green' , color: const Color(0xFF32CD32), themeKey: 'lime_green'),
    ThemeOption(name: 'Light Blue' , color: const Color(0xFF1E90FF), themeKey: 'light_blue'),
    ThemeOption(name: 'Soft Lavender', color: const Color(0xFFDFD3FE), themeKey: 'soft_lavender'),
    ThemeOption(name: 'Dark Gray', color: const Color(0xFF4F4F4F), themeKey: 'dark_gray'),
    ThemeOption(name: 'Rich Burgundy' , color: const Color(0xFF800020), themeKey: 'rich_burgundy'),
    ThemeOption(name: 'Accent Magenta', color: const Color(0xFFFF00FF), themeKey: 'accent_magenta'),
    ThemeOption(name: 'Warm Brown', color: const Color(0xFF8B4513), themeKey: 'warm_brown'),
    ThemeOption(name: 'Medium Gray', color: const Color(0xFF848484), themeKey: 'medium_gray'),
    ThemeOption(name: 'Pale Lavender', color: const Color(0xFFF2EDFF), themeKey: 'pale_lavender'),
    ThemeOption(name: 'Soft Purple', color: const Color(0xFF8C74EB), themeKey: 'soft_purple'),
    ThemeOption(name: 'Deep Purple', color: const Color(0xFF4D23B1), themeKey: 'deep_purple_bg'),
  ];

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  void loadSettings() {
    // Get current theme and font size from ThemeHelper
    final currentTheme = ThemeHelper().currentTheme;
    final fontSize = ThemeHelper().fontSize;

    savedFontSize.value = fontSize;
    previewFontSize.value = fontSize;

    // Find the index of the current theme in our list
    savedColorIndex.value = themeColors.indexWhere((t) => t.themeKey == currentTheme);
    if (savedColorIndex.value == -1) savedColorIndex.value = 0;
    selectedColorIndex.value = savedColorIndex.value;

    hasChanges.value = false;
  }

  void toggleDropdown() {
    isDropdownOpen.value = !isDropdownOpen.value;
  }

  void updatePreviewFontSize(double size) {
    previewFontSize.value = size;
    checkForChanges();
  }

  // Apply font size changes immediately
  Future<void> applyFontSizeChanges() async {
    if (previewFontSize.value != savedFontSize.value) {
      await _applyChanges(fontSizeOnly: true);
    }
  }

  // Apply theme changes immediately when a theme is selected
  Future<void> changeTheme(int index) async {
    if (index >= 0 && index < themeColors.length && index != selectedColorIndex.value) {
      selectedColorIndex.value = index;
      await _applyChanges(themeOnly: true);
    }
  }

  void checkForChanges() {
    hasChanges.value = previewFontSize.value != savedFontSize.value ||
        selectedColorIndex.value != savedColorIndex.value;
  }

  void undoChanges() {
    previewFontSize.value = savedFontSize.value;
    selectedColorIndex.value = savedColorIndex.value;
    hasChanges.value = false;
    Get.snackbar(
      'Changes Reset',
      'Your changes have been reset to the saved settings',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.grey[200],
      colorText: Colors.black87,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> resetToDefaults() async {
    // Set preview values to defaults
    previewFontSize.value = DEFAULT_FONT_SIZE;

    // Find default theme index
    int defaultIndex = themeColors.indexWhere((t) => t.themeKey == DEFAULT_THEME_KEY);
    if (defaultIndex == -1) defaultIndex = DEFAULT_COLOR_INDEX;

    selectedColorIndex.value = defaultIndex;

    // Apply changes immediately
    await _applyChanges();

    Get.snackbar(
      'Reset to Defaults',
      'Settings have been reset to default values',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue[100],
      colorText: Colors.blue[800],
      duration: const Duration(seconds: 2),
    );
  }

  // Consolidated method to apply changes
  Future<void> _applyChanges({bool themeOnly = false, bool fontSizeOnly = false}) async {
    if (isProcessing.value) return; // Prevent multiple simultaneous operations

    try {
      isProcessing.value = true;

      // Show loading indicator
      final dialog = Get.dialog(
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const CircularProgressIndicator(),
          ),
        ),
        barrierDismissible: false,
      );

      // Save font size if not theme-only operation
      if (!themeOnly) {
        await ThemeHelper().changeFontSize(previewFontSize.value);
        savedFontSize.value = previewFontSize.value;
      }

      // Save theme if not font-size-only operation
      if (!fontSizeOnly) {
        if (selectedColorIndex.value >= 0 && selectedColorIndex.value < themeColors.length) {
          await ThemeHelper().changeTheme(themeColors[selectedColorIndex.value].themeKey);
          savedColorIndex.value = selectedColorIndex.value;
        }
      }

      // Update saved state flags
      hasChanges.value = false;

      // Close loading indicator
      Get.back();

      // Show success message
      Get.snackbar(
        'Settings Updated',
        themeOnly ? 'Theme has been updated' :
        fontSizeOnly ? 'Font size has been updated' :
        'Display settings have been updated',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        duration: const Duration(seconds: 2),
      );

    } catch (e) {
      // Close loading indicator if open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      // Show error message
      Get.snackbar(
        'Error',
        'Failed to update settings: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        duration: const Duration(seconds: 3),
      );
    } finally {
      isProcessing.value = false;
    }
  }

  // Keep this for backward compatibility or for manual application
  Future<void> confirmChanges() async {
    if (hasChanges.value) {
      await _applyChanges();

      // Delay navigation to allow theme to apply fully
      await Future.delayed(const Duration(milliseconds: 300));
      Get.back();
    } else {
      Get.back();
    }
  }

  @override
  void onClose() {
    colorScrollController.dispose();
    super.onClose();
  }
}

class ThemeOption {
  final String name;
  final Color color;
  final String themeKey;

  ThemeOption({required this.name, required this.color, required this.themeKey});
}