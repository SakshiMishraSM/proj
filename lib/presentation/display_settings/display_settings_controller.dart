import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';

/// Controller for managing display settings state and actions
class DisplaySettingsController extends GetxController {
  // Scroll controller for theme color options
  final ScrollController colorScrollController = ScrollController();

  // Default values
  static const double DEFAULT_FONT_SIZE = 16.0;
  static const String DEFAULT_THEME_KEY = 'nyota_purple';
  static const int DEFAULT_COLOR_INDEX = 0;
  static const Color DEFAULT_CUSTOM_COLOR = Color(0xFF8C74EB);

  // Observable states for font size
  final RxDouble previewFontSize = 16.0.obs;
  final RxDouble savedFontSize = 16.0.obs;

  // Observable states for theme selection
  final RxBool isThemeDropdownOpen = true.obs;
  final RxInt selectedColorIndex = 0.obs;
  final RxInt savedColorIndex = 0.obs;

  // Observable states for custom color picker
  final RxBool isColorPickerOpen = false.obs;
  final Rx<Color> customColor = DEFAULT_CUSTOM_COLOR.obs;
  final Rx<Color> savedCustomColor = DEFAULT_CUSTOM_COLOR.obs;
  final RxBool isUsingCustomColor = false.obs;

  // Process tracking
  final RxBool hasChanges = false.obs;
  final RxBool isProcessing = false.obs;

  // Theme options - list of predefined themes
  final List<ThemeOption> themeColors = [
    ThemeOption(name: 'Nyota Purple', color: const Color(0xFF8C74EB), themeKey: 'nyota_purple'),
    ThemeOption(name: 'Bright Green', color: const Color(0xFF3BAB2E), themeKey: 'bright_green'),
    ThemeOption(name: 'Bright Orange', color: const Color(0xFFFF9533), themeKey: 'bright_orange'),
    ThemeOption(name: 'Deep Blue', color: const Color(0xFF0047AB), themeKey: 'deep_blue'),
    ThemeOption(name: 'Soft Purple', color: const Color(0xFFB89CF8), themeKey: 'soft_purple_accent'),
    ThemeOption(name: 'Vibrant Red', color: const Color(0xFFE63946), themeKey: 'vibrant_red'),
    ThemeOption(name: 'Vibrant Purple', color: const Color(0xFF865AEE), themeKey: 'vibrant_purple'),
    ThemeOption(name: 'Tangy Orange', color: const Color(0xFFFFA500), themeKey: 'tangy_orange'),
    ThemeOption(name: 'Midnight Black', color: const Color(0xFF1B1B1B), themeKey: 'midnight_black'),
    ThemeOption(name: 'Golden Yellow', color: const Color(0xFFFFD700), themeKey: 'golden_yellow'),
    ThemeOption(name: 'Teal Blue', color: const Color(0xFF008080), themeKey: 'teal_blue'),
    ThemeOption(name: 'Lime Green', color: const Color(0xFF32CD32), themeKey: 'lime_green'),
  ];

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  /// Load current theme settings from ThemeHelper
  void loadSettings() {
    // Get current theme and font size from ThemeHelper
    final currentTheme = ThemeHelper().currentTheme;
    final fontSize = ThemeHelper().fontSize;

    // Set current font size
    savedFontSize.value = fontSize;
    previewFontSize.value = fontSize;

    // Check if current theme is a custom color
    if (currentTheme == 'custom') {
      isUsingCustomColor.value = true;
      savedCustomColor.value = ThemeHelper().primaryColor;
      customColor.value = ThemeHelper().primaryColor;
    } else {
      // Find the index of the current theme in our list
      isUsingCustomColor.value = false;
      savedColorIndex.value = themeColors.indexWhere((t) => t.themeKey == currentTheme);
      if (savedColorIndex.value == -1) savedColorIndex.value = 0;
      selectedColorIndex.value = savedColorIndex.value;
    }

    hasChanges.value = false;
  }

  /// Toggle predefined themes dropdown visibility
  void toggleThemeDropdown() {
    isThemeDropdownOpen.value = !isThemeDropdownOpen.value;
    if (isThemeDropdownOpen.value && isColorPickerOpen.value) {
      isColorPickerOpen.value = false;
    }
  }

  /// Toggle color picker dropdown visibility
  void toggleColorPickerDropdown() {
    isColorPickerOpen.value = !isColorPickerOpen.value;
    if (isColorPickerOpen.value && isThemeDropdownOpen.value) {
      isThemeDropdownOpen.value = false;
    }
  }

  /// Update font size preview
  void updatePreviewFontSize(double size) {
    previewFontSize.value = size;
    checkForChanges();
  }

  /// Apply font size changes immediately
  Future<void> applyFontSizeChanges() async {
    if (previewFontSize.value != savedFontSize.value) {
      await _applyChanges(fontSizeOnly: true);
    }
  }

  /// Update custom color selection
  void updateCustomColor(Color color) {
    customColor.value = color;
    checkForChanges();
  }

  /// Apply custom color theme
  Future<void> applyCustomColor() async {
    // Switch to using custom color mode
    isUsingCustomColor.value = true;
    await _applyChanges(customColorOnly: true);
  }

  /// Apply predefined theme changes
  Future<void> changeTheme(int index) async {
    if (index >= 0 && index < themeColors.length && index != selectedColorIndex.value) {
      selectedColorIndex.value = index;
      isUsingCustomColor.value = false;
      await _applyChanges(themeOnly: true);
    }
  }

  /// Check if there are unsaved changes
  void checkForChanges() {
    hasChanges.value = previewFontSize.value != savedFontSize.value ||
        (isUsingCustomColor.value && customColor.value != savedCustomColor.value) ||
        (!isUsingCustomColor.value && selectedColorIndex.value != savedColorIndex.value);
  }

  /// Reset to default settings
  Future<void> resetToDefaults() async {
    // Set preview values to defaults
    previewFontSize.value = DEFAULT_FONT_SIZE;
    isUsingCustomColor.value = false;

    // Find default theme index
    int defaultIndex = themeColors.indexWhere((t) => t.themeKey == DEFAULT_THEME_KEY);
    if (defaultIndex == -1) defaultIndex = DEFAULT_COLOR_INDEX;

    selectedColorIndex.value = defaultIndex;

    // Apply changes immediately
    await _applyChanges();

    // Get.snackbar(
    //   'Reset to Defaults',
    //   'Settings have been reset to default values',
    //   snackPosition: SnackPosition.BOTTOM,
    //   backgroundColor: Colors.blue[100],
    //   colorText: Colors.blue[800],
    //   duration: const Duration(seconds: 2),
    // );
  }

  /// Apply all setting changes
  Future<void> _applyChanges({
    bool themeOnly = false,
    bool fontSizeOnly = false,
    bool customColorOnly = false,
  }) async {
    if (isProcessing.value) return; // Prevent multiple simultaneous operations

    try {
      isProcessing.value = true;

      // Save font size if not theme-only operation
      if (!themeOnly && !customColorOnly) {
        await ThemeHelper().changeFontSize(previewFontSize.value);
        savedFontSize.value = previewFontSize.value;
      }

      // Apply appropriate theme changes
      if (!fontSizeOnly) {
        if (isUsingCustomColor.value) {
          // Apply custom color theme
          await ThemeHelper().applyCustomColor(customColor.value);
          savedCustomColor.value = customColor.value;
        } else {
          // Apply predefined theme
          if (selectedColorIndex.value >= 0 && selectedColorIndex.value < themeColors.length) {
            await ThemeHelper().changeTheme(themeColors[selectedColorIndex.value].themeKey);
            savedColorIndex.value = selectedColorIndex.value;
          }
        }
      }

      // Update saved state flags
      hasChanges.value = false;

    } catch (e) {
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

  @override
  void onClose() {
    colorScrollController.dispose();
    super.onClose();
  }
}

/// Class to represent a theme option
class ThemeOption {
  final String name;
  final Color color;
  final String themeKey;

  ThemeOption({required this.name, required this.color, required this.themeKey});
}