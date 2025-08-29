import 'package:flutter/material.dart';

/// Comprehensive color palette data organized by categories
class ColorPaletteData {
  /// All color categories with their respective colors
  static const Map<String, List<Color>> colorCategories = {
    'Basic': basicColors,
    'Skin Tones': skinTones,
    'Nature': natureColors,
    'Popular': popularColors,
    'Grayscale': grayscaleColors,
    'Vibrant': vibrantColors,
    'Pastels': pastelColors,
  };

  /// Basic primary and secondary colors
  static const List<Color> basicColors = [
    Color(0xFF000000), // Black
    Color(0xFFFFFFFF), // White
    Color(0xFFFF0000), // Red
    Color(0xFF00FF00), // Green
    Color(0xFF0000FF), // Blue
    Color(0xFFFFFF00), // Yellow
    Color(0xFFFF00FF), // Magenta
    Color(0xFF00FFFF), // Cyan
    Color(0xFFFFA500), // Orange
    Color(0xFF800080), // Purple
    Color(0xFFFFC0CB), // Pink
    Color(0xFFA52A2A), // Brown
  ];

  /// Various realistic skin tone options
  static const List<Color> skinTones = [
    Color(0xFFFDDBC7), // Very light
    Color(0xFFF3E5AB), // Light
    Color(0xFFE8C2A0), // Light medium
    Color(0xFFDEB887), // Burlywood
    Color(0xFFD2B48C), // Tan
    Color(0xFFBC9A6A), // Medium
    Color(0xFFA0764A), // Medium dark
    Color(0xFF8B4513), // Saddle brown
    Color(0xFF654321), // Dark brown
    Color(0xFF3C2415), // Very dark
    Color(0xFFFFCBA4), // Peach
    Color(0xFFFFB07C), // Light peach
  ];

  /// Nature-inspired colors
  static const List<Color> natureColors = [
    Color(0xFF87CEEB), // Sky blue
    Color(0xFF228B22), // Forest green
    Color(0xFF32CD32), // Lime green
    Color(0xFF90EE90), // Light green
    Color(0xFF006400), // Dark green
    Color(0xFF8B4513), // Saddle brown
    Color(0xFFD2691E), // Chocolate
    Color(0xFFDEB887), // Burlywood
    Color(0xFFDC143C), // Crimson
    Color(0xFFFF6347), // Tomato
    Color(0xFFFFD700), // Gold
    Color(0xFF4169E1), // Royal blue
    Color(0xFF8A2BE2), // Blue violet
    Color(0xFFDA70D6), // Orchid
    Color(0xFF40E0D0), // Turquoise
    Color(0xFFFF7F50), // Coral
  ];

  /// Popular social media and trendy colors
  static const List<Color> popularColors = [
    Color(0xFFFF6B6B), // Coral red
    Color(0xFF4ECDC4), // Turquoise
    Color(0xFF45B7D1), // Sky blue
    Color(0xFF96CEB4), // Mint green
    Color(0xFFFEECA7), // Light yellow
    Color(0xFFDDA0DD), // Plum
    Color(0xFFFF9FF3), // Pink
    Color(0xFF54A0FF), // Blue
    Color(0xFF5F27CD), // Purple
    Color(0xFF00D2D3), // Cyan
    Color(0xFFFF9F43), // Orange
    Color(0xFF10AC84), // Green
    Color(0xFFEE5A24), // Red orange
    Color(0xFF9C88FF), // Light purple
    Color(0xFFFBC531), // Yellow
    Color(0xFF2ED573), // Green
  ];

  /// Grayscale colors from light to dark
  static const List<Color> grayscaleColors = [
    Color(0xFFFFFFFF), // White
    Color(0xFFF8F8FF), // Ghost white
    Color(0xFFF5F5F5), // White smoke
    Color(0xFFE0E0E0), // Light gray
    Color(0xFFD3D3D3), // Light gray
    Color(0xFFC0C0C0), // Silver
    Color(0xFFA9A9A9), // Dark gray
    Color(0xFF808080), // Gray
    Color(0xFF696969), // Dim gray
    Color(0xFF555555), // Dark gray
    Color(0xFF404040), // Charcoal
    Color(0xFF2F2F2F), // Dark charcoal
    Color(0xFF1C1C1C), // Almost black
    Color(0xFF000000), // Black
  ];

  /// Vibrant, high-saturation colors
  static const List<Color> vibrantColors = [
    Color(0xFFFF1744), // Red accent
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
    Color(0xFF673AB7), // Deep purple
    Color(0xFF3F51B5), // Indigo
    Color(0xFF2196F3), // Blue
    Color(0xFF03A9F4), // Light blue
    Color(0xFF00BCD4), // Cyan
    Color(0xFF009688), // Teal
    Color(0xFF4CAF50), // Green
    Color(0xFF8BC34A), // Light green
    Color(0xFFCDDC39), // Lime
    Color(0xFFFFEB3B), // Yellow
    Color(0xFFFFC107), // Amber
    Color(0xFFFF9800), // Orange
    Color(0xFFFF5722), // Deep orange
  ];

  /// Soft, pastel colors
  static const List<Color> pastelColors = [
    Color(0xFFFFB3BA), // Light pink
    Color(0xFFFFDFBA), // Light peach
    Color(0xFFFFFFBA), // Light yellow
    Color(0xFFBAFFC9), // Light green
    Color(0xFFBAE1FF), // Light blue
    Color(0xFFD4BAFF), // Light purple
    Color(0xFFFFBAE3), // Light magenta
    Color(0xFFFFC9BA), // Light coral
    Color(0xFFE3BAFF), // Light lavender
    Color(0xFFBAFFD4), // Light mint
    Color(0xFFFFE1BA), // Light cream
    Color(0xFFC9BAFF), // Light violet
    Color(0xFFBAD4FF), // Pale blue
    Color(0xFFD1FFB3), // Pale green
    Color(0xFFFFD1DC), // Pale pink
    Color(0xFFFFF2CC), // Pale yellow
  ];

  /// Get all colors in a flat list for search functionality
  static List<Color> get allColors {
    List<Color> colors = [];
    for (var category in colorCategories.values) {
      colors.addAll(category);
    }
    return colors;
  }

  /// Get color name (optional feature for tooltips)
  static String getColorName(Color color) {
    // Map of colors to their names for popular colors
    const Map<int, String> colorNames = {
      0xFF000000: 'Black',
      0xFFFFFFFF: 'White',
      0xFFFF0000: 'Red',
      0xFF00FF00: 'Green',
      0xFF0000FF: 'Blue',
      0xFFFFFF00: 'Yellow',
      0xFFFF00FF: 'Magenta',
      0xFF00FFFF: 'Cyan',
      0xFFFFA500: 'Orange',
      0xFF800080: 'Purple',
      0xFFFFC0CB: 'Pink',
      0xFFA52A2A: 'Brown',
      0xFF87CEEB: 'Sky Blue',
      0xFF228B22: 'Forest Green',
      0xFFFFD700: 'Gold',
      0xFF4169E1: 'Royal Blue',
      0xFFDC143C: 'Crimson',
    };

    return colorNames[color.value] ?? '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Get hex string representation of color
  static String getColorHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }
}