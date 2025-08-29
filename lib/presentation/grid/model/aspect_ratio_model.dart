import 'package:flutter/material.dart';

class AspectRatioPreset {
  final String id;
  final String name;
  final String displayName;
  final double width;
  final double height;
  final IconData icon;
  final Color color;
  final String category;
  final bool isPopular;

  AspectRatioPreset({
    required this.id,
    required this.name,
    required this.displayName,
    required this.width,
    required this.height,
    required this.icon,
    required this.color,
    required this.category,
    this.isPopular = false,
  });

  double get ratio => width / height;
  String get ratioText => '${width.toInt()}:${height.toInt()}';
}

class AspectRatioDatabase {
  static final List<AspectRatioPreset> _presets = [
    AspectRatioPreset(
      id: 'square',
      name: '1:1',
      displayName: 'Square',
      width: 1,
      height: 1,
      icon: Icons.crop_square,
      color: const Color(0xFF4CAF50),
      category: 'Popular',
      isPopular: true,
    ),
    AspectRatioPreset(
      id: 'story',
      name: '9:16',
      displayName: 'Story',
      width: 9,
      height: 16,
      icon: Icons.smartphone,
      color: const Color(0xFFE91E63),
      category: 'Popular',
      isPopular: true,
    ),
    AspectRatioPreset(
      id: 'landscape',
      name: '16:9',
      displayName: 'Landscape',
      width: 16,
      height: 9,
      icon: Icons.landscape,
      color: const Color(0xFF2196F3),
      category: 'Popular',
      isPopular: true,
    ),
    AspectRatioPreset(
      id: 'instagram_post',
      name: '1:1',
      displayName: 'IG Post',
      width: 1,
      height: 1,
      icon: Icons.camera_alt,
      color: const Color(0xFFE4405F),
      category: 'Instagram',
    ),
    AspectRatioPreset(
      id: 'instagram_story',
      name: '9:16',
      displayName: 'IG Story',
      width: 9,
      height: 16,
      icon: Icons.add_circle_outline,
      color: const Color(0xFFE4405F),
      category: 'Instagram',
    ),
    AspectRatioPreset(
      id: 'instagram_reel',
      name: '9:16',
      displayName: 'IG Reel',
      width: 9,
      height: 16,
      icon: Icons.movie,
      color: const Color(0xFFE4405F),
      category: 'Instagram',
    ),
    AspectRatioPreset(
      id: 'youtube_video',
      name: '16:9',
      displayName: 'YouTube',
      width: 16,
      height: 9,
      icon: Icons.play_circle,
      color: const Color(0xFFFF0000),
      category: 'YouTube',
    ),
    AspectRatioPreset(
      id: 'youtube_short',
      name: '9:16',
      displayName: 'YT Short',
      width: 9,
      height: 16,
      icon: Icons.video_library,
      color: const Color(0xFFFF0000),
      category: 'YouTube',
    ),
    AspectRatioPreset(
      id: 'tiktok',
      name: '9:16',
      displayName: 'TikTok',
      width: 9,
      height: 16,
      icon: Icons.music_video,
      color: const Color(0xFF000000),
      category: 'TikTok',
    ),
    AspectRatioPreset(
      id: 'whatsapp_status',
      name: '9:16',
      displayName: 'WA Status',
      width: 9,
      height: 16,
      icon: Icons.chat,
      color: const Color(0xFF25D366),
      category: 'WhatsApp',
    ),
    AspectRatioPreset(
      id: 'twitter_post',
      name: '16:9',
      displayName: 'Twitter',
      width: 16,
      height: 9,
      icon: Icons.flutter_dash,
      color: const Color(0xFF1DA1F2),
      category: 'Twitter',
    ),
    AspectRatioPreset(
      id: 'facebook_post',
      name: '1.91:1',
      displayName: 'FB Post',
      width: 1.91,
      height: 1,
      icon: Icons.facebook,
      color: const Color(0xFF1877F2),
      category: 'Facebook',
    ),
    AspectRatioPreset(
      id: 'facebook_story',
      name: '9:16',
      displayName: 'FB Story',
      width: 9,
      height: 16,
      icon: Icons.add_circle,
      color: const Color(0xFF1877F2),
      category: 'Facebook',
    ),
    AspectRatioPreset(
      id: 'snapchat',
      name: '9:16',
      displayName: 'Snapchat',
      width: 9,
      height: 16,
      icon: Icons.camera,
      color: const Color(0xFFFFFC00),
      category: 'Snapchat',
    ),
    AspectRatioPreset(
      id: 'linkedin_post',
      name: '1.91:1',
      displayName: 'LinkedIn',
      width: 1.91,
      height: 1,
      icon: Icons.work,
      color: const Color(0xFF0077B5),
      category: 'LinkedIn',
    ),
    AspectRatioPreset(
      id: 'pinterest_pin',
      name: '2:3',
      displayName: 'Pinterest',
      width: 2,
      height: 3,
      icon: Icons.push_pin,
      color: const Color(0xFFBD081C),
      category: 'Pinterest',
    ),
    AspectRatioPreset(
      id: 'photo_4x6',
      name: '4:6',
      displayName: '4x6 Photo',
      width: 4,
      height: 6,
      icon: Icons.photo,
      color: const Color(0xFF795548),
      category: 'Print',
    ),
    AspectRatioPreset(
      id: 'photo_5x7',
      name: '5:7',
      displayName: '5x7 Photo',
      width: 5,
      height: 7,
      icon: Icons.photo_size_select_actual,
      color: const Color(0xFF795548),
      category: 'Print',
    ),
    AspectRatioPreset(
      id: 'custom',
      name: 'Custom',
      displayName: 'Custom',
      width: 1,
      height: 1,
      icon: Icons.tune,
      color: const Color(0xFF9C27B0),
      category: 'Custom',
    ),
  ];

  static List<AspectRatioPreset> getAllPresets() => _presets;

  static List<AspectRatioPreset> getPopularPresets() =>
      _presets.where((preset) => preset.isPopular).toList();

  static List<AspectRatioPreset> getByCategory(String category) =>
      _presets.where((preset) => preset.category == category).toList();

  static List<String> getCategories() =>
      _presets.map((preset) => preset.category).toSet().toList();

  static AspectRatioPreset? getById(String id) => _presets
      .firstWhere((preset) => preset.id == id, orElse: () => _presets.first);
}
