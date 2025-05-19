import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/size_utils.dart';
import '../utils/pref_utils.dart';
import 'package:get/get.dart';

/// Helper class for managing themes and colors.
class ThemeHelper {
  static final ThemeHelper _instance = ThemeHelper._internal();
  factory ThemeHelper() => _instance;
  ThemeHelper._internal();

  // Observable values for theme and font size
  final Rx<String> _currentTheme = 'nyota_purple'.obs;
  final Rx<double> _fontSize = 16.0.obs;
  final Rx<bool> _isInitialized = false.obs;

  // Base multipliers for different text styles
  final Map<String, double> _fontSizeMultipliers = {
    'appBarTitle': 1.2,       // 19.2 at default
    'sectionTitle': 1.0,      // 16 at default
    'bodyText': 0.9,          // 14.4 at default
    'smallText': 0.8,         // 12.8 at default
    'tiny': 0.7,              // 11.2 at default
    'button': 1.1,            // 17.6 at default
    'headline': 1.5,          // 24 at default
    'subheading': 1.1,        // 17.6 at default
    'caption': 0.75,          // 12 at default
  };

  // Getters
  String get currentTheme => _currentTheme.value;
  double get fontSize => _fontSize.value;
  bool get isInitialized => _isInitialized.value;

  // Font size getters with scaling
  double get appBarTitleSize => _fontSize.value * _fontSizeMultipliers['appBarTitle']!;
  double get sectionTitleSize => _fontSize.value * _fontSizeMultipliers['sectionTitle']!;
  double get bodyTextSize => _fontSize.value * _fontSizeMultipliers['bodyText']!;
  double get smallTextSize => _fontSize.value * _fontSizeMultipliers['smallText']!;
  double get tinyTextSize => _fontSize.value * _fontSizeMultipliers['tiny']!;
  double get buttonTextSize => _fontSize.value * _fontSizeMultipliers['button']!;
  double get headlineSize => _fontSize.value * _fontSizeMultipliers['headline']!;
  double get subheadingSize => _fontSize.value * _fontSizeMultipliers['subheading']!;
  double get captionSize => _fontSize.value * _fontSizeMultipliers['caption']!;

  // The current app theme - for backward compatibility
  String getThemeData() {
    return _currentTheme.value;
  }

  // Initialize theme data from preferences
  Future<void> init() async {
    await PrefUtils().init();

    // Load theme
    _currentTheme.value = PrefUtils.getString('app_theme', 'nyota_purple');

    // Load font size with default of 16.0
    try {
      _fontSize.value = double.parse(PrefUtils.getString('font_size', '16.0'));
    } catch (e) {
      _fontSize.value = 16.0; // Fallback if parsing fails
      print('Failed to parse font size, using default: $e');
    }

    _isInitialized.value = true;
    print('ThemeHelper initialized with theme: ${_currentTheme.value}, font size: ${_fontSize.value}');
  }

  // Generate a lighter shade of a given color
  Color getLighterShade(Color color, {double lightnessFactor = 0.85}) {
    final hslColor = HSLColor.fromColor(color);

    // Create a lighter color by adjusting lightness
    // We increase lightness toward 1.0 (white) while preserving hue and saturation
    final lighterColor = hslColor.withLightness(
        (hslColor.lightness + (1 - hslColor.lightness) * lightnessFactor).clamp(0.0, 1.0)
    );

    return lighterColor.toColor();
  }

  // A map of custom color themes supported by the app
  final Map<String, PrimaryColors> _supportedCustomColor = {
    'nyota_purple': PrimaryColors(),
    'bright_orange': PrimaryColors()..primaryColor = const Color(0xFFFF9533),
    'bright_green': PrimaryColors()..primaryColor = const Color(0xFF3BAB2E),

    'deep_blue': PrimaryColors()..primaryColor = const Color(0xFF0047AB),
    'vibrant_red': PrimaryColors()..primaryColor = const Color(0xFFE63946),
    'golden_yellow': PrimaryColors()..primaryColor = const Color(0xFFFFD700),
    'teal_blue': PrimaryColors()..primaryColor = const Color(0xFF008080),
    'dark_gray': PrimaryColors()..primaryColor = const Color(0xFF4F4F4F),

    'rich_burgundy': PrimaryColors()..primaryColor = const Color(0xFF800020),
    'emerald_green': PrimaryColors()..primaryColor = const Color(0xFF50C878),
    'sunset_purple': PrimaryColors()..primaryColor = const Color(0xFF6A0572),
    'midnight_black': PrimaryColors()..primaryColor = const Color(0xFF1B1B1B),
    'warm_brown': PrimaryColors()..primaryColor = const Color(0xFF8B4513),
    'muted_coral': PrimaryColors()..primaryColor = const Color(0xFFFF6F61),


    'soft_purple_accent': PrimaryColors()..primaryColor = const Color(0xFFB89CF8),
    'accent_red': PrimaryColors()..primaryColor = const Color(0xFFFF3326),
    'vibrant_purple': PrimaryColors()..primaryColor = const Color(0xFF865AEE),
    'tangy_orange': PrimaryColors()..primaryColor = const Color(0xFFFFA500),
    'soft_pink': PrimaryColors()..primaryColor = const Color(0xFFFFC1CC),
    'deep_dark_blue': PrimaryColors()..primaryColor = const Color(0xFF2B2E35),
    'dark_yellow': PrimaryColors()..primaryColor = const Color(0xFFFFD700),
    'light_green': PrimaryColors()..primaryColor = const Color(0xFF32CD32),
    'light_blue': PrimaryColors()..primaryColor = const Color(0xFF1E90FF),
    'ocean_turquoise': PrimaryColors()..primaryColor = const Color(0xFF40E0D0),

    'accent_purple': PrimaryColors()..primaryColor = const Color(0xFF8A2BE2),
    'cool_gray': PrimaryColors()..primaryColor = const Color(0xFFB0BEC5),
    'bright_pink': PrimaryColors()..primaryColor = const Color(0xFFFF1493),
    'accent_teal': PrimaryColors()..primaryColor = const Color(0xFF008080),
    'accent_magenta': PrimaryColors()..primaryColor = const Color(0xFFFF00FF),
    'accent_lime': PrimaryColors()..primaryColor = const Color(0xFFBFFF00),
    'soft_lavender': PrimaryColors()..primaryColor = const Color(0xFFDFD3FE),
    'medium_gray': PrimaryColors()..primaryColor = const Color(0xFF848484),
    'pale_lavender': PrimaryColors()..primaryColor = const Color(0xFFF2EDFF),
    'soft_purple': PrimaryColors()..primaryColor = const Color(0xFF8C74EB),
    'deep_purple_bg': PrimaryColors()..primaryColor = const Color(0xFF4D23B1),
  };

  // Change theme and notify app
  Future<void> changeTheme(String newTheme) async {
    try {
      // Convert spaces to underscores for consistency
      String normalizedTheme = newTheme.toLowerCase().replaceAll(' ', '_');

      if (_supportedCustomColor.containsKey(normalizedTheme)) {
        await PrefUtils.setString('app_theme', normalizedTheme);
        _currentTheme.value = normalizedTheme;

        // Force rebuild of dependent widgets
        Get.forceAppUpdate();

        print('Theme changed successfully to: $normalizedTheme');
      } else {
        // If theme not found, default to 'default_nyota_purple'
        print('Theme not found: $normalizedTheme, defaulting to nyota_purple');
        await PrefUtils.setString('app_theme', 'nyota_purple');
        _currentTheme.value = 'nyota_purple';
        Get.forceAppUpdate();
      }
    } catch (e) {
      print('Error changing theme: $e');
      // Ensure we don't leave the app in a broken state
      _currentTheme.value = 'nyota_purple';
      throw Exception('Failed to update theme: $e');
    }
  }

  // Update font size and notify app
  Future<void> changeFontSize(double size) async {
    try {
      // Validate size is in reasonable range
      if (size < 8.0) size = 8.0;
      if (size > 36.0) size = 36.0;

      await PrefUtils.setString('font_size', size.toString());
      _fontSize.value = size;

      print('Font size changed successfully to: $size');

      // Force rebuild of dependent widgets
      Get.forceAppUpdate();
    } catch (e) {
      print('Error changing font size: $e');
      throw Exception('Failed to update font size: $e');
    }
  }

  // Get the current primary color
  Color get primaryColor {
    final themeColor = _supportedCustomColor[_currentTheme.value]?.primaryColor ??
        _supportedCustomColor['nyota_purple']!.primaryColor;
    return themeColor;
  }

  // Get the gradient start color (lighter shade of primary color)
  Color get gradientStartColor {
    return getLighterShade(primaryColor);
  }

  // Get appropriate contrast color (white or black) based on background color
  Color getContrastColor(Color backgroundColor) {
    final double luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  // Get text style for various UI elements
  TextStyle get appBarTitleStyle => TextStyle(
    fontSize: appBarTitleSize,
    fontFamily: 'Quicksand',
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  TextStyle get sectionTitleStyle => TextStyle(
    fontSize: sectionTitleSize,
    fontFamily: 'Quicksand',
    fontWeight: FontWeight.w600,
    color: const Color.fromRGBO(96, 93, 93, 1),
  );

  TextStyle get bodyTextStyle => TextStyle(
    fontSize: bodyTextSize,
    fontFamily: 'Quicksand',
    fontWeight: FontWeight.w500,
    color: Colors.black87,
  );

  TextStyle get smallTextStyle => TextStyle(
    fontSize: smallTextSize,
    fontFamily: 'Quicksand',
    fontWeight: FontWeight.w500,
    color: Colors.grey[700],
  );

  TextStyle get buttonTextStyle => TextStyle(
    fontSize: buttonTextSize,
    fontFamily: 'Quicksand',
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  // Get color scheme for the current theme
  ColorScheme get currentColorScheme {
    final themeColor = primaryColor;

    return ColorScheme.light(
      primary: themeColor,
      primaryContainer: themeColor.withOpacity(0.8),
      secondary: themeColor,
      secondaryContainer: themeColor.withOpacity(0.6),
      surface: themeColor.withOpacity(0.1),
      error: const Color(0xFFFF3326),
      onPrimary: getContrastColor(themeColor),
      onSecondary: Colors.white,
      onSurface: themeColor,
      onError: Colors.white,
      brightness: Brightness.light,
    );
  }

  // Get theme data with current settings
  ThemeData themeData() {
    final colorScheme = currentColorScheme;

    return ThemeData(
      useMaterial3: false,
      colorScheme: colorScheme,
      primaryColor: colorScheme.primary,
      primaryColorLight: colorScheme.primary.withOpacity(0.5),
      primaryColorDark: colorScheme.primary.withOpacity(0.8),
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      cardColor: Colors.white,
      dividerColor: Colors.grey[300],
      focusColor: colorScheme.primary.withOpacity(0.2),
      hoverColor: colorScheme.primary.withOpacity(0.1),
      highlightColor: colorScheme.primary.withOpacity(0.2),
      splashColor: colorScheme.primary.withOpacity(0.1),
      textTheme: _getTextTheme(colorScheme),
      appBarTheme: _getAppBarTheme(colorScheme),
      elevatedButtonTheme: _getElevatedButtonTheme(colorScheme),
      iconTheme: IconThemeData(
        color: colorScheme.primary,
        size: 24.adaptSize,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primary;
            }
            return Colors.white;
          },
        ),
        trackColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primary.withOpacity(0.5);
            }
            return Colors.grey[300]!;
          },
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primary;
            }
            return Colors.transparent;
          },
        ),
        checkColor: WidgetStateProperty.all(colorScheme.onPrimary),
        side: BorderSide(color: Colors.grey[400]!),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primary;
            }
            return Colors.transparent;
          },
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: TextStyle(
          fontSize: smallTextSize,
          fontFamily: 'Quicksand',
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: smallTextSize,
          fontFamily: 'Quicksand',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  TextTheme _getTextTheme(ColorScheme colorScheme) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: fontSize * 2,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: fontSize * 1.5,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: fontSize * 1.3,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: fontSize * 1.2,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: fontSize * 1.1,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: fontSize,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: fontSize,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: fontSize * 0.9,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: fontSize * 0.8,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: fontSize * 0.9,
        fontFamily: 'Inter',
        fontWeight: FontWeight.normal,
        color: colorScheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: fontSize * 0.8,
        fontFamily: 'Inter',
        fontWeight: FontWeight.normal,
        color: colorScheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: fontSize * 0.7,
        fontFamily: 'Inter',
        fontWeight: FontWeight.normal,
        color: colorScheme.onSurface.withOpacity(0.8),
      ),
      labelLarge: TextStyle(
        fontSize: fontSize * 0.8,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: fontSize * 0.7,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      labelSmall: TextStyle(
        fontSize: fontSize * 0.6,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface.withOpacity(0.8),
      ),
    );
  }

  AppBarTheme _getAppBarTheme(ColorScheme colorScheme) {
    return AppBarTheme(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: appBarTitleSize,
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w600,
        color: colorScheme.onPrimary,
      ),
      iconTheme: IconThemeData(
        color: colorScheme.onPrimary,
        size: 24.adaptSize,
      ),
    );
  }

  ElevatedButtonThemeData _getElevatedButtonTheme(ColorScheme colorScheme) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        disabledBackgroundColor: Colors.grey[300],
        disabledForegroundColor: Colors.grey[600],
        textStyle: TextStyle(
          fontSize: buttonTextSize,
          fontFamily: 'Quicksand',
          fontWeight: FontWeight.w600,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 24.h,
          vertical: 12.v,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.h),
        ),
      ),
    );
  }

  // Added for backwards compatibility
  PrimaryColors themeColor() {
    if (!_supportedCustomColor.containsKey(_currentTheme.value)) {
      return _supportedCustomColor['nyota_purple']!;
    }
    return _supportedCustomColor[_currentTheme.value]!;
  }

  // Method to refresh theme in widgets that might not auto-update
  void refreshTheme() {
    Get.forceAppUpdate();
  }

  // Get app bar gradient decoration with dynamic gradient based on the current theme
  BoxDecoration get appBarGradient {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          gradientStartColor, // Dynamically generated lighter shade
          primaryColor,       // Current theme color
        ],
      ),
    );
  }
}

/// Class containing custom colors for a primary theme.
class PrimaryColors {
  Color primaryColor = const Color(0xFF8C74EB); // Default purple

  // Legacy colors for backward compatibility
  Color get black900 => const Color(0XFF000000);

  // Gray
  Color get gray100 => const Color(0XFFF3F3F3);
  Color get gray10001 => const Color(0XFFF6F6F6);
  Color get gray200 => const Color(0XFFF0F0F0);
  Color get gray20001 => const Color(0XFFEBEBEB);
  Color get gray300 => const Color(0XFFDDDDDD);
  Color get gray30001 => const Color(0XFFDBDBDB);
  Color get gray400 => const Color(0XFFC1C1C1);
  Color get gray50 => const Color(0XFFF8F8F8);
  Color get gray500 => const Color(0XFF999999);
  Color get gray600 => const Color(0XFF757575);
  Color get gray60001 => const Color(0XFF7C7C7C);
  Color get gray60002 => const Color(0XFF767676);
  Color get gray900 => const Color(0XFF202020);
  Color get gray90001 => const Color(0XFF1E1E1E);

  // Primary Colors
  Color get primaryPurple => primaryColor;
  Color get primaryGreen => const Color(0xFF34A853);
  Color get darkBlue => const Color(0xFF2B2E35);

  // Accent Colors
  Color get accentRed => const Color(0xFFFF3326);
  Color get accentGrey => const Color(0xFF969AA4);
  Color get accentPurple => const Color(0xFF4D23B1);
  Color get accentOrange => const Color(0xFFFE8800);
  Color get deepPurple => const Color(0xFF6442B5);

  // Gradient Colors
  Color get gradientPurple1 => const Color(0xFF865AEE);
  Color get gradientPurple2 => const Color(0xFFD6C6FB);

  //New Colors
  Color get white => const Color.fromRGBO(255, 255, 255, 1);
  Color get darkestBlack => const Color.fromRGBO(12, 11, 11, 1);
  Color get lightPurple => const Color.fromRGBO(140, 116, 235, 1);
  Color get deepDarkBlue => const Color.fromRGBO(6, 30, 53, 1);
  Color get softLavender => const Color.fromRGBO(223, 211, 254, 1);
  Color get vibrantPurple => const Color.fromRGBO(134, 90, 238, 1);
  Color get darkGray => const Color.fromRGBO(79, 79, 79, 1);
  Color get mediumGray => const Color.fromRGBO(132, 132, 132, 1);
  Color get paleLavender => const Color.fromRGBO(242, 237, 255, 1);
  Color get softPurple => const Color.fromRGBO(140, 116, 235, 1);
  Color get deepPurpleBg => const Color.fromRGBO(77, 35, 177, 1);
  Color get brightOrange => const Color.fromRGBO(255, 149, 51, 1);
  Color get brightGreen => const Color.fromRGBO(59, 171, 46, 1);
  Color get softPurpleAccent => const Color.fromRGBO(184, 156, 248, 1);
}

// Global accessors (for backward compatibility)
PrimaryColors get appTheme => ThemeHelper().themeColor();
ThemeData get theme => ThemeHelper().themeData();

/// Gradient decoration utility (updated to use dynamic gradient)
BoxDecoration get mainGradientDecoration => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      ThemeHelper().gradientStartColor, // Use dynamic gradient start color
      appTheme.primaryColor,
      Colors.white,
    ],
    stops: const [0.0, 0.3, 0.5],
  ),
);