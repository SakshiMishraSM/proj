import 'package:flutter/material.dart';

extension StickerItemCopyWith on StickerItem {
  StickerItem copyWith({
    String? id,
    String? name,
    StickerCategory? category,
    String? type,
    dynamic content,
    Offset? position,
    double? scale,
    double? rotation,
    double? opacity,
    bool? isSelected,
    bool? showControls,
    Color? defaultColor,
    List<String>? tags,
  }) {
    return StickerItem.fromCatalog(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      type: type ?? this.type,
      content: content ?? this.content,
      tags: tags ?? this.tags,
    )..position = position ?? this.position
     ..scale = scale ?? this.scale
     ..rotation = rotation ?? this.rotation
     ..opacity = opacity ?? this.opacity
     ..isSelected = isSelected ?? this.isSelected
     ..showControls = showControls ?? this.showControls
     ..defaultColor = defaultColor ?? this.defaultColor;
  }
}
class StickerItem {
  final String id;
  final String type;
  final dynamic content;
  Offset position;
  double scale;
  double rotation;
  bool isSelected;
  bool showControls;
  double opacity;

  final String name;
  final StickerCategory category;
  final List<String> tags;
  late final Color? defaultColor;
  final bool isAnimated;
  final bool isPremium;
  final bool hasGradient;
  final List<Color>? gradientColors;
  final String? animationType; // 'bounce', 'rotate', 'pulse', 'shake', 'glow', 'wiggle', 'heartbeat'
  final double? animationDuration;
  final bool isLayered;
  final int layerIndex;
  final String? author; // For custom stickers
  final DateTime? createdAt;
  final Map<String, dynamic>? metadata; // For additional properties

  // Real-time features
  final bool isRealTime;
  final Duration? updateInterval;
  final List<String>? requiresPermission; // ['location', 'microphone', 'camera', 'health', 'activity']
  final bool isInteractive;
  final bool isDataDriven;
  final bool respondsToTouch;
  final bool respondsToAccelerometer;
  final bool respondsToGyroscope;
  final int? particleCount;
  final bool hasPhysics;
  final Map<String, dynamic>? realtimeConfig;

  // Animation state (for real-time animations)
  double _animationValue = 0.0;
  DateTime _lastUpdate = DateTime.now();
  dynamic _cachedData;
  bool _isUpdating = false;

  StickerItem({
    required this.id,
    required this.type,
    required this.content,
    this.position = const Offset(100, 100),
    this.scale = 1.0,
    this.rotation = 0.0,
    this.isSelected = false,
    this.showControls = false,
    this.opacity = 1.0,
    required this.name,
    required this.category,
    this.tags = const [],
    this.defaultColor,
    this.isAnimated = false,
    this.isPremium = false,
    this.hasGradient = false,
    this.gradientColors,
    this.animationType,
    this.animationDuration,
    this.isLayered = false,
    this.layerIndex = 0,
    this.author,
    this.createdAt,
    this.metadata,
    // Real-time properties
    this.isRealTime = false,
    this.updateInterval,
    this.requiresPermission,
    this.isInteractive = false,
    this.isDataDriven = false,
    this.respondsToTouch = false,
    this.respondsToAccelerometer = false,
    this.respondsToGyroscope = false,
    this.particleCount,
    this.hasPhysics = false,
    this.realtimeConfig,
  });

  factory StickerItem.fromCatalog({
    required String id,
    required String name,
    required StickerCategory category,
    required String type,
    required dynamic content,
    List<String> tags = const [],
    Color? defaultColor,
    bool isAnimated = false,
    bool isPremium = false,
    bool hasGradient = false,
    List<Color>? gradientColors,
    String? animationType,
    double? animationDuration,
    bool isLayered = false,
    int layerIndex = 0,
    String? author,
    Map<String, dynamic>? metadata,
    // Real-time parameters
    bool isRealTime = false,
    Duration? updateInterval,
    List<String>? requiresPermission,
    bool isInteractive = false,
    bool isDataDriven = false,
    bool respondsToTouch = false,
    bool respondsToAccelerometer = false,
    bool respondsToGyroscope = false,
    int? particleCount,
    bool hasPhysics = false,
    Map<String, dynamic>? realtimeConfig,
  }) {
    return StickerItem(
      id: id,
      name: name,
      category: category,
      type: type,
      content: content,
      tags: tags,
      defaultColor: defaultColor,
      isAnimated: isAnimated,
      isPremium: isPremium,
      hasGradient: hasGradient,
      gradientColors: gradientColors,
      animationType: animationType,
      animationDuration: animationDuration,
      isLayered: isLayered,
      layerIndex: layerIndex,
      author: author,
      createdAt: DateTime.now(),
      metadata: metadata,
      position: const Offset(0, 0),
      scale: 1.0,
      rotation: 0.0,
      isSelected: false,
      showControls: false,
      opacity: 1.0,
      // Real-time properties
      isRealTime: isRealTime,
      updateInterval: updateInterval,
      requiresPermission: requiresPermission,
      isInteractive: isInteractive,
      isDataDriven: isDataDriven,
      respondsToTouch: respondsToTouch,
      respondsToAccelerometer: respondsToAccelerometer,
      respondsToGyroscope: respondsToGyroscope,
      particleCount: particleCount,
      hasPhysics: hasPhysics,
      realtimeConfig: realtimeConfig,
    );
  }

  factory StickerItem.forCanvas({
    required String catalogId,
    required String name,
    required StickerCategory category,
    required String type,
    required dynamic content,
    List<String> tags = const [],
    Color? defaultColor,
    bool isAnimated = false,
    bool isPremium = false,
    bool hasGradient = false,
    List<Color>? gradientColors,
    String? animationType,
    double? animationDuration,
    bool isLayered = false,
    int layerIndex = 0,
    String? author,
    Map<String, dynamic>? metadata,
    required Offset position,
    double scale = 1.0,
    double rotation = 0.0,
    bool isSelected = false,
    bool showControls = false,
    double opacity = 1.0,
    // Real-time parameters
    bool isRealTime = false,
    Duration? updateInterval,
    List<String>? requiresPermission,
    bool isInteractive = false,
    bool isDataDriven = false,
    bool respondsToTouch = false,
    bool respondsToAccelerometer = false,
    bool respondsToGyroscope = false,
    int? particleCount,
    bool hasPhysics = false,
    Map<String, dynamic>? realtimeConfig,
  }) {
    return StickerItem(
      id: 'canvas_${DateTime.now().millisecondsSinceEpoch}_$catalogId',
      name: name,
      category: category,
      type: type,
      content: content,
      tags: tags,
      defaultColor: defaultColor,
      isAnimated: isAnimated,
      isPremium: isPremium,
      hasGradient: hasGradient,
      gradientColors: gradientColors,
      animationType: animationType,
      animationDuration: animationDuration,
      isLayered: isLayered,
      layerIndex: layerIndex,
      author: author,
      createdAt: DateTime.now(),
      metadata: metadata,
      position: position,
      scale: scale,
      rotation: rotation,
      isSelected: isSelected,
      showControls: showControls,
      opacity: opacity,
      // Real-time properties
      isRealTime: isRealTime,
      updateInterval: updateInterval,
      requiresPermission: requiresPermission,
      isInteractive: isInteractive,
      isDataDriven: isDataDriven,
      respondsToTouch: respondsToTouch,
      respondsToAccelerometer: respondsToAccelerometer,
      respondsToGyroscope: respondsToGyroscope,
      particleCount: particleCount,
      hasPhysics: hasPhysics,
      realtimeConfig: realtimeConfig,
    );
  }

  StickerItem copyWith({
    String? id,
    String? type,
    dynamic content,
    Offset? position,
    double? scale,
    double? rotation,
    bool? isSelected,
    bool? showControls,
    double? opacity,
    String? name,
    StickerCategory? category,
    List<String>? tags,
    Color? defaultColor,
    bool? isAnimated,
    bool? isPremium,
    bool? hasGradient,
    List<Color>? gradientColors,
    String? animationType,
    double? animationDuration,
    bool? isLayered,
    int? layerIndex,
    String? author,
    DateTime? createdAt,
    Map<String, dynamic>? metadata,
    // Real-time parameters
    bool? isRealTime,
    Duration? updateInterval,
    List<String>? requiresPermission,
    bool? isInteractive,
    bool? isDataDriven,
    bool? respondsToTouch,
    bool? respondsToAccelerometer,
    bool? respondsToGyroscope,
    int? particleCount,
    bool? hasPhysics,
    Map<String, dynamic>? realtimeConfig,
  }) {
    return StickerItem(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      position: position ?? this.position,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      isSelected: isSelected ?? this.isSelected,
      showControls: showControls ?? this.showControls,
      opacity: opacity ?? this.opacity,
      name: name ?? this.name,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      defaultColor: defaultColor ?? this.defaultColor,
      isAnimated: isAnimated ?? this.isAnimated,
      isPremium: isPremium ?? this.isPremium,
      hasGradient: hasGradient ?? this.hasGradient,
      gradientColors: gradientColors ?? this.gradientColors,
      animationType: animationType ?? this.animationType,
      animationDuration: animationDuration ?? this.animationDuration,
      isLayered: isLayered ?? this.isLayered,
      layerIndex: layerIndex ?? this.layerIndex,
      author: author ?? this.author,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
      // Real-time properties
      isRealTime: isRealTime ?? this.isRealTime,
      updateInterval: updateInterval ?? this.updateInterval,
      requiresPermission: requiresPermission ?? this.requiresPermission,
      isInteractive: isInteractive ?? this.isInteractive,
      isDataDriven: isDataDriven ?? this.isDataDriven,
      respondsToTouch: respondsToTouch ?? this.respondsToTouch,
      respondsToAccelerometer: respondsToAccelerometer ?? this.respondsToAccelerometer,
      respondsToGyroscope: respondsToGyroscope ?? this.respondsToGyroscope,
      particleCount: particleCount ?? this.particleCount,
      hasPhysics: hasPhysics ?? this.hasPhysics,
      realtimeConfig: realtimeConfig ?? this.realtimeConfig,
    );
  }

  bool get isCatalogItem =>
      position == const Offset(0, 0) && !isSelected && !showControls;
  bool get isCanvasItem => !isCatalogItem;

  // Real-time helper methods
  bool get needsUpdate {
    if (!isRealTime || updateInterval == null) return false;
    return DateTime.now().difference(_lastUpdate) >= updateInterval!;
  }

  bool get hasPermissions {
    if (requiresPermission == null || requiresPermission!.isEmpty) return true;
    // This would check actual permissions in real implementation
    return true;
  }

  void markUpdated() {
    _lastUpdate = DateTime.now();
  }

  void setAnimationValue(double value) {
    _animationValue = value;
  }

  double get animationValue => _animationValue;

  void setCachedData(dynamic data) {
    _cachedData = data;
  }

  dynamic get cachedData => _cachedData;

  bool get isUpdating => _isUpdating;

  void setUpdating(bool updating) {
    _isUpdating = updating;
  }

  StickerItem toCanvasItem(Offset canvasPosition) {
    return StickerItem.forCanvas(
      catalogId: id,
      name: name,
      category: category,
      type: type,
      content: content,
      tags: tags,
      defaultColor: defaultColor,
      isAnimated: isAnimated,
      isPremium: isPremium,
      hasGradient: hasGradient,
      gradientColors: gradientColors,
      animationType: animationType,
      animationDuration: animationDuration,
      isLayered: isLayered,
      layerIndex: layerIndex,
      author: author,
      metadata: metadata,
      position: canvasPosition,
      scale: 1.0,
      rotation: 0.0,
      isSelected: true,
      showControls: false,
      opacity: 1.0,
      // Real-time properties
      isRealTime: isRealTime,
      updateInterval: updateInterval,
      requiresPermission: requiresPermission,
      isInteractive: isInteractive,
      isDataDriven: isDataDriven,
      respondsToTouch: respondsToTouch,
      respondsToAccelerometer: respondsToAccelerometer,
      respondsToGyroscope: respondsToGyroscope,
      particleCount: particleCount,
      hasPhysics: hasPhysics,
      realtimeConfig: realtimeConfig,
    );
  }

  StickerItem toExportCopy() {
    return copyWith(
      isSelected: false,
      showControls: false,
    );
  }

  StickerItem toEditingCopy() {
    return copyWith(
      isSelected: true,
      showControls: true,
    );
  }

  // Helper method to get real-time configuration
  T? getRealtimeConfig<T>(String key) {
    if (realtimeConfig == null) return null;
    return realtimeConfig![key] as T?;
  }

  // Helper method to check if sticker needs specific permission
  bool requiresPermissionType(String permission) {
    return requiresPermission?.contains(permission) ?? false;
  }

  // Helper method to get permission list for UI
  List<String> get permissionList => requiresPermission ?? [];
}

// class StickerItem {
//   final String id;
//   final String type;
//   final dynamic content;
//   Offset position;
//   double scale;
//   double rotation;
//   bool isSelected;
//   bool showControls;
//   double opacity;

//   final String name;
//   final StickerCategory category;
//   final List<String> tags;
//   late final Color? defaultColor;
//   final bool isAnimated;
//   final bool isPremium;
//   final bool hasGradient;
//   final List<Color>? gradientColors;
//   final String?
//       animationType; // 'bounce', 'rotate', 'pulse', 'shake', 'glow', 'wiggle', 'heartbeat'
//   final double? animationDuration;
//   final bool isLayered;
//   final int layerIndex;
//   final String? author; // For custom stickers
//   final DateTime? createdAt;
//   final Map<String, dynamic>? metadata; // For additional properties

//   StickerItem({
//     required this.id,
//     required this.type,
//     required this.content,
//     this.position = const Offset(100, 100),
//     this.scale = 1.0,
//     this.rotation = 0.0,
//     this.isSelected = false,
//     this.showControls = false,
//     this.opacity = 1.0,
//     required this.name,
//     required this.category,
//     this.tags = const [],
//     this.defaultColor,
//     this.isAnimated = false,
//     this.isPremium = false,
//     this.hasGradient = false,
//     this.gradientColors,
//     this.animationType,
//     this.animationDuration,
//     this.isLayered = false,
//     this.layerIndex = 0,
//     this.author,
//     this.createdAt,
//     this.metadata,
//   });

//   factory StickerItem.fromCatalog({
//     required String id,
//     required String name,
//     required StickerCategory category,
//     required String type,
//     required dynamic content,
//     List<String> tags = const [],
//     Color? defaultColor,
//     bool isAnimated = false,
//     bool isPremium = false,
//     bool hasGradient = false,
//     List<Color>? gradientColors,
//     String? animationType,
//     double? animationDuration,
//     bool isLayered = false,
//     int layerIndex = 0,
//     String? author,
//     Map<String, dynamic>? metadata,
//   }) {
//     return StickerItem(
//       id: id,
//       name: name,
//       category: category,
//       type: type,
//       content: content,
//       tags: tags,
//       defaultColor: defaultColor,
//       isAnimated: isAnimated,
//       isPremium: isPremium,
//       hasGradient: hasGradient,
//       gradientColors: gradientColors,
//       animationType: animationType,
//       animationDuration: animationDuration,
//       isLayered: isLayered,
//       layerIndex: layerIndex,
//       author: author,
//       createdAt: DateTime.now(),
//       metadata: metadata,
//       position: const Offset(0, 0),
//       scale: 1.0,
//       rotation: 0.0,
//       isSelected: false,
//       showControls: false,
//       opacity: 1.0,
//     );
//   }

//   factory StickerItem.forCanvas({
//     required String catalogId,
//     required String name,
//     required StickerCategory category,
//     required String type,
//     required dynamic content,
//     List<String> tags = const [],
//     Color? defaultColor,
//     bool isAnimated = false,
//     bool isPremium = false,
//     bool hasGradient = false,
//     List<Color>? gradientColors,
//     String? animationType,
//     double? animationDuration,
//     bool isLayered = false,
//     int layerIndex = 0,
//     String? author,
//     Map<String, dynamic>? metadata,
//     required Offset position,
//     double scale = 1.0,
//     double rotation = 0.0,
//     bool isSelected = false,
//     bool showControls = false,
//     double opacity = 1.0,
//   }) {
//     return StickerItem(
//       id: 'canvas_${DateTime.now().millisecondsSinceEpoch}_$catalogId',
//       name: name,
//       category: category,
//       type: type,
//       content: content,
//       tags: tags,
//       defaultColor: defaultColor,
//       isAnimated: isAnimated,
//       isPremium: isPremium,
//       hasGradient: hasGradient,
//       gradientColors: gradientColors,
//       animationType: animationType,
//       animationDuration: animationDuration,
//       isLayered: isLayered,
//       layerIndex: layerIndex,
//       author: author,
//       createdAt: DateTime.now(),
//       metadata: metadata,
//       position: position,
//       scale: scale,
//       rotation: rotation,
//       isSelected: isSelected,
//       showControls: showControls,
//       opacity: opacity,
//     );
//   }

//   StickerItem copyWith({
//     String? id,
//     String? type,
//     dynamic content,
//     Offset? position,
//     double? scale,
//     double? rotation,
//     bool? isSelected,
//     bool? showControls,
//     double? opacity,
//     String? name,
//     StickerCategory? category,
//     List<String>? tags,
//     Color? defaultColor,
//     bool? isAnimated,
//     bool? isPremium,
//     bool? hasGradient,
//     List<Color>? gradientColors,
//     String? animationType,
//     double? animationDuration,
//     bool? isLayered,
//     int? layerIndex,
//     String? author,
//     DateTime? createdAt,
//     Map<String, dynamic>? metadata,
//   }) {
//     return StickerItem(
//       id: id ?? this.id,
//       type: type ?? this.type,
//       content: content ?? this.content,
//       position: position ?? this.position,
//       scale: scale ?? this.scale,
//       rotation: rotation ?? this.rotation,
//       isSelected: isSelected ?? this.isSelected,
//       showControls: showControls ?? this.showControls,
//       opacity: opacity ?? this.opacity,
//       name: name ?? this.name,
//       category: category ?? this.category,
//       tags: tags ?? this.tags,
//       defaultColor: defaultColor ?? this.defaultColor,
//       isAnimated: isAnimated ?? this.isAnimated,
//       isPremium: isPremium ?? this.isPremium,
//       hasGradient: hasGradient ?? this.hasGradient,
//       gradientColors: gradientColors ?? this.gradientColors,
//       animationType: animationType ?? this.animationType,
//       animationDuration: animationDuration ?? this.animationDuration,
//       isLayered: isLayered ?? this.isLayered,
//       layerIndex: layerIndex ?? this.layerIndex,
//       author: author ?? this.author,
//       createdAt: createdAt ?? this.createdAt,
//       metadata: metadata ?? this.metadata,
//     );
//   }

//   bool get isCatalogItem =>
//       position == const Offset(0, 0) && !isSelected && !showControls;
//   bool get isCanvasItem => !isCatalogItem;

//   StickerItem toCanvasItem(Offset canvasPosition) {
//     return StickerItem.forCanvas(
//       catalogId: id,
//       name: name,
//       category: category,
//       type: type,
//       content: content,
//       tags: tags,
//       defaultColor: defaultColor,
//       isAnimated: isAnimated,
//       isPremium: isPremium,
//       hasGradient: hasGradient,
//       gradientColors: gradientColors,
//       animationType: animationType,
//       animationDuration: animationDuration,
//       isLayered: isLayered,
//       layerIndex: layerIndex,
//       author: author,
//       metadata: metadata,
//       position: canvasPosition,
//       scale: 1.0,
//       rotation: 0.0,
//       isSelected: true,
//       showControls: false,
//       opacity: 1.0,
//     );
//   }

//   StickerItem toExportCopy() {
//     return copyWith(
//       isSelected: false,
//       showControls: false,
//     );
//   }

//   StickerItem toEditingCopy() {
//     return copyWith(
//       isSelected: true,
//       showControls: true,
//     );
//   }
// }

enum StickerCategory {
  emojis,
  

  quotes,
 
  reactions,
  
  memes,
  
  motivation,

  
  
}

class StickerDatabase {
  static const List<List<Color>> gradientCombinations = [
    [Colors.purple, Colors.pink],
    [Colors.blue, Colors.cyan],
    [Colors.orange, Colors.red],
    [Colors.green, Colors.lime],
    [Colors.indigo, Colors.purple],
    [Colors.pink, Colors.orange],
    [Colors.teal, Colors.blue],
    [Colors.amber, Colors.orange],
    [Colors.deepPurple, Colors.pink],
    [Colors.lightBlue, Colors.purple],
    [Colors.red, Colors.pink, Colors.orange],
    [Colors.blue, Colors.purple, Colors.pink],
    [Colors.green, Colors.teal, Colors.cyan],
    [Colors.yellow, Colors.orange, Colors.red],
    [Colors.indigo, Colors.blue, Colors.cyan],
  ];

  static List<StickerItem> getAllStickers() {
    return [
      ...getEmojis(),
    
      ...getQuoteStickers(),
     
      ...getReactionStickers(),
     
      ...getMemeStickers(),
    
      ...getMotivationStickers(),
     
   
     
    ];
  }
  static List<StickerItem> getByCategoryAndSearch(
      StickerCategory? category, String search) {
    var stickers = getAllStickers();

    if (category != null) {
      stickers = stickers.where((s) => s.category == category).toList();
    }

    if (search.isNotEmpty) {
      stickers = stickers
          .where((s) =>
              s.name.toLowerCase().contains(search.toLowerCase()) ||
              s.tags.any(
                  (tag) => tag.toLowerCase().contains(search.toLowerCase())) ||
              s.content.toString().toLowerCase().contains(search.toLowerCase()))
          .toList();
    }

    return stickers;
  }

  static List<StickerItem> getEmojis() {
    return [
      StickerItem.fromCatalog(
          id: 'emoji_1',
          name: 'Grinning Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😀',
          tags: ['happy', 'smile', 'joy']),
      StickerItem.fromCatalog(
          id: 'emoji_2',
          name: 'Face with Tears of Joy',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😂',
          tags: ['laugh', 'funny', 'lol'],
          isAnimated: true,
          animationType: 'bounce'),
      StickerItem.fromCatalog(
          id: 'emoji_3',
          name: 'Smiling Face with Heart-Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😍',
          tags: ['love', 'heart', 'crush'],
          isAnimated: true,
          animationType: 'heartbeat'),
      StickerItem.fromCatalog(
          id: 'emoji_4',
          name: 'Face Blowing a Kiss',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😘',
          tags: ['kiss', 'love', 'romance']),
      StickerItem.fromCatalog(
          id: 'emoji_5',
          name: 'Winking Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😉',
          tags: ['wink', 'flirt', 'playful']),
      StickerItem.fromCatalog(
          id: 'emoji_6',
          name: 'Smiling Face with Smiling Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😊',
          tags: ['happy', 'smile', 'gentle']),
      StickerItem.fromCatalog(
          id: 'emoji_7',
          name: 'Face Savoring Food',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😋',
          tags: ['delicious', 'food', 'yum']),
      StickerItem.fromCatalog(
          id: 'emoji_8',
          name: 'Smiling Face with Sunglasses',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😎',
          tags: ['cool', 'sunglasses', 'awesome']),
      StickerItem.fromCatalog(
          id: 'emoji_9',
          name: 'Smiling Face with Hearts',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🥰',
          tags: ['love', 'adore', 'hearts']),
      StickerItem.fromCatalog(
          id: 'emoji_10',
          name: 'Star-Struck',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤩',
          tags: ['star', 'amazing', 'wow']),
      StickerItem.fromCatalog(
          id: 'emoji_11',
          name: 'Thinking Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤔',
          tags: ['think', 'hmm', 'wondering']),
      StickerItem.fromCatalog(
          id: 'emoji_12',
          name: 'Face with Rolling Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙄',
          tags: ['roll', 'annoyed', 'whatever']),
      StickerItem.fromCatalog(
          id: 'emoji_13',
          name: 'Face with Raised Eyebrow',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤨',
          tags: ['suspicious', 'doubt', 'questioning']),
      StickerItem.fromCatalog(
          id: 'emoji_14',
          name: 'Neutral Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😐',
          tags: ['neutral', 'meh', 'blank']),
      StickerItem.fromCatalog(
          id: 'emoji_15',
          name: 'Expressionless Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😑',
          tags: ['blank', 'expressionless', 'deadpan']),
      StickerItem.fromCatalog(
          id: 'emoji_16',
          name: 'Face Without Mouth',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😶',
          tags: ['silence', 'quiet', 'speechless']),
      StickerItem.fromCatalog(
          id: 'emoji_17',
          name: 'Smirking Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😏',
          tags: ['smirk', 'sly', 'mischievous']),
      StickerItem.fromCatalog(
          id: 'emoji_18',
          name: 'Unamused Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😒',
          tags: ['unamused', 'unimpressed', 'meh']),
      StickerItem.fromCatalog(
          id: 'emoji_19',
          name: 'Face with Rolling Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙄',
          tags: ['eye roll', 'annoyed', 'sarcastic']),
      StickerItem.fromCatalog(
          id: 'emoji_20',
          name: 'Grimacing Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😬',
          tags: ['grimace', 'awkward', 'uncomfortable']),
      StickerItem.fromCatalog(
          id: 'emoji_21',
          name: 'Beaming Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😁',
          tags: ['happy', 'excited', 'big smile']),
      StickerItem.fromCatalog(
          id: 'emoji_22',
          name: 'Grinning Squinting Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😆',
          tags: ['laugh', 'happy', 'excited']),
      StickerItem.fromCatalog(
          id: 'emoji_23',
          name: 'Rolling on Floor Laughing',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤣',
          tags: ['rofl', 'hilarious', 'laughter'],
          isAnimated: true,
          animationType: 'shake'),
      StickerItem.fromCatalog(
          id: 'emoji_24',
          name: 'Slightly Smiling Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙂',
          tags: ['smile', 'content', 'pleasant']),
      StickerItem.fromCatalog(
          id: 'emoji_25',
          name: 'Upside-Down Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙃',
          tags: ['silly', 'sarcastic', 'upside down']),
      StickerItem.fromCatalog(
          id: 'emoji_26',
          name: 'Kissing Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😗',
          tags: ['kiss', 'affection', 'love']),
      StickerItem.fromCatalog(
          id: 'emoji_27',
          name: 'Kissing Face with Smiling Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😙',
          tags: ['kiss', 'happy', 'affection']),
      StickerItem.fromCatalog(
          id: 'emoji_28',
          name: 'Kissing Face with Closed Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😚',
          tags: ['kiss', 'peaceful', 'love']),
      StickerItem.fromCatalog(
          id: 'emoji_29',
          name: 'Face with Tongue',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😛',
          tags: ['tongue', 'playful', 'silly']),
      StickerItem.fromCatalog(
          id: 'emoji_30',
          name: 'Winking Face with Tongue',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😜',
          tags: ['wink', 'tongue', 'playful']),
      StickerItem.fromCatalog(
          id: 'emoji_31',
          name: 'Red Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '❤️',
          tags: ['love', 'heart', 'red', 'romance'],
          isAnimated: true,
          animationType: 'heartbeat'),
      StickerItem.fromCatalog(
          id: 'emoji_32',
          name: 'Orange Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🧡',
          tags: ['love', 'heart', 'orange', 'friendship']),
      StickerItem.fromCatalog(
          id: 'emoji_33',
          name: 'Yellow Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💛',
          tags: ['love', 'heart', 'yellow', 'friendship']),
      StickerItem.fromCatalog(
          id: 'emoji_34',
          name: 'Green Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💚',
          tags: ['love', 'heart', 'green', 'nature']),
      StickerItem.fromCatalog(
          id: 'emoji_35',
          name: 'Blue Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💙',
          tags: ['love', 'heart', 'blue', 'trust']),
      StickerItem.fromCatalog(
          id: 'emoji_36',
          name: 'Purple Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💜',
          tags: ['love', 'heart', 'purple', 'compassion']),
      StickerItem.fromCatalog(
          id: 'emoji_37',
          name: 'Black Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🖤',
          tags: ['love', 'heart', 'black', 'dark']),
      StickerItem.fromCatalog(
          id: 'emoji_38',
          name: 'White Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤍',
          tags: ['love', 'heart', 'white', 'pure']),
      StickerItem.fromCatalog(
          id: 'emoji_39',
          name: 'Brown Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤎',
          tags: ['love', 'heart', 'brown', 'earth']),
      StickerItem.fromCatalog(
          id: 'emoji_40',
          name: 'Broken Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💔',
          tags: ['broken', 'heart', 'sad', 'breakup']),
      StickerItem.fromCatalog(
          id: 'emoji_41',
          name: 'Heart Exclamation',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '❣️',
          tags: ['heart', 'exclamation', 'love']),
      StickerItem.fromCatalog(
          id: 'emoji_42',
          name: 'Two Hearts',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💕',
          tags: ['two hearts', 'love', 'romance']),
      StickerItem.fromCatalog(
          id: 'emoji_43',
          name: 'Revolving Hearts',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💞',
          tags: ['revolving', 'hearts', 'love'],
          isAnimated: true,
          animationType: 'rotate'),
      StickerItem.fromCatalog(
          id: 'emoji_44',
          name: 'Beating Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💓',
          tags: ['beating', 'heart', 'pulse'],
          isAnimated: true,
          animationType: 'pulse'),
      StickerItem.fromCatalog(
          id: 'emoji_45',
          name: 'Growing Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💗',
          tags: ['growing', 'heart', 'expanding']),
      StickerItem.fromCatalog(
          id: 'emoji_46',
          name: 'Sparkling Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💖',
          tags: ['sparkling', 'heart', 'special'],
          isAnimated: true,
          animationType: 'glow'),
      StickerItem.fromCatalog(
          id: 'emoji_47',
          name: 'Fire',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🔥',
          tags: ['fire', 'hot', 'trending', 'flame'],
          isAnimated: true,
          animationType: 'wiggle'),
      StickerItem.fromCatalog(
          id: 'emoji_48',
          name: 'Sparkles',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '✨',
          tags: ['sparkle', 'magic', 'shine', 'glitter'],
          isAnimated: true,
          animationType: 'glow'),
      StickerItem.fromCatalog(
          id: 'emoji_49',
          name: 'Star',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '⭐',
          tags: ['star', 'favorite', 'rating']),
      StickerItem.fromCatalog(
          id: 'emoji_50',
          name: 'Glowing Star',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌟',
          tags: ['star', 'bright', 'shining'],
          isAnimated: true,
          animationType: 'pulse'),
      StickerItem.fromCatalog(
          id: 'emoji_51',
          name: 'Thumbs Up',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👍',
          tags: ['like', 'good', 'approve', 'yes']),
      StickerItem.fromCatalog(
          id: 'emoji_52',
          name: 'Thumbs Down',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👎',
          tags: ['dislike', 'bad', 'disapprove', 'no']),
      StickerItem.fromCatalog(
          id: 'emoji_53',
          name: 'Clapping Hands',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👏',
          tags: ['clap', 'applause', 'bravo'],
          isAnimated: true,
          animationType: 'bounce'),
      StickerItem.fromCatalog(
          id: 'emoji_54',
          name: 'Raising Hands',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙌',
          tags: ['celebration', 'praise', 'hooray']),
      StickerItem.fromCatalog(
          id: 'emoji_55',
          name: 'OK Hand',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👌',
          tags: ['ok', 'perfect', 'fine']),
      StickerItem.fromCatalog(
          id: 'emoji_56',
          name: 'Peace Sign',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '✌️',
          tags: ['peace', 'victory', 'two']),
      StickerItem.fromCatalog(
          id: 'emoji_57',
          name: 'Crossed Fingers',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤞',
          tags: ['luck', 'hope', 'fingers crossed']),
      StickerItem.fromCatalog(
          id: 'emoji_58',
          name: 'Love-You Gesture',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤟',
          tags: ['love you', 'sign language', 'rock']),
      StickerItem.fromCatalog(
          id: 'emoji_59',
          name: 'Sign of Horns',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤘',
          tags: ['rock', 'horns', 'metal']),
      StickerItem.fromCatalog(
          id: 'emoji_60',
          name: 'Call Me Hand',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤙',
          tags: ['call me', 'shaka', 'hang loose']),
      StickerItem.fromCatalog(
          id: 'emoji_61',
          name: 'Pointing Right',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👉',
          tags: ['point', 'right', 'direction']),
      StickerItem.fromCatalog(
          id: 'emoji_62',
          name: 'Pointing Left',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👈',
          tags: ['point', 'left', 'direction']),
      StickerItem.fromCatalog(
          id: 'emoji_63',
          name: 'Pointing Up',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👆',
          tags: ['point', 'up', 'direction']),
      StickerItem.fromCatalog(
          id: 'emoji_64',
          name: 'Pointing Down',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👇',
          tags: ['point', 'down', 'direction']),
      StickerItem.fromCatalog(
          id: 'emoji_65',
          name: 'Raised Hand',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '✋',
          tags: ['stop', 'high five', 'hand']),
      StickerItem.fromCatalog(
          id: 'emoji_66',
          name: 'Raised Back of Hand',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤚',
          tags: ['stop', 'back of hand', 'halt']),
      StickerItem.fromCatalog(
          id: 'emoji_67',
          name: 'Raised Fist',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '✊',
          tags: ['fist', 'power', 'strength']),
      StickerItem.fromCatalog(
          id: 'emoji_68',
          name: 'Oncoming Fist',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👊',
          tags: ['punch', 'fist bump', 'power']),
      StickerItem.fromCatalog(
          id: 'emoji_69',
          name: 'Waving Hand',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👋',
          tags: ['wave', 'hello', 'goodbye'],
          isAnimated: true,
          animationType: 'wiggle'),
      StickerItem.fromCatalog(
          id: 'emoji_70',
          name: 'Folded Hands',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙏',
          tags: ['pray', 'please', 'thank you']),
      StickerItem.fromCatalog(
          id: 'emoji_71',
          name: 'Crying Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😢',
          tags: ['cry', 'sad', 'tear']),
      StickerItem.fromCatalog(
          id: 'emoji_72',
          name: 'Loudly Crying Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😭',
          tags: ['cry', 'sobbing', 'tears']),
      StickerItem.fromCatalog(
          id: 'emoji_73',
          name: 'Face with Steam',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😤',
          tags: ['angry', 'mad', 'frustrated']),
      StickerItem.fromCatalog(
          id: 'emoji_74',
          name: 'Pouting Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😡',
          tags: ['angry', 'mad', 'rage']),
      StickerItem.fromCatalog(
          id: 'emoji_75',
          name: 'Angry Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😠',
          tags: ['angry', 'mad', 'upset']),
      StickerItem.fromCatalog(
          id: 'emoji_76',
          name: 'Face with Symbols',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤬',
          tags: ['swearing', 'angry', 'censored']),
      StickerItem.fromCatalog(
          id: 'emoji_77',
          name: 'Skull',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💀',
          tags: ['skull', 'dead', 'funny', 'dying']),
      StickerItem.fromCatalog(
          id: 'emoji_78',
          name: 'Skull and Crossbones',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '☠️',
          tags: ['danger', 'poison', 'death']),
      StickerItem.fromCatalog(
          id: 'emoji_79',
          name: 'Ghost',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👻',
          tags: ['ghost', 'spooky', 'boo']),
      StickerItem.fromCatalog(
          id: 'emoji_80',
          name: 'Alien',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👽',
          tags: ['alien', 'space', 'ufo']),
      StickerItem.fromCatalog(
          id: 'emoji_81',
          name: 'Robot',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤖',
          tags: ['robot', 'ai', 'technology']),
      StickerItem.fromCatalog(
          id: 'emoji_82',
          name: 'Pile of Poo',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💩',
          tags: ['poop', 'funny', 'silly']),
      StickerItem.fromCatalog(
          id: 'emoji_83',
          name: 'Clown Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤡',
          tags: ['clown', 'funny', 'circus']),
      StickerItem.fromCatalog(
          id: 'emoji_84',
          name: 'Ogre',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👹',
          tags: ['ogre', 'monster', 'scary']),
      StickerItem.fromCatalog(
          id: 'emoji_85',
          name: 'Goblin',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👺',
          tags: ['goblin', 'monster', 'scary']),
      StickerItem.fromCatalog(
          id: 'emoji_86',
          name: 'Dog Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐶',
          tags: ['dog', 'pet', 'puppy']),
      StickerItem.fromCatalog(
          id: 'emoji_87',
          name: 'Cat Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐱',
          tags: ['cat', 'pet', 'kitten']),
      StickerItem.fromCatalog(
          id: 'emoji_88',
          name: 'Mouse Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐭',
          tags: ['mouse', 'cute', 'small']),
      StickerItem.fromCatalog(
          id: 'emoji_89',
          name: 'Hamster',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐹',
          tags: ['hamster', 'cute', 'pet']),
      StickerItem.fromCatalog(
          id: 'emoji_90',
          name: 'Rabbit Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐰',
          tags: ['rabbit', 'bunny', 'cute']),
      StickerItem.fromCatalog(
          id: 'emoji_91',
          name: 'Fox',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🦊',
          tags: ['fox', 'clever', 'wild']),
      StickerItem.fromCatalog(
          id: 'emoji_92',
          name: 'Bear',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐻',
          tags: ['bear', 'strong', 'wild']),
      StickerItem.fromCatalog(
          id: 'emoji_93',
          name: 'Panda',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐼',
          tags: ['panda', 'cute', 'china']),
      StickerItem.fromCatalog(
          id: 'emoji_94',
          name: 'Koala',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐨',
          tags: ['koala', 'australia', 'cute']),
      StickerItem.fromCatalog(
          id: 'emoji_95',
          name: 'Tiger Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐯',
          tags: ['tiger', 'wild', 'fierce']),
      StickerItem.fromCatalog(
          id: 'emoji_96',
          name: 'Lion',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🦁',
          tags: ['lion', 'king', 'brave']),
      StickerItem.fromCatalog(
          id: 'emoji_97',
          name: 'Cow Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐮',
          tags: ['cow', 'farm', 'milk']),
      StickerItem.fromCatalog(
          id: 'emoji_98',
          name: 'Pig Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐷',
          tags: ['pig', 'farm', 'cute']),
      StickerItem.fromCatalog(
          id: 'emoji_99',
          name: 'Unicorn',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🦄',
          tags: ['unicorn', 'magic', 'fantasy'],
          isAnimated: true,
          animationType: 'glow'),
      StickerItem.fromCatalog(
          id: 'emoji_100',
          name: 'Horse Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐴',
          tags: ['horse', 'gallop', 'fast']),
      StickerItem.fromCatalog(
          id: 'emoji_101',
          name: 'Monkey Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐵',
          tags: ['monkey', 'playful', 'banana']),
      StickerItem.fromCatalog(
          id: 'emoji_102',
          name: 'See-No-Evil Monkey',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙈',
          tags: ['monkey', 'see no evil', 'shy']),
      StickerItem.fromCatalog(
          id: 'emoji_103',
          name: 'Hear-No-Evil Monkey',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙉',
          tags: ['monkey', 'hear no evil', 'ignore']),
      StickerItem.fromCatalog(
          id: 'emoji_104',
          name: 'Speak-No-Evil Monkey',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🙊',
          tags: ['monkey', 'speak no evil', 'quiet']),
      StickerItem.fromCatalog(
          id: 'emoji_105',
          name: 'Chicken',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐔',
          tags: ['chicken', 'farm', 'bird']),
      StickerItem.fromCatalog(
          id: 'emoji_106',
          name: 'Penguin',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐧',
          tags: ['penguin', 'cold', 'cute']),
      StickerItem.fromCatalog(
          id: 'emoji_107',
          name: 'Bird',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐦',
          tags: ['bird', 'fly', 'tweet']),
      StickerItem.fromCatalog(
          id: 'emoji_108',
          name: 'Baby Chick',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐤',
          tags: ['chick', 'baby', 'cute']),
      StickerItem.fromCatalog(
          id: 'emoji_109',
          name: 'Hatching Chick',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐣',
          tags: ['hatching', 'birth', 'new']),
      StickerItem.fromCatalog(
          id: 'emoji_110',
          name: 'Eagle',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🦅',
          tags: ['eagle', 'freedom', 'powerful']),
      StickerItem.fromCatalog(
          id: 'emoji_111',
          name: 'Fish',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐟',
          tags: ['fish', 'ocean', 'swim']),
      StickerItem.fromCatalog(
          id: 'emoji_112',
          name: 'Tropical Fish',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐠',
          tags: ['tropical fish', 'colorful', 'ocean']),
      StickerItem.fromCatalog(
          id: 'emoji_113',
          name: 'Blowfish',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐡',
          tags: ['blowfish', 'puffer', 'spiky']),
      StickerItem.fromCatalog(
          id: 'emoji_114',
          name: 'Shark',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🦈',
          tags: ['shark', 'dangerous', 'ocean']),
      StickerItem.fromCatalog(
          id: 'emoji_115',
          name: 'Octopus',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐙',
          tags: ['octopus', 'tentacles', 'smart']),
      StickerItem.fromCatalog(
          id: 'emoji_116',
          name: 'Whale',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐳',
          tags: ['whale', 'big', 'ocean']),
      StickerItem.fromCatalog(
          id: 'emoji_117',
          name: 'Dolphin',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐬',
          tags: ['dolphin', 'smart', 'friendly']),
      StickerItem.fromCatalog(
          id: 'emoji_118',
          name: 'Butterfly',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🦋',
          tags: ['butterfly', 'beautiful', 'transformation']),
      StickerItem.fromCatalog(
          id: 'emoji_119',
          name: 'Bug',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐛',
          tags: ['bug', 'insect', 'crawl']),
      StickerItem.fromCatalog(
          id: 'emoji_120',
          name: 'Ant',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐜',
          tags: ['ant', 'worker', 'small']),
      StickerItem.fromCatalog(
          id: 'emoji_121',
          name: 'Bee',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐝',
          tags: ['bee', 'honey', 'busy']),
      StickerItem.fromCatalog(
          id: 'emoji_122',
          name: 'Ladybug',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐞',
          tags: ['ladybug', 'lucky', 'red']),
      StickerItem.fromCatalog(
          id: 'emoji_123',
          name: 'Spider',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🕷️',
          tags: ['spider', 'web', 'scary']),
      StickerItem.fromCatalog(
          id: 'emoji_124',
          name: 'Snail',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐌',
          tags: ['snail', 'slow', 'shell']),
      StickerItem.fromCatalog(
          id: 'emoji_125',
          name: 'Snake',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🐍',
          tags: ['snake', 'slither', 'dangerous']),
      StickerItem.fromCatalog(
          id: 'emoji_126',
          name: 'Cactus',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌵',
          tags: ['cactus', 'desert', 'prickly']),
      StickerItem.fromCatalog(
          id: 'emoji_127',
          name: 'Christmas Tree',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎄',
          tags: ['christmas', 'tree', 'holiday']),
      StickerItem.fromCatalog(
          id: 'emoji_128',
          name: 'Evergreen Tree',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌲',
          tags: ['tree', 'forest', 'nature']),
      StickerItem.fromCatalog(
          id: 'emoji_129',
          name: 'Deciduous Tree',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌳',
          tags: ['tree', 'leaves', 'nature']),
      StickerItem.fromCatalog(
          id: 'emoji_130',
          name: 'Four Leaf Clover',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍀',
          tags: ['clover', 'lucky', 'ireland']),
      StickerItem.fromCatalog(
          id: 'emoji_131',
          name: 'Shamrock',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '☘️',
          tags: ['shamrock', 'ireland', 'green']),
      StickerItem.fromCatalog(
          id: 'emoji_132',
          name: 'Rose',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌹',
          tags: ['rose', 'love', 'romantic']),
      StickerItem.fromCatalog(
          id: 'emoji_133',
          name: 'Tulip',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌷',
          tags: ['tulip', 'spring', 'flower']),
      StickerItem.fromCatalog(
          id: 'emoji_134',
          name: 'Sunflower',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌻',
          tags: ['sunflower', 'bright', 'yellow']),
      StickerItem.fromCatalog(
          id: 'emoji_135',
          name: 'Blossom',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌸',
          tags: ['blossom', 'pink', 'spring']),
      StickerItem.fromCatalog(
          id: 'emoji_136',
          name: 'Sun',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '☀️',
          tags: ['sun', 'sunny', 'bright']),
      StickerItem.fromCatalog(
          id: 'emoji_137',
          name: 'Sun with Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌞',
          tags: ['sun', 'happy', 'face']),
      StickerItem.fromCatalog(
          id: 'emoji_138',
          name: 'Full Moon',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌕',
          tags: ['moon', 'full', 'night']),
      StickerItem.fromCatalog(
          id: 'emoji_139',
          name: 'New Moon',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌑',
          tags: ['moon', 'new', 'dark']),
      StickerItem.fromCatalog(
          id: 'emoji_140',
          name: 'Crescent Moon',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌙',
          tags: ['moon', 'crescent', 'night']),
      StickerItem.fromCatalog(
          id: 'emoji_141',
          name: 'Cloud',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '☁️',
          tags: ['cloud', 'weather', 'sky']),
      StickerItem.fromCatalog(
          id: 'emoji_142',
          name: 'Rain Cloud',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌧️',
          tags: ['rain', 'weather', 'wet']),
      StickerItem.fromCatalog(
          id: 'emoji_143',
          name: 'Thunder Cloud',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '⛈️',
          tags: ['thunder', 'storm', 'lightning']),
      StickerItem.fromCatalog(
          id: 'emoji_144',
          name: 'Lightning',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '⚡',
          tags: ['lightning', 'electric', 'power']),
      StickerItem.fromCatalog(
          id: 'emoji_145',
          name: 'Rainbow',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌈',
          tags: ['rainbow', 'colorful', 'hope']),
      StickerItem.fromCatalog(
          id: 'emoji_146',
          name: 'Red Apple',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍎',
          tags: ['apple', 'fruit', 'healthy']),
      StickerItem.fromCatalog(
          id: 'emoji_147',
          name: 'Green Apple',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍏',
          tags: ['apple', 'green', 'sour']),
      StickerItem.fromCatalog(
          id: 'emoji_148',
          name: 'Banana',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍌',
          tags: ['banana', 'yellow', 'potassium']),
      StickerItem.fromCatalog(
          id: 'emoji_149',
          name: 'Orange',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍊',
          tags: ['orange', 'citrus', 'vitamin']),
      StickerItem.fromCatalog(
          id: 'emoji_150',
          name: 'Grapes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍇',
          tags: ['grapes', 'wine', 'purple']),
      StickerItem.fromCatalog(
          id: 'emoji_151',
          name: 'Strawberry',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍓',
          tags: ['strawberry', 'sweet', 'red']),
      StickerItem.fromCatalog(
          id: 'emoji_152',
          name: 'Watermelon',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍉',
          tags: ['watermelon', 'summer', 'juicy']),
      StickerItem.fromCatalog(
          id: 'emoji_153',
          name: 'Peach',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍑',
          tags: ['peach', 'soft', 'sweet']),
      StickerItem.fromCatalog(
          id: 'emoji_154',
          name: 'Pineapple',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍍',
          tags: ['pineapple', 'tropical', 'crown']),
      StickerItem.fromCatalog(
          id: 'emoji_155',
          name: 'Avocado',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🥑',
          tags: ['avocado', 'healthy', 'green']),
      StickerItem.fromCatalog(
          id: 'emoji_156',
          name: 'Pizza',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍕',
          tags: ['pizza', 'italian', 'cheese']),
      StickerItem.fromCatalog(
          id: 'emoji_157',
          name: 'Hamburger',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍔',
          tags: ['burger', 'fast food', 'meat']),
      StickerItem.fromCatalog(
          id: 'emoji_158',
          name: 'Hot Dog',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌭',
          tags: ['hot dog', 'sausage', 'american']),
      StickerItem.fromCatalog(
          id: 'emoji_159',
          name: 'Taco',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌮',
          tags: ['taco', 'mexican', 'spicy']),
      StickerItem.fromCatalog(
          id: 'emoji_160',
          name: 'Burrito',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🌯',
          tags: ['burrito', 'wrap', 'filling']),
      StickerItem.fromCatalog(
          id: 'emoji_161',
          name: 'French Fries',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍟',
          tags: ['fries', 'potato', 'crispy']),
      StickerItem.fromCatalog(
          id: 'emoji_162',
          name: 'Popcorn',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍿',
          tags: ['popcorn', 'movie', 'snack']),
      StickerItem.fromCatalog(
          id: 'emoji_163',
          name: 'Pretzel',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🥨',
          tags: ['pretzel', 'salty', 'twisted']),
      StickerItem.fromCatalog(
          id: 'emoji_164',
          name: 'Ice Cream',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍦',
          tags: ['ice cream', 'cold', 'sweet']),
      StickerItem.fromCatalog(
          id: 'emoji_165',
          name: 'Birthday Cake',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎂',
          tags: ['cake', 'birthday', 'celebration']),
      StickerItem.fromCatalog(
          id: 'emoji_166',
          name: 'Cupcake',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🧁',
          tags: ['cupcake', 'sweet', 'frosting']),
      StickerItem.fromCatalog(
          id: 'emoji_167',
          name: 'Cookie',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍪',
          tags: ['cookie', 'chocolate chip', 'sweet']),
      StickerItem.fromCatalog(
          id: 'emoji_168',
          name: 'Doughnut',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍩',
          tags: ['donut', 'glazed', 'sweet']),
      StickerItem.fromCatalog(
          id: 'emoji_169',
          name: 'Chocolate Bar',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍫',
          tags: ['chocolate', 'sweet', 'cocoa']),
      StickerItem.fromCatalog(
          id: 'emoji_170',
          name: 'Candy',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍬',
          tags: ['candy', 'sweet', 'wrapper']),
      StickerItem.fromCatalog(
          id: 'emoji_171',
          name: 'Lollipop',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍭',
          tags: ['lollipop', 'sucker', 'stick']),
      StickerItem.fromCatalog(
          id: 'emoji_172',
          name: 'Coffee',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '☕',
          tags: ['coffee', 'caffeine', 'morning']),
      StickerItem.fromCatalog(
          id: 'emoji_173',
          name: 'Tea',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍵',
          tags: ['tea', 'green', 'hot']),
      StickerItem.fromCatalog(
          id: 'emoji_174',
          name: 'Wine Glass',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍷',
          tags: ['wine', 'red', 'elegant']),
      StickerItem.fromCatalog(
          id: 'emoji_175',
          name: 'Cocktail',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍸',
          tags: ['cocktail', 'martini', 'party']),
      StickerItem.fromCatalog(
          id: 'emoji_176',
          name: 'Beer',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍺',
          tags: ['beer', 'mug', 'foam']),
      StickerItem.fromCatalog(
          id: 'emoji_177',
          name: 'Tropical Drink',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍹',
          tags: ['tropical', 'cocktail', 'vacation']),
      StickerItem.fromCatalog(
          id: 'emoji_178',
          name: 'Milk',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🥛',
          tags: ['milk', 'glass', 'calcium']),
      StickerItem.fromCatalog(
          id: 'emoji_179',
          name: 'Bottle',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🍼',
          tags: ['bottle', 'baby', 'milk']),
      StickerItem.fromCatalog(
          id: 'emoji_180',
          name: 'Pleading Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🥺',
          tags: ['pleading', 'puppy eyes', 'cute'],
          isAnimated: true,
          animationType: 'pulse'),
      StickerItem.fromCatalog(
          id: 'emoji_181',
          name: 'Face with Monocle',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🧐',
          tags: ['monocle', 'fancy', 'sophisticated']),
      StickerItem.fromCatalog(
          id: 'emoji_182',
          name: 'Partying Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🥳',
          tags: ['party', 'celebration', 'hat'],
          isAnimated: true,
          animationType: 'bounce'),
      StickerItem.fromCatalog(
          id: 'emoji_183',
          name: 'Yawning Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🥱',
          tags: ['yawn', 'tired', 'sleepy']),
      StickerItem.fromCatalog(
          id: 'emoji_184',
          name: 'Shushing Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤫',
          tags: ['shush', 'quiet', 'secret']),
      StickerItem.fromCatalog(
          id: 'emoji_185',
          name: 'Lying Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🤥',
          tags: ['lying', 'pinocchio', 'dishonest']),
      StickerItem.fromCatalog(
          id: 'emoji_186',
          name: 'Melting Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🫠',
          tags: ['melting', 'hot', 'overwhelmed']),
      StickerItem.fromCatalog(
          id: 'emoji_187',
          name: 'Saluting Face',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🫡',
          tags: ['salute', 'respect', 'military']),
      StickerItem.fromCatalog(
          id: 'emoji_188',
          name: 'Face with Peeking Eye',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🫣',
          tags: ['peeking', 'shy', 'hiding']),
      StickerItem.fromCatalog(
          id: 'emoji_189',
          name: 'Face with Open Eyes and Hand Over Mouth',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🫢',
          tags: ['gasp', 'surprise', 'shock']),
      StickerItem.fromCatalog(
          id: 'emoji_190',
          name: 'Face in Clouds',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😶‍🌫️',
          tags: ['confused', 'foggy', 'unclear']),
      StickerItem.fromCatalog(
          id: 'emoji_191',
          name: 'Face with Spiral Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '😵‍💫',
          tags: ['dizzy', 'confused', 'spiral'],
          isAnimated: true,
          animationType: 'rotate'),
      StickerItem.fromCatalog(
          id: 'emoji_192',
          name: 'Heart on Fire',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '❤️‍🔥',
          tags: ['heart', 'fire', 'passion'],
          isAnimated: true,
          animationType: 'pulse'),
      StickerItem.fromCatalog(
          id: 'emoji_193',
          name: 'Mending Heart',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '❤️‍🩹',
          tags: ['healing', 'recovery', 'bandage']),
      StickerItem.fromCatalog(
          id: 'emoji_194',
          name: 'Soccer Ball',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '⚽',
          tags: ['soccer', 'football', 'sport']),
      StickerItem.fromCatalog(
          id: 'emoji_195',
          name: 'Basketball',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🏀',
          tags: ['basketball', 'sport', 'orange']),
      StickerItem.fromCatalog(
          id: 'emoji_196',
          name: 'American Football',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🏈',
          tags: ['football', 'american', 'sport']),
      StickerItem.fromCatalog(
          id: 'emoji_197',
          name: 'Baseball',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '⚾',
          tags: ['baseball', 'sport', 'america']),
      StickerItem.fromCatalog(
          id: 'emoji_198',
          name: 'Tennis',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎾',
          tags: ['tennis', 'sport', 'court']),
      StickerItem.fromCatalog(
          id: 'emoji_199',
          name: 'Volleyball',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🏐',
          tags: ['volleyball', 'sport', 'beach']),
      StickerItem.fromCatalog(
          id: 'emoji_200',
          name: 'Rugby',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🏉',
          tags: ['rugby', 'sport', 'oval']),
      StickerItem.fromCatalog(
          id: 'emoji_201',
          name: 'Crown',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👑',
          tags: ['crown', 'royal', 'king', 'queen']),
      StickerItem.fromCatalog(
          id: 'emoji_202',
          name: 'Diamond',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💎',
          tags: ['diamond', 'precious', 'expensive']),
      StickerItem.fromCatalog(
          id: 'emoji_203',
          name: 'Ring',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💍',
          tags: ['ring', 'engagement', 'marriage']),
      StickerItem.fromCatalog(
          id: 'emoji_204',
          name: 'Gem Stone',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💠',
          tags: ['gem', 'crystal', 'blue']),
      StickerItem.fromCatalog(
          id: 'emoji_205',
          name: 'Money Bag',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💰',
          tags: ['money', 'rich', 'wealth']),
      StickerItem.fromCatalog(
          id: 'emoji_206',
          name: 'Dollar Sign',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💲',
          tags: ['dollar', 'money', 'currency']),
      StickerItem.fromCatalog(
          id: 'emoji_207',
          name: 'Credit Card',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💳',
          tags: ['credit card', 'payment', 'shopping']),
      StickerItem.fromCatalog(
          id: 'emoji_208',
          name: 'Gift',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎁',
          tags: ['gift', 'present', 'surprise']),
      StickerItem.fromCatalog(
          id: 'emoji_209',
          name: 'Balloon',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎈',
          tags: ['balloon', 'party', 'celebration']),
      StickerItem.fromCatalog(
          id: 'emoji_210',
          name: 'Confetti Ball',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎊',
          tags: ['confetti', 'celebration', 'party']),
      StickerItem.fromCatalog(
          id: 'emoji_211',
          name: 'Mobile Phone',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '📱',
          tags: ['phone', 'mobile', 'smartphone']),
      StickerItem.fromCatalog(
          id: 'emoji_212',
          name: 'Laptop',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💻',
          tags: ['laptop', 'computer', 'work']),
      StickerItem.fromCatalog(
          id: 'emoji_213',
          name: 'Camera',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '📷',
          tags: ['camera', 'photo', 'picture']),
      StickerItem.fromCatalog(
          id: 'emoji_214',
          name: 'Video Camera',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '📹',
          tags: ['video', 'camera', 'recording']),
      StickerItem.fromCatalog(
          id: 'emoji_215',
          name: 'Television',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '📺',
          tags: ['tv', 'television', 'entertainment']),
      StickerItem.fromCatalog(
          id: 'emoji_216',
          name: 'Radio',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '📻',
          tags: ['radio', 'music', 'broadcast']),
      StickerItem.fromCatalog(
          id: 'emoji_217',
          name: 'Joystick',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🕹️',
          tags: ['joystick', 'gaming', 'controller']),
      StickerItem.fromCatalog(
          id: 'emoji_218',
          name: 'Video Game',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎮',
          tags: ['gaming', 'controller', 'play']),
      StickerItem.fromCatalog(
          id: 'emoji_219',
          name: 'Airplane',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '✈️',
          tags: ['airplane', 'travel', 'flight']),
      StickerItem.fromCatalog(
          id: 'emoji_220',
          name: 'Car',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🚗',
          tags: ['car', 'automobile', 'drive']),
      StickerItem.fromCatalog(
          id: 'emoji_221',
          name: 'Train',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🚂',
          tags: ['train', 'locomotive', 'travel']),
      StickerItem.fromCatalog(
          id: 'emoji_222',
          name: 'Ship',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🚢',
          tags: ['ship', 'boat', 'ocean']),
      StickerItem.fromCatalog(
          id: 'emoji_223',
          name: 'Rocket',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🚀',
          tags: ['rocket', 'space', 'launch']),
      StickerItem.fromCatalog(
          id: 'emoji_224',
          name: 'Bicycle',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🚴',
          tags: ['bicycle', 'bike', 'exercise']),
      StickerItem.fromCatalog(
          id: 'emoji_225',
          name: 'Motorcycle',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🏍️',
          tags: ['motorcycle', 'bike', 'speed']),
      StickerItem.fromCatalog(
          id: 'emoji_226',
          name: 'Hundred Points',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💯',
          tags: ['hundred', 'perfect', 'score']),
      StickerItem.fromCatalog(
          id: 'emoji_227',
          name: 'Collision',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💥',
          tags: ['boom', 'explosion', 'impact']),
      StickerItem.fromCatalog(
          id: 'emoji_228',
          name: 'Sweat Droplets',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💦',
          tags: ['sweat', 'water', 'droplets']),
      StickerItem.fromCatalog(
          id: 'emoji_229',
          name: 'Dash Symbol',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💨',
          tags: ['dash', 'wind', 'fast']),
      StickerItem.fromCatalog(
          id: 'emoji_230',
          name: 'Zzz',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💤',
          tags: ['sleep', 'tired', 'zzz']),
      StickerItem.fromCatalog(
          id: 'emoji_231',
          name: 'Eyes',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👀',
          tags: ['eyes', 'looking', 'watching']),
      StickerItem.fromCatalog(
          id: 'emoji_232',
          name: 'Brain',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🧠',
          tags: ['brain', 'smart', 'thinking']),
      StickerItem.fromCatalog(
          id: 'emoji_233',
          name: 'Flexed Biceps',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💪',
          tags: ['strong', 'muscle', 'power']),
      StickerItem.fromCatalog(
          id: 'emoji_234',
          name: 'Backhand Index Pointing Right',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👉',
          tags: ['point', 'right', 'direction']),
      StickerItem.fromCatalog(
          id: 'emoji_235',
          name: 'Backhand Index Pointing Left',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '👈',
          tags: ['point', 'left', 'direction']),
      StickerItem.fromCatalog(
          id: 'emoji_236',
          name: 'Index Pointing Up',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '☝️',
          tags: ['point', 'up', 'one']),
      StickerItem.fromCatalog(
          id: 'emoji_237',
          name: 'Victory Hand',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '✌️',
          tags: ['peace', 'victory', 'two']),
      StickerItem.fromCatalog(
          id: 'emoji_238',
          name: 'Kiss Mark',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💋',
          tags: ['kiss', 'lipstick', 'love']),
      StickerItem.fromCatalog(
          id: 'emoji_239',
          name: 'Love Letter',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '💌',
          tags: ['love', 'letter', 'romance']),
      StickerItem.fromCatalog(
          id: 'emoji_240',
          name: 'Musical Note',
          category: StickerCategory.emojis,
          type: 'unicode',
          content: '🎵',
          tags: ['music', 'note', 'song']),
    ];
  }
// static List<StickerItem> getStickers() {
//   return [
//     // Time-based stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_time_1',
//         name: 'Live Clock',
//         category: StickerCategory.stickers,
//         type: 'time',
//         content: 'live_clock',
//         hasGradient: true,
//         gradientColors: [Colors.blue, Colors.purple],
//         isAnimated: true,
//         animationType: 'tick',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 1),
//         tags: ['time', 'clock', 'live']),
    
//     StickerItem.fromCatalog(
//         id: 'sticker_time_2',
//         name: 'Countdown Timer',
//         category: StickerCategory.stickers,
//         type: 'time',
//         content: 'countdown',
//         hasGradient: true,
//         gradientColors: [Colors.orange, Colors.red],
//         isAnimated: true,
//         animationType: 'pulse',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 1),
//         tags: ['countdown', 'timer', 'urgent']),

//     // Weather-based stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_weather_1',
//         name: 'Live Weather',
//         category: StickerCategory.stickers,
//         type: 'weather',
//         content: 'weather_live',
//         hasGradient: true,
//         gradientColors: [Colors.lightBlue, Colors.white],
//         isAnimated: true,
//         animationType: 'float',
//         isRealTime: true,
//         updateInterval: Duration(minutes: 15),
//         requiresPermission: ['location'],
//         tags: ['weather', 'live', 'temperature']),

//     StickerItem.fromCatalog(
//         id: 'sticker_weather_2',
//         name: 'Rain Drops',
//         category: StickerCategory.stickers,
//         type: 'weather',
//         content: 'rain_animated',
//         hasGradient: true,
//         gradientColors: [Colors.blue, Colors.indigo],
//         isAnimated: true,
//         animationType: 'rain_fall',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 30),
//         tags: ['rain', 'weather', 'animated']),

//     // Activity-based stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_activity_1',
//         name: 'Step Counter',
//         category: StickerCategory.stickers,
//         type: 'activity',
//         content: 'step_counter',
//         hasGradient: true,
//         gradientColors: [Colors.green, Colors.teal],
//         isAnimated: true,
//         animationType: 'step_bounce',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 5),
//         requiresPermission: ['activity'],
//         tags: ['steps', 'health', 'fitness']),

//     StickerItem.fromCatalog(
//         id: 'sticker_activity_2',
//         name: 'Heart Rate',
//         category: StickerCategory.stickers,
//         type: 'activity',
//         content: 'heart_rate',
//         hasGradient: true,
//         gradientColors: [Colors.red, Colors.pink],
//         isAnimated: true,
//         animationType: 'heartbeat_live',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 2),
//         requiresPermission: ['health'],
//         tags: ['heart', 'health', 'pulse']),

//     // Social/Interactive stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_social_1',
//         name: 'Live Reactions',
//         category: StickerCategory.stickers,
//         type: 'social',
//         content: 'reaction_counter',
//         hasGradient: true,
//         gradientColors: [Colors.purple, Colors.pink],
//         isAnimated: true,
//         animationType: 'pop_up',
//         isRealTime: true,
//         updateInterval: Duration(milliseconds: 500),
//         isInteractive: true,
//         tags: ['reactions', 'social', 'interactive']),

//     StickerItem.fromCatalog(
//         id: 'sticker_social_2',
//         name: 'Typing Indicator',
//         category: StickerCategory.stickers,
//         type: 'social',
//         content: 'typing_dots',
//         hasGradient: true,
//         gradientColors: [Colors.grey, Colors.blueGrey],
//         isAnimated: true,
//         animationType: 'typing_wave',
//         isRealTime: true,
//         updateInterval: Duration(milliseconds: 300),
//         tags: ['typing', 'chat', 'indicator']),

//     // Data-driven stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_data_1',
//         name: 'Battery Level',
//         category: StickerCategory.stickers,
//         type: 'device',
//         content: 'battery_live',
//         hasGradient: true,
//         gradientColors: [Colors.green, Colors.yellow, Colors.red],
//         isAnimated: true,
//         animationType: 'charge_pulse',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 30),
//         isDataDriven: true,
//         tags: ['battery', 'device', 'power']),

//     StickerItem.fromCatalog(
//         id: 'sticker_data_2',
//         name: 'Network Signal',
//         category: StickerCategory.stickers,
//         type: 'device',
//         content: 'signal_bars',
//         hasGradient: true,
//         gradientColors: [Colors.blue, Colors.cyan],
//         isAnimated: true,
//         animationType: 'signal_wave',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 5),
//         isDataDriven: true,
//         tags: ['signal', 'network', 'connection']),

//     // Music/Audio stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_audio_1',
//         name: 'Audio Visualizer',
//         category: StickerCategory.stickers,
//         type: 'audio',
//         content: 'audio_bars',
//         hasGradient: true,
//         gradientColors: [Colors.purple, Colors.cyan],
//         isAnimated: true,
//         animationType: 'audio_bounce',
//         isRealTime: true,
//         updateInterval: Duration(milliseconds: 100),
//         requiresPermission: ['microphone'],
//         tags: ['audio', 'music', 'visualizer']),

//     StickerItem.fromCatalog(
//         id: 'sticker_audio_2',
//         name: 'Now Playing',
//         category: StickerCategory.stickers,
//         type: 'audio',
//         content: 'now_playing',
//         hasGradient: true,
//         gradientColors: [Colors.deepPurple, Colors.indigo],
//         isAnimated: true,
//         animationType: 'music_wave',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 1),
//         tags: ['music', 'playing', 'track']),

//     // Enhanced original stickers with real-time features
//     StickerItem.fromCatalog(
//         id: 'sticker_enhanced_1',
//         name: 'Reactive Heart',
//         category: StickerCategory.stickers,
//         type: 'shape',
//         content: 'heart',
//         hasGradient: true,
//         gradientColors: gradientCombinations[2],
//         isAnimated: true,
//         animationType: 'heartbeat_responsive',
//         isRealTime: true,
//         updateInterval: Duration(milliseconds: 800),
//         isInteractive: true,
//         respondsToTouch: true,
//         tags: ['heart', 'love', 'interactive']),

//     StickerItem.fromCatalog(
//         id: 'sticker_enhanced_2',
//         name: 'Dynamic Star',
//         category: StickerCategory.stickers,
//         type: 'shape',
//         content: 'star',
//         hasGradient: true,
//         gradientColors: gradientCombinations[3],
//         isAnimated: true,
//         animationType: 'glow_reactive',
//         isRealTime: true,
//         updateInterval: Duration(milliseconds: 200),
//         isInteractive: true,
//         respondsToAccelerometer: true,
//         tags: ['star', 'dynamic', 'motion']),

//     // Particle effect stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_particle_1',
//         name: 'Fire Effect',
//         category: StickerCategory.stickers,
//         type: 'particle',
//         content: 'fire_particles',
//         hasGradient: true,
//         gradientColors: [Colors.red, Colors.orange, Colors.yellow],
//         isAnimated: true,
//         animationType: 'particle_fire',
//         isRealTime: true,
//         updateInterval: Duration(milliseconds: 50),
//         particleCount: 20,
//         tags: ['fire', 'particles', 'effect']),

//     StickerItem.fromCatalog(
//         id: 'sticker_particle_2',
//         name: 'Snow Fall',
//         category: StickerCategory.stickers,
//         type: 'particle',
//         content: 'snow_particles',
//         hasGradient: true,
//         gradientColors: [Colors.white, Colors.lightBlue],
//         isAnimated: true,
//         animationType: 'particle_snow',
//         isRealTime: true,
//         updateInterval: Duration(milliseconds: 100),
//         particleCount: 15,
//         tags: ['snow', 'particles', 'winter']),

//     // Location-based stickers
//     StickerItem.fromCatalog(
//         id: 'sticker_location_1',
//         name: 'Speed Meter',
//         category: StickerCategory.stickers,
//         type: 'location',
//         content: 'speedometer',
//         hasGradient: true,
//         gradientColors: [Colors.green, Colors.yellow, Colors.red],
//         isAnimated: true,
//         animationType: 'needle_move',
//         isRealTime: true,
//         updateInterval: Duration(seconds: 2),
//         requiresPermission: ['location'],
//         tags: ['speed', 'travel', 'location']),

//     // Generate remaining custom stickers with enhanced features
//     for (int i = 17; i <= 100; i++)
//       StickerItem.fromCatalog(
//         id: 'sticker_$i',
//         name: 'Dynamic Sticker $i',
//         category: StickerCategory.stickers,
//         type: 'custom',
//         content: 'sticker_$i',
//         hasGradient: i % 2 == 0,
//         gradientColors: i % 2 == 0
//             ? gradientCombinations[i % gradientCombinations.length]
//             : null,
//         isAnimated: i % 3 == 0,
//         animationType: i % 3 == 0 
//             ? ['bounce', 'rotate', 'pulse', 'glow', 'float', 'shake'][i % 6] 
//             : null,
//         isRealTime: i % 5 == 0,
//         updateInterval: i % 5 == 0 
//             ? Duration(milliseconds: 100 + (i % 10) * 100)
//             : null,
//         isInteractive: i % 7 == 0,
//         tags: ['custom', 'dynamic', 'enhanced'],
//       ),
//   ];
// }
//   // static List<StickerItem> getStickers() {
//   //   return [
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_1',
//   //         name: 'Gradient Circle',
//   //         category: StickerCategory.stickers,
//   //         type: 'shape',
//   //         content: 'circle',
//   //         hasGradient: true,
//   //         gradientColors: gradientCombinations[0],
//   //         tags: ['circle', 'shape', 'basic']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_2',
//   //         name: 'Gradient Square',
//   //         category: StickerCategory.stickers,
//   //         type: 'shape',
//   //         content: 'square',
//   //         hasGradient: true,
//   //         gradientColors: gradientCombinations[1],
//   //         tags: ['square', 'shape', 'basic']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_3',
//   //         name: 'Gradient Heart',
//   //         category: StickerCategory.stickers,
//   //         type: 'shape',
//   //         content: 'heart',
//   //         hasGradient: true,
//   //         gradientColors: gradientCombinations[2],
//   //         isAnimated: true,
//   //         animationType: 'heartbeat',
//   //         tags: ['heart', 'love', 'romance']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_4',
//   //         name: 'Gradient Star',
//   //         category: StickerCategory.stickers,
//   //         type: 'shape',
//   //         content: 'star',
//   //         hasGradient: true,
//   //         gradientColors: gradientCombinations[3],
//   //         isAnimated: true,
//   //         animationType: 'glow',
//   //         tags: ['star', 'favorite', 'rating']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_5',
//   //         name: 'Gradient Diamond',
//   //         category: StickerCategory.stickers,
//   //         type: 'shape',
//   //         content: 'diamond',
//   //         hasGradient: true,
//   //         gradientColors: gradientCombinations[4],
//   //         isAnimated: true,
//   //         animationType: 'rotate',
//   //         tags: ['diamond', 'gem', 'precious']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_6',
//   //         name: 'Neon Arrow Right',
//   //         category: StickerCategory.stickers,
//   //         type: 'arrow',
//   //         content: 'arrow_right',
//   //         hasGradient: true,
//   //         gradientColors: [Colors.cyan, Colors.blue],
//   //         isAnimated: true,
//   //         animationType: 'pulse',
//   //         tags: ['arrow', 'direction', 'neon']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_7',
//   //         name: 'Neon Arrow Left',
//   //         category: StickerCategory.stickers,
//   //         type: 'arrow',
//   //         content: 'arrow_left',
//   //         hasGradient: true,
//   //         gradientColors: [Colors.pink, Colors.purple],
//   //         isAnimated: true,
//   //         animationType: 'pulse',
//   //         tags: ['arrow', 'direction', 'neon']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_8',
//   //         name: 'Curved Arrow',
//   //         category: StickerCategory.stickers,
//   //         type: 'arrow',
//   //         content: 'arrow_curved',
//   //         hasGradient: true,
//   //         gradientColors: [Colors.orange, Colors.red],
//   //         tags: ['arrow', 'curved', 'direction']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_9',
//   //         name: 'Star Burst',
//   //         category: StickerCategory.stickers,
//   //         type: 'effect',
//   //         content: 'star_burst',
//   //         hasGradient: true,
//   //         gradientColors: [Colors.yellow, Colors.orange],
//   //         isAnimated: true,
//   //         animationType: 'pulse',
//   //         tags: ['burst', 'explosion', 'effect']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_10',
//   //         name: 'Comic Boom',
//   //         category: StickerCategory.stickers,
//   //         type: 'effect',
//   //         content: 'boom',
//   //         hasGradient: true,
//   //         gradientColors: [Colors.red, Colors.yellow],
//   //         isAnimated: true,
//   //         animationType: 'bounce',
//   //         tags: ['boom', 'comic', 'explosion']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_11',
//   //         name: 'Sparkle Frame',
//   //         category: StickerCategory.stickers,
//   //         type: 'frame',
//   //         content: 'sparkle_frame',
//   //         hasGradient: true,
//   //         gradientColors: [Colors.purple, Colors.pink],
//   //         isAnimated: true,
//   //         animationType: 'glow',
//   //         tags: ['frame', 'sparkle', 'decorative']),
//   //     StickerItem.fromCatalog(
//   //         id: 'sticker_12',
//   //         name: 'Neon Border',
//   //         category: StickerCategory.stickers,
//   //         type: 'frame',
//   //         content: 'neon_border',
//   //         hasGradient: true,
//   //         gradientColors: [Colors.cyan, Colors.blue],
//   //         isAnimated: true,
//   //         animationType: 'pulse',
//   //         tags: ['frame', 'neon', 'border']),
//   //     for (int i = 13; i <= 100; i++)
//   //       StickerItem.fromCatalog(
//   //         id: 'sticker_$i',
//   //         name: 'Custom Sticker $i',
//   //         category: StickerCategory.stickers,
//   //         type: 'custom',
//   //         content: 'sticker_$i',
//   //         hasGradient: i % 3 == 0,
//   //         gradientColors: i % 3 == 0
//   //             ? gradientCombinations[i % gradientCombinations.length]
//   //             : null,
//   //         isAnimated: i % 4 == 0,
//   //         animationType:
//   //             i % 4 == 0 ? ['bounce', 'rotate', 'pulse', 'glow'][i % 4] : null,
//   //         tags: ['custom', 'sticker', 'design'],
//   //       ),
//   //   ];
//   // }

//   static List<StickerItem> getAvatars() {
//     return [
//       for (int i = 1; i <= 50; i++)
//         StickerItem.fromCatalog(
//           id: 'avatar_$i',
//           name: 'Avatar Style $i',
//           category: StickerCategory.avatars,
//           type: 'avatar',
//           content: 'human_avatar_$i',
//           hasGradient: i % 2 == 0,
//           gradientColors: i % 2 == 0
//               ? gradientCombinations[i % gradientCombinations.length]
//               : null,
//           tags: ['avatar', 'human', 'profile'],
//         ),
//       for (int i = 51; i <= 100; i++)
//         StickerItem.fromCatalog(
//           id: 'avatar_$i',
//           name: 'Animal Avatar ${i - 50}',
//           category: StickerCategory.avatars,
//           type: 'avatar',
//           content: 'animal_avatar_${i - 50}',
//           tags: ['avatar', 'animal', 'cute'],
//         ),
//       for (int i = 101; i <= 150; i++)
//         StickerItem.fromCatalog(
//           id: 'avatar_$i',
//           name: 'Fantasy Avatar ${i - 100}',
//           category: StickerCategory.avatars,
//           type: 'avatar',
//           content: 'fantasy_avatar_${i - 100}',
//           hasGradient: true,
//           gradientColors: gradientCombinations[i % gradientCombinations.length],
//           tags: ['avatar', 'fantasy', 'magical'],
//         ),
//       for (int i = 151; i <= 200; i++)
//         StickerItem.fromCatalog(
//           id: 'avatar_$i',
//           name: 'Professional Avatar ${i - 150}',
//           category: StickerCategory.avatars,
//           type: 'avatar',
//           content: 'professional_avatar_${i - 150}',
//           tags: ['avatar', 'professional', 'business'],
//         ),
//     ];
//   }

//   static List<StickerItem> getAnimatedStickers() {
//     return [
//       for (int i = 1; i <= 50; i++)
//         StickerItem.fromCatalog(
//           id: 'animated_bounce_$i',
//           name: 'Bouncing Animation $i',
//           category: StickerCategory.animated,
//           type: 'animated',
//           content: 'bounce_animation_$i',
//           isAnimated: true,
//           animationType: 'bounce',
//           animationDuration: 1.0 + (i % 3),
//           hasGradient: i % 2 == 0,
//           gradientColors: i % 2 == 0
//               ? gradientCombinations[i % gradientCombinations.length]
//               : null,
//           tags: ['animated', 'bounce', 'fun'],
//         ),
//       for (int i = 51; i <= 100; i++)
//         StickerItem.fromCatalog(
//           id: 'animated_rotate_$i',
//           name: 'Rotating Animation ${i - 50}',
//           category: StickerCategory.animated,
//           type: 'animated',
//           content: 'rotate_animation_${i - 50}',
//           isAnimated: true,
//           animationType: 'rotate',
//           animationDuration: 2.0 + (i % 4),
//           tags: ['animated', 'rotate', 'spin'],
//         ),
//       for (int i = 101; i <= 150; i++)
//         StickerItem.fromCatalog(
//           id: 'animated_pulse_$i',
//           name: 'Pulsing Animation ${i - 100}',
//           category: StickerCategory.animated,
//           type: 'animated',
//           content: 'pulse_animation_${i - 100}',
//           isAnimated: true,
//           animationType: 'pulse',
//           animationDuration: 1.5,
//           hasGradient: true,
//           gradientColors: gradientCombinations[i % gradientCombinations.length],
//           tags: ['animated', 'pulse', 'heartbeat'],
//         ),
//       for (int i = 151; i <= 200; i++)
//         StickerItem.fromCatalog(
//           id: 'animated_wiggle_$i',
//           name: 'Wiggling Animation ${i - 150}',
//           category: StickerCategory.animated,
//           type: 'animated',
//           content: 'wiggle_animation_${i - 150}',
//           isAnimated: true,
//           animationType: 'wiggle',
//           animationDuration: 0.8,
//           tags: ['animated', 'wiggle', 'shake'],
//         ),
//       for (int i = 201; i <= 250; i++)
//         StickerItem.fromCatalog(
//           id: 'animated_glow_$i',
//           name: 'Glowing Animation ${i - 200}',
//           category: StickerCategory.animated,
//           type: 'animated',
//           content: 'glow_animation_${i - 200}',
//           isAnimated: true,
//           animationType: 'glow',
//           animationDuration: 2.0,
//           hasGradient: true,
//           gradientColors: gradientCombinations[i % gradientCombinations.length],
//           tags: ['animated', 'glow', 'sparkle'],
//         ),
//     ];
//   }

//   static List<StickerItem> getSocialMediaStickers() {
//     return [
//       StickerItem.fromCatalog(
//           id: 'social_1',
//           name: 'Instagram Heart',
//           category: StickerCategory.socialMedia,
//           type: 'icon',
//           content: Icons.favorite,
//           defaultColor: Colors.red,
//           isAnimated: true,
//           animationType: 'heartbeat',
//           tags: ['instagram', 'like', 'heart']),
//       StickerItem.fromCatalog(
//           id: 'social_2',
//           name: 'Story Ring',
//           category: StickerCategory.socialMedia,
//           type: 'shape',
//           content: 'story_ring',
//           hasGradient: true,
//           gradientColors: [Colors.purple, Colors.pink, Colors.orange],
//           isAnimated: true,
//           animationType: 'rotate',
//           tags: ['instagram', 'story', 'ring']),
//       StickerItem.fromCatalog(
//           id: 'social_3',
//           name: 'Camera Flash',
//           category: StickerCategory.socialMedia,
//           type: 'icon',
//           content: Icons.camera_alt,
//           defaultColor: Colors.black,
//           isAnimated: true,
//           animationType: 'pulse',
//           tags: ['camera', 'photo', 'flash']),
//       StickerItem.fromCatalog(
//           id: 'social_4',
//           name: 'Music Wave',
//           category: StickerCategory.socialMedia,
//           type: 'effect',
//           content: 'music_wave',
//           hasGradient: true,
//           gradientColors: [Colors.pink, Colors.cyan],
//           isAnimated: true,
//           animationType: 'wiggle',
//           tags: ['tiktok', 'music', 'wave']),
//       StickerItem.fromCatalog(
//           id: 'social_5',
//           name: 'Trending Up',
//           category: StickerCategory.socialMedia,
//           type: 'icon',
//           content: Icons.trending_up,
//           defaultColor: Colors.green,
//           isAnimated: true,
//           animationType: 'bounce',
//           tags: ['trending', 'viral', 'popular']),
//       StickerItem.fromCatalog(
//           id: 'social_6',
//           name: 'Play Button',
//           category: StickerCategory.socialMedia,
//           type: 'icon',
//           content: Icons.play_circle_filled,
//           defaultColor: Colors.red,
//           isAnimated: true,
//           animationType: 'pulse',
//           tags: ['youtube', 'play', 'video']),
//       StickerItem.fromCatalog(
//           id: 'social_7',
//           name: 'Subscribe Bell',
//           category: StickerCategory.socialMedia,
//           type: 'icon',
//           content: Icons.notifications,
//           defaultColor: Colors.red,
//           isAnimated: true,
//           animationType: 'wiggle',
//           tags: ['youtube', 'subscribe', 'bell']),
//       for (int i = 8; i <= 200; i++)
//         StickerItem.fromCatalog(
//           id: 'social_$i',
//           name: 'Social Media Sticker $i',
//           category: StickerCategory.socialMedia,
//           type: 'social',
//           content: 'social_sticker_$i',
//           hasGradient: i % 3 == 0,
//           gradientColors: i % 3 == 0
//               ? gradientCombinations[i % gradientCombinations.length]
//               : null,
//           isAnimated: i % 4 == 0,
//           animationType:
//               i % 4 == 0 ? ['bounce', 'pulse', 'wiggle', 'glow'][i % 4] : null,
//           tags: ['social', 'media', 'platform'],
//         ),
//     ];
//   }

  static List<StickerItem> getQuoteStickers() {
    return [
      StickerItem.fromCatalog(
          id: 'quote_1',
          name: 'Good Vibes Only',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'Good Vibes Only',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.pink],
          isAnimated: true,
          animationType: 'glow',
          tags: ['motivation', 'positive', 'vibes']),
      StickerItem.fromCatalog(
          id: 'quote_2',
          name: 'Stay Strong',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'Stay Strong',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.cyan],
          tags: ['motivation', 'strength', 'power']),
      StickerItem.fromCatalog(
          id: 'quote_3',
          name: 'Dream Big',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'Dream Big',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.orange],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['motivation', 'dreams', 'ambition']),
      StickerItem.fromCatalog(
          id: 'quote_4',
          name: 'Be Kind',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'Be Kind',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.lime],
          tags: ['kindness', 'positive', 'compassion']),
      StickerItem.fromCatalog(
          id: 'quote_5',
          name: 'Never Give Up',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'Never Give Up',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['motivation', 'perseverance', 'determination']),
      StickerItem.fromCatalog(
          id: 'quote_6',
          name: 'You Got This',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'You Got This!',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.pink],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['motivation', 'confidence', 'support']),
      StickerItem.fromCatalog(
          id: 'quote_7',
          name: 'Blessed',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'Blessed',
          hasGradient: true,
          gradientColors: [Colors.amber, Colors.orange],
          isAnimated: true,
          animationType: 'glow',
          tags: ['blessed', 'grateful', 'spiritual']),
      StickerItem.fromCatalog(
          id: 'quote_8',
          name: 'Mood',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'MOOD',
          defaultColor: Colors.black,
          isAnimated: true,
          animationType: 'bounce',
          tags: ['mood', 'relatable', 'trendy']),
      StickerItem.fromCatalog(
          id: 'quote_9',
          name: 'Slay',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'SLAY',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.pink],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['confidence', 'slay', 'fierce']),
      StickerItem.fromCatalog(
          id: 'quote_10',
          name: 'No Cap',
          category: StickerCategory.quotes,
          type: 'text',
          content: 'No Cap',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.cyan],
          tags: ['trendy', 'honest', 'truth']),
      // for (int i = 11; i <= 300; i++)
      //   StickerItem.fromCatalog(
      //     id: 'quote_$i',
      //     name: 'Quote Sticker $i',
      //     category: StickerCategory.quotes,
      //     type: 'text',
      //     content: 'Inspirational Quote $i',
      //     hasGradient: i % 2 == 0,
      //     gradientColors: i % 2 == 0
      //         ? gradientCombinations[i % gradientCombinations.length]
      //         : null,
      //     isAnimated: i % 5 == 0,
      //     animationType:
      //         i % 5 == 0 ? ['bounce', 'pulse', 'glow', 'wiggle'][i % 4] : null,
      //     tags: ['quote', 'inspiration', 'text'],
      //   ),
          StickerItem.fromCatalog(
        id: 'quote_11',
        name: 'Chill',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Chill',
        defaultColor: Colors.blueGrey,
        tags: ['relax', 'calm']),
    StickerItem.fromCatalog(
        id: 'quote_12',
        name: 'Love Wins',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Love Wins',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.pink],
        tags: ['love', 'pride']),
    StickerItem.fromCatalog(
        id: 'quote_13',
        name: 'Hustle',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Hustle',
        hasGradient: true,
        gradientColors: [Colors.amber, Colors.red],
        tags: ['grind', 'work', 'success']),
    StickerItem.fromCatalog(
        id: 'quote_14',
        name: 'Smile More',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Smile More',
        defaultColor: Colors.orange,
        tags: ['happy', 'positive']),
    StickerItem.fromCatalog(
        id: 'quote_15',
        name: 'Self Love',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Self Love',
        hasGradient: true,
        gradientColors: [Colors.pink, Colors.purple],
        isAnimated: true,
        animationType: 'glow',
        tags: ['selfcare', 'confidence']),
    StickerItem.fromCatalog(
        id: 'quote_16',
        name: 'Grateful',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Grateful',
        defaultColor: Colors.green,
        tags: ['gratitude']),
    StickerItem.fromCatalog(
        id: 'quote_17',
        name: 'Peace',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Peace',
        hasGradient: true,
        gradientColors: [Colors.teal, Colors.cyan],
        tags: ['calm', 'meditation']),
    StickerItem.fromCatalog(
        id: 'quote_18',
        name: 'Glow Up',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Glow Up',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.orange],
        isAnimated: true,
        animationType: 'pulse',
        tags: ['transformation', 'beauty']),
    StickerItem.fromCatalog(
        id: 'quote_19',
        name: 'Faith',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Faith',
        defaultColor: Colors.indigo,
        tags: ['spiritual', 'hope']),
    StickerItem.fromCatalog(
        id: 'quote_20',
        name: 'Fearless',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Fearless',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.black],
        tags: ['courage', 'power']),
    StickerItem.fromCatalog(
        id: 'quote_21',
        name: 'No Limits',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'No Limits',
        defaultColor: Colors.deepPurple,
        tags: ['freedom', 'ambition']),
    StickerItem.fromCatalog(
        id: 'quote_22',
        name: 'Boss Mode',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Boss Mode',
        hasGradient: true,
        gradientColors: [Colors.black, Colors.grey],
        isAnimated: true,
        animationType: 'bounce',
        tags: ['confidence', 'work']),
    StickerItem.fromCatalog(
        id: 'quote_23',
        name: 'Level Up',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Level Up',
        hasGradient: true,
        gradientColors: [Colors.blue, Colors.indigo],
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['growth', 'success']),
    StickerItem.fromCatalog(
        id: 'quote_24',
        name: 'Shine',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Shine',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.amber],
        tags: ['light', 'positive']),
    StickerItem.fromCatalog(
        id: 'quote_25',
        name: 'Stay Wild',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Wild',
        defaultColor: Colors.brown,
        tags: ['adventure', 'freedom']),
    StickerItem.fromCatalog(
        id: 'quote_26',
        name: 'Focus',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Focus',
        hasGradient: true,
        gradientColors: [Colors.green, Colors.teal],
        tags: ['determination', 'work']),
    StickerItem.fromCatalog(
        id: 'quote_27',
        name: 'Rise Up',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Rise Up',
        hasGradient: true,
        gradientColors: [Colors.orange, Colors.red],
        isAnimated: true,
        animationType: 'pulse',
        tags: ['motivation', 'courage']),
    StickerItem.fromCatalog(
        id: 'quote_28',
        name: 'Big Mood',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Big Mood',
        defaultColor: Colors.black,
        tags: ['trendy', 'relatable']),
    StickerItem.fromCatalog(
        id: 'quote_29',
        name: 'Stay Lit',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Lit',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.orange],
        isAnimated: true,
        animationType: 'glow',
        tags: ['fun', 'party']),
    StickerItem.fromCatalog(
        id: 'quote_30',
        name: 'Hope',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Hope',
        defaultColor: Colors.purple,
        tags: ['faith', 'inspiration']),
    StickerItem.fromCatalog(
        id: 'quote_31',
        name: 'Vibes',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Vibes',
        hasGradient: true,
        gradientColors: [Colors.teal, Colors.purple],
        tags: ['mood', 'energy']),
    StickerItem.fromCatalog(
        id: 'quote_32',
        name: 'Be Real',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Be Real',
        defaultColor: Colors.black,
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['honest', 'truth']),
    StickerItem.fromCatalog(
        id: 'quote_33',
        name: 'Chase Dreams',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Chase Dreams',
        hasGradient: true,
        gradientColors: [Colors.pink, Colors.orange],
        tags: ['ambition', 'motivation']),
    StickerItem.fromCatalog(
        id: 'quote_34',
        name: 'Good Energy',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Good Energy',
        hasGradient: true,
        gradientColors: [Colors.green, Colors.lime],
        tags: ['positive', 'wellbeing']),
    StickerItem.fromCatalog(
        id: 'quote_35',
        name: 'Game On',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Game On',
        defaultColor: Colors.indigo,
        isAnimated: true,
        animationType: 'bounce',
        tags: ['sports', 'focus']),
    StickerItem.fromCatalog(
        id: 'quote_36',
        name: 'Legend',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Legend',
        hasGradient: true,
        gradientColors: [Colors.grey, Colors.black],
        tags: ['respect', 'power']),
    StickerItem.fromCatalog(
        id: 'quote_37',
        name: 'No Excuses',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'No Excuses',
        hasGradient: true,
        gradientColors: [Colors.orange, Colors.red],
        isAnimated: true,
        animationType: 'pulse',
        tags: ['discipline', 'work']),
    StickerItem.fromCatalog(
        id: 'quote_38',
        name: 'Breathe',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Breathe',
        defaultColor: Colors.blueGrey,
        tags: ['calm', 'meditation']),
    StickerItem.fromCatalog(
        id: 'quote_39',
        name: 'Vibe Check',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Vibe Check',
        hasGradient: true,
        gradientColors: [Colors.blue, Colors.pink],
        isAnimated: true,
        animationType: 'glow',
        tags: ['funny', 'trendy']),
    StickerItem.fromCatalog(
        id: 'quote_40',
        name: 'Go For It',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Go For It',
        defaultColor: Colors.deepOrange,
        tags: ['motivation', 'courage']),
    StickerItem.fromCatalog(
        id: 'quote_41',
        name: 'Live Free',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Live Free',
        hasGradient: true,
        gradientColors: [Colors.cyan, Colors.teal],
        tags: ['freedom', 'life']),
    StickerItem.fromCatalog(
        id: 'quote_42',
        name: 'Fresh',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Fresh',
        defaultColor: Colors.green,
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['cool', 'style']),
    StickerItem.fromCatalog(
        id: 'quote_43',
        name: 'Keep Smiling',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Keep Smiling',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.orange],
        tags: ['happy', 'positive']),
    StickerItem.fromCatalog(
        id: 'quote_44',
        name: 'Stay Focused',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Focused',
        hasGradient: true,
        gradientColors: [Colors.indigo, Colors.blue],
        tags: ['discipline', 'study']),
    StickerItem.fromCatalog(
        id: 'quote_45',
        name: 'Be Brave',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Be Brave',
        defaultColor: Colors.red,
        isAnimated: true,
        animationType: 'bounce',
        tags: ['courage', 'motivation']),
    StickerItem.fromCatalog(
        id: 'quote_46',
        name: 'No Fear',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'No Fear',
        hasGradient: true,
        gradientColors: [Colors.black, Colors.red],
        tags: ['strength', 'power']),
    StickerItem.fromCatalog(
        id: 'quote_47',
        name: 'Wild One',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Wild One',
        defaultColor: Colors.brown,
        tags: ['freedom', 'adventure']),
    StickerItem.fromCatalog(
        id: 'quote_48',
        name: 'Glow',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Glow',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.pink],
        isAnimated: true,
        animationType: 'glow',
        tags: ['beauty', 'shine']),
    StickerItem.fromCatalog(
        id: 'quote_49',
        name: 'Work Hard',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Work Hard',
        defaultColor: Colors.deepPurple,
        tags: ['success', 'hustle']),
    StickerItem.fromCatalog(
        id: 'quote_50',
        name: 'Enjoy Life',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Enjoy Life',
        hasGradient: true,
        gradientColors: [Colors.teal, Colors.green],
        tags: ['happiness', 'fun']),
    StickerItem.fromCatalog(
        id: 'quote_51',
        name: 'Chill Vibes',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Chill Vibes',
        hasGradient: true,
        gradientColors: [Colors.cyan, Colors.blue],
        tags: ['relax', 'mood']),
    StickerItem.fromCatalog(
        id: 'quote_52',
        name: 'Boss Babe',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Boss Babe',
        defaultColor: Colors.pink,
        isAnimated: true,
        animationType: 'bounce',
        tags: ['confidence', 'girlpower']),
    StickerItem.fromCatalog(
        id: 'quote_53',
        name: 'Stay Positive',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Positive',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.green],
        tags: ['happy', 'motivation']),
    StickerItem.fromCatalog(
        id: 'quote_54',
        name: 'Do Epic',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Do Epic',
        defaultColor: Colors.deepOrange,
        tags: ['bold', 'fun']),
    StickerItem.fromCatalog(
        id: 'quote_55',
        name: 'Slay Queen',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Slay Queen',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.red],
        isAnimated: true,
        animationType: 'glow',
        tags: ['fashion', 'power']),
    StickerItem.fromCatalog(
        id: 'quote_56',
        name: 'Happiness',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Happiness',
        defaultColor: Colors.amber,
        tags: ['positive', 'joy']),
    StickerItem.fromCatalog(
        id: 'quote_57',
        name: 'On Fire',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'On Fire',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.orange],
        isAnimated: true,
        animationType: 'pulse',
        tags: ['hot', 'trendy']),
    StickerItem.fromCatalog(
        id: 'quote_58',
        name: 'Work It',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Work It',
        defaultColor: Colors.blueGrey,
        tags: ['style', 'confidence']),
    StickerItem.fromCatalog(
        id: 'quote_59',
        name: 'Shook',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Shook',
        hasGradient: true,
        gradientColors: [Colors.pink, Colors.purple],
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['trendy', 'funny']),
    StickerItem.fromCatalog(
        id: 'quote_60',
        name: 'Respect',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Respect',
        defaultColor: Colors.indigo,
        tags: ['respect', 'attitude']),
    StickerItem.fromCatalog(
        id: 'quote_61',
        name: 'Stay Humble',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Humble',
        hasGradient: true,
        gradientColors: [Colors.green, Colors.teal],
        tags: ['values', 'kindness']),
    StickerItem.fromCatalog(
        id: 'quote_62',
        name: 'Rock On',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Rock On',
        hasGradient: true,
        gradientColors: [Colors.black, Colors.red],
        isAnimated: true,
        animationType: 'bounce',
        tags: ['music', 'fun']),
    StickerItem.fromCatalog(
        id: 'quote_63',
        name: 'Pure Soul',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Pure Soul',
        defaultColor: Colors.white,
        tags: ['spiritual', 'kindness']),
    StickerItem.fromCatalog(
        id: 'quote_64',
        name: 'Chasing Stars',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Chasing Stars',
        hasGradient: true,
        gradientColors: [Colors.blue, Colors.indigo],
        isAnimated: true,
        animationType: 'glow',
        tags: ['dreams', 'sky']),
    StickerItem.fromCatalog(
        id: 'quote_65',
        name: 'Stay True',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay True',
        defaultColor: Colors.deepPurple,
        tags: ['honesty', 'authentic']),
    StickerItem.fromCatalog(
        id: 'quote_66',
        name: 'Epic Mood',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Epic Mood',
        hasGradient: true,
        gradientColors: [Colors.pink, Colors.orange],
        tags: ['funny', 'trendy']),
    StickerItem.fromCatalog(
        id: 'quote_67',
        name: 'Fear Less',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Fear Less',
        defaultColor: Colors.red,
        isAnimated: true,
        animationType: 'pulse',
        tags: ['courage', 'strength']),
    StickerItem.fromCatalog(
        id: 'quote_68',
        name: 'Love Life',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Love Life',
        hasGradient: true,
        gradientColors: [Colors.pink, Colors.amber],
        tags: ['positive', 'happy']),
    StickerItem.fromCatalog(
        id: 'quote_69',
        name: 'Shh...',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Shh...',
        defaultColor: Colors.black,
        tags: ['funny', 'secret']),
    StickerItem.fromCatalog(
        id: 'quote_70',
        name: 'Stay Cool',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Cool',
        hasGradient: true,
        gradientColors: [Colors.cyan, Colors.teal],
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['chill', 'style']),
    StickerItem.fromCatalog(
        id: 'quote_71',
        name: 'Focus On You',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Focus On You',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.pink],
        tags: ['selfcare', 'growth']),
    StickerItem.fromCatalog(
        id: 'quote_72',
        name: 'Chillax',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Chillax',
        defaultColor: Colors.blueGrey,
        tags: ['relax', 'calm']),
    StickerItem.fromCatalog(
        id: 'quote_73',
        name: 'One Day',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'One Day',
        hasGradient: true,
        gradientColors: [Colors.blue, Colors.cyan],
        isAnimated: true,
        animationType: 'pulse',
        tags: ['hope', 'dreams']),
    StickerItem.fromCatalog(
        id: 'quote_74',
        name: 'Smile :)',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Smile :)',
        defaultColor: Colors.orange,
        tags: ['happy', 'positive']),
    StickerItem.fromCatalog(
        id: 'quote_75',
        name: 'Be Yourself',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Be Yourself',
        hasGradient: true,
        gradientColors: [Colors.teal, Colors.green],
        tags: ['authentic', 'confidence']),
    StickerItem.fromCatalog(
        id: 'quote_76',
        name: 'Shine Bright',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Shine Bright',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.orange],
        isAnimated: true,
        animationType: 'glow',
        tags: ['positive', 'light']),
    StickerItem.fromCatalog(
        id: 'quote_77',
        name: 'Loyal',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Loyal',
        defaultColor: Colors.indigo,
        tags: ['friendship', 'values']),
    StickerItem.fromCatalog(
        id: 'quote_78',
        name: 'Squad',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Squad',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.blue],
        tags: ['friends', 'team']),
    StickerItem.fromCatalog(
        id: 'quote_79',
        name: 'Stay Calm',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Calm',
        defaultColor: Colors.teal,
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['relax', 'focus']),
    StickerItem.fromCatalog(
        id: 'quote_80',
        name: 'Boss',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Boss',
        hasGradient: true,
        gradientColors: [Colors.black, Colors.grey],
        tags: ['power', 'leadership']),
    StickerItem.fromCatalog(
        id: 'quote_81',
        name: 'Glow Girl',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Glow Girl',
        hasGradient: true,
        gradientColors: [Colors.pink, Colors.orange],
        isAnimated: true,
        animationType: 'bounce',
        tags: ['beauty', 'selflove']),
    StickerItem.fromCatalog(
        id: 'quote_82',
        name: 'Be Happy',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Be Happy',
        defaultColor: Colors.amber,
        tags: ['joy', 'smile']),
    StickerItem.fromCatalog(
        id: 'quote_83',
        name: 'Limitless',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Limitless',
        hasGradient: true,
        gradientColors: [Colors.blue, Colors.indigo],
        tags: ['freedom', 'ambition']),
    StickerItem.fromCatalog(
        id: 'quote_84',
        name: 'Own It',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Own It',
        defaultColor: Colors.red,
        isAnimated: true,
        animationType: 'pulse',
        tags: ['confidence', 'attitude']),
    StickerItem.fromCatalog(
        id: 'quote_85',
        name: 'Be Strong',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Be Strong',
        hasGradient: true,
        gradientColors: [Colors.orange, Colors.red],
        tags: ['strength', 'courage']),
    StickerItem.fromCatalog(
        id: 'quote_86',
        name: 'Daydream',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Daydream',
        defaultColor: Colors.purple,
        tags: ['imagination', 'relax']),
    StickerItem.fromCatalog(
        id: 'quote_87',
        name: 'Rise & Shine',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Rise & Shine',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.orange],
        isAnimated: true,
        animationType: 'glow',
        tags: ['morning', 'positive']),
    StickerItem.fromCatalog(
        id: 'quote_88',
        name: 'Faith Over Fear',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Faith Over Fear',
        defaultColor: Colors.indigo,
        tags: ['hope', 'spiritual']),
    StickerItem.fromCatalog(
        id: 'quote_89',
        name: 'Hustle Hard',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Hustle Hard',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.amber],
        tags: ['work', 'grind']),
    StickerItem.fromCatalog(
        id: 'quote_90',
        name: 'Good Times',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Good Times',
        defaultColor: Colors.teal,
        tags: ['fun', 'memories']),
    StickerItem.fromCatalog(
        id: 'quote_91',
        name: 'Rise',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Rise',
        hasGradient: true,
        gradientColors: [Colors.orange, Colors.red],
        tags: ['motivation', 'growth']),
    StickerItem.fromCatalog(
        id: 'quote_92',
        name: 'Unstoppable',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Unstoppable',
        defaultColor: Colors.black,
        isAnimated: true,
        animationType: 'bounce',
        tags: ['power', 'focus']),
    StickerItem.fromCatalog(
        id: 'quote_93',
        name: 'Shine On',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Shine On',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.pink],
        tags: ['positive', 'light']),
    StickerItem.fromCatalog(
        id: 'quote_94',
        name: 'Good Luck',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Good Luck',
        defaultColor: Colors.green,
        tags: ['hope', 'success']),
    StickerItem.fromCatalog(
        id: 'quote_95',
        name: 'Fresh Start',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Fresh Start',
        hasGradient: true,
        gradientColors: [Colors.teal, Colors.cyan],
        tags: ['new', 'life']),
    StickerItem.fromCatalog(
        id: 'quote_96',
        name: 'Be Chill',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Be Chill',
        defaultColor: Colors.blueGrey,
        tags: ['relax', 'calm']),
    StickerItem.fromCatalog(
        id: 'quote_97',
        name: 'Legendary',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Legendary',
        hasGradient: true,
        gradientColors: [Colors.grey, Colors.black],
        isAnimated: true,
        animationType: 'pulse',
        tags: ['power', 'respect']),
    StickerItem.fromCatalog(
        id: 'quote_98',
        name: 'No Drama',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'No Drama',
        defaultColor: Colors.pink,
        tags: ['calm', 'peace']),
    StickerItem.fromCatalog(
        id: 'quote_99',
        name: 'Bestie',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Bestie',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.blue],
        tags: ['friends', 'fun']),
    StickerItem.fromCatalog(
        id: 'quote_100',
        name: 'Stay Golden',
        category: StickerCategory.quotes,
        type: 'text',
        content: 'Stay Golden',
        hasGradient: true,
        gradientColors: [Colors.amber, Colors.yellow],
        isAnimated: true,
        animationType: 'glow',
        tags: ['shine', 'positive']),
StickerItem.fromCatalog(
  id: 'quote_101',
  name: 'Shine Bright',
  category: StickerCategory.quotes,
  type: 'text',
  content: 'Shine Bright ✨',
  hasGradient: true,
  gradientColors: [Colors.yellow, Colors.orange],
  isAnimated: true,
  animationType: 'glow',
  tags: ['shine', 'positivity', 'light'],
),

    ];
  }


  static List<StickerItem> getReactionStickers() {
    return [
      StickerItem.fromCatalog(
          id: 'reaction_1',
          name: 'LOL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'LOL',
          hasGradient: true,
          gradientColors: [Colors.yellow, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['laugh', 'funny', 'lol']),
      StickerItem.fromCatalog(
          id: 'reaction_2',
          name: 'OMG',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OMG',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.purple],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['shocked', 'surprise', 'omg']),
      StickerItem.fromCatalog(
          id: 'reaction_3',
          name: 'WOW',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'WOW!',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['amazed', 'wow', 'impressed']),
      StickerItem.fromCatalog(
          id: 'reaction_4',
          name: 'YASSS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'YASSS',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.lime],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['excited', 'yes', 'approval']),
      StickerItem.fromCatalog(
          id: 'reaction_5',
          name: 'NO WAY',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'NO WAY',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.orange],
          isAnimated: true,
          animationType: 'shake',
          tags: ['disbelief', 'shocked', 'no']),
            StickerItem.fromCatalog(
          id: 'reaction_6',
          name: 'BRUH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BRUH',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.indigo],
          isAnimated: true,
          animationType: 'shake',
          tags: ['funny', 'meme', 'bruh']),
      StickerItem.fromCatalog(
          id: 'reaction_7',
          name: 'SMH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'SMH',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.black],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['disbelief', 'shake head', 'smh']),
      StickerItem.fromCatalog(
          id: 'reaction_8',
          name: 'LMAO',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'LMAO',
          hasGradient: true,
          gradientColors: [Colors.yellow, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['funny', 'laugh', 'lol']),
      StickerItem.fromCatalog(
          id: 'reaction_9',
          name: 'ROFL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'ROFL',
          hasGradient: true,
          gradientColors: [Colors.teal, Colors.cyan],
          isAnimated: true,
          animationType: 'roll',
          tags: ['laugh', 'funny', 'rofl']),
      StickerItem.fromCatalog(
          id: 'reaction_10',
          name: 'UGH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'UGH',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.pink],
          isAnimated: true,
          animationType: 'shake',
          tags: ['annoyed', 'ugh', 'frustration']),
      StickerItem.fromCatalog(
          id: 'reaction_11',
          name: 'YOLO',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'YOLO',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.purple],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['yolo', 'life', 'fun']),
      StickerItem.fromCatalog(
          id: 'reaction_12',
          name: 'GOAT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'GOAT 🐐',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.blue],
          isAnimated: true,
          animationType: 'glow',
          tags: ['best', 'legend', 'goat']),
      StickerItem.fromCatalog(
          id: 'reaction_13',
          name: 'BFF',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BFF 💕',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.red],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['friends', 'love', 'bff']),
      StickerItem.fromCatalog(
          id: 'reaction_14',
          name: 'SAVAGE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'SAVAGE',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.black],
          isAnimated: true,
          animationType: 'shake',
          tags: ['cool', 'boss', 'savage']),
      StickerItem.fromCatalog(
          id: 'reaction_15',
          name: 'CHILL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CHILL 😎',
          hasGradient: true,
          gradientColors: [Colors.cyan, Colors.blue],
          isAnimated: true,
          animationType: 'fade',
          tags: ['cool', 'relax', 'chill']),
      StickerItem.fromCatalog(
          id: 'reaction_16',
          name: 'BINGO',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BINGO 🎯',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['win', 'success', 'bingo']),
      StickerItem.fromCatalog(
          id: 'reaction_17',
          name: 'FACTS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'FACTS ✔',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.lime],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['truth', 'facts', 'real']),
      StickerItem.fromCatalog(
          id: 'reaction_18',
          name: 'HYPE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'HYPE 🔥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['excited', 'hype', 'fire']),
      StickerItem.fromCatalog(
          id: 'reaction_19',
          name: 'MEH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'MEH 😐',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.blueGrey],
          isAnimated: true,
          animationType: 'fade',
          tags: ['boring', 'meh', 'neutral']),
      StickerItem.fromCatalog(
          id: 'reaction_20',
          name: 'OK BOOMER',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OK BOOMER',
          hasGradient: true,
          gradientColors: [Colors.teal, Colors.blue],
          isAnimated: true,
          animationType: 'shake',
          tags: ['funny', 'boomer', 'meme']),
      StickerItem.fromCatalog(
          id: 'reaction_21',
          name: 'BET',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BET',
          hasGradient: true,
          gradientColors: [Colors.indigo, Colors.purple],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['bet', 'deal', 'yes']),
      StickerItem.fromCatalog(
          id: 'reaction_22',
          name: 'SUS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'SUS 😏',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['suspicious', 'sus', 'among us']),
      StickerItem.fromCatalog(
          id: 'reaction_23',
          name: 'NO CAP',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'NO CAP 🧢',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.cyan],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['truth', 'nocap', 'real']),
      StickerItem.fromCatalog(
          id: 'reaction_24',
          name: 'DEAD',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'I’M DEAD 💀',
          hasGradient: true,
          gradientColors: [Colors.black, Colors.grey],
          isAnimated: true,
          animationType: 'shake',
          tags: ['funny', 'dead', 'meme']),
      StickerItem.fromCatalog(
          id: 'reaction_25',
          name: 'BRB',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BRB',
          hasGradient: true,
          gradientColors: [Colors.blueGrey, Colors.teal],
          isAnimated: true,
          animationType: 'fade',
          tags: ['brb', 'away', 'chat']),
      StickerItem.fromCatalog(
          id: 'reaction_26',
          name: 'IDC',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'IDC',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.black],
          isAnimated: true,
          animationType: 'shake',
          tags: ['don’t care', 'idc', 'chat']),
      StickerItem.fromCatalog(
          id: 'reaction_27',
          name: 'IDK',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'IDK 🤷',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.purple],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['idk', 'shrug', 'chat']),
      StickerItem.fromCatalog(
          id: 'reaction_28',
          name: 'AFK',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'AFK',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.teal],
          isAnimated: true,
          animationType: 'fade',
          tags: ['afk', 'gaming', 'chat']),
      StickerItem.fromCatalog(
          id: 'reaction_29',
          name: 'OMG YES',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OMG YES 🙌',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.yellow],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['omg', 'yes', 'excited']),
      StickerItem.fromCatalog(
          id: 'reaction_30',
          name: 'BOOM',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BOOM 💥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.orange],
          isAnimated: true,
          animationType: 'shake',
          tags: ['boom', 'explosion', 'wow']),
      StickerItem.fromCatalog(
          id: 'reaction_31',
          name: 'OUCH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OUCH 😣',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.pink],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['ouch', 'pain', 'reaction']),
      StickerItem.fromCatalog(
          id: 'reaction_32',
          name: 'EWW',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'EWW 🤢',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.lime],
          isAnimated: true,
          animationType: 'shake',
          tags: ['gross', 'eww', 'yuck']),
      StickerItem.fromCatalog(
          id: 'reaction_33',
          name: 'NVM',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'NVM',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.blueGrey],
          isAnimated: true,
          animationType: 'fade',
          tags: ['nevermind', 'chat', 'nvm']),
      StickerItem.fromCatalog(
          id: 'reaction_34',
          name: 'OMG NO',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OMG NO 😱',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.pink],
          isAnimated: true,
          animationType: 'shake',
          tags: ['omg', 'no', 'shocked']),
      StickerItem.fromCatalog(
          id: 'reaction_35',
          name: 'YIKES',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'YIKES 😬',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['awkward', 'yikes', 'cringe']),
      StickerItem.fromCatalog(
          id: 'reaction_36',
          name: 'COOL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'COOL 😎',
          hasGradient: true,
          gradientColors: [Colors.cyan, Colors.blue],
          isAnimated: true,
          animationType: 'fade',
          tags: ['cool', 'nice', 'chill']),
      StickerItem.fromCatalog(
          id: 'reaction_37',
          name: 'EPIC',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'EPIC!',
          hasGradient: true,
          gradientColors: [Colors.teal, Colors.blue],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['awesome', 'legendary', 'epic']),
      StickerItem.fromCatalog(
          id: 'reaction_38',
          name: 'CRAZY',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CRAZY!',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'shake',
          tags: ['wild', 'fun', 'crazy']),
      StickerItem.fromCatalog(
          id: 'reaction_39',
          name: 'INSANE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'INSANE!',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.purple],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['insane', 'mad', 'wow']),
      StickerItem.fromCatalog(
          id: 'reaction_40',
          name: 'ICONIC',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'ICONIC ✨',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.indigo],
          isAnimated: true,
          animationType: 'glow',
          tags: ['iconic', 'legend', 'trend']),
      StickerItem.fromCatalog(
          id: 'reaction_41',
          name: 'BANGER',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BANGER 🔥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['music', 'song', 'fire']),
      StickerItem.fromCatalog(
          id: 'reaction_42',
          name: 'GENIUS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'GENIUS 🧠',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.teal],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['smart', 'brainy', 'genius']),
      StickerItem.fromCatalog(
          id: 'reaction_43',
          name: 'RESPECT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'RESPECT 🙌',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.lime],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['respect', 'salute', 'honor']),
      StickerItem.fromCatalog(
          id: 'reaction_44',
          name: 'LEGIT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'LEGIT ✅',
          hasGradient: true,
          gradientColors: [Colors.indigo, Colors.blue],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['real', 'authentic', 'legit']),
      StickerItem.fromCatalog(
          id: 'reaction_45',
          name: 'COOL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'COOL 😎',
          hasGradient: true,
          gradientColors: [Colors.cyan, Colors.blue],
          isAnimated: true,
          animationType: 'shake',
          tags: ['chill', 'cool', 'smooth']),
      StickerItem.fromCatalog(
          id: 'reaction_46',
          name: 'BRUH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BRUH 🤦',
          hasGradient: true,
          gradientColors: [Colors.brown, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['bruh', 'seriously', 'lol']),
      StickerItem.fromCatalog(
          id: 'reaction_47',
          name: 'RIP',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'RIP 💀',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.black],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['rip', 'fail', 'funny']),
      StickerItem.fromCatalog(
          id: 'reaction_48',
          name: 'WILD',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'WILD 🐯',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.yellow],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['wild', 'crazy', 'party']),
      StickerItem.fromCatalog(
          id: 'reaction_49',
          name: 'SHOOK',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'SHOOK 😲',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.teal],
          isAnimated: true,
          animationType: 'shake',
          tags: ['shocked', 'wow', 'amazed']),
      StickerItem.fromCatalog(
          id: 'reaction_50',
          name: 'PERIODT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'PERIODT 💅',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.purple],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['final', 'done', 'slay']),
      StickerItem.fromCatalog(
          id: 'reaction_51',
          name: 'REAL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'REAL 100%',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.blue],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['true', 'authentic', 'facts']),
      StickerItem.fromCatalog(
          id: 'reaction_52',
          name: 'FLEX',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'FLEX 💪',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.cyan],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['strength', 'showoff', 'flex']),
      StickerItem.fromCatalog(
          id: 'reaction_53',
          name: 'OUCH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OUCH 😬',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.orange],
          isAnimated: true,
          animationType: 'shake',
          tags: ['pain', 'oops', 'ouch']),
      StickerItem.fromCatalog(
          id: 'reaction_54',
          name: 'EEK',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'EEK 😱',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.yellow],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['scared', 'eek', 'shocked']),
      StickerItem.fromCatalog(
          id: 'reaction_55',
          name: 'YIKES',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'YIKES 😬',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.grey],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['awkward', 'oops', 'yikes']),
      StickerItem.fromCatalog(
          id: 'reaction_56',
          name: 'BET',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BET ✔️',
          hasGradient: true,
          gradientColors: [Colors.teal, Colors.green],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['bet', 'yes', 'deal']),
      StickerItem.fromCatalog(
          id: 'reaction_57',
          name: 'BRAVO',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BRAVO 👏',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.pink],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['applause', 'clap', 'bravo']),
      StickerItem.fromCatalog(
          id: 'reaction_58',
          name: 'CHILL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CHILL ❄️',
          hasGradient: true,
          gradientColors: [Colors.cyan, Colors.blue],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['relax', 'cool', 'chill']),
      StickerItem.fromCatalog(
          id: 'reaction_59',
          name: 'CURSED',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CURSED 😈',
          hasGradient: true,
          gradientColors: [Colors.black, Colors.purple],
          isAnimated: true,
          animationType: 'shake',
          tags: ['evil', 'cursed', 'funny']),
      StickerItem.fromCatalog(
          id: 'reaction_60',
          name: 'CHAOS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CHAOS 💥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.black],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['crazy', 'chaos', 'mess']),
      StickerItem.fromCatalog(
          id: 'reaction_61',
          name: 'OUCHH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OUCHH 🔥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.yellow],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['ouch', 'burn', 'fail']),
      StickerItem.fromCatalog(
          id: 'reaction_62',
          name: 'GASSED',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'GASSED ⛽',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.blue],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['energy', 'excited', 'gassed']),
      StickerItem.fromCatalog(
          id: 'reaction_63',
          name: 'HYPE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'HYPE 🔊',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'shake',
          tags: ['hype', 'party', 'music']),
      StickerItem.fromCatalog(
          id: 'reaction_64',
          name: 'WOOHOO',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'WOOHOO 🎉',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['woohoo', 'celebrate', 'fun']),
      StickerItem.fromCatalog(
          id: 'reaction_65',
          name: 'GOAT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'GOAT 🐐',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.yellow],
          isAnimated: true,
          animationType: 'glow',
          tags: ['greatest', 'legend', 'goat']),
      StickerItem.fromCatalog(
          id: 'reaction_66',
          name: 'LOLZ',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'LOLZ 😂',
          hasGradient: true,
          gradientColors: [Colors.yellow, Colors.pink],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['funny', 'lol', 'lolz']),
      StickerItem.fromCatalog(
          id: 'reaction_66',
          name: 'ON POINT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'ON POINT 🔥',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['perfect', 'sharp', 'amazing']),
      StickerItem.fromCatalog(
          id: 'reaction_67',
          name: 'NO CHILL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'NO CHILL 😤',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.pink],
          isAnimated: true,
          animationType: 'shake',
          tags: ['crazy', 'funny', 'wild']),
      StickerItem.fromCatalog(
          id: 'reaction_68',
          name: 'ICONIC',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'ICONIC 💎',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.teal],
          isAnimated: true,
          animationType: 'glow',
          tags: ['legend', 'memorable', 'classic']),
      StickerItem.fromCatalog(
          id: 'reaction_69',
          name: 'OUCH',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OUCH 💥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.black],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['pain', 'funny', 'oops']),
      StickerItem.fromCatalog(
          id: 'reaction_70',
          name: 'DEAD',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'I’M DEAD 💀',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.black],
          isAnimated: true,
          animationType: 'fade',
          tags: ['funny', 'lol', 'rofl']),
      StickerItem.fromCatalog(
          id: 'reaction_71',
          name: 'WOWZA',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'WOWZA 🤩',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.lime],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['surprise', 'wow', 'shock']),
      StickerItem.fromCatalog(
          id: 'reaction_72',
          name: 'HUNGRY',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'HUNGRY 🍔',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.brown],
          isAnimated: true,
          animationType: 'shake',
          tags: ['food', 'mood', 'lol']),
      StickerItem.fromCatalog(
          id: 'reaction_73',
          name: 'CRYING',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CRYING 😭',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.indigo],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['sad', 'tears', 'funny']),
      StickerItem.fromCatalog(
          id: 'reaction_74',
          name: 'HEART EYES',
          category: StickerCategory.reactions,
          type: 'text',
          content: '😍',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.red],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['love', 'crush', 'cute']),
      StickerItem.fromCatalog(
          id: 'reaction_75',
          name: 'BOSS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BOSS 💼',
          hasGradient: true,
          gradientColors: [Colors.black, Colors.yellow],
          isAnimated: true,
          animationType: 'glow',
          tags: ['power', 'control', 'leader']),
      StickerItem.fromCatalog(
          id: 'reaction_76',
          name: 'HYPED',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'HYPED ⚡',
          hasGradient: true,
          gradientColors: [Colors.yellow, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['excited', 'energy', 'wow']),
      StickerItem.fromCatalog(
          id: 'reaction_77',
          name: 'HOT MESS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'HOT MESS 🔥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.orange],
          isAnimated: true,
          animationType: 'shake',
          tags: ['chaos', 'funny', 'wild']),
      StickerItem.fromCatalog(
          id: 'reaction_78',
          name: 'NOPE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'NOPE 🙅',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.grey],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['reject', 'denial', 'stop']),
      StickerItem.fromCatalog(
          id: 'reaction_79',
          name: 'OMG YES',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'OMG YES 🙌',
          hasGradient: true,
          gradientColors: [Colors.teal, Colors.green],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['yes', 'excitement', 'happy']),
      StickerItem.fromCatalog(
          id: 'reaction_80',
          name: 'FAM',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'FAM 👨‍👩‍👧‍👦',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.pink],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['family', 'friends', 'love']),
      StickerItem.fromCatalog(
          id: 'reaction_81',
          name: 'HUGS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'HUGS 🤗',
          hasGradient: true,
          gradientColors: [Colors.yellow, Colors.orange],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['love', 'comfort', 'cute']),
      StickerItem.fromCatalog(
          id: 'reaction_82',
          name: 'WOW COOL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'WOW COOL 😎',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.cyan],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['cool', 'wow', 'impressed']),
      StickerItem.fromCatalog(
          id: 'reaction_83',
          name: 'BYE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BYE 👋',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.blue],
          isAnimated: true,
          animationType: 'fade',
          tags: ['goodbye', 'leave', 'end']),
      StickerItem.fromCatalog(
          id: 'reaction_84',
          name: 'GOOD NIGHT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'GOOD NIGHT 🌙',
          hasGradient: true,
          gradientColors: [Colors.indigo, Colors.black],
          isAnimated: true,
          animationType: 'fade',
          tags: ['sleep', 'night', 'rest']),
      StickerItem.fromCatalog(
          id: 'reaction_85',
          name: 'GOOD MORNING',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'GOOD MORNING ☀️',
          hasGradient: true,
          gradientColors: [Colors.yellow, Colors.orange],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['morning', 'sun', 'fresh']),
      StickerItem.fromCatalog(
          id: 'reaction_86',
          name: 'BIG MOOD',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BIG MOOD 😌',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.blue],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['vibe', 'relatable', 'feel']),
      StickerItem.fromCatalog(
          id: 'reaction_87',
          name: 'SAVAGE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'SAVAGE 🔥',
          hasGradient: true,
          gradientColors: [Colors.black, Colors.red],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['boss', 'cool', 'slay']),
      StickerItem.fromCatalog(
          id: 'reaction_88',
          name: 'NAILED IT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'NAILED IT 👍',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.lime],
          isAnimated: true,
          animationType: 'glow',
          tags: ['success', 'done', 'perfect']),
      StickerItem.fromCatalog(
          id: 'reaction_89',
          name: 'BESTIE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BESTIE 💕',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.purple],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['friend', 'love', 'close']),
      StickerItem.fromCatalog(
          id: 'reaction_90',
          name: 'NO CAP',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'NO CAP 🧢',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.grey],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['truth', 'real', 'slang']),
      StickerItem.fromCatalog(
          id: 'reaction_91',
          name: 'FACTS',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'FACTS ✔️',
          hasGradient: true,
          gradientColors: [Colors.green, Colors.teal],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['truth', 'agree', 'yes']),
      StickerItem.fromCatalog(
          id: 'reaction_92',
          name: 'EXTRA',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'EXTRA ✨',
          hasGradient: true,
          gradientColors: [Colors.purple, Colors.pink],
          isAnimated: true,
          animationType: 'glow',
          tags: ['dramatic', 'funny', 'bold']),
      StickerItem.fromCatalog(
          id: 'reaction_93',
          name: 'CHILL',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CHILL ❄️',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.cyan],
          isAnimated: true,
          animationType: 'fade',
          tags: ['relax', 'cool', 'calm']),
      StickerItem.fromCatalog(
          id: 'reaction_94',
          name: 'FIRE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'FIRE 🔥',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.orange],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['hot', 'amazing', 'cool']),
      StickerItem.fromCatalog(
          id: 'reaction_95',
          name: 'CUTE',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'CUTE 🥰',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.orange],
          isAnimated: true,
          animationType: 'bounce',
          tags: ['adorable', 'sweet', 'love']),
      StickerItem.fromCatalog(
          id: 'reaction_96',
          name: 'PERIODT',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'PERIODT 👑',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.purple],
          isAnimated: true,
          animationType: 'glow',
          tags: ['truth', 'slay', 'final']),
      StickerItem.fromCatalog(
          id: 'reaction_96',
          name: 'Busted',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'BUSTED!',
          hasGradient: true,
          gradientColors: [Colors.orange, Colors.red],
          isAnimated: true,
          animationType: 'shake',
          tags: ['caught', 'fail', 'oops']),
      StickerItem.fromCatalog(
          id: 'reaction_97',
          name: 'Yummy',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'YUM 😋',
          hasGradient: true,
          gradientColors: [Colors.pink, Colors.orange],
          isAnimated: true,
          animationType: 'wiggle',
          tags: ['food', 'delicious', 'craving']),
      StickerItem.fromCatalog(
          id: 'reaction_98',
          name: 'Awkward',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'AWKWARD...',
          hasGradient: true,
          gradientColors: [Colors.grey, Colors.blueGrey],
          isAnimated: true,
          animationType: 'fade',
          tags: ['weird', 'oops', 'shy']),
      StickerItem.fromCatalog(
          id: 'reaction_99',
          name: 'Spicy',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'SPICY 🌶️',
          hasGradient: true,
          gradientColors: [Colors.red, Colors.deepOrange],
          isAnimated: true,
          animationType: 'pulse',
          tags: ['hot', 'bold', 'fire']),
      StickerItem.fromCatalog(
          id: 'reaction_100',
          name: 'Mic Drop',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'MIC DROP 🎤',
          hasGradient: true,
          gradientColors: [Colors.blue, Colors.black],
          isAnimated: true,
          animationType: 'drop',
          tags: ['done', 'boss', 'exit']),
      StickerItem.fromCatalog(
          id: 'reaction_101',
          name: 'Legend',
          category: StickerCategory.reactions,
          type: 'text',
          content: 'LEGEND 🔥',
          hasGradient: true,
          gradientColors: [const Color.fromARGB(255, 198, 185, 65), Colors.red],
          isAnimated: true,
          animationType: 'glow',
          tags: ['epic', 'hero', 'icon']),

    ];
  }


static List<StickerItem> getMemeStickers() {
  return [
    StickerItem.fromCatalog(
        id: 'meme_1',
        name: 'This is Fine',
        category: StickerCategory.memes,
        type: 'text',
        content: 'This is Fine',
        hasGradient: true,
        gradientColors: [Colors.orange, Colors.red],
        tags: ['meme', 'fine', 'chaos']),
    StickerItem.fromCatalog(
        id: 'meme_2',
        name: 'Big Mood',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Big Mood',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.pink],
        isAnimated: true,
        animationType: 'pulse',
        tags: ['meme', 'mood', 'relatable']),
    StickerItem.fromCatalog(
        id: 'meme_3',
        name: 'Sus',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Sus',
        defaultColor: Colors.red,
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['meme', 'suspicious', 'among us']),
    StickerItem.fromCatalog(
        id: 'meme_4',
        name: 'Nope',
        category: StickerCategory.memes,
        type: 'text',
        content: 'NOPE',
        defaultColor: Colors.black,
        tags: ['meme', 'nope', 'fail']),
    StickerItem.fromCatalog(
        id: 'meme_5',
        name: 'Bruh',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Bruh',
        defaultColor: Colors.blueGrey,
        isAnimated: true,
        animationType: 'shake',
        tags: ['meme', 'bruh', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_6',
        name: 'Yeet',
        category: StickerCategory.memes,
        type: 'text',
        content: 'YEET!',
        hasGradient: true,
        gradientColors: [Colors.green, Colors.yellow],
        tags: ['meme', 'yeet', 'throw']),
    StickerItem.fromCatalog(
        id: 'meme_7',
        name: 'Mood',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Mood',
        defaultColor: Colors.pink,
        tags: ['meme', 'vibe', 'relatable']),
    StickerItem.fromCatalog(
        id: 'meme_8',
        name: 'Ok Boomer',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Ok Boomer',
        defaultColor: Colors.teal,
        tags: ['meme', 'ok', 'boomer']),
    StickerItem.fromCatalog(
        id: 'meme_9',
        name: 'Sheesh',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Sheeeeesh',
        isAnimated: true,
        animationType: 'bounce',
        gradientColors: [Colors.lightBlue, Colors.white],
        hasGradient: true,
        tags: ['meme', 'sheesh', 'hype']),
    StickerItem.fromCatalog(
        id: 'meme_10',
        name: 'LOL',
        category: StickerCategory.memes,
        type: 'text',
        content: 'LOL',
        defaultColor: Colors.orangeAccent,
        tags: ['meme', 'lol', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_11',
        name: 'Triggered',
        category: StickerCategory.memes,
        type: 'text',
        content: 'TRIGGERED',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.black],
        isAnimated: true,
        animationType: 'shake',
        tags: ['meme', 'triggered', 'rage']),
    StickerItem.fromCatalog(
        id: 'meme_12',
        name: 'Savage',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Savage',
        defaultColor: Colors.deepPurple,
        tags: ['meme', 'savage', 'burn']),
    StickerItem.fromCatalog(
        id: 'meme_13',
        name: 'F',
        category: StickerCategory.memes,
        type: 'text',
        content: 'F',
        defaultColor: Colors.grey,
        tags: ['meme', 'press f', 'respect']),
    StickerItem.fromCatalog(
        id: 'meme_14',
        name: 'Bet',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Bet',
        defaultColor: Colors.indigo,
        tags: ['meme', 'bet', 'challenge']),
    StickerItem.fromCatalog(
        id: 'meme_15',
        name: 'WTF',
        category: StickerCategory.memes,
        type: 'text',
        content: 'WTF?!',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.black],
        tags: ['meme', 'wtf', 'confused']),
    StickerItem.fromCatalog(
        id: 'meme_16',
        name: 'Cringe',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Cringe',
        defaultColor: Colors.purpleAccent,
        tags: ['meme', 'cringe', 'fail']),
    StickerItem.fromCatalog(
        id: 'meme_17',
        name: 'Shook',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Shook',
        defaultColor: Colors.pinkAccent,
        isAnimated: true,
        animationType: 'pulse',
        tags: ['meme', 'shook', 'surprised']),
    StickerItem.fromCatalog(
        id: 'meme_18',
        name: 'Cap',
        category: StickerCategory.memes,
        type: 'text',
        content: 'No Cap',
        defaultColor: Colors.blue,
        tags: ['meme', 'cap', 'truth']),
    StickerItem.fromCatalog(
        id: 'meme_19',
        name: 'Flex',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Flex 💪',
        hasGradient: true,
        gradientColors: [Colors.amber, Colors.red],
        tags: ['meme', 'flex', 'strength']),
    StickerItem.fromCatalog(
        id: 'meme_20',
        name: 'Dead',
        category: StickerCategory.memes,
        type: 'text',
        content: 'I\'m Dead 💀',
        defaultColor: Colors.black,
        tags: ['meme', 'dead', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_21',
        name: 'Facepalm',
        category: StickerCategory.memes,
        type: 'text',
        content: '🤦 Facepalm',
        defaultColor: Colors.brown,
        tags: ['meme', 'fail', 'oops']),
    StickerItem.fromCatalog(
        id: 'meme_22',
        name: 'Clown',
        category: StickerCategory.memes,
        type: 'text',
        content: '🤡',
        defaultColor: Colors.redAccent,
        tags: ['meme', 'clown', 'joke']),
    StickerItem.fromCatalog(
        id: 'meme_23',
        name: 'Simp',
        category: StickerCategory.memes,
        type: 'text',
        content: 'SIMP',
        defaultColor: Colors.pink,
        tags: ['meme', 'simp', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_24',
        name: 'Karen',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Karen',
        defaultColor: Colors.lightBlue,
        tags: ['meme', 'karen', 'complain']),
    StickerItem.fromCatalog(
        id: 'meme_25',
        name: 'Sussy Baka',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Sussy Baka',
        defaultColor: Colors.red,
        isAnimated: true,
        animationType: 'wiggle',
        tags: ['meme', 'sus', 'baka']),
        // Continue inside getMemeStickers()
    StickerItem.fromCatalog(
        id: 'meme_26',
        name: 'No U',
        category: StickerCategory.memes,
        type: 'text',
        content: 'No U',
        defaultColor: Colors.deepOrange,
        tags: ['meme', 'reverse', 'roast']),
    StickerItem.fromCatalog(
        id: 'meme_27',
        name: 'Boom',
        category: StickerCategory.memes,
        type: 'text',
        content: '💥 BOOM',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.yellow],
        tags: ['meme', 'boom', 'explosion']),
    StickerItem.fromCatalog(
        id: 'meme_28',
        name: 'EZ',
        category: StickerCategory.memes,
        type: 'text',
        content: 'EZ',
        defaultColor: Colors.lightGreen,
        tags: ['meme', 'easy', 'win']),
    StickerItem.fromCatalog(
        id: 'meme_29',
        name: 'GG',
        category: StickerCategory.memes,
        type: 'text',
        content: 'GG',
        defaultColor: Colors.blue,
        tags: ['meme', 'gg', 'game over']),
    StickerItem.fromCatalog(
        id: 'meme_30',
        name: 'RIP',
        category: StickerCategory.memes,
        type: 'text',
        content: 'RIP 💀',
        defaultColor: Colors.black,
        tags: ['meme', 'rip', 'dead']),
    StickerItem.fromCatalog(
        id: 'meme_31',
        name: 'Boomerang',
        category: StickerCategory.memes,
        type: 'text',
        content: '↩️ Back Again',
        defaultColor: Colors.teal,
        tags: ['meme', 'boomerang', 'repeat']),
    StickerItem.fromCatalog(
        id: 'meme_32',
        name: 'UwU',
        category: StickerCategory.memes,
        type: 'text',
        content: 'UwU',
        defaultColor: Colors.pinkAccent,
        isAnimated: true,
        animationType: 'pulse',
        tags: ['meme', 'uwu', 'cute']),
    StickerItem.fromCatalog(
        id: 'meme_33',
        name: 'Oof',
        category: StickerCategory.memes,
        type: 'text',
        content: 'OOF',
        defaultColor: Colors.blueGrey,
        tags: ['meme', 'roblox', 'fail']),
    StickerItem.fromCatalog(
        id: 'meme_34',
        name: 'Dab',
        category: StickerCategory.memes,
        type: 'text',
        content: 'DAB 💯',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.cyan],
        tags: ['meme', 'dab', 'dance']),
    StickerItem.fromCatalog(
        id: 'meme_35',
        name: 'Vibe',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Vibe ✨',
        defaultColor: Colors.deepPurple,
        tags: ['meme', 'vibe', 'aesthetic']),
    StickerItem.fromCatalog(
        id: 'meme_36',
        name: 'Lit',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Lit 🔥',
        defaultColor: Colors.orangeAccent,
        tags: ['meme', 'lit', 'fire']),
    StickerItem.fromCatalog(
        id: 'meme_37',
        name: 'Mic Drop',
        category: StickerCategory.memes,
        type: 'text',
        content: '🎤 Drop',
        defaultColor: Colors.black,
        tags: ['meme', 'micdrop', 'end']),
    StickerItem.fromCatalog(
        id: 'meme_38',
        name: 'Boom Roasted',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Boom, Roasted',
        defaultColor: Colors.redAccent,
        tags: ['meme', 'roast', 'burn']),
    StickerItem.fromCatalog(
        id: 'meme_39',
        name: 'Send It',
        category: StickerCategory.memes,
        type: 'text',
        content: 'SEND IT 🚀',
        defaultColor: Colors.green,
        tags: ['meme', 'sendit', 'fun']),
    StickerItem.fromCatalog(
        id: 'meme_40',
        name: 'No Chill',
        category: StickerCategory.memes,
        type: 'text',
        content: 'No Chill ❄️',
        defaultColor: Colors.lightBlueAccent,
        tags: ['meme', 'nochill', 'savage']),
    StickerItem.fromCatalog(
        id: 'meme_41',
        name: 'GG EZ',
        category: StickerCategory.memes,
        type: 'text',
        content: 'GG EZ',
        defaultColor: Colors.amber,
        tags: ['meme', 'gg', 'ez']),
    StickerItem.fromCatalog(
        id: 'meme_42',
        name: 'Yikes',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Yikes 😬',
        defaultColor: Colors.orange,
        tags: ['meme', 'yikes', 'awkward']),
    StickerItem.fromCatalog(
        id: 'meme_43',
        name: 'Bye Felicia',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Bye Felicia',
        defaultColor: Colors.purple,
        tags: ['meme', 'bye', 'sassy']),
    StickerItem.fromCatalog(
        id: 'meme_44',
        name: 'Plot Twist',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Plot Twist',
        defaultColor: Colors.indigoAccent,
        tags: ['meme', 'twist', 'unexpected']),
    StickerItem.fromCatalog(
        id: 'meme_45',
        name: 'Bruh Moment',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Bruh Moment',
        defaultColor: Colors.blueGrey,
        isAnimated: true,
        animationType: 'shake',
        tags: ['meme', 'bruh', 'moment']),
    StickerItem.fromCatalog(
        id: 'meme_46',
        name: 'Over 9000',
        category: StickerCategory.memes,
        type: 'text',
        content: 'It\'s Over 9000!!!',
        defaultColor: Colors.redAccent,
        tags: ['meme', 'dbz', 'power']),
    StickerItem.fromCatalog(
        id: 'meme_47',
        name: 'Hacker Man',
        category: StickerCategory.memes,
        type: 'text',
        content: 'HACKERMAN',
        hasGradient: true,
        gradientColors: [Colors.cyan, Colors.blue],
        tags: ['meme', 'hack', 'cool']),
    StickerItem.fromCatalog(
        id: 'meme_48',
        name: '404',
        category: StickerCategory.memes,
        type: 'text',
        content: '404 Not Found',
        defaultColor: Colors.grey,
        tags: ['meme', '404', 'error']),
    StickerItem.fromCatalog(
        id: 'meme_49',
        name: 'Insert Coin',
        category: StickerCategory.memes,
        type: 'text',
        content: 'INSERT COIN',
        defaultColor: Colors.yellow,
        tags: ['meme', 'retro', 'arcade']),
    StickerItem.fromCatalog(
        id: 'meme_50',
        name: 'Lag',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Lagggg 🐌',
        defaultColor: Colors.lightGreen,
        isAnimated: true,
        animationType: 'glitch',
        tags: ['meme', 'lag', 'slow']),
// Continue inside getMemeStickers()
    StickerItem.fromCatalog(
        id: 'meme_51',
        name: 'Thug Life',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Thug Life 😎',
        hasGradient: true,
        gradientColors: [Colors.black, Colors.white],
        tags: ['meme', 'thuglife', 'gangsta']),
    StickerItem.fromCatalog(
        id: 'meme_52',
        name: 'Deal With It',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Deal With It',
        defaultColor: Colors.black,
        tags: ['meme', 'deal', 'cool']),
    StickerItem.fromCatalog(
        id: 'meme_53',
        name: 'Boom Headshot',
        category: StickerCategory.memes,
        type: 'text',
        content: '💥 Headshot!',
        defaultColor: Colors.redAccent,
        tags: ['meme', 'boom', 'headshot']),
    StickerItem.fromCatalog(
        id: 'meme_54',
        name: 'Pog',
        category: StickerCategory.memes,
        type: 'text',
        content: 'POG',
        defaultColor: Colors.cyan,
        tags: ['meme', 'pog', 'win']),
    StickerItem.fromCatalog(
        id: 'meme_55',
        name: 'Clap',
        category: StickerCategory.memes,
        type: 'text',
        content: '👏 Clap',
        defaultColor: Colors.amber,
        tags: ['meme', 'clap', 'applause']),
    StickerItem.fromCatalog(
        id: 'meme_56',
        name: 'Wow',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Wow 🤯',
        defaultColor: Colors.deepPurpleAccent,
        tags: ['meme', 'wow', 'mindblown']),
    StickerItem.fromCatalog(
        id: 'meme_57',
        name: 'Fake News',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Fake News 🚫',
        defaultColor: Colors.red,
        tags: ['meme', 'fake', 'news']),
    StickerItem.fromCatalog(
        id: 'meme_58',
        name: 'Epic Fail',
        category: StickerCategory.memes,
        type: 'text',
        content: 'EPIC FAIL',
        defaultColor: Colors.orange,
        tags: ['meme', 'epic', 'fail']),
    StickerItem.fromCatalog(
        id: 'meme_59',
        name: 'Nope Rope',
        category: StickerCategory.memes,
        type: 'text',
        content: '🐍 Nope Rope',
        defaultColor: Colors.green,
        tags: ['meme', 'snake', 'nope']),
    StickerItem.fromCatalog(
        id: 'meme_60',
        name: 'Absolute Unit',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Absolute Unit',
        defaultColor: Colors.indigo,
        tags: ['meme', 'unit', 'big']),
    StickerItem.fromCatalog(
        id: 'meme_61',
        name: 'Sadge',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Sadge 😢',
        defaultColor: Colors.lightBlue,
        tags: ['meme', 'sad', 'pepe']),
    StickerItem.fromCatalog(
        id: 'meme_62',
        name: 'Based',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Based',
        defaultColor: Colors.teal,
        tags: ['meme', 'based', 'truth']),
    StickerItem.fromCatalog(
        id: 'meme_63',
        name: 'Boomer Humor',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Boomer Humor 🤔',
        defaultColor: Colors.brown,
        tags: ['meme', 'boomer', 'joke']),
    StickerItem.fromCatalog(
        id: 'meme_64',
        name: 'Dank',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Dank 💯',
        defaultColor: Colors.purpleAccent,
        tags: ['meme', 'dank', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_65',
        name: 'Rekt',
        category: StickerCategory.memes,
        type: 'text',
        content: 'REKT',
        defaultColor: Colors.redAccent,
        isAnimated: true,
        animationType: 'shake',
        tags: ['meme', 'rekt', 'fail']),
    StickerItem.fromCatalog(
        id: 'meme_66',
        name: 'Epic Win',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Epic Win 🎉',
        defaultColor: Colors.lightGreen,
        tags: ['meme', 'epic', 'win']),
    StickerItem.fromCatalog(
        id: 'meme_67',
        name: 'Nani?!',
        category: StickerCategory.memes,
        type: 'text',
        content: 'NANI?! 😱',
        defaultColor: Colors.deepOrangeAccent,
        tags: ['meme', 'anime', 'nani']),
    StickerItem.fromCatalog(
        id: 'meme_68',
        name: 'UwU Stop',
        category: StickerCategory.memes,
        type: 'text',
        content: 'UwU Stop 👉👈',
        defaultColor: Colors.pink,
        tags: ['meme', 'uwu', 'cute']),
    StickerItem.fromCatalog(
        id: 'meme_69',
        name: 'Wholesome',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Wholesome ❤️',
        defaultColor: Colors.red,
        tags: ['meme', 'wholesome', 'love']),
    StickerItem.fromCatalog(
        id: 'meme_70',
        name: 'Big Brain',
        category: StickerCategory.memes,
        type: 'text',
        content: '🧠 Big Brain',
        defaultColor: Colors.blue,
        tags: ['meme', 'bigbrain', 'smart']),
    StickerItem.fromCatalog(
        id: 'meme_71',
        name: 'Small Brain',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Small Brain 🤏',
        defaultColor: Colors.grey,
        tags: ['meme', 'smallbrain', 'dumb']),
    StickerItem.fromCatalog(
        id: 'meme_72',
        name: 'Galaxy Brain',
        category: StickerCategory.memes,
        type: 'text',
        content: '✨ Galaxy Brain',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.blue],
        tags: ['meme', 'galaxy', 'smart']),
    StickerItem.fromCatalog(
        id: 'meme_73',
        name: 'Chef\'s Kiss',
        category: StickerCategory.memes,
        type: 'text',
        content: '👨‍🍳💋 Chef\'s Kiss',
        defaultColor: Colors.orangeAccent,
        tags: ['meme', 'chef', 'kiss']),
    StickerItem.fromCatalog(
        id: 'meme_74',
        name: 'Monke',
        category: StickerCategory.memes,
        type: 'text',
        content: '🐒 Monke',
        defaultColor: Colors.brown,
        tags: ['meme', 'monke', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_75',
        name: 'Banana',
        category: StickerCategory.memes,
        type: 'text',
        content: '🍌 Banana',
        defaultColor: Colors.yellow,
        tags: ['meme', 'banana', 'fruit']),
// Continue inside getMemeStickers()
    StickerItem.fromCatalog(
        id: 'meme_76',
        name: 'Rickroll',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Never Gonna Give You Up 🎵',
        defaultColor: Colors.pinkAccent,
        tags: ['meme', 'rickroll', 'music']),
    StickerItem.fromCatalog(
        id: 'meme_77',
        name: 'Shrek',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Get Outta My Swamp!',
        defaultColor: Colors.green,
        tags: ['meme', 'shrek', 'swamp']),
    StickerItem.fromCatalog(
        id: 'meme_78',
        name: 'Troll',
        category: StickerCategory.memes,
        type: 'text',
        content: 'TROLOLO',
        defaultColor: Colors.grey,
        tags: ['meme', 'troll', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_79',
        name: 'Forever Alone',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Forever Alone 😭',
        defaultColor: Colors.blueGrey,
        tags: ['meme', 'alone', 'sad']),
    StickerItem.fromCatalog(
        id: 'meme_80',
        name: 'Pepe',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Pepe 🐸',
        defaultColor: Colors.greenAccent,
        tags: ['meme', 'pepe', 'frog']),
    StickerItem.fromCatalog(
        id: 'meme_81',
        name: 'Feels Bad Man',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Feels Bad Man 😢',
        defaultColor: Colors.cyan,
        tags: ['meme', 'feelsbad', 'sad']),
    StickerItem.fromCatalog(
        id: 'meme_82',
        name: 'Feels Good Man',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Feels Good Man 😊',
        defaultColor: Colors.lightGreen,
        tags: ['meme', 'feelsgood', 'happy']),
    StickerItem.fromCatalog(
        id: 'meme_83',
        name: 'Shibe',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Wow. Much Sticker. Very Meme.',
        defaultColor: Colors.amber,
        tags: ['meme', 'doge', 'shibe']),
    StickerItem.fromCatalog(
        id: 'meme_84',
        name: 'Doge',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Doge 🐕',
        hasGradient: true,
        gradientColors: [Colors.yellow, Colors.orange],
        tags: ['meme', 'doge', 'wow']),
    StickerItem.fromCatalog(
        id: 'meme_85',
        name: 'Nyan Cat',
        category: StickerCategory.memes,
        type: 'text',
        content: '🌈 Nyan Cat',
        hasGradient: true,
        gradientColors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple],
        tags: ['meme', 'nyan', 'cat']),
    StickerItem.fromCatalog(
        id: 'meme_86',
        name: 'Keyboard Cat',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Keyboard Cat 🎹🐱',
        defaultColor: Colors.lightBlueAccent,
        tags: ['meme', 'keyboardcat', 'music']),
    StickerItem.fromCatalog(
        id: 'meme_87',
        name: 'Dramatic Chipmunk',
        category: StickerCategory.memes,
        type: 'text',
        content: '😱 *dramatic*',
        defaultColor: Colors.brown,
        tags: ['meme', 'chipmunk', 'dramatic']),
    StickerItem.fromCatalog(
        id: 'meme_88',
        name: 'Grumpy Cat',
        category: StickerCategory.memes,
        type: 'text',
        content: 'No. 😾',
        defaultColor: Colors.grey,
        tags: ['meme', 'grumpycat', 'angry']),
    StickerItem.fromCatalog(
        id: 'meme_89',
        name: 'Y U No',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Y U NO?!',
        defaultColor: Colors.blue,
        tags: ['meme', 'yuno', 'rage']),
    StickerItem.fromCatalog(
        id: 'meme_90',
        name: 'Me Gusta',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Me Gusta 😏',
        defaultColor: Colors.red,
        tags: ['meme', 'megusta', 'rage']),
    StickerItem.fromCatalog(
        id: 'meme_91',
        name: 'Derp',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Derp 🤪',
        defaultColor: Colors.purpleAccent,
        tags: ['meme', 'derp', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_92',
        name: 'Herp Derp',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Herp Derp',
        defaultColor: Colors.orangeAccent,
        tags: ['meme', 'herpderp', 'funny']),
    StickerItem.fromCatalog(
        id: 'meme_93',
        name: 'Le Epic Face',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Le Epic Face',
        defaultColor: Colors.yellow,
        tags: ['meme', 'epicface', 'rage']),
    StickerItem.fromCatalog(
        id: 'meme_94',
        name: 'Trollface',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Problem?',
        defaultColor: Colors.black,
        tags: ['meme', 'trollface', 'rage']),
    StickerItem.fromCatalog(
        id: 'meme_95',
        name: 'Okay',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Okay...',
        defaultColor: Colors.grey,
        tags: ['meme', 'okay', 'sad']),
    StickerItem.fromCatalog(
        id: 'meme_96',
        name: 'Crying Jordan',
        category: StickerCategory.memes,
        type: 'text',
        content: '😭 Jordan Crying',
        defaultColor: Colors.blueGrey,
        tags: ['meme', 'crying', 'jordan']),
    StickerItem.fromCatalog(
        id: 'meme_97',
        name: 'Distracted BF',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Distracted Boyfriend 👀',
        defaultColor: Colors.pinkAccent,
        tags: ['meme', 'distracted', 'bf']),
    StickerItem.fromCatalog(
        id: 'meme_98',
        name: 'Change My Mind',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Change My Mind',
        defaultColor: Colors.blue,
        tags: ['meme', 'changemymind', 'debate']),
    StickerItem.fromCatalog(
        id: 'meme_99',
        name: 'Expanding Brain',
        category: StickerCategory.memes,
        type: 'text',
        content: 'Expanding Brain',
        hasGradient: true,
        gradientColors: [Colors.indigo, Colors.lightBlue],
        tags: ['meme', 'expanding', 'brain']),
    StickerItem.fromCatalog(
        id: 'meme_100',
        name: 'Surprised Pikachu',
        category: StickerCategory.memes,
        type: 'text',
        content: '😮 Pikachu Face',
        defaultColor: Colors.yellow,
        tags: ['meme', 'pikachu', 'surprised']),
    StickerItem.fromCatalog(
        id: 'meme_101',
        name: 'Galaxy Cat',
        category: StickerCategory.memes,
        type: 'text',
        content: '🌌 Cat in Space',
        hasGradient: true,
        gradientColors: [Colors.purple, Colors.blue, Colors.black],
        tags: ['meme', 'galaxy', 'cat']),
  
  ];
}

static List<StickerItem> getMotivationStickers() {
  return [
    StickerItem.fromCatalog(id: 'motivation_1', name: 'Dream Big', category: StickerCategory.motivation, type: 'text', content: 'Dream Big'),
    StickerItem.fromCatalog(id: 'motivation_2', name: 'Stay Strong', category: StickerCategory.motivation, type: 'text', content: 'Stay Strong'),
    StickerItem.fromCatalog(id: 'motivation_3', name: 'Keep Going', category: StickerCategory.motivation, type: 'text', content: 'Keep Going'),
    StickerItem.fromCatalog(id: 'motivation_4', name: 'Believe', category: StickerCategory.motivation, type: 'text', content: 'Believe'),
    StickerItem.fromCatalog(id: 'motivation_5', name: 'Stay Positive', category: StickerCategory.motivation, type: 'text', content: 'Stay Positive'),
    StickerItem.fromCatalog(id: 'motivation_6', name: 'Never Quit', category: StickerCategory.motivation, type: 'text', content: 'Never Quit'),
    StickerItem.fromCatalog(id: 'motivation_7', name: 'Work Hard', category: StickerCategory.motivation, type: 'text', content: 'Work Hard'),
    StickerItem.fromCatalog(id: 'motivation_8', name: 'Shine Bright', category: StickerCategory.motivation, type: 'text', content: 'Shine Bright'),
    StickerItem.fromCatalog(id: 'motivation_9', name: 'Yes You Can', category: StickerCategory.motivation, type: 'text', content: 'Yes You Can'),
    StickerItem.fromCatalog(id: 'motivation_10', name: 'Stay Focused', category: StickerCategory.motivation, type: 'text', content: 'Stay Focused'),
    StickerItem.fromCatalog(id: 'motivation_11', name: 'Keep Rising', category: StickerCategory.motivation, type: 'text', content: 'Keep Rising'),
    StickerItem.fromCatalog(id: 'motivation_12', name: 'Stay Humble', category: StickerCategory.motivation, type: 'text', content: 'Stay Humble'),
    StickerItem.fromCatalog(id: 'motivation_13', name: 'Push Limits', category: StickerCategory.motivation, type: 'text', content: 'Push Limits'),
    StickerItem.fromCatalog(id: 'motivation_14', name: 'Be Fearless', category: StickerCategory.motivation, type: 'text', content: 'Be Fearless'),
    StickerItem.fromCatalog(id: 'motivation_15', name: 'No Excuses', category: StickerCategory.motivation, type: 'text', content: 'No Excuses'),
    StickerItem.fromCatalog(id: 'motivation_16', name: 'Chase Dreams', category: StickerCategory.motivation, type: 'text', content: 'Chase Dreams'),
    StickerItem.fromCatalog(id: 'motivation_17', name: 'Prove Them Wrong', category: StickerCategory.motivation, type: 'text', content: 'Prove Them Wrong'),
    StickerItem.fromCatalog(id: 'motivation_18', name: 'Make It Happen', category: StickerCategory.motivation, type: 'text', content: 'Make It Happen'),
    StickerItem.fromCatalog(id: 'motivation_19', name: 'Focus Up', category: StickerCategory.motivation, type: 'text', content: 'Focus Up'),
    StickerItem.fromCatalog(id: 'motivation_20', name: 'Stronger Everyday', category: StickerCategory.motivation, type: 'text', content: 'Stronger Everyday'),
    StickerItem.fromCatalog(id: 'motivation_21', name: 'Stay Hungry', category: StickerCategory.motivation, type: 'text', content: 'Stay Hungry'),
    StickerItem.fromCatalog(id: 'motivation_22', name: 'Be Legendary', category: StickerCategory.motivation, type: 'text', content: 'Be Legendary'),
    StickerItem.fromCatalog(id: 'motivation_23', name: 'Win Today', category: StickerCategory.motivation, type: 'text', content: 'Win Today'),
    StickerItem.fromCatalog(id: 'motivation_24', name: 'Level Up', category: StickerCategory.motivation, type: 'text', content: 'Level Up'),
    StickerItem.fromCatalog(id: 'motivation_25', name: 'Do It Now', category: StickerCategory.motivation, type: 'text', content: 'Do It Now'),
    StickerItem.fromCatalog(id: 'motivation_26', name: 'Stay Bold', category: StickerCategory.motivation, type: 'text', content: 'Stay Bold'),
    StickerItem.fromCatalog(id: 'motivation_27', name: 'Rise Up', category: StickerCategory.motivation, type: 'text', content: 'Rise Up'),
    StickerItem.fromCatalog(id: 'motivation_28', name: 'Prove Yourself', category: StickerCategory.motivation, type: 'text', content: 'Prove Yourself'),
    StickerItem.fromCatalog(id: 'motivation_29', name: 'Keep Fighting', category: StickerCategory.motivation, type: 'text', content: 'Keep Fighting'),
    StickerItem.fromCatalog(id: 'motivation_30', name: 'Strive More', category: StickerCategory.motivation, type: 'text', content: 'Strive More'),
    StickerItem.fromCatalog(id: 'motivation_31', name: 'Stay Determined', category: StickerCategory.motivation, type: 'text', content: 'Stay Determined'),
    StickerItem.fromCatalog(id: 'motivation_32', name: 'Go Beyond', category: StickerCategory.motivation, type: 'text', content: 'Go Beyond'),
    StickerItem.fromCatalog(id: 'motivation_33', name: 'Own The Day', category: StickerCategory.motivation, type: 'text', content: 'Own The Day'),
    StickerItem.fromCatalog(id: 'motivation_34', name: 'Grind Hard', category: StickerCategory.motivation, type: 'text', content: 'Grind Hard'),
    StickerItem.fromCatalog(id: 'motivation_35', name: 'Chase Greatness', category: StickerCategory.motivation, type: 'text', content: 'Chase Greatness'),
    StickerItem.fromCatalog(id: 'motivation_36', name: 'Push Harder', category: StickerCategory.motivation, type: 'text', content: 'Push Harder'),
    StickerItem.fromCatalog(id: 'motivation_37', name: 'Stay Brave', category: StickerCategory.motivation, type: 'text', content: 'Stay Brave'),
    StickerItem.fromCatalog(id: 'motivation_38', name: 'Keep Shining', category: StickerCategory.motivation, type: 'text', content: 'Keep Shining'),
    StickerItem.fromCatalog(id: 'motivation_39', name: 'Rise Stronger', category: StickerCategory.motivation, type: 'text', content: 'Rise Stronger'),
    StickerItem.fromCatalog(id: 'motivation_40', name: 'Work For It', category: StickerCategory.motivation, type: 'text', content: 'Work For It'),
    StickerItem.fromCatalog(id: 'motivation_41', name: 'Hustle Hard', category: StickerCategory.motivation, type: 'text', content: 'Hustle Hard'),
    StickerItem.fromCatalog(id: 'motivation_42', name: 'Keep Smiling', category: StickerCategory.motivation, type: 'text', content: 'Keep Smiling'),
    StickerItem.fromCatalog(id: 'motivation_43', name: 'Fear Less', category: StickerCategory.motivation, type: 'text', content: 'Fear Less'),
    StickerItem.fromCatalog(id: 'motivation_44', name: 'Never Stop', category: StickerCategory.motivation, type: 'text', content: 'Never Stop'),
    StickerItem.fromCatalog(id: 'motivation_45', name: 'Stay Cool', category: StickerCategory.motivation, type: 'text', content: 'Stay Cool'),
    StickerItem.fromCatalog(id: 'motivation_46', name: 'Fight On', category: StickerCategory.motivation, type: 'text', content: 'Fight On'),
    StickerItem.fromCatalog(id: 'motivation_47', name: 'Strive On', category: StickerCategory.motivation, type: 'text', content: 'Strive On'),
    StickerItem.fromCatalog(id: 'motivation_48', name: 'Focus Hard', category: StickerCategory.motivation, type: 'text', content: 'Focus Hard'),
    StickerItem.fromCatalog(id: 'motivation_49', name: 'Think Big', category: StickerCategory.motivation, type: 'text', content: 'Think Big'),
    StickerItem.fromCatalog(id: 'motivation_50', name: 'Do More', category: StickerCategory.motivation, type: 'text', content: 'Do More'),
     StickerItem.fromCatalog(
      id: 'motivation_26',
      name: 'Stay Positive',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Stay Positive',
      tags: ['motivation', 'positive', 'mindset'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_27',
      name: 'Work Hard',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Work Hard',
      tags: ['motivation', 'effort', 'grind'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_28',
      name: 'Shine Bright',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Shine Bright',
      tags: ['motivation', 'shine', 'confidence'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_29',
      name: 'Never Quit',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Never Quit',
      tags: ['motivation', 'grit', 'perseverance'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_30',
      name: 'Dream Big',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Dream Big',
      tags: ['motivation', 'dream', 'ambition'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_31',
      name: 'Push Forward',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Push Forward',
      tags: ['motivation', 'progress', 'effort'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_32',
      name: 'Rise Above',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Rise Above',
      tags: ['motivation', 'strength', 'mindset'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_33',
      name: 'Grind Time',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Grind Time',
      tags: ['motivation', 'grind', 'focus'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_34',
      name: 'Keep Climbing',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Keep Climbing',
      tags: ['motivation', 'journey', 'growth'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_35',
      name: 'Be Limitless',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Be Limitless',
      tags: ['motivation', 'inspiration', 'freedom'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_36',
      name: 'Stay Strong',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Stay Strong',
      tags: ['motivation', 'strength', 'courage'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_37',
      name: 'Act Now',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Act Now',
      tags: ['motivation', 'action', 'moment'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_38',
      name: 'Embrace Change',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Embrace Change',
      tags: ['motivation', 'growth', 'life'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_39',
      name: 'Stay Humble',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Stay Humble',
      tags: ['motivation', 'humility', 'character'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_40',
      name: 'Make Moves',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Make Moves',
      tags: ['motivation', 'progress', 'ambition'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_41',
      name: 'Fearless',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Fearless',
      tags: ['motivation', 'bravery', 'courage'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_42',
      name: 'Focus Up',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Focus Up',
      tags: ['motivation', 'focus', 'discipline'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_43',
      name: 'Keep Shining',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Keep Shining',
      tags: ['motivation', 'shine', 'light'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_44',
      name: 'Trust Yourself',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Trust Yourself',
      tags: ['motivation', 'confidence', 'belief'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_45',
      name: 'Stay Hungry',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Stay Hungry',
      tags: ['motivation', 'drive', 'ambition'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_46',
      name: 'Keep Winning',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Keep Winning',
      tags: ['motivation', 'success', 'victory'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_47',
      name: 'Stay Bold',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Stay Bold',
      tags: ['motivation', 'courage', 'fearless'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_48',
      name: 'Chase Goals',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Chase Goals',
      tags: ['motivation', 'dreams', 'focus'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_49',
      name: 'Stay Focused',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Stay Focused',
      tags: ['motivation', 'discipline', 'clarity'],
    ),
    StickerItem.fromCatalog(
      id: 'motivation_50',
      name: 'Go Hard',
      category: StickerCategory.motivation,
      type: 'text',
      content: 'Go Hard',
      tags: ['motivation', 'grind', 'effort'],
    ),
          StickerItem.fromCatalog(
          id: 'motivation_41',
          name: 'Hustle Hard',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Hustle Hard',
          tags: ['motivation', 'hustle', 'grind']),
      StickerItem.fromCatalog(
          id: 'motivation_42',
          name: 'Dream It. Do It.',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Dream It. Do It.',
          tags: ['motivation', 'dream', 'action']),
      StickerItem.fromCatalog(
          id: 'motivation_43',
          name: 'Be Relentless',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Be Relentless',
          tags: ['motivation', 'grind', 'focus']),
      StickerItem.fromCatalog(
          id: 'motivation_44',
          name: 'Keep Going',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Keep Going',
          tags: ['motivation', 'perseverance']),
      StickerItem.fromCatalog(
          id: 'motivation_45',
          name: 'Dream Big',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Dream Big',
          tags: ['motivation', 'dream']),
      StickerItem.fromCatalog(
          id: 'motivation_46',
          name: 'No Limits',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'No Limits',
          tags: ['motivation', 'fearless']),
      StickerItem.fromCatalog(
          id: 'motivation_47',
          name: 'Take the Risk',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Take the Risk',
          tags: ['motivation', 'risk', 'growth']),
      StickerItem.fromCatalog(
          id: 'motivation_48',
          name: 'Born to Win',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Born to Win',
          tags: ['motivation', 'success']),
      StickerItem.fromCatalog(
          id: 'motivation_49',
          name: 'Just Start',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Just Start',
          tags: ['motivation', 'begin']),
      StickerItem.fromCatalog(
          id: 'motivation_50',
          name: 'Chase Dreams',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Chase Dreams',
          tags: ['motivation', 'dream', 'focus']),
      StickerItem.fromCatalog(
          id: 'motivation_51',
          name: 'Stay Bold',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Bold',
          tags: ['motivation', 'fearless']),
      StickerItem.fromCatalog(
          id: 'motivation_52',
          name: 'Break Barriers',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Break Barriers',
          tags: ['motivation', 'strength']),
      StickerItem.fromCatalog(
          id: 'motivation_53',
          name: 'Keep Believing',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Keep Believing',
          tags: ['motivation', 'belief']),
      StickerItem.fromCatalog(
          id: 'motivation_54',
          name: 'Success is Earned',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Success is Earned',
          tags: ['motivation', 'success']),
      StickerItem.fromCatalog(
          id: 'motivation_55',
          name: 'Rise Daily',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Rise Daily',
          tags: ['motivation', 'daily']),
      StickerItem.fromCatalog(
          id: 'motivation_56',
          name: 'Grind Now',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Grind Now',
          tags: ['motivation', 'hustle']),
      StickerItem.fromCatalog(
          id: 'motivation_57',
          name: 'Limitless Mind',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Limitless Mind',
          tags: ['motivation', 'limitless']),
      StickerItem.fromCatalog(
          id: 'motivation_58',
          name: 'Push Past Fear',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Push Past Fear',
          tags: ['motivation', 'fearless']),
      StickerItem.fromCatalog(
          id: 'motivation_59',
          name: 'Fight On',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Fight On',
          tags: ['motivation', 'strength']),
      StickerItem.fromCatalog(
          id: 'motivation_60',
          name: 'Prove Them Wrong',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Prove Them Wrong',
          tags: ['motivation', 'prove']),
      StickerItem.fromCatalog(
          id: 'motivation_61',
          name: 'Never Quit',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Never Quit',
          tags: ['motivation', 'perseverance']),
      StickerItem.fromCatalog(
          id: 'motivation_62',
          name: 'Make It Happen',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Make It Happen',
          tags: ['motivation', 'action']),
      StickerItem.fromCatalog(
          id: 'motivation_63',
          name: 'Stay Relentless',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Relentless',
          tags: ['motivation', 'grind']),
      StickerItem.fromCatalog(
          id: 'motivation_64',
          name: 'Own The Day',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Own The Day',
          tags: ['motivation', 'daily']),
      StickerItem.fromCatalog(
          id: 'motivation_65',
          name: 'Be Fearless',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Be Fearless',
          tags: ['motivation', 'fearless']),
      StickerItem.fromCatalog(
          id: 'motivation_66',
          name: 'Rise Again',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Rise Again',
          tags: ['motivation', 'perseverance']),
      StickerItem.fromCatalog(
          id: 'motivation_67',
          name: 'Chase Greatness',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Chase Greatness',
          tags: ['motivation', 'success']),
      StickerItem.fromCatalog(
          id: 'motivation_68',
          name: 'Dare To Begin',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Dare To Begin',
          tags: ['motivation', 'begin']),
      StickerItem.fromCatalog(
          id: 'motivation_69',
          name: 'Mind Over Matter',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Mind Over Matter',
          tags: ['motivation', 'focus']),
      StickerItem.fromCatalog(
          id: 'motivation_70',
          name: 'No Excuses',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'No Excuses',
          tags: ['motivation', 'discipline']),
      StickerItem.fromCatalog(
          id: 'motivation_71',
          name: 'Stay Hungry',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Hungry',
          tags: ['motivation', 'ambition']),
      StickerItem.fromCatalog(
          id: 'motivation_72',
          name: 'Focus Forward',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Focus Forward',
          tags: ['motivation', 'focus']),
      StickerItem.fromCatalog(
          id: 'motivation_73',
          name: 'Be Unstoppable',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Be Unstoppable',
          tags: ['motivation', 'unstoppable']),
      StickerItem.fromCatalog(
          id: 'motivation_74',
          name: 'Strength Within',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Strength Within',
          tags: ['motivation', 'strength']),
      StickerItem.fromCatalog(
          id: 'motivation_75',
          name: 'Push Harder',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Push Harder',
          tags: ['motivation', 'effort']),
      StickerItem.fromCatalog(
          id: 'motivation_76',
          name: 'Go Beyond',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Go Beyond',
          tags: ['motivation', 'limitless']),
      StickerItem.fromCatalog(
          id: 'motivation_77',
          name: 'Keep Climbing',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Keep Climbing',
          tags: ['motivation', 'perseverance']),
      StickerItem.fromCatalog(
          id: 'motivation_78',
          name: 'Stay Positive',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Positive',
          tags: ['motivation', 'mindset']),
      StickerItem.fromCatalog(
          id: 'motivation_79',
          name: 'Dominate Today',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Dominate Today',
          tags: ['motivation', 'daily']),
      StickerItem.fromCatalog(
          id: 'motivation_80',
          name: 'Stay Brave',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Brave',
          tags: ['motivation', 'fearless']),
      StickerItem.fromCatalog(
          id: 'motivation_81',
          name: 'One More Step',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'One More Step',
          tags: ['motivation', 'perseverance']),
      StickerItem.fromCatalog(
          id: 'motivation_82',
          name: 'Dream Big',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Dream Big',
          tags: ['motivation', 'dream']),
      StickerItem.fromCatalog(
          id: 'motivation_83',
          name: 'Stay Dedicated',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Dedicated',
          tags: ['motivation', 'discipline']),
      StickerItem.fromCatalog(
          id: 'motivation_84',
          name: 'Level Up',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Level Up',
          tags: ['motivation', 'growth']),
      StickerItem.fromCatalog(
          id: 'motivation_85',
          name: 'Keep Fighting',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Keep Fighting',
          tags: ['motivation', 'strength']),
      StickerItem.fromCatalog(
          id: 'motivation_86',
          name: 'Work For It',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Work For It',
          tags: ['motivation', 'effort']),
      StickerItem.fromCatalog(
          id: 'motivation_87',
          name: 'Stay Bold',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Bold',
          tags: ['motivation', 'fearless']),
      StickerItem.fromCatalog(
          id: 'motivation_88',
          name: 'Eyes On The Goal',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Eyes On The Goal',
          tags: ['motivation', 'focus']),
      StickerItem.fromCatalog(
          id: 'motivation_89',
          name: 'Keep Moving',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Keep Moving',
          tags: ['motivation', 'momentum']),
      StickerItem.fromCatalog(
          id: 'motivation_90',
          name: 'No Limits',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'No Limits',
          tags: ['motivation', 'limitless']),
      StickerItem.fromCatalog(
          id: 'motivation_91',
          name: 'Stay Consistent',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Consistent',
          tags: ['motivation', 'discipline']),
      StickerItem.fromCatalog(
          id: 'motivation_92',
          name: 'Keep Believing',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Keep Believing',
          tags: ['motivation', 'faith']),
      StickerItem.fromCatalog(
          id: 'motivation_93',
          name: 'Stay Limitless',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Limitless',
          tags: ['motivation', 'potential']),
      StickerItem.fromCatalog(
          id: 'motivation_94',
          name: 'Do The Work',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Do The Work',
          tags: ['motivation', 'effort']),
      StickerItem.fromCatalog(
          id: 'motivation_95',
          name: 'Never Look Back',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Never Look Back',
          tags: ['motivation', 'future']),
      StickerItem.fromCatalog(
          id: 'motivation_96',
          name: 'Strong Mind',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Strong Mind',
          tags: ['motivation', 'strength']),
      StickerItem.fromCatalog(
          id: 'motivation_97',
          name: 'Win The Day',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Win The Day',
          tags: ['motivation', 'success']),
      StickerItem.fromCatalog(
          id: 'motivation_98',
          name: 'Stay Resilient',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Resilient',
          tags: ['motivation', 'resilience']),
      StickerItem.fromCatalog(
          id: 'motivation_99',
          name: 'Keep Pushing',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Keep Pushing',
          tags: ['motivation', 'perseverance']),
      StickerItem.fromCatalog(
          id: 'motivation_100',
          name: 'Stay Victorious',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Stay Victorious',
          tags: ['motivation', 'victory']),
      StickerItem.fromCatalog(
          id: 'motivation_101',
          name: 'Create Your Future',
          category: StickerCategory.motivation,
          type: 'text',
          content: 'Create Your Future',
          tags: ['motivation', 'future']),

  ];
}



  static List<StickerItem> getAnimatedStickersOnly() {
    return getAllStickers().where((s) => s.isAnimated).toList();
  }

  static List<StickerItem> getGradientStickersOnly() {
    return getAllStickers().where((s) => s.hasGradient).toList();
  }

  static List<StickerItem> getPremiumStickersOnly() {
    return getAllStickers().where((s) => s.isPremium).toList();
  }

  static List<StickerItem> getPopularStickers() {
    return [
      ...getEmojis().take(20),
     
      ...getReactionStickers().take(15),
      ...getQuoteStickers().take(10),
    
    ];
  }

  static List<StickerItem> getRecentStickers() {
    return getAllStickers().where((s) => s.createdAt != null).toList()
      ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!))
      ..take(50).toList();
  }

  static List<StickerItem> getTrendingStickers() {
    var trendingTags = [
      'viral',
      'trending',
      'popular',
      'hot',
      'fire',
      'slay',
      'mood'
    ];
    return getAllStickers()
        .where((s) => s.tags.any((tag) => trendingTags.contains(tag)))
        .toList();
  }

  static List<StickerCategory> getAllCategories() {
    return StickerCategory.values;
  }

  static int getStickerCountByCategory(StickerCategory category) {
    return getAllStickers().where((s) => s.category == category).length;
  }

  static Map<StickerCategory, int> getCategoryCounts() {
    var counts = <StickerCategory, int>{};
    for (var category in StickerCategory.values) {
      counts[category] = getStickerCountByCategory(category);
    }
    return counts;
  }

  static List<String> getAllTags() {
    var allTags = <String>[];
    for (var sticker in getAllStickers()) {
      allTags.addAll(sticker.tags);
    }
    return allTags.toSet().toList()..sort();
  }

  static List<StickerItem> getStickersByTag(String tag) {
    return getAllStickers()
        .where((s) => s.tags.any((t) => t.toLowerCase() == tag.toLowerCase()))
        .toList();
  }

  static List<String> getAnimationTypes() {
    return [
      'bounce',
      'rotate',
      'pulse',
      'shake',
      'glow',
      'wiggle',
      'heartbeat'
    ];
  }

  static List<StickerItem> getStickersByAnimationType(String animationType) {
    return getAllStickers()
        .where((s) => s.animationType == animationType)
        .toList();
  }

  // static StickerItem createCustomSticker({
  //   required String name,
  //   required StickerCategory category,
  //   required String type,
  //   required dynamic content,
  //   List<String> tags = const [],
  //   Color? defaultColor,
  //   bool isAnimated = false,
  //   bool hasGradient = false,
  //   List<Color>? gradientColors,
  //   String? animationType,
  //   double? animationDuration,
  //   String? author,
  //   Map<String, dynamic>? metadata,
  // }) {
  //   return StickerItem.fromCatalog(
  //     id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
  //     name: name,
  //     category: category,
  //     type: type,
  //     content: content,
  //     tags: ['custom', ...tags],
  //     defaultColor: defaultColor,
  //     isAnimated: isAnimated,
  //     hasGradient: hasGradient,
  //     gradientColors: gradientColors,
  //     animationType: animationType,
  //     animationDuration: animationDuration,
  //     author: author,
  //     metadata: metadata,
  //   );
  // }

}

class LayerManager {
  static int getNextLayerIndex(List<StickerItem> existingItems) {
    if (existingItems.isEmpty) return 0;
    return existingItems
            .map((item) => item.layerIndex)
            .reduce((a, b) => a > b ? a : b) +
        1;
  }

  static List<StickerItem> sortByLayer(List<StickerItem> items) {
    return items..sort((a, b) => a.layerIndex.compareTo(b.layerIndex));
  }

  static StickerItem moveToTop(StickerItem item, List<StickerItem> allItems) {
    int maxLayer =
        allItems.map((i) => i.layerIndex).reduce((a, b) => a > b ? a : b);
    return item.copyWith(layerIndex: maxLayer + 1);
  }

  static StickerItem moveToBottom(StickerItem item) {
    return item.copyWith(layerIndex: 0);
  }

  static StickerItem moveUp(StickerItem item, List<StickerItem> allItems) {
    var sortedItems = sortByLayer(allItems);
    int currentIndex = sortedItems.indexWhere((i) => i.id == item.id);
    if (currentIndex < sortedItems.length - 1) {
      int nextLayer = sortedItems[currentIndex + 1].layerIndex;
      return item.copyWith(layerIndex: nextLayer + 1);
    }
    return item;
  }

  static StickerItem moveDown(StickerItem item, List<StickerItem> allItems) {
    var sortedItems = sortByLayer(allItems);
    int currentIndex = sortedItems.indexWhere((i) => i.id == item.id);
    if (currentIndex > 0) {
      int prevLayer = sortedItems[currentIndex - 1].layerIndex;
      return item.copyWith(layerIndex: prevLayer - 1);
    }
    return item;
  }
}

class StickerExportUtils {
  static List<StickerItem> prepareForExport(List<StickerItem> items) {
    return items.map((item) => item.toExportCopy()).toList();
  }

  static Map<String, dynamic> exportToJson(List<StickerItem> items) {
    return {
      'version': '1.0',
      'exported_at': DateTime.now().toIso8601String(),
      'stickers': items
          .map((item) => {
                'id': item.id,
                'name': item.name,
                'category': item.category.toString(),
                'type': item.type,
                'position': {'x': item.position.dx, 'y': item.position.dy},
                'scale': item.scale,
                'rotation': item.rotation,
                'opacity': item.opacity,
                'layer_index': item.layerIndex,
                'is_animated': item.isAnimated,
                'animation_type': item.animationType,
                'has_gradient': item.hasGradient,
                'tags': item.tags,
              })
          .toList(),
    };
  }
}

class StickerSearchUtils {
  static List<StickerItem> searchStickers(
      String query, List<StickerItem> stickers) {
    if (query.isEmpty) return stickers;

    query = query.toLowerCase();
    return stickers.where((sticker) {
      return sticker.name.toLowerCase().contains(query) ||
          sticker.tags.any((tag) => tag.toLowerCase().contains(query)) ||
          sticker.category.toString().toLowerCase().contains(query) ||
          sticker.content.toString().toLowerCase().contains(query);
    }).toList();
  }

  static List<StickerItem> filterByCategory(
      StickerCategory category, List<StickerItem> stickers) {
    return stickers.where((sticker) => sticker.category == category).toList();
  }

  static List<StickerItem> filterAnimated(List<StickerItem> stickers) {
    return stickers.where((sticker) => sticker.isAnimated).toList();
  }

  static List<StickerItem> filterGradient(List<StickerItem> stickers) {
    return stickers.where((sticker) => sticker.hasGradient).toList();
  }

  static List<StickerItem> filterPremium(List<StickerItem> stickers) {
    return stickers.where((sticker) => sticker.isPremium).toList();
  }
}

class StickerAnalytics {
  static Map<String, int> _usageCount = {};
  static Map<String, DateTime> _lastUsed = {};
  static Map<String, List<DateTime>> _usageHistory = {};
  static Map<StickerCategory, int> _categoryUsage = {};
  static Map<String, int> _tagUsage = {};
  static Set<String> _favorites = {};

  static void trackUsage(String stickerId,
      {StickerCategory? category, List<String>? tags}) {
    _usageCount[stickerId] = (_usageCount[stickerId] ?? 0) + 1;
    _lastUsed[stickerId] = DateTime.now();

    _usageHistory[stickerId] ??= [];
    _usageHistory[stickerId]!.add(DateTime.now());

    if (category != null) {
      _categoryUsage[category] = (_categoryUsage[category] ?? 0) + 1;
    }

    if (tags != null) {
      for (String tag in tags) {
        _tagUsage[tag] = (_tagUsage[tag] ?? 0) + 1;
      }
    }
  }

  static List<StickerItem> getMostUsedStickers(List<StickerItem> allStickers,
      {int limit = 20}) {
    var sortedUsage = _usageCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    var mostUsedIds = sortedUsage.take(limit).map((e) => e.key).toList();
    return allStickers.where((s) => mostUsedIds.contains(s.id)).toList();
  }

  static List<StickerItem> getRecentlyUsedStickers(
      List<StickerItem> allStickers,
      {int limit = 20}) {
    var sortedByTime = _lastUsed.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    var recentIds = sortedByTime.take(limit).map((e) => e.key).toList();
    return allStickers.where((s) => recentIds.contains(s.id)).toList();
  }

  static List<StickerItem> getTrendingStickers(List<StickerItem> allStickers,
      {int limit = 20, Duration period = const Duration(days: 7)}) {
    var now = DateTime.now();
    var cutoff = now.subtract(period);

    Map<String, int> recentUsage = {};

    _usageHistory.forEach((stickerId, timestamps) {
      var recentCount = timestamps.where((time) => time.isAfter(cutoff)).length;
      if (recentCount > 0) {
        recentUsage[stickerId] = recentCount;
      }
    });

    var sortedTrending = recentUsage.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    var trendingIds = sortedTrending.take(limit).map((e) => e.key).toList();
    return allStickers.where((s) => trendingIds.contains(s.id)).toList();
  }

  static int getUsageCount(String stickerId) {
    return _usageCount[stickerId] ?? 0;
  }

  static DateTime? getLastUsed(String stickerId) {
    return _lastUsed[stickerId];
  }

  static double getUsageFrequency(String stickerId,
      {Duration period = const Duration(days: 30)}) {
    var history = _usageHistory[stickerId];
    if (history == null || history.isEmpty) return 0.0;

    var now = DateTime.now();
    var cutoff = now.subtract(period);
    var recentUsage = history.where((time) => time.isAfter(cutoff)).length;

    return recentUsage / period.inDays;
  }

  static Map<StickerCategory, int> getCategoryUsageStats() {
    return Map.from(_categoryUsage);
  }

  static StickerCategory? getMostUsedCategory() {
    if (_categoryUsage.isEmpty) return null;
    return _categoryUsage.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  static Map<String, int> getTagUsageStats() {
    return Map.from(_tagUsage);
  }

  static List<String> getMostUsedTags({int limit = 10}) {
    var sortedTags = _tagUsage.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedTags.take(limit).map((e) => e.key).toList();
  }

  static void addToFavorites(String stickerId) {
    _favorites.add(stickerId);
  }

  static void removeFromFavorites(String stickerId) {
    _favorites.remove(stickerId);
  }

  static bool isFavorite(String stickerId) {
    return _favorites.contains(stickerId);
  }

  static List<StickerItem> getFavoriteStickers(List<StickerItem> allStickers) {
    return allStickers.where((s) => _favorites.contains(s.id)).toList();
  }

  static Set<String> getAllFavorites() {
    return Set.from(_favorites);
  }

  static List<StickerItem> getRecommendedStickers(List<StickerItem> allStickers,
      {int limit = 20}) {
    var mostUsedTags = getMostUsedTags(limit: 5);
    var mostUsedCategory = getMostUsedCategory();

    var recommended = <StickerItem>[];

    for (String tag in mostUsedTags) {
      var tagStickers = allStickers
          .where((s) => s.tags.contains(tag) && !_usageCount.containsKey(s.id))
          .take(3);
      recommended.addAll(tagStickers);
    }

    if (mostUsedCategory != null) {
      var categoryStickers = allStickers
          .where((s) =>
              s.category == mostUsedCategory && !_usageCount.containsKey(s.id))
          .take(5);
      recommended.addAll(categoryStickers);
    }

    var uniqueRecommended = recommended.toSet().toList();
    return uniqueRecommended.take(limit).toList();
  }

  static Map<String, dynamic> getUserInsights() {
    var totalUsage = _usageCount.values.fold(0, (sum, count) => sum + count);
    var uniqueStickers = _usageCount.keys.length;
    var mostUsedCategory = getMostUsedCategory();
    var topTags = getMostUsedTags(limit: 5);
    var favoriteCount = _favorites.length;

    return {
      'total_usage': totalUsage,
      'unique_stickers_used': uniqueStickers,
      'most_used_category': mostUsedCategory?.toString(),
      'top_tags': topTags,
      'favorite_count': favoriteCount,
      'average_uses_per_sticker':
          uniqueStickers > 0 ? totalUsage / uniqueStickers : 0,
      'days_since_first_use': _getDaysSinceFirstUse(),
      'most_active_day': _getMostActiveDay(),
    };
  }

  static Map<String, dynamic> getUsageStatsForPeriod(Duration period) {
    var now = DateTime.now();
    var cutoff = now.subtract(period);

    var recentUsage = 0;
    var uniqueStickersInPeriod = <String>{};

    _usageHistory.forEach((stickerId, timestamps) {
      var recentTimestamps = timestamps.where((time) => time.isAfter(cutoff));
      recentUsage += recentTimestamps.length;
      if (recentTimestamps.isNotEmpty) {
        uniqueStickersInPeriod.add(stickerId);
      }
    });

    return {
      'period_days': period.inDays,
      'total_usage_in_period': recentUsage,
      'unique_stickers_in_period': uniqueStickersInPeriod.length,
      'average_daily_usage': recentUsage / period.inDays,
    };
  }

  static Map<String, dynamic> exportAnalyticsData() {
    return {
      'usage_count': _usageCount,
      'last_used':
          _lastUsed.map((key, value) => MapEntry(key, value.toIso8601String())),
      'usage_history': _usageHistory.map((key, value) =>
          MapEntry(key, value.map((time) => time.toIso8601String()).toList())),
      'category_usage':
          _categoryUsage.map((key, value) => MapEntry(key.toString(), value)),
      'tag_usage': _tagUsage,
      'favorites': _favorites.toList(),
      'exported_at': DateTime.now().toIso8601String(),
    };
  }

  static void importAnalyticsData(Map<String, dynamic> data) {
    try {
      _usageCount = Map<String, int>.from(data['usage_count'] ?? {});

      if (data['last_used'] != null) {
        _lastUsed = (data['last_used'] as Map<String, dynamic>)
            .map((key, value) => MapEntry(key, DateTime.parse(value)));
      }

      if (data['usage_history'] != null) {
        _usageHistory = (data['usage_history'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key,
                (value as List).map((time) => DateTime.parse(time)).toList()));
      }

      if (data['category_usage'] != null) {
        _categoryUsage = (data['category_usage'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(_parseStickerCategory(key), value as int));
      }

      _tagUsage = Map<String, int>.from(data['tag_usage'] ?? {});
      _favorites = Set<String>.from(data['favorites'] ?? []);
    } catch (e) {
      print('Error importing analytics data: $e');
    }
  }

  static void clearAnalytics() {
    _usageCount.clear();
    _lastUsed.clear();
    _usageHistory.clear();
    _categoryUsage.clear();
    _tagUsage.clear();
    _favorites.clear();
  }

  static void clearOldData(Duration maxAge) {
    var cutoff = DateTime.now().subtract(maxAge);

    _usageHistory.forEach((stickerId, timestamps) {
      timestamps.removeWhere((time) => time.isBefore(cutoff));
    });

    _usageHistory.removeWhere((key, value) => value.isEmpty);

    _lastUsed.removeWhere((key, value) => value.isBefore(cutoff));
  }

  static int _getDaysSinceFirstUse() {
    if (_usageHistory.isEmpty) return 0;

    var allTimestamps = <DateTime>[];
    for (var timestamps in _usageHistory.values) {
      allTimestamps.addAll(timestamps);
    }

    if (allTimestamps.isEmpty) return 0;

    var firstUse = allTimestamps.reduce((a, b) => a.isBefore(b) ? a : b);
    return DateTime.now().difference(firstUse).inDays;
  }

  static String? _getMostActiveDay() {
    if (_usageHistory.isEmpty) return null;

    var dayUsage = <String, int>{};
    var weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];

    for (var timestamps in _usageHistory.values) {
      for (var timestamp in timestamps) {
        var dayName = weekdays[timestamp.weekday - 1];
        dayUsage[dayName] = (dayUsage[dayName] ?? 0) + 1;
      }
    }

    if (dayUsage.isEmpty) return null;

    return dayUsage.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  static StickerCategory _parseStickerCategory(String categoryString) {
    return StickerCategory.values.firstWhere(
      (category) => category.toString() == categoryString,
      orElse: () => StickerCategory.emojis,
    );
  }
}

class StickerRecommendationEngine {
  static List<StickerItem> getPersonalizedRecommendations(
    List<StickerItem> allStickers, {
    int limit = 20,
  }) {
    var userInsights = StickerAnalytics.getUserInsights();
    var mostUsedTags = StickerAnalytics.getMostUsedTags(limit: 10);
    var mostUsedCategory = StickerAnalytics.getMostUsedCategory();
    var favorites = StickerAnalytics.getAllFavorites();

    var recommendations = <StickerItem>[];
    var usedStickerIds = StickerAnalytics._usageCount.keys.toSet();

    for (var favoriteId in favorites) {
      StickerItem? favorite;
      try {
        favorite = allStickers.firstWhere(
          (s) => s.id == favoriteId,
        );
      } catch (_) {
        favorite = null;
      }
      if (favorite == null) {
        continue;
      }

      var similar = allStickers
          .where((s) =>
              s.id != favoriteId &&
              !usedStickerIds.contains(s.id) &&
              (s.category == favorite!.category ||
                  s.tags.any((tag) => favorite!.tags.contains(tag))))
          .take(2);

      recommendations.addAll(similar);
    }

    for (var tag in mostUsedTags) {
      var tagStickers = allStickers
          .where((s) =>
              s.tags.contains(tag) &&
              !usedStickerIds.contains(s.id) &&
              !recommendations.any((r) => r.id == s.id))
          .take(2);

      recommendations.addAll(tagStickers);
    }

    if (mostUsedCategory != null) {
      var categoryStickers = allStickers
          .where((s) =>
              s.category == mostUsedCategory &&
              !usedStickerIds.contains(s.id) &&
              !recommendations.any((r) => r.id == s.id))
          .take(5);

      recommendations.addAll(categoryStickers);
    }

    var trending = StickerAnalytics.getTrendingStickers(allStickers, limit: 5);
    for (var trendingSticker in trending) {
      if (!recommendations.any((r) => r.id == trendingSticker.id)) {
        recommendations.add(trendingSticker);
      }
    }

    var animatedUsage = StickerAnalytics._usageCount.entries
        .where((entry) =>
            allStickers.any((s) => s.id == entry.key && s.isAnimated))
        .length;

    if (animatedUsage > 0) {
      var newAnimated = allStickers
          .where((s) =>
              s.isAnimated &&
              !usedStickerIds.contains(s.id) &&
              !recommendations.any((r) => r.id == s.id))
          .take(3);

      recommendations.addAll(newAnimated);
    }

    var uniqueRecommendations = recommendations.toSet().toList();
    return uniqueRecommendations.take(limit).toList();
  }

  static List<StickerItem> getContextualRecommendations(
    List<StickerItem> allStickers,
    String context, {
    int limit = 10,
  }) {
    var contextTags = _getContextTags(context.toLowerCase());

    return allStickers
        .where((sticker) =>
            sticker.tags.any((tag) => contextTags.contains(tag.toLowerCase())))
        .take(limit)
        .toList();
  }

  static List<String> _getContextTags(String context) {
    var contextMap = {
      'happy': ['happy', 'joy', 'smile', 'celebration', 'party'],
      'sad': ['sad', 'cry', 'tear', 'disappointed'],
      'love': ['love', 'heart', 'romance', 'kiss', 'valentine'],
      'angry': ['angry', 'mad', 'frustrated', 'rage'],
      'work': ['business', 'professional', 'office', 'work'],
      'party': ['party', 'celebration', 'dance', 'music', 'festive'],
      'food': ['food', 'eat', 'delicious', 'hungry', 'cooking'],
      'travel': ['travel', 'vacation', 'adventure', 'explore'],
      'gaming': ['gaming', 'game', 'play', 'controller'],
      'music': ['music', 'song', 'dance', 'melody'],
    };

    return contextMap[context] ?? [context];
  }
}

class StickerPerformanceMonitor {
  static Map<String, Duration> _renderTimes = {};
  static Map<String, int> _renderCount = {};
  static Map<String, Duration> _animationTimes = {};
  static Map<String, int> _frameDrops = {};
  static Map<String, int> _memoryUsage = {};
  static final Map<String, DateTime> _lastPerformanceCheck = {};
  static final Map<String, List<Duration>> _renderHistory = {};
  static Map<StickerCategory, Duration> _categoryRenderTimes = {};
  static Map<String, int> _errorCount = {};
  static Duration _targetFrameTime = const Duration(milliseconds: 16); // 60 FPS

  static void recordRenderTime(String stickerId, Duration renderTime) {
    _renderTimes[stickerId] = renderTime;
    _renderCount[stickerId] = (_renderCount[stickerId] ?? 0) + 1;
    _lastPerformanceCheck[stickerId] = DateTime.now();

    _renderHistory[stickerId] ??= [];
    _renderHistory[stickerId]!.add(renderTime);

    if (_renderHistory[stickerId]!.length > 100) {
      _renderHistory[stickerId]!.removeAt(0);
    }

    if (renderTime > _targetFrameTime) {
      _frameDrops[stickerId] = (_frameDrops[stickerId] ?? 0) + 1;
    }
  }

  static void recordAnimationTime(String stickerId, Duration animationTime) {
    _animationTimes[stickerId] = animationTime;
  }

  static void recordMemoryUsage(String stickerId, int memoryBytes) {
    _memoryUsage[stickerId] = memoryBytes;
  }

  static void recordRenderError(String stickerId) {
    _errorCount[stickerId] = (_errorCount[stickerId] ?? 0) + 1;
  }

  static void recordCategoryRenderTime(
      StickerCategory category, Duration renderTime) {
    _categoryRenderTimes[category] = renderTime;
  }

  static Duration? getAverageRenderTime(String stickerId) {
    var history = _renderHistory[stickerId];
    if (history == null || history.isEmpty) return null;

    var totalMicroseconds =
        history.map((d) => d.inMicroseconds).reduce((a, b) => a + b);

    return Duration(microseconds: totalMicroseconds ~/ history.length);
  }

  static String getRenderTrend(String stickerId) {
    var history = _renderHistory[stickerId];
    if (history == null || history.length < 10) return 'insufficient_data';

    var firstHalf = history.take(history.length ~/ 2);
    var secondHalf = history.skip(history.length ~/ 2);

    var firstHalfAvg =
        firstHalf.map((d) => d.inMicroseconds).reduce((a, b) => a + b) /
            firstHalf.length;

    var secondHalfAvg =
        secondHalf.map((d) => d.inMicroseconds).reduce((a, b) => a + b) /
            secondHalf.length;

    var improvement = (firstHalfAvg - secondHalfAvg) / firstHalfAvg;

    if (improvement > 0.1) return 'improving';
    if (improvement < -0.1) return 'degrading';
    return 'stable';
  }

  static List<String> getSlowRenderingStickers(
      {Duration? threshold, int minRenderCount = 5}) {
    threshold ??= _targetFrameTime;

    return _renderTimes.entries
        .where((entry) =>
            entry.value > threshold! &&
            (_renderCount[entry.key] ?? 0) >= minRenderCount)
        .map((entry) => entry.key)
        .toList();
  }

  static List<String> getHighFrameDropStickers({double threshold = 0.1}) {
    var problematicStickers = <String>[];

    _frameDrops.forEach((stickerId, drops) {
      var totalRenders = _renderCount[stickerId] ?? 1;
      var dropRate = drops / totalRenders;

      if (dropRate > threshold) {
        problematicStickers.add(stickerId);
      }
    });

    return problematicStickers;
  }

  static List<String> getHighMemoryStickers({int thresholdMB = 10}) {
    var thresholdBytes = thresholdMB * 1024 * 1024;

    return _memoryUsage.entries
        .where((entry) => entry.value > thresholdBytes)
        .map((entry) => entry.key)
        .toList();
  }

  static List<String> getProblematicStickers({int errorThreshold = 3}) {
    return _errorCount.entries
        .where((entry) => entry.value >= errorThreshold)
        .map((entry) => entry.key)
        .toList();
  }

  static Map<String, dynamic> getCategoryPerformance(StickerCategory category) {
    var categoryStickers = <String>[];

    var avgRenderTime = _categoryRenderTimes[category];
    var totalRenders = 0;
    var totalFrameDrops = 0;
    var totalMemory = 0;

    return {
      'category': category.toString(),
      'average_render_time_ms': avgRenderTime?.inMilliseconds ?? 0,
      'total_renders': totalRenders,
      'total_frame_drops': totalFrameDrops,
      'total_memory_mb': totalMemory / (1024 * 1024),
    };
  }

  static Map<String, dynamic> getPerformanceReport() {
    var totalRenders = _renderCount.values.fold(0, (sum, count) => sum + count);
    var totalFrameDrops =
        _frameDrops.values.fold(0, (sum, drops) => sum + drops);
    var totalErrors = _errorCount.values.fold(0, (sum, errors) => sum + errors);
    var totalMemoryMB =
        _memoryUsage.values.fold(0, (sum, memory) => sum + memory) /
            (1024 * 1024);

    var avgRenderTime = _renderTimes.isNotEmpty
        ? Duration(
            microseconds: _renderTimes.values
                    .map((d) => d.inMicroseconds)
                    .reduce((a, b) => a + b) ~/
                _renderTimes.length)
        : Duration.zero;

    var frameDropRate = totalRenders > 0 ? totalFrameDrops / totalRenders : 0.0;
    var errorRate = totalRenders > 0 ? totalErrors / totalRenders : 0.0;

    return {
      'summary': {
        'total_renders': totalRenders,
        'unique_stickers_rendered': _renderTimes.length,
        'average_render_time_ms': avgRenderTime.inMilliseconds,
        'frame_drop_rate': frameDropRate,
        'error_rate': errorRate,
        'total_memory_usage_mb': totalMemoryMB,
      },
      'performance_issues': {
        'slow_stickers_count': getSlowRenderingStickers().length,
        'high_frame_drop_stickers': getHighFrameDropStickers().length,
        'high_memory_stickers': getHighMemoryStickers().length,
        'problematic_stickers': getProblematicStickers().length,
      },
      'recommendations': _getPerformanceRecommendations(),
      'generated_at': DateTime.now().toIso8601String(),
    };
  }

  static List<String> _getPerformanceRecommendations() {
    var recommendations = <String>[];

    var slowStickers = getSlowRenderingStickers();
    if (slowStickers.isNotEmpty) {
      recommendations.add(
          '${slowStickers.length} stickers have slow render times. Consider optimizing their rendering or reducing complexity.');
    }

    var highFrameDropStickers = getHighFrameDropStickers();
    if (highFrameDropStickers.isNotEmpty) {
      recommendations.add(
          '${highFrameDropStickers.length} stickers cause frequent frame drops. Review their animation complexity.');
    }

    var highMemoryStickers = getHighMemoryStickers();
    if (highMemoryStickers.isNotEmpty) {
      recommendations.add(
          '${highMemoryStickers.length} stickers use excessive memory. Consider image compression or caching optimizations.');
    }

    var problematicStickers = getProblematicStickers();
    if (problematicStickers.isNotEmpty) {
      recommendations.add(
          '${problematicStickers.length} stickers have rendering errors. Check their implementation and error handling.');
    }

    var totalMemoryMB =
        _memoryUsage.values.fold(0, (sum, memory) => sum + memory) /
            (1024 * 1024);
    if (totalMemoryMB > 100) {
      recommendations.add(
          'Total memory usage is high (${totalMemoryMB.toStringAsFixed(1)}MB). Consider implementing memory cleanup.');
    }

    if (recommendations.isEmpty) {
      recommendations.add('Performance looks good! No issues detected.');
    }

    return recommendations;
  }

  static Map<String, dynamic> compareStickers(List<String> stickerIds) {
    var comparison = <String, dynamic>{};

    for (var stickerId in stickerIds) {
      var avgRenderTime = getAverageRenderTime(stickerId);
      var renderCount = _renderCount[stickerId] ?? 0;
      var frameDrops = _frameDrops[stickerId] ?? 0;
      var memoryUsage = _memoryUsage[stickerId] ?? 0;
      var errors = _errorCount[stickerId] ?? 0;
      var trend = getRenderTrend(stickerId);

      comparison[stickerId] = {
        'average_render_time_ms': avgRenderTime?.inMilliseconds ?? 0,
        'render_count': renderCount,
        'frame_drops': frameDrops,
        'frame_drop_rate': renderCount > 0 ? frameDrops / renderCount : 0.0,
        'memory_usage_mb': memoryUsage / (1024 * 1024),
        'error_count': errors,
        'error_rate': renderCount > 0 ? errors / renderCount : 0.0,
        'performance_trend': trend,
      };
    }

    return comparison;
  }

  static List<String> getTopPerformingStickers(
      {int limit = 10, int minRenderCount = 5}) {
    var performanceScores = <String, double>{};

    _renderTimes.forEach((stickerId, renderTime) {
      var renderCount = _renderCount[stickerId] ?? 0;
      if (renderCount < minRenderCount) return;

      var frameDrops = _frameDrops[stickerId] ?? 0;
      var errors = _errorCount[stickerId] ?? 0;
      var memoryUsage = _memoryUsage[stickerId] ?? 0;

      var score = renderTime.inMicroseconds.toDouble() +
          (frameDrops * 10000) + // Penalize frame drops heavily
          (errors * 50000) + // Penalize errors very heavily
          (memoryUsage / 1024); // Penalize memory usage

      performanceScores[stickerId] = score;
    });

    var sortedStickers = performanceScores.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return sortedStickers.take(limit).map((e) => e.key).toList();
  }

  static List<String> getWorstPerformingStickers(
      {int limit = 10, int minRenderCount = 5}) {
    var performanceScores = <String, double>{};

    _renderTimes.forEach((stickerId, renderTime) {
      var renderCount = _renderCount[stickerId] ?? 0;
      if (renderCount < minRenderCount) return;

      var frameDrops = _frameDrops[stickerId] ?? 0;
      var errors = _errorCount[stickerId] ?? 0;
      var memoryUsage = _memoryUsage[stickerId] ?? 0;

      var score = renderTime.inMicroseconds.toDouble() +
          (frameDrops * 10000) +
          (errors * 50000) +
          (memoryUsage / 1024);

      performanceScores[stickerId] = score;
    });

    var sortedStickers = performanceScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedStickers.take(limit).map((e) => e.key).toList();
  }

  static void setPerformanceThresholds({
    Duration? targetFrameTime,
    double? frameDropThreshold,
    int? memoryThresholdMB,
    int? errorThreshold,
  }) {
    if (targetFrameTime != null) _targetFrameTime = targetFrameTime;
  }

  static Map<String, dynamic> exportPerformanceData() {
    return {
      'render_times':
          _renderTimes.map((key, value) => MapEntry(key, value.inMicroseconds)),
      'render_count': _renderCount,
      'animation_times': _animationTimes
          .map((key, value) => MapEntry(key, value.inMicroseconds)),
      'frame_drops': _frameDrops,
      'memory_usage': _memoryUsage,
      'error_count': _errorCount,
      'category_render_times': _categoryRenderTimes
          .map((key, value) => MapEntry(key.toString(), value.inMicroseconds)),
      'target_frame_time_microseconds': _targetFrameTime.inMicroseconds,
      'exported_at': DateTime.now().toIso8601String(),
    };
  }

  static void importPerformanceData(Map<String, dynamic> data) {
    try {
      if (data['render_times'] != null) {
        _renderTimes = (data['render_times'] as Map<String, dynamic>).map(
            (key, value) =>
                MapEntry(key, Duration(microseconds: value as int)));
      }

      _renderCount = Map<String, int>.from(data['render_count'] ?? {});

      if (data['animation_times'] != null) {
        _animationTimes = (data['animation_times'] as Map<String, dynamic>).map(
            (key, value) =>
                MapEntry(key, Duration(microseconds: value as int)));
      }

      _frameDrops = Map<String, int>.from(data['frame_drops'] ?? {});
      _memoryUsage = Map<String, int>.from(data['memory_usage'] ?? {});
      _errorCount = Map<String, int>.from(data['error_count'] ?? {});

      if (data['target_frame_time_microseconds'] != null) {
        _targetFrameTime =
            Duration(microseconds: data['target_frame_time_microseconds']);
      }

      if (data['category_render_times'] != null) {
        _categoryRenderTimes =
            (data['category_render_times'] as Map<String, dynamic>).map(
                (key, value) => MapEntry(
                    StickerCategory.values
                        .firstWhere((cat) => cat.toString() == key),
                    Duration(microseconds: value as int)));
      }
    } catch (e) {
      print('Error importing performance data: $e');
    }
  }

  static void cleanupOldData({Duration maxAge = const Duration(days: 30)}) {
    var cutoff = DateTime.now().subtract(maxAge);

    _lastPerformanceCheck.removeWhere((key, value) => value.isBefore(cutoff));

    var activeStickers = _lastPerformanceCheck.keys.toSet();

    _renderTimes.removeWhere((key, value) => !activeStickers.contains(key));
    _renderCount.removeWhere((key, value) => !activeStickers.contains(key));
    _animationTimes.removeWhere((key, value) => !activeStickers.contains(key));
    _frameDrops.removeWhere((key, value) => !activeStickers.contains(key));
    _memoryUsage.removeWhere((key, value) => !activeStickers.contains(key));
    _errorCount.removeWhere((key, value) => !activeStickers.contains(key));
    _renderHistory.removeWhere((key, value) => !activeStickers.contains(key));
  }

  static void clearPerformanceData() {
    _renderTimes.clear();
    _renderCount.clear();
    _animationTimes.clear();
    _frameDrops.clear();
    _memoryUsage.clear();
    _lastPerformanceCheck.clear();
    _renderHistory.clear();
    _categoryRenderTimes.clear();
    _errorCount.clear();
  }

  static bool isPerformanceGood() {
    var recentStickers = _lastPerformanceCheck.entries
        .where((entry) => DateTime.now().difference(entry.value).inMinutes < 5)
        .map((entry) => entry.key)
        .toList();

    if (recentStickers.isEmpty) return true;

    var slowStickers = getSlowRenderingStickers();
    var highFrameDropStickers = getHighFrameDropStickers();
    var problematicStickers = getProblematicStickers();

    var recentSlowStickers =
        slowStickers.where((id) => recentStickers.contains(id)).length;
    var recentFrameDropStickers =
        highFrameDropStickers.where((id) => recentStickers.contains(id)).length;
    var recentProblematicStickers =
        problematicStickers.where((id) => recentStickers.contains(id)).length;

    var issueRate = (recentSlowStickers +
            recentFrameDropStickers +
            recentProblematicStickers) /
        recentStickers.length;

    return issueRate < 0.1;
  }

  static List<String> getPerformanceAlerts() {
    var alerts = <String>[];

    if (!isPerformanceGood()) {
      alerts.add('Performance degradation detected in recent sticker renders');
    }

    var totalMemoryMB =
        _memoryUsage.values.fold(0, (sum, memory) => sum + memory) /
            (1024 * 1024);
    if (totalMemoryMB > 200) {
      alerts.add(
          'High memory usage detected: ${totalMemoryMB.toStringAsFixed(1)}MB');
    }

    var recentErrors = _errorCount.entries
        .where((entry) => (_lastPerformanceCheck[entry.key]
                ?.isAfter(DateTime.now().subtract(Duration(minutes: 5))) ??
            false))
        .length;

    if (recentErrors > 3) {
      alerts.add('Multiple render errors detected in the last 5 minutes');
    }

    return alerts;
  }
}

class StickerCacheManager {
  static final Map<String, dynamic> _cache = {};
  static final Map<String, DateTime> _cacheTimestamps = {};
  static final Map<String, int> _accessCount = {};
  static final Map<String, DateTime> _lastAccess = {};
  static int _maxCacheSize = 100; // Maximum number of cached items
  static Duration _cacheExpiry = Duration(hours: 24);
  static int _totalCacheSize = 0; // Total cache size in bytes
  static int _maxCacheSizeMB = 50; // Maximum cache size in MB

  static void cacheSticker(String stickerId, dynamic stickerData,
      {int? sizeBytes}) {
    if (_cache.length >= _maxCacheSize) {
      _evictLeastRecentlyUsed();
    }

    if (sizeBytes != null) {
      var maxSizeBytes = _maxCacheSizeMB * 1024 * 1024;
      if (_totalCacheSize + sizeBytes > maxSizeBytes) {
        _evictLargestItems(sizeBytes);
      }
    }

    _cache[stickerId] = stickerData;
    _cacheTimestamps[stickerId] = DateTime.now();
    _accessCount[stickerId] = (_accessCount[stickerId] ?? 0) + 1;
    _lastAccess[stickerId] = DateTime.now();

    if (sizeBytes != null) {
      _totalCacheSize += sizeBytes;
    }
  }

  static dynamic getCachedSticker(String stickerId) {
    var cachedData = _cache[stickerId];
    if (cachedData == null) return null;

    var timestamp = _cacheTimestamps[stickerId];
    if (timestamp != null &&
        DateTime.now().difference(timestamp) > _cacheExpiry) {
      removeCachedSticker(stickerId);
      return null;
    }

    _accessCount[stickerId] = (_accessCount[stickerId] ?? 0) + 1;
    _lastAccess[stickerId] = DateTime.now();

    return cachedData;
  }

  static bool isCached(String stickerId) {
    return _cache.containsKey(stickerId) && !_isExpired(stickerId);
  }

  static void removeCachedSticker(String stickerId) {
    _cache.remove(stickerId);
    _cacheTimestamps.remove(stickerId);
    _accessCount.remove(stickerId);
    _lastAccess.remove(stickerId);
  }

  static void clearCache() {
    _cache.clear();
    _cacheTimestamps.clear();
    _accessCount.clear();
    _lastAccess.clear();
    _totalCacheSize = 0;
  }

  static void cleanExpiredCache() {
    var now = DateTime.now();
    var expiredKeys = <String>[];

    _cacheTimestamps.forEach((key, timestamp) {
      if (now.difference(timestamp) > _cacheExpiry) {
        expiredKeys.add(key);
      }
    });

    for (var key in expiredKeys) {
      removeCachedSticker(key);
    }
  }

  static Map<String, dynamic> getCacheStats() {
    cleanExpiredCache(); // Clean before calculating stats

    var hitRate = _accessCount.values.fold(0, (sum, count) => sum + count);
    var totalRequests =
        hitRate; // This would need to be tracked separately for accurate hit rate

    return {
      'cache_size': _cache.length,
      'max_cache_size': _maxCacheSize,
      'cache_usage_percent':
          (_cache.length / _maxCacheSize * 100).toStringAsFixed(1),
      'total_cache_size_mb':
          (_totalCacheSize / (1024 * 1024)).toStringAsFixed(2),
      'max_cache_size_mb': _maxCacheSizeMB,
      'memory_usage_percent':
          (_totalCacheSize / (_maxCacheSizeMB * 1024 * 1024) * 100)
              .toStringAsFixed(1),
      'most_accessed_stickers': _getMostAccessedStickers(5),
      'cache_expiry_hours': _cacheExpiry.inHours,
    };
  }

  static List<String> _getMostAccessedStickers(int limit) {
    var sortedAccess = _accessCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedAccess.take(limit).map((e) => e.key).toList();
  }

  static void _evictLeastRecentlyUsed() {
    if (_lastAccess.isEmpty) return;

    var oldestEntry =
        _lastAccess.entries.reduce((a, b) => a.value.isBefore(b.value) ? a : b);

    removeCachedSticker(oldestEntry.key);
  }

  static void _evictLargestItems(int neededSpace) {
    var itemsToRemove = (_cache.length * 0.1).ceil(); // Remove 10% of cache

    for (int i = 0; i < itemsToRemove && _cache.isNotEmpty; i++) {
      _evictLeastRecentlyUsed();
    }
  }

  static bool _isExpired(String stickerId) {
    var timestamp = _cacheTimestamps[stickerId];
    if (timestamp == null) return true;
    return DateTime.now().difference(timestamp) > _cacheExpiry;
  }

  static void configureCacheSettings({
    int? maxCacheSize,
    Duration? cacheExpiry,
    int? maxCacheSizeMB,
  }) {
    if (maxCacheSize != null) _maxCacheSize = maxCacheSize;
    if (cacheExpiry != null) _cacheExpiry = cacheExpiry;
    if (maxCacheSizeMB != null) _maxCacheSizeMB = maxCacheSizeMB;
  }

  static void preloadPopularStickers(List<StickerItem> popularStickers) {
    for (var sticker in popularStickers.take(_maxCacheSize ~/ 2)) {
      if (!isCached(sticker.id)) {
        cacheSticker(sticker.id, sticker);
      }
    }
  }
}

class StickerStateManager {
  static final Map<String, StickerItem> _canvasItems = {};
  static final List<String> _selectedItems = [];
  static String? _editingItem;
  static final Map<String, dynamic> _undoStack = {};
  static final Map<String, dynamic> _redoStack = {};
  static final int _maxUndoSteps = 50;
  static bool _isDirty = false;
  static DateTime? _lastSaved;

  static void addStickerToCanvas(StickerItem sticker) {
    var canvasSticker = sticker.toCanvasItem(sticker.position);
    _canvasItems[canvasSticker.id] = canvasSticker;
    _saveStateToUndo();
    _isDirty = true;

    StickerAnalytics.trackUsage(sticker.id,
        category: sticker.category, tags: sticker.tags);
  }

  static void removeStickerFromCanvas(String stickerId) {
    _canvasItems.remove(stickerId);
    _selectedItems.remove(stickerId);
    if (_editingItem == stickerId) _editingItem = null;
    _saveStateToUndo();
    _isDirty = true;
  }

  static void updateStickerOnCanvas(
      String stickerId, StickerItem updatedSticker) {
    if (_canvasItems.containsKey(stickerId)) {
      _canvasItems[stickerId] = updatedSticker;
      _saveStateToUndo();
      _isDirty = true;
    }
  }

  static List<StickerItem> getCanvasItems() {
    return LayerManager.sortByLayer(_canvasItems.values.toList());
  }

  static StickerItem? getStickerById(String stickerId) {
    return _canvasItems[stickerId];
  }

  static void selectSticker(String stickerId) {
    if (!_selectedItems.contains(stickerId)) {
      _selectedItems.add(stickerId);
    }
    _editingItem = stickerId;
  }

  static void deselectSticker(String stickerId) {
    _selectedItems.remove(stickerId);
    if (_editingItem == stickerId) _editingItem = null;
  }

  static void selectMultipleStickers(List<String> stickerIds) {
    _selectedItems.clear();
    _selectedItems.addAll(stickerIds);
  }

  static void clearSelection() {
    _selectedItems.clear();
    _editingItem = null;
  }

  static List<String> getSelectedStickers() {
    return List.from(_selectedItems);
  }

  static bool isSelected(String stickerId) {
    return _selectedItems.contains(stickerId);
  }

  static String? getEditingSticker() {
    return _editingItem;
  }

  static void moveToFront(String stickerId) {
    var sticker = _canvasItems[stickerId];
    if (sticker != null) {
      var updatedSticker =
          LayerManager.moveToTop(sticker, _canvasItems.values.toList());
      _canvasItems[stickerId] = updatedSticker;
      _saveStateToUndo();
      _isDirty = true;
    }
  }

  static void moveToBack(String stickerId) {
    var sticker = _canvasItems[stickerId];
    if (sticker != null) {
      var updatedSticker = LayerManager.moveToBottom(sticker);
      _canvasItems[stickerId] = updatedSticker;
      _saveStateToUndo();
      _isDirty = true;
    }
  }

  static void moveLayerUp(String stickerId) {
    var sticker = _canvasItems[stickerId];
    if (sticker != null) {
      var updatedSticker =
          LayerManager.moveUp(sticker, _canvasItems.values.toList());
      _canvasItems[stickerId] = updatedSticker;
      _saveStateToUndo();
      _isDirty = true;
    }
  }

  static void moveLayerDown(String stickerId) {
    var sticker = _canvasItems[stickerId];
    if (sticker != null) {
      var updatedSticker =
          LayerManager.moveDown(sticker, _canvasItems.values.toList());
      _canvasItems[stickerId] = updatedSticker;
      _saveStateToUndo();
      _isDirty = true;
    }
  }

  static void _saveStateToUndo() {
    var currentState = _serializeCanvasState();
    var timestamp = DateTime.now().millisecondsSinceEpoch.toString();

    _undoStack[timestamp] = currentState;

    if (_undoStack.length > _maxUndoSteps) {
      var oldestKey = _undoStack.keys.first;
      _undoStack.remove(oldestKey);
    }

    _redoStack.clear();
  }

  static bool canUndo() {
    return _undoStack.isNotEmpty;
  }

  static bool canRedo() {
    return _redoStack.isNotEmpty;
  }

  static void undo() {
    if (!canUndo()) return;

    var currentState = _serializeCanvasState();
    var timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    _redoStack[timestamp] = currentState;

    var lastStateKey = _undoStack.keys.last;
    var lastState = _undoStack[lastStateKey];
    _undoStack.remove(lastStateKey);

    _deserializeCanvasState(lastState);
    _isDirty = true;
  }

  static void redo() {
    if (!canRedo()) return;

    _saveStateToUndo();

    var lastStateKey = _redoStack.keys.last;
    var lastState = _redoStack[lastStateKey];
    _redoStack.remove(lastStateKey);

    _deserializeCanvasState(lastState);
    _isDirty = true;
  }

  static Map<String, dynamic> _serializeCanvasState() {
    return {
      'canvas_items': _canvasItems.map((key, value) => MapEntry(key, {
            'id': value.id,
            'name': value.name,
            'category': value.category.toString(),
            'type': value.type,
            'content': value.content,
            'position': {'x': value.position.dx, 'y': value.position.dy},
            'scale': value.scale,
            'rotation': value.rotation,
            'opacity': value.opacity,
            'layer_index': value.layerIndex,
            'is_selected': value.isSelected,
            'show_controls': value.showControls,
            'tags': value.tags,
            'is_animated': value.isAnimated,
            'animation_type': value.animationType,
            'has_gradient': value.hasGradient,
            'gradient_colors':
                value.gradientColors?.map((c) => c.value).toList(),
          })),
      'selected_items': List.from(_selectedItems),
      'editing_item': _editingItem,
    };
  }

  static void _deserializeCanvasState(Map<String, dynamic> state) {
    _canvasItems.clear();
    _selectedItems.clear();

    if (state['canvas_items'] != null) {
      var itemsData = state['canvas_items'] as Map<String, dynamic>;
      itemsData.forEach((key, value) {
        var position = value['position'];
        var gradientColors = value['gradient_colors'] != null
            ? (value['gradient_colors'] as List)
                .map((colorValue) => Color(colorValue))
                .toList()
            : null;

        var stickerItem = StickerItem(
          id: value['id'],
          name: value['name'],
          category: StickerCategory.values
              .firstWhere((cat) => cat.toString() == value['category']),
          type: value['type'],
          content: value['content'],
          position: Offset(position['x'], position['y']),
          scale: value['scale'],
          rotation: value['rotation'],
          opacity: value['opacity'],
          layerIndex: value['layer_index'],
          isSelected: value['is_selected'],
          showControls: value['show_controls'],
          tags: List<String>.from(value['tags'] ?? []),
          isAnimated: value['is_animated'] ?? false,
          animationType: value['animation_type'],
          hasGradient: value['has_gradient'] ?? false,
          gradientColors: gradientColors,
        );

        _canvasItems[key] = stickerItem;
      });
    }

    if (state['selected_items'] != null) {
      _selectedItems.addAll(List<String>.from(state['selected_items']));
    }

    _editingItem = state['editing_item'];
  }

  static void clearCanvas() {
    _saveStateToUndo();
    _canvasItems.clear();
    _selectedItems.clear();
    _editingItem = null;
    _isDirty = true;
  }

  static void duplicateSelectedStickers() {
    var selectedStickers = _selectedItems
        .map((id) => _canvasItems[id])
        .where((sticker) => sticker != null)
        .cast<StickerItem>()
        .toList();

    if (selectedStickers.isEmpty) return;

    _saveStateToUndo();
    clearSelection();

    for (var sticker in selectedStickers) {
      var duplicated = sticker.copyWith(
        id: 'canvas_${DateTime.now().millisecondsSinceEpoch}_dup',
        position: Offset(sticker.position.dx + 20, sticker.position.dy + 20),
        layerIndex:
            LayerManager.getNextLayerIndex(_canvasItems.values.toList()),
      );

      _canvasItems[duplicated.id] = duplicated;
      selectSticker(duplicated.id);
    }

    _isDirty = true;
  }

  static void deleteSelectedStickers() {
    if (_selectedItems.isEmpty) return;

    _saveStateToUndo();

    for (var stickerId in List.from(_selectedItems)) {
      removeStickerFromCanvas(stickerId);
    }

    clearSelection();
    _isDirty = true;
  }

  static void transformSelectedStickers({
    Offset? deltaPosition,
    double? deltaScale,
    double? deltaRotation,
    double? deltaOpacity,
  }) {
    if (_selectedItems.isEmpty) return;

    for (var stickerId in _selectedItems) {
      var sticker = _canvasItems[stickerId];
      if (sticker == null) continue;

      var updatedSticker = sticker.copyWith(
        position: deltaPosition != null
            ? Offset(sticker.position.dx + deltaPosition.dx,
                sticker.position.dy + deltaPosition.dy)
            : null,
        scale: deltaScale != null
            ? (sticker.scale + deltaScale).clamp(0.1, 5.0)
            : null,
        rotation:
            deltaRotation != null ? sticker.rotation + deltaRotation : null,
        opacity: deltaOpacity != null
            ? (sticker.opacity + deltaOpacity).clamp(0.0, 1.0)
            : null,
      );

      _canvasItems[stickerId] = updatedSticker;
    }

    _isDirty = true;
  }

  static Map<String, dynamic> saveCanvasToJson() {
    var exportData = StickerExportUtils.exportToJson(getCanvasItems());
    _lastSaved = DateTime.now();
    _isDirty = false;
    return exportData;
  }

  static void loadCanvasFromJson(Map<String, dynamic> jsonData) {
    _saveStateToUndo();
    clearCanvas();

    if (jsonData['stickers'] != null) {
      var stickersData = jsonData['stickers'] as List;

      for (var stickerData in stickersData) {
        var position = stickerData['position'];
        var stickerItem = StickerItem(
          id: stickerData['id'],
          name: stickerData['name'],
          category: StickerCategory.values.firstWhere(
            (cat) => cat.toString() == stickerData['category'],
            orElse: () => StickerCategory.emojis,
          ),
          type: stickerData['type'],
          content: stickerData[
              'type'], // This might need more sophisticated content reconstruction
          position: Offset(position['x'], position['y']),
          scale: stickerData['scale'],
          rotation: stickerData['rotation'],
          opacity: stickerData['opacity'],
          layerIndex: stickerData['layer_index'],
          tags: List<String>.from(stickerData['tags'] ?? []),
          isAnimated: stickerData['is_animated'] ?? false,
          animationType: stickerData['animation_type'],
          hasGradient: stickerData['has_gradient'] ?? false,
        );

        _canvasItems[stickerItem.id] = stickerItem;
      }
    }

    _lastSaved = DateTime.now();
    _isDirty = false;
  }

  static bool isDirty() => _isDirty;
  static DateTime? getLastSaved() => _lastSaved;
  static int getCanvasItemCount() => _canvasItems.length;
  static int getSelectedItemCount() => _selectedItems.length;

  static void performBatchOperation(Function() operation) {
    _saveStateToUndo();
    operation();
    _isDirty = true;
  }

  static void enableAutoSave(
      {Duration interval = const Duration(minutes: 5)}) {}

  static Map<String, dynamic> getCanvasStatistics() {
    var items = _canvasItems.values.toList();
    var categoryCounts = <StickerCategory, int>{};
    var totalAnimated = 0;
    var totalWithGradients = 0;
    var totalPremium = 0;
    var animationTypeCounts = <String, int>{};
    var tagCounts = <String, int>{};
    var sizeCounts = {'small': 0, 'medium': 0, 'large': 0};
    var rotationStats = {'rotated': 0, 'not_rotated': 0};
    var opacityStats = {
      'full_opacity': 0,
      'partial_opacity': 0,
      'transparent': 0
    };
    var positionStats = {
      'top_half': 0,
      'bottom_half': 0,
      'left_half': 0,
      'right_half': 0
    };

    var canvasWidth = 400.0;
    var canvasHeight = 600.0;

    for (var item in items) {
      categoryCounts[item.category] = (categoryCounts[item.category] ?? 0) + 1;

      if (item.isAnimated) {
        totalAnimated++;
        if (item.animationType != null) {
          animationTypeCounts[item.animationType!] =
              (animationTypeCounts[item.animationType!] ?? 0) + 1;
        }
      }
      if (item.hasGradient) totalWithGradients++;
      if (item.isPremium) totalPremium++;

      for (var tag in item.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }

      if (item.scale < 0.5) {
        sizeCounts['small'] = sizeCounts['small']! + 1;
      } else if (item.scale < 1.5) {
        sizeCounts['medium'] = sizeCounts['medium']! + 1;
      } else {
        sizeCounts['large'] = sizeCounts['large']! + 1;
      }

      if (item.rotation != 0.0) {
        rotationStats['rotated'] = rotationStats['rotated']! + 1;
      } else {
        rotationStats['not_rotated'] = rotationStats['not_rotated']! + 1;
      }

      if (item.opacity >= 1.0) {
        opacityStats['full_opacity'] = opacityStats['full_opacity']! + 1;
      } else if (item.opacity > 0.1) {
        opacityStats['partial_opacity'] = opacityStats['partial_opacity']! + 1;
      } else {
        opacityStats['transparent'] = opacityStats['transparent']! + 1;
      }

      if (item.position.dy < canvasHeight / 2) {
        positionStats['top_half'] = positionStats['top_half']! + 1;
      } else {
        positionStats['bottom_half'] = positionStats['bottom_half']! + 1;
      }

      if (item.position.dx < canvasWidth / 2) {
        positionStats['left_half'] = positionStats['left_half']! + 1;
      } else {
        positionStats['right_half'] = positionStats['right_half']! + 1;
      }
    }

    var totalItems = items.length;
    var averageScale = totalItems > 0
        ? items.map((item) => item.scale).reduce((a, b) => a + b) / totalItems
        : 0.0;
    var averageOpacity = totalItems > 0
        ? items.map((item) => item.opacity).reduce((a, b) => a + b) / totalItems
        : 0.0;
    var averageRotation = totalItems > 0
        ? items.map((item) => item.rotation).reduce((a, b) => a + b) /
            totalItems
        : 0.0;

    var topCategories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    var topTags = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    var complexityScore = _calculateCanvasComplexity(items);

    var performancePrediction = _predictCanvasPerformance(items);

    return {
      'basic_stats': {
        'total_items': totalItems,
        'selected_items': _selectedItems.length,
        'animated_items': totalAnimated,
        'gradient_items': totalWithGradients,
        'premium_items': totalPremium,
        'layers_used': items.map((item) => item.layerIndex).toSet().length,
      },
      'category_breakdown': {
        'counts':
            categoryCounts.map((key, value) => MapEntry(key.toString(), value)),
        'top_categories': topCategories
            .take(5)
            .map((entry) => {
                  'category': entry.key.toString(),
                  'count': entry.value,
                  'percentage': totalItems > 0
                      ? (entry.value / totalItems * 100).toStringAsFixed(1)
                      : '0'
                })
            .toList(),
        'category_diversity': categoryCounts.length,
      },
      'animation_stats': {
        'animated_percentage': totalItems > 0
            ? (totalAnimated / totalItems * 100).toStringAsFixed(1)
            : '0',
        'animation_types': animationTypeCounts,
        'most_used_animation': animationTypeCounts.isNotEmpty
            ? animationTypeCounts.entries
                .reduce((a, b) => a.value > b.value ? a : b)
                .key
            : null,
      },
      'visual_properties': {
        'size_distribution': sizeCounts,
        'rotation_stats': rotationStats,
        'opacity_distribution': opacityStats,
        'position_distribution': positionStats,
        'averages': {
          'scale': averageScale.toStringAsFixed(2),
          'opacity': averageOpacity.toStringAsFixed(2),
          'rotation': averageRotation.toStringAsFixed(2),
        },
      },
      'content_analysis': {
        'tag_diversity': tagCounts.length,
        'top_tags': topTags
            .take(10)
            .map((entry) => {
                  'tag': entry.key,
                  'count': entry.value,
                  'percentage': totalItems > 0
                      ? (entry.value / totalItems * 100).toStringAsFixed(1)
                      : '0'
                })
            .toList(),
        'unique_content_types': items.map((item) => item.type).toSet().length,
      },
      'canvas_state': {
        'can_undo': canUndo(),
        'can_redo': canRedo(),
        'undo_steps_available': _undoStack.length,
        'redo_steps_available': _redoStack.length,
        'is_dirty': _isDirty,
        'last_saved': _lastSaved?.toIso8601String(),
        'editing_item': _editingItem,
      },
      'complexity_analysis': {
        'complexity_score': complexityScore,
        'complexity_level': _getComplexityLevel(complexityScore),
        'performance_prediction': performancePrediction,
        'optimization_suggestions': _getOptimizationSuggestions(items),
      },
      'usage_patterns': {
        'most_used_features': _getMostUsedFeatures(items),
        'canvas_density':
            _calculateCanvasDensity(items, canvasWidth, canvasHeight),
        'layer_distribution': _getLayerDistribution(items),
        'transformation_usage': _getTransformationUsage(items),
      },
      'export_info': {
        'estimated_export_size_kb': _estimateExportSize(items),
        'export_complexity': _getExportComplexity(items),
        'recommended_format': _getRecommendedExportFormat(items),
      },
      'recommendations': _getCanvasRecommendations(items),
      'generated_at': DateTime.now().toIso8601String(),
    };
  }

  static double _calculateCanvasComplexity(List<StickerItem> items) {
    if (items.isEmpty) return 0.0;

    var score = 0.0;

    score += items.length * 2;

    var animatedItems = items.where((item) => item.isAnimated).length;
    score += animatedItems * 5;

    var gradientItems = items.where((item) => item.hasGradient).length;
    score += gradientItems * 3;

    var uniqueLayers = items.map((item) => item.layerIndex).toSet().length;
    score += uniqueLayers * 1.5;

    var transformedItems = items
        .where((item) =>
            item.scale != 1.0 || item.rotation != 0.0 || item.opacity != 1.0)
        .length;
    score += transformedItems * 2;

    var uniqueCategories = items.map((item) => item.category).toSet().length;
    score += uniqueCategories * 1;

    return (score / items.length).clamp(0.0, 100.0);
  }

  static String _getComplexityLevel(double score) {
    if (score < 20) return 'Simple';
    if (score < 40) return 'Moderate';
    if (score < 60) return 'Complex';
    if (score < 80) return 'Very Complex';
    return 'Extremely Complex';
  }

  static Map<String, dynamic> _predictCanvasPerformance(
      List<StickerItem> items) {
    var animatedCount = items.where((item) => item.isAnimated).length;
    var gradientCount = items.where((item) => item.hasGradient).length;
    var totalItems = items.length;

    var renderScore =
        (totalItems * 1.0) + (animatedCount * 3.0) + (gradientCount * 2.0);
    var memoryScore = (totalItems * 0.5) + (gradientCount * 1.5);

    return {
      'render_performance': renderScore < 50
          ? 'Excellent'
          : renderScore < 100
              ? 'Good'
              : renderScore < 200
                  ? 'Fair'
                  : 'Poor',
      'memory_usage': memoryScore < 25
          ? 'Low'
          : memoryScore < 50
              ? 'Medium'
              : memoryScore < 100
                  ? 'High'
                  : 'Very High',
      'estimated_fps': renderScore < 50
          ? '60+'
          : renderScore < 100
              ? '45-60'
              : renderScore < 200
                  ? '30-45'
                  : '15-30',
      'render_score': renderScore.toStringAsFixed(1),
      'memory_score': memoryScore.toStringAsFixed(1),
    };
  }

  static List<String> _getOptimizationSuggestions(List<StickerItem> items) {
    var suggestions = <String>[];

    var animatedCount = items.where((item) => item.isAnimated).length;
    var gradientCount = items.where((item) => item.hasGradient).length;
    var totalItems = items.length;

    if (totalItems > 50) {
      suggestions.add(
          'Consider reducing the number of stickers for better performance');
    }

    if (animatedCount > 10) {
      suggestions
          .add('High number of animated stickers may impact performance');
    }

    if (gradientCount > 15) {
      suggestions.add(
          'Consider reducing gradient effects for better rendering performance');
    }

    var overlappingItems = _findOverlappingItems(items);
    if (overlappingItems > 5) {
      suggestions.add(
          '$overlappingItems stickers are overlapping, consider repositioning');
    }

    var highTransformCount =
        items.where((item) => item.scale > 2.0 || item.scale < 0.3).length;
    if (highTransformCount > 0) {
      suggestions.add(
          '$highTransformCount stickers have extreme scaling, which may affect quality');
    }

    var lowOpacityCount = items.where((item) => item.opacity < 0.3).length;
    if (lowOpacityCount > 0) {
      suggestions.add(
          '$lowOpacityCount stickers have very low opacity and may be hard to see');
    }

    if (suggestions.isEmpty) {
      suggestions.add('Canvas is well optimized, no suggestions at this time');
    }

    return suggestions;
  }

  static Map<String, int> _getMostUsedFeatures(List<StickerItem> items) {
    var features = <String, int>{};

    for (var item in items) {
      if (item.isAnimated) {
        features['Animation'] = (features['Animation'] ?? 0) + 1;
      }
      if (item.hasGradient) {
        features['Gradient'] = (features['Gradient'] ?? 0) + 1;
      }
      if (item.scale != 1.0) {
        features['Scaling'] = (features['Scaling'] ?? 0) + 1;
      }
      if (item.rotation != 0.0) {
        features['Rotation'] = (features['Rotation'] ?? 0) + 1;
      }
      if (item.opacity != 1.0) {
        features['Opacity'] = (features['Opacity'] ?? 0) + 1;
      }
      if (item.isPremium) {
        features['Premium'] = (features['Premium'] ?? 0) + 1;
      }
    }

    return features;
  }

  static double _calculateCanvasDensity(
      List<StickerItem> items, double width, double height) {
    if (items.isEmpty) return 0.0;

    var canvasArea = width * height;
    var estimatedStickerArea =
        items.length * 50 * 50; // Assume average 50x50 sticker size

    return (estimatedStickerArea / canvasArea * 100).clamp(0.0, 100.0);
  }

  static Map<String, dynamic> _getLayerDistribution(List<StickerItem> items) {
    var layerCounts = <int, int>{};
    var maxLayer = 0;
    var minLayer = 0;

    for (var item in items) {
      layerCounts[item.layerIndex] = (layerCounts[item.layerIndex] ?? 0) + 1;
      if (item.layerIndex > maxLayer) maxLayer = item.layerIndex;
      if (item.layerIndex < minLayer) minLayer = item.layerIndex;
    }

    return {
      'layer_counts': layerCounts,
      'total_layers': layerCounts.length,
      'max_layer': maxLayer,
      'min_layer': minLayer,
      'average_items_per_layer':
          items.isNotEmpty ? items.length / layerCounts.length : 0,
    };
  }

  static Map<String, dynamic> _getTransformationUsage(List<StickerItem> items) {
    var scaled = items.where((item) => item.scale != 1.0).length;
    var rotated = items.where((item) => item.rotation != 0.0).length;
    var transparent = items.where((item) => item.opacity != 1.0).length;

    return {
      'scaled_items': scaled,
      'rotated_items': rotated,
      'transparent_items': transparent,
      'transformation_percentage': items.isNotEmpty
          ? ((scaled + rotated + transparent) / (items.length * 3) * 100)
              .toStringAsFixed(1)
          : '0',
    };
  }

  static double _estimateExportSize(List<StickerItem> items) {
    var baseSize = 2.0; // Base JSON structure size in KB
    var itemSize = 0.5; // Average size per item in KB
    var gradientBonus = 0.2; // Additional size for gradient items
    var animationBonus = 0.3; // Additional size for animated items

    var totalSize = baseSize + (items.length * itemSize);

    for (var item in items) {
      if (item.hasGradient) totalSize += gradientBonus;
      if (item.isAnimated) totalSize += animationBonus;
    }

    return totalSize;
  }

  static String _getExportComplexity(List<StickerItem> items) {
    var complexity = _calculateCanvasComplexity(items);

    if (complexity < 30) return 'Simple';
    if (complexity < 60) return 'Moderate';
    return 'Complex';
  }

  static String _getRecommendedExportFormat(List<StickerItem> items) {
    var hasAnimations = items.any((item) => item.isAnimated);
    var hasGradients = items.any((item) => item.hasGradient);
    var itemCount = items.length;

    if (hasAnimations && itemCount > 20)
      return 'Optimized JSON with Animation Data';
    if (hasGradients && itemCount > 15) return 'High-Quality Vector Format';
    if (itemCount > 50) return 'Compressed JSON';
    return 'Standard JSON';
  }

  static int _findOverlappingItems(List<StickerItem> items) {
    var overlapping = 0;
    var threshold = 30.0; // Overlap threshold in pixels

    for (int i = 0; i < items.length; i++) {
      for (int j = i + 1; j < items.length; j++) {
        var distance = (items[i].position - items[j].position).distance;
        if (distance < threshold) {
          overlapping++;
        }
      }
    }

    return overlapping;
  }

  static List<String> _getCanvasRecommendations(List<StickerItem> items) {
    var recommendations = <String>[];
    var totalItems = items.length;

    if (totalItems == 0) {
      recommendations.add('Canvas is empty. Add some stickers to get started!');
      return recommendations;
    }

    var categories = items.map((item) => item.category).toSet();
    if (categories.length == 1) {
      recommendations.add(
          'Try adding stickers from different categories for more variety');
    }

    var density = _calculateCanvasDensity(items, 400, 600);
    if (density < 10) {
      recommendations.add(
          'Canvas looks sparse. Consider adding more content or adjusting layout');
    } else if (density > 70) {
      recommendations.add(
          'Canvas is very dense. Consider removing some items or increasing spacing');
    }

    var animatedPercentage =
        items.where((item) => item.isAnimated).length / totalItems;
    if (animatedPercentage < 0.1 && totalItems > 5) {
      recommendations
          .add('Add some animated stickers to make your canvas more engaging');
    } else if (animatedPercentage > 0.5) {
      recommendations
          .add('Consider reducing animations for better performance');
    }

    var uniqueLayers = items.map((item) => item.layerIndex).toSet().length;
    if (uniqueLayers == 1 && totalItems > 3) {
      recommendations.add('Use layers to create depth and visual hierarchy');
    }

    var complexity = _calculateCanvasComplexity(items);
    if (complexity > 70) {
      recommendations.add(
          'Canvas is very complex. Consider optimizing for better performance');
    }

    if (recommendations.isEmpty) {
      recommendations
          .add('Your canvas looks great! Keep creating amazing content!');
    }

    return recommendations;
  }

  static void reset() {
    _canvasItems.clear();
    _selectedItems.clear();
    _editingItem = null;
    _undoStack.clear();
    _redoStack.clear();
    _isDirty = false;
    _lastSaved = null;
  }
}

class StickerValidationUtils {
  static const double minScale = 0.1;
  static const double maxScale = 5.0;
  static const double minOpacity = 0.0;
  static const double maxOpacity = 1.0;
  static const int maxCanvasItems = 100;
  static const int maxUndoSteps = 50;

  static Map<String, dynamic> validateSticker(StickerItem sticker) {
    var errors = <String>[];
    var warnings = <String>[];

    if (sticker.id.isEmpty) {
      errors.add('Sticker ID cannot be empty');
    }

    if (sticker.name.isEmpty) {
      errors.add('Sticker name cannot be empty');
    }

    if (sticker.scale < minScale || sticker.scale > maxScale) {
      errors.add('Scale must be between $minScale and $maxScale');
    }

    if (sticker.scale < 0.3 || sticker.scale > 3.0) {
      warnings.add('Extreme scaling may affect visual quality');
    }

    if (sticker.opacity < minOpacity || sticker.opacity > maxOpacity) {
      errors.add('Opacity must be between $minOpacity and $maxOpacity');
    }

    if (sticker.opacity < 0.3) {
      warnings.add('Low opacity may make sticker hard to see');
    }

    if (sticker.position.dx < -100 || sticker.position.dx > 500) {
      warnings.add('Sticker may be outside visible canvas area (horizontal)');
    }

    if (sticker.position.dy < -100 || sticker.position.dy > 700) {
      warnings.add('Sticker may be outside visible canvas area (vertical)');
    }

    if (sticker.isAnimated && sticker.animationType == null) {
      warnings.add('Animated sticker should have an animation type specified');
    }

    if (sticker.hasGradient &&
        (sticker.gradientColors == null ||
            sticker.gradientColors!.length < 2)) {
      warnings.add('Gradient sticker should have at least 2 colors');
    }

    if (sticker.tags.isEmpty) {
      warnings.add('Adding tags will improve searchability');
    }

    return {
      'is_valid': errors.isEmpty,
      'errors': errors,
      'warnings': warnings,
      'validation_score':
          _calculateValidationScore(errors.length, warnings.length),
    };
  }

  static Map<String, dynamic> validateCanvas(List<StickerItem> items) {
    var errors = <String>[];
    var warnings = <String>[];

    if (items.length > maxCanvasItems) {
      warnings.add(
          'Canvas has ${items.length} items. Performance may be affected with over $maxCanvasItems items');
    }

    var ids = items.map((item) => item.id).toList();
    var uniqueIds = ids.toSet();
    if (ids.length != uniqueIds.length) {
      errors.add('Duplicate sticker IDs found on canvas');
    }

    var layers = items.map((item) => item.layerIndex).toList();
    if (layers.isNotEmpty) {
      var minLayer = layers.reduce((a, b) => a < b ? a : b);
      var maxLayer = layers.reduce((a, b) => a > b ? a : b);

      if (maxLayer - minLayer > 100) {
        warnings.add(
            'Large layer index range may indicate layer management issues');
      }
    }

    var overlappingCount = _findOverlappingItems(items);
    if (overlappingCount > items.length * 0.3) {
      warnings.add('High number of overlapping stickers detected');
    }

    var animatedCount = items.where((item) => item.isAnimated).length;
    var gradientCount = items.where((item) => item.hasGradient).length;

    if (animatedCount > 15) {
      warnings.add('High number of animated stickers may impact performance');
    }

    if (gradientCount > 20) {
      warnings.add(
          'High number of gradient stickers may impact rendering performance');
    }

    var categories = items.map((item) => item.category).toSet();
    if (categories.length == 1 && items.length > 5) {
      warnings.add(
          'Consider adding variety with stickers from different categories');
    }

    return {
      'is_valid': errors.isEmpty,
      'errors': errors,
      'warnings': warnings,
      'validation_score':
          _calculateValidationScore(errors.length, warnings.length),
      'performance_impact': _assessPerformanceImpact(items),
    };
  }

  static int _calculateValidationScore(int errorCount, int warningCount) {
    var score = 100;
    score -= errorCount * 25; // Errors heavily penalized
    score -= warningCount * 5; // Warnings lightly penalized
    return score.clamp(0, 100);
  }

  static String _assessPerformanceImpact(List<StickerItem> items) {
    var complexity = StickerStateManager._calculateCanvasComplexity(items);

    if (complexity < 30) return 'Low';
    if (complexity < 60) return 'Medium';
    if (complexity < 80) return 'High';
    return 'Very High';
  }

  static int _findOverlappingItems(List<StickerItem> items) {
    return StickerStateManager._findOverlappingItems(items);
  }

  static Map<String, dynamic> validateExportData(
      Map<String, dynamic> exportData) {
    var errors = <String>[];
    var warnings = <String>[];

    if (!exportData.containsKey('version')) {
      errors.add('Export data missing version information');
    }

    if (!exportData.containsKey('stickers')) {
      errors.add('Export data missing stickers array');
    } else {
      var stickers = exportData['stickers'];
      if (stickers is! List) {
        errors.add('Stickers data should be an array');
      } else if (stickers.isEmpty) {
        warnings.add('Export contains no stickers');
      }
    }

    var estimatedSize = _estimateJsonSize(exportData);
    if (estimatedSize > 5000) {

      warnings.add(
          'Export file is very large (${(estimatedSize / 1000).toStringAsFixed(1)}MB)');
    }

    return {
      'is_valid': errors.isEmpty,
      'errors': errors,
      'warnings': warnings,
      'estimated_size_kb': estimatedSize,
    };
  }

  static double _estimateJsonSize(Map<String, dynamic> data) {
    var jsonString = data.toString();
    return jsonString.length / 1024.0; // Convert to KB
  }
}
