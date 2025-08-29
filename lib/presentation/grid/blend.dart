// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
//
// import 'dart:ui' as ui;
// import 'dart:math' as math;
//
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:share_plus/share_plus.dart';
// import 'dart:io';
//
// class PhotoItem {
//   String id;
//   Uint8List imageData;
//   ui.Image? decodedImage;
//   Offset position;
//   Size size;
//   double scale;
//   double rotation;
//   double opacity;
//   BlendMode blendMode;
//   bool isSelected;
//   Rect cropRect;
//   Offset imageOffset;
//   double cornerRadius;
//   int frameIndex;
//   bool isEditing;
//   double brightness;
//   double contrast;
//   double saturation;
//   bool isFlippedHorizontally;
//   bool isFlippedVertically;
//   Color tintColor;
//   double featherRadius;
//   bool hasGradientMask;
//   List<Color> gradientColors;
//
//   PhotoItem({
//     required this.id,
//     required this.imageData,
//     this.decodedImage,
//     this.position = Offset.zero,
//     this.size = const Size(200, 200),
//     this.scale = 1.0,
//     this.rotation = 0.0,
//     this.opacity = 1.0,
//     this.blendMode = BlendMode.srcOver,
//     this.isSelected = false,
//     this.cropRect = Rect.zero,
//     this.imageOffset = Offset.zero,
//     this.cornerRadius = 0.0,
//     this.frameIndex = 0,
//     this.isEditing = false,
//     this.brightness = 0.0,
//     this.contrast = 1.0,
//     this.saturation = 1.0,
//     this.isFlippedHorizontally = false,
//     this.isFlippedVertically = false,
//     this.tintColor = Colors.transparent,
//     this.featherRadius = 0.0,
//     this.hasGradientMask = false,
//     this.gradientColors = const [Colors.white, Colors.transparent],
//   });
//
//   PhotoItem copyWith({
//     String? id,
//     Uint8List? imageData,
//     ui.Image? decodedImage,
//     Offset? position,
//     Size? size,
//     double? scale,
//     double? rotation,
//     double? opacity,
//     BlendMode? blendMode,
//     bool? isSelected,
//     Rect? cropRect,
//     Offset? imageOffset,
//     double? cornerRadius,
//     int? frameIndex,
//     bool? isEditing,
//     double? brightness,
//     double? contrast,
//     double? saturation,
//     bool? isFlippedHorizontally,
//     bool? isFlippedVertically,
//     Color? tintColor,
//     double? featherRadius,
//     bool? hasGradientMask,
//     List<Color>? gradientColors,
//   }) {
//     return PhotoItem(
//       id: id ?? this.id,
//       imageData: imageData ?? this.imageData,
//       decodedImage: decodedImage ?? this.decodedImage,
//       position: position ?? this.position,
//       size: size ?? this.size,
//       scale: scale ?? this.scale,
//       rotation: rotation ?? this.rotation,
//       opacity: opacity ?? this.opacity,
//       blendMode: blendMode ?? this.blendMode,
//       isSelected: isSelected ?? this.isSelected,
//       cropRect: cropRect ?? this.cropRect,
//       imageOffset: imageOffset ?? this.imageOffset,
//       cornerRadius: cornerRadius ?? this.cornerRadius,
//       frameIndex: frameIndex ?? this.frameIndex,
//       isEditing: isEditing ?? this.isEditing,
//       brightness: brightness ?? this.brightness,
//       contrast: contrast ?? this.contrast,
//       saturation: saturation ?? this.saturation,
//       isFlippedHorizontally:
//           isFlippedHorizontally ?? this.isFlippedHorizontally,
//       isFlippedVertically: isFlippedVertically ?? this.isFlippedVertically,
//       tintColor: tintColor ?? this.tintColor,
//       featherRadius: featherRadius ?? this.featherRadius,
//       hasGradientMask: hasGradientMask ?? this.hasGradientMask,
//       gradientColors: gradientColors ?? this.gradientColors,
//     );
//   }
// }
//
// enum nyotaBlendMode {
//   seamlessFlow, // Seamless gradient blending like nyota
//   dreamyMerge, // Dreamy overlapping with soft edges
//   lightBurst, // Light burst effect with radial blending
//   organicFlow, // Natural organic flowing
//   prismEffect, // Prismatic color blending
//   sunlightGlow, // Sunlight glow effect like in your image
//   fadeTransition, // Fade transition between images
//   colorHarmony, // Color harmony blending
//   artisticBlend, // Artistic paint-like blending
//   magazineStyle, // Modern magazine layout
//
//   seamlessGradient, // Seamless Gradient Blend Collage
//   dreamySoftLight, // Dreamy Soft-Light Collage
//   gradientFused, // Gradient Fused Collage
//   etherealBlend, // Ethereal Gradient Blend
//   silkySmooth, // Silky Smooth Transitions
//   luminousFlow, // Luminous Flow Blend
//   mysticalMerge, // Mystical Merge Effect
//   cloudDream, // Cloud Dream Blend
//   auraBurst, // Aura Burst Gradient
//   infiniteBlend, // Infinite Seamless Blend
// }
//
// class BlendLayout {
//   final String name;
//   final String description;
//   final nyotaBlendMode mode;
//   final List<BlendFrame> frames;
//   final bool hasSeamlessBlending;
//   final bool hasLightEffect;
//   final Color primaryColor;
//   final Color secondaryColor;
//   final String category;
//   final double blendIntensity;
//   final List<Gradient> blendGradients;
//
//   BlendLayout({
//     required this.name,
//     required this.description,
//     required this.mode,
//     required this.frames,
//     this.hasSeamlessBlending = true,
//     this.hasLightEffect = false,
//     this.primaryColor = Colors.orange,
//     this.secondaryColor = Colors.blue,
//     this.category = 'Blend',
//     this.blendIntensity = 0.8,
//     this.blendGradients = const [],
//   });
// }
//
// class BlendFrame {
//   final Rect rect;
//   final double opacity;
//   final BlendMode blendMode;
//   final Gradient? seamlessGradient;
//   final double cornerRadius;
//   final double rotation;
//   final double featherRadius;
//   final bool hasLightEffect;
//   final Color tintColor;
//   final List<Color> transitionColors;
//   final double blendRadius;
//
//   final List<Offset> seamlessPoints; // Points for custom masking
//   final BlendShape blendShape; // Shape of the blend area
//   final double maskSoftness; // Softness of the mask edges
//   final bool hasGradientOverlay; // Whether to apply gradient overlay
//   final List<double> maskStops; // Custom gradient stops
//   final AlignmentGeometry maskAlignment; // Direction of gradient mask
//   final double edgeBlendRadius; // Radius for edge blending
//   final bool useAdvancedMasking; // Enable advanced masking algorithm
//
//   BlendFrame({
//     required this.rect,
//     this.opacity = 1.0,
//     this.blendMode = BlendMode.srcOver,
//     this.seamlessGradient,
//     this.cornerRadius = 0.0,
//     this.rotation = 0.0,
//     this.featherRadius = 20.0,
//     this.hasLightEffect = false,
//     this.tintColor = Colors.transparent,
//     this.transitionColors = const [Colors.white, Colors.transparent],
//     this.blendRadius = 50.0,
//     this.seamlessPoints = const [],
//     this.blendShape = BlendShape.circular,
//     this.maskSoftness = 0.8,
//     this.hasGradientOverlay = true,
//     this.maskStops = const [0.0, 0.3, 0.7, 1.0],
//     this.maskAlignment = Alignment.center,
//     this.edgeBlendRadius = 35.0,
//     this.useAdvancedMasking = true,
//   });
// }
//
// enum BlendShape {
//   circular,
//   elliptical,
//   rectangular,
//   organic,
//   radial,
//   linear,
//   custom,
// }
//
// class AspectRatioPresetBlend {
//   final String name;
//   final String platform;
//   final double ratio;
//   final IconData icon;
//   final Color color;
//
//   AspectRatioPresetBlend({
//     required this.name,
//     required this.platform,
//     required this.ratio,
//     required this.icon,
//     required this.color,
//   });
// }
//
// class nyotaCollageEditor extends StatefulWidget {
//   const nyotaCollageEditor({super.key});
//
//   @override
//   _nyotaCollageEditorState createState() => _nyotaCollageEditorState();
// }
//
// class _nyotaCollageEditorState extends State<nyotaCollageEditor>
//     with TickerProviderStateMixin {
//   List<PhotoItem> photos = [];
//   PhotoItem? selectedPhoto;
//   Size canvasSize = Size(800, 600);
//   nyotaBlendMode currentBlendMode = nyotaBlendMode.seamlessFlow;
//   BlendLayout? currentLayout;
//   double blendStrength = 0.85;
//   Color backgroundColor = Color(0xFF1a1a1a);
//   bool showPreview = true;
//   String currentTab = 'Layout';
//   double aspectRatio = 1.0;
//
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late AnimationController _swapAnimationController;
//   late Animation<double> _swapAnimation;
//   late AnimationController _blendAnimationController;
//   late Animation<double> _blendAnimation;
//
//   List<BlendLayout> blendLayouts = [];
//   PhotoItem? draggedPhoto;
//   Offset? dragStartPosition;
//   PhotoItem? swapTargetPhoto;
//   bool isAutoSwapping = false;
//   int currentLayoutIndex = 0;
//
//   int tapCount = 0;
//   DateTime? lastTapTime;
//   String? _selectedCategory;
//
//   bool showImageEditToolbar = false;
//
//   List<AspectRatioPresetBlend> aspectRatioPresets = [
//     AspectRatioPresetBlend(
//       name: '1:1',
//       platform: 'Instagram Square',
//       ratio: 1.0,
//       icon: Icons.crop_square,
//       color: Colors.pink,
//     ),
//     AspectRatioPresetBlend(
//       name: '4:5',
//       platform: 'Instagram Portrait',
//       ratio: 0.8,
//       icon: Icons.crop_portrait,
//       color: Colors.purple,
//     ),
//     AspectRatioPresetBlend(
//       name: '16:9',
//       platform: 'YouTube/Facebook',
//       ratio: 1.78,
//       icon: Icons.crop_16_9,
//       color: Colors.red,
//     ),
//     AspectRatioPresetBlend(
//       name: '9:16',
//       platform: 'Stories/TikTok',
//       ratio: 0.56,
//       icon: Icons.crop_rotate,
//       color: Colors.blue,
//     ),
//     AspectRatioPresetBlend(
//       name: '3:4',
//       platform: 'Pinterest',
//       ratio: 0.75,
//       icon: Icons.crop_3_2,
//       color: Colors.orange,
//     ),
//     AspectRatioPresetBlend(
//       name: '2:3',
//       platform: 'Twitter Card',
//       ratio: 0.67,
//       icon: Icons.crop_7_5,
//       color: Colors.lightBlue,
//     ),
//     AspectRatioPresetBlend(
//       name: '5:4',
//       platform: 'Facebook Post',
//       ratio: 1.25,
//       icon: Icons.crop_5_4,
//       color: Colors.indigo,
//     ),
//     AspectRatioPresetBlend(
//       name: '21:9',
//       platform: 'Cover Photo',
//       ratio: 2.33,
//       icon: Icons.panorama_wide_angle,
//       color: Colors.green,
//     ),
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _initializenyotaBlendLayouts();
//     _animationController = AnimationController(
//       duration: Duration(milliseconds: 400),
//       vsync: this,
//     );
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//     _swapAnimationController = AnimationController(
//       duration: Duration(milliseconds: 600),
//       vsync: this,
//     );
//     _swapAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _swapAnimationController,
//         curve: Curves.elasticOut,
//       ),
//     );
//     _blendAnimationController = AnimationController(
//       duration: Duration(milliseconds: 2000),
//       vsync: this,
//     );
//     _blendAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _blendAnimationController,
//         curve: Curves.easeInOut,
//       ),
//     );
//
//     _animationController.forward();
//     _blendAnimationController.repeat();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _swapAnimationController.dispose();
//     _blendAnimationController.dispose();
//     super.dispose();
//   }
//
//   void _initializenyotaBlendLayouts() {
//     blendLayouts = [];
//
//     for (int imageCount = 2; imageCount <= 12; imageCount++) {
//       for (int layoutIndex = 0; layoutIndex < 66; layoutIndex++) {
//         BlendLayout layout = _createnyotaStyleLayout(imageCount, layoutIndex);
//         blendLayouts.add(layout);
//       }
//     }
//   }
//
//   BlendLayout _createnyotaStyleLayout(int imageCount, int layoutIndex) {
//     String layoutName;
//     nyotaBlendMode mode;
//     Color primaryColor;
//     Color secondaryColor;
//     List<BlendFrame> frames;
//
//     switch (layoutIndex) {
//       case 0: // Seamless Circular Flow
//         layoutName = 'Seamless Flow ($imageCount)';
//         mode = nyotaBlendMode.seamlessFlow;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generateSeamlessCircularFrames(imageCount);
//         break;
//       case 1: // Dreamy Merge
//         layoutName = 'Dreamy Merge ($imageCount)';
//         mode = nyotaBlendMode.dreamyMerge;
//         primaryColor = Colors.purple;
//         secondaryColor = Colors.blue;
//         frames = _generateDreamyMergeFrames(imageCount);
//         break;
//       case 2: // Light Burst
//         layoutName = 'Light Burst ($imageCount)';
//         mode = nyotaBlendMode.lightBurst;
//         primaryColor = Colors.amber;
//         secondaryColor = Colors.orange;
//         frames = _generateLightBurstFrames(imageCount);
//         break;
//       case 3: // Organic Flow
//         layoutName = 'Organic Flow ($imageCount)';
//         mode = nyotaBlendMode.organicFlow;
//         primaryColor = Colors.green;
//         secondaryColor = Colors.teal;
//         frames = _generateOrganicFlowFrames(imageCount);
//         break;
//       case 4: // Prism Effect
//         layoutName = 'Prism Effect ($imageCount)';
//         mode = nyotaBlendMode.prismEffect;
//         primaryColor = Colors.cyan;
//         secondaryColor = Colors.indigo;
//         frames = _generatePrismEffectFrames(imageCount);
//         break;
//       case 5: // Sunlight Glow
//         layoutName = 'Sunlight Glow ($imageCount)';
//         mode = nyotaBlendMode.sunlightGlow;
//         primaryColor = Colors.yellow;
//         secondaryColor = Colors.orange;
//         frames = _generateSunlightGlowFrames(imageCount);
//         break;
//       case 6: // Fade Transition
//         layoutName = 'Fade Transition ($imageCount)';
//         mode = nyotaBlendMode.fadeTransition;
//         primaryColor = Colors.grey;
//         secondaryColor = Colors.blueGrey;
//         frames = _generateFadeTransitionFrames(imageCount);
//         break;
//       case 7: // Color Harmony
//         layoutName = 'Color Harmony ($imageCount)';
//         mode = nyotaBlendMode.colorHarmony;
//         primaryColor = Colors.pink;
//         secondaryColor = Colors.purple;
//         frames = _generateColorHarmonyFrames(imageCount);
//         break;
//       case 8: // Artistic Blend
//         layoutName = 'Artistic Blend ($imageCount)';
//         mode = nyotaBlendMode.artisticBlend;
//         primaryColor = Colors.deepOrange;
//         secondaryColor = Colors.red;
//         frames = _generateArtisticBlendFrames(imageCount);
//         break;
//       case 9: // Magazine Style
//         layoutName = 'Magazine Style ($imageCount)';
//         mode = nyotaBlendMode.magazineStyle;
//         primaryColor = Colors.blue;
//         secondaryColor = Colors.lightBlue;
//         frames = _generateMagazineStyleFrames(imageCount);
//         break;
//       case 10: // Seamless Gradient
//         layoutName = 'Seamless Gradient ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.deepPurple;
//         secondaryColor = Colors.indigo;
//         frames = _generateSeamlessGradientFrames(imageCount);
//         break;
//       case 11: // Dreamy Soft-Light
//         layoutName = 'Dreamy Soft-Light ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.pinkAccent;
//         secondaryColor = Colors.purpleAccent;
//         frames = _generateDreamySoftLightFrames(imageCount);
//         break;
//       case 12: // Gradient Fused
//         layoutName = 'Gradient Fused ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.tealAccent;
//         secondaryColor = Colors.cyanAccent;
//         frames = _generateGradientFusedFrames(imageCount);
//         break;
//       case 13: // Ethereal Blend
//         layoutName = 'Ethereal Blend ($imageCount)';
//         mode = nyotaBlendMode.etherealBlend;
//         primaryColor = Colors.lightBlueAccent;
//         secondaryColor = Colors.indigoAccent;
//         frames = _generateEtherealBlendFrames(imageCount);
//         break;
//       case 14: // Silky Smooth
//         layoutName = 'Silky Smooth ($imageCount)';
//         mode = nyotaBlendMode.silkySmooth;
//         primaryColor = Colors.amber;
//         secondaryColor = Colors.deepOrange;
//         frames = _generateSilkySmoothFrames(imageCount);
//         break;
//       case 15: // Luminous Flow
//         layoutName = 'Luminous Flow ($imageCount)';
//         mode = nyotaBlendMode.luminousFlow;
//         primaryColor = Colors.yellowAccent;
//         secondaryColor = Colors.amberAccent;
//         frames = _generateLuminousFlowFrames(imageCount);
//         break;
//       case 16: // Mystical Merge
//         layoutName = 'Mystical Merge ($imageCount)';
//         mode = nyotaBlendMode.mysticalMerge;
//         primaryColor = Colors.deepPurpleAccent;
//         secondaryColor = Colors.purpleAccent;
//         frames = _generateMysticalMergeFrames(imageCount);
//         break;
//       case 17: // Cloud Dream
//         layoutName = 'Cloud Dream ($imageCount)';
//         mode = nyotaBlendMode.cloudDream;
//         primaryColor = Colors.lightBlue;
//         secondaryColor = Colors.white70;
//         frames = _generateCloudDreamFrames(imageCount);
//         break;
//       case 18: // Aura Burst
//         layoutName = 'Aura Burst ($imageCount)';
//         mode = nyotaBlendMode.auraBurst;
//         primaryColor = Colors.pinkAccent;
//         secondaryColor = Colors.purpleAccent;
//         frames = _generateAuraBurstFrames(imageCount);
//         break;
//       case 19: // Infinite Blend
//         layoutName = 'Infinite Blend ($imageCount)';
//         mode = nyotaBlendMode.infiniteBlend;
//         primaryColor = Colors.teal;
//         secondaryColor = Colors.cyan;
//         frames = _generateInfiniteBlendFrames(imageCount);
//         break;
//       case 20: // Layout 1 from Image (Square Grid)
//         layoutName = 'Square Grid ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generateSquareGridFrames(imageCount);
//         break;
//       case 21: // Layout 2 from Image (Rectangle Grid)
//         layoutName = 'Rectangle Grid ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.purple;
//         secondaryColor = Colors.blue;
//         frames = _generateRectangleGridFrames(imageCount);
//         break;
//       case 22: // Layout 3 from Image (Circular Cluster)
//         layoutName = 'Circular Cluster ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.teal;
//         secondaryColor = Colors.cyan;
//         frames = _generateCircularClusterFrames(imageCount);
//         break;
//       case 23: // Layout 4 from Image (Vertical Stack)
//         layoutName = 'Vertical Stack ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.lightBlue;
//         secondaryColor = Colors.indigo;
//         frames = _generateVerticalStackFrames(imageCount);
//         break;
//       case 24: // Layout 5 from Image (Horizontal Wave)
//         layoutName = 'Horizontal Wave ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.amber;
//         secondaryColor = Colors.orange;
//         frames = _generateHorizontalWaveFrames(imageCount);
//         break;
//       case 25: // Layout 6 from Image (Central Focus)
//         layoutName = 'Central Focus ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.yellow;
//         secondaryColor = Colors.amber;
//         frames = _generateCentralFocusFrames(imageCount);
//         break;
//       case 26: // Layout 7 from Image (Spiral Merge)
//         layoutName = 'Spiral Merge ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.purple;
//         secondaryColor = Colors.deepPurple;
//         frames = _generateSpiralMergeFrames(imageCount);
//         break;
//       case 27: // Layout 8 from Image (Cloud Overlap)
//         layoutName = 'Cloud Overlap ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.lightBlue;
//         secondaryColor = Colors.white70;
//         frames = _generateCloudOverlapFrames(imageCount);
//         break;
//       case 28: // Layout 9 from Image (Mosaic Pattern)
//         layoutName = 'Mosaic Pattern ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.pink;
//         secondaryColor = Colors.purple;
//         frames = _generateMosaicPatternFrames(imageCount);
//         break;
//       case 29: // Layout 10 from Image (Staggered Grid)
//         layoutName = 'Staggered Grid ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.teal;
//         secondaryColor = Colors.cyan;
//         frames = _generateStaggeredGridFrames(imageCount);
//         break;
//       case 30: // Collapsed Seamless Merge
//         layoutName = 'Collapsed Seamless Merge ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generateCollapsedSeamlessMergeFrames(imageCount);
//         break;
//       case 31: // Layout 11: Perfect 4x3 Grid
//         layoutName = 'Perfect Grid ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generatePerfectGrid4x3Frames(imageCount);
//         break;
//       case 32: // Layout 12: Horizontal Strips
//         layoutName = 'H-Strips ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.blue;
//         secondaryColor = Colors.cyan;
//         frames = _generateHorizontalStripsFrames(imageCount);
//         break;
//       case 33: // Layout 13: Mixed Size Grid
//         layoutName = 'Mixed Grid ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.purple;
//         secondaryColor = Colors.pink;
//         frames = _generateMixedSizeGridFrames(imageCount);
//         break;
//       case 34: // Layout 14: Large Center Focus
//         layoutName = 'Center Focus ($imageCount)';
//         mode = nyotaBlendMode.etherealBlend;
//         primaryColor = Colors.yellow;
//         secondaryColor = Colors.orange;
//         frames = _generateLargeCenterFocusFrames(imageCount);
//         break;
//       case 35: // Layout 15: Diagonal Wave
//         layoutName = 'Diagonal Wave ($imageCount)';
//         mode = nyotaBlendMode.silkySmooth;
//         primaryColor = Colors.teal;
//         secondaryColor = Colors.cyan;
//         frames = _generateDiagonalWaveFrames(imageCount);
//         break;
//       case 36: // Layout 16: Central Large
//         layoutName = 'Central Large ($imageCount)';
//         mode = nyotaBlendMode.luminousFlow;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.red;
//         frames = _generateCentralLargeFrames(imageCount);
//         break;
//       case 37: // Layout 17: Flowing Mosaic
//         layoutName = 'Flow Mosaic ($imageCount)';
//         mode = nyotaBlendMode.mysticalMerge;
//         primaryColor = Colors.purple;
//         secondaryColor = Colors.pink;
//         frames = _generateFlowingMosaicFrames(imageCount);
//         break;
//       case 38: // Layout 18: Layered Stack
//         layoutName = 'Layer Stack ($imageCount)';
//         mode = nyotaBlendMode.cloudDream;
//         primaryColor = Colors.blue;
//         secondaryColor = Colors.cyan;
//         frames = _generateLayeredStackFrames(imageCount);
//         break;
//       case 39: // Layout 19: Wave Pattern
//         layoutName = 'Wave Pattern ($imageCount)';
//         mode = nyotaBlendMode.auraBurst;
//         primaryColor = Colors.green;
//         secondaryColor = Colors.teal;
//         frames = _generateWavePatternFrames(imageCount);
//         break;
//       case 40: // Layout 20: Radial Burst
//         layoutName = 'Radial Burst ($imageCount)';
//         mode = nyotaBlendMode.infiniteBlend;
//         primaryColor = Colors.yellow;
//         secondaryColor = Colors.orange;
//         frames = _generateRadialBurstFrames(imageCount);
//         break;
//       case 41: // Collapsed Seamless Merge (keep existing)
//         layoutName = 'Collapsed Seamless Merge ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generateCollapsedSeamlessMergeFrames(imageCount);
//         break;
//       case 42: // Overlapping Seamless Grid
//         layoutName = 'Seamless Overlap ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generateOverlappingSeamlessGridFrames(imageCount);
//         break;
//       case 43: // Artistic Seamless Blend
//         layoutName = 'Artistic Blend ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.purple;
//         secondaryColor = Colors.blue;
//         frames = _generateArtisticSeamlessBlendFrames(imageCount);
//         break;
//       case 44: // Dreamy Floating Blend
//         layoutName = 'Dreamy Float ($imageCount)';
//         mode = nyotaBlendMode.etherealBlend;
//         primaryColor = Colors.blue;
//         secondaryColor = Colors.purple;
//         frames = _generateDreamyFloatingBlendFrames(imageCount);
//         break;
//       case 45: // Magazine Style Seamless
//         layoutName = 'Magazine Seamless ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.indigo;
//         secondaryColor = Colors.pink;
//         frames = _generateMagazineSeamlessFrames(imageCount);
//         break;
//       case 46: // Organic Flow Seamless
//         layoutName = 'Organic Flow ($imageCount)';
//         mode = nyotaBlendMode.silkySmooth;
//         primaryColor = Colors.teal;
//         secondaryColor = Colors.green;
//         frames = _generateOrganicFlowSeamlessFrames(imageCount);
//         break;
//       case 47: // True Seamless Layered
//         layoutName = 'Seamless Layers ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.deepPurple;
//         secondaryColor = Colors.pink;
//         frames = _generateTrueSeamlessLayeredFrames(imageCount);
//         break;
//       case 48: // Artistic Dreamlike
//         layoutName = 'Dreamlike Art ($imageCount)';
//         mode = nyotaBlendMode.etherealBlend;
//         primaryColor = Colors.indigo;
//         secondaryColor = Colors.purple;
//         frames = _generateArtisticDreamlikeFrames(imageCount);
//         break;
//       case 49: // Flowing Watercolor
//         layoutName = 'Watercolor Flow ($imageCount)';
//         mode = nyotaBlendMode.silkySmooth;
//         primaryColor = Colors.blue;
//         secondaryColor = Colors.teal;
//         frames = _generateFlowingWatercolorFrames(imageCount);
//         break;
//       case 50: // Ethereal Mist
//         layoutName = 'Ethereal Mist ($imageCount)';
//         mode = nyotaBlendMode.cloudDream;
//         primaryColor = Colors.lightBlue;
//         secondaryColor = Colors.white;
//         frames = _generateEtherealMistFrames(imageCount);
//         break;
//       case 51: // Poetic Overlay (matches your reference images)
//         layoutName = 'Poetic Blend ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.purple;
//         frames = _generatePoeticOverlayFrames(imageCount);
//         break;
//       case 52: // Perfect 4x3 Grid Seamless
//         layoutName = 'Perfect Grid ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generatePerfectGrid4x3SeamlessFrames(imageCount);
//         break;
//       case 53: // Horizontal Strips Seamless
//         layoutName = 'H-Strips ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.blue;
//         secondaryColor = Colors.cyan;
//         frames = _generateHorizontalStripsSeamlessFrames(imageCount);
//         break;
//       case 54: // Mixed Cell Sizes Seamless
//         layoutName = 'Mixed Cells ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.purple;
//         secondaryColor = Colors.pink;
//         frames = _generateMixedCellSeamlessFrames(imageCount);
//         break;
//       case 55: // Large Center Focus Seamless
//         layoutName = 'Center Focus ($imageCount)';
//         mode = nyotaBlendMode.etherealBlend;
//         primaryColor = Colors.yellow;
//         secondaryColor = Colors.orange;
//         frames = _generateLargeCenterSeamlessFrames(imageCount);
//         break;
//       case 56: // Complex Mosaic Seamless
//         layoutName = 'Complex Mosaic ($imageCount)';
//         mode = nyotaBlendMode.silkySmooth;
//         primaryColor = Colors.teal;
//         secondaryColor = Colors.cyan;
//         frames = _generateComplexMosaicSeamlessFrames(imageCount);
//         break;
//       case 57: // Center Dominant Seamless
//         layoutName = 'Center Dominant ($imageCount)';
//         mode = nyotaBlendMode.luminousFlow;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.red;
//         frames = _generateCenterDominantSeamlessFrames(imageCount);
//         break;
//       case 58: // Photoshop Overlay Grid
//         layoutName = 'Photoshop Grid ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.pink;
//         frames = _generatePhotoshopOverlayGridFrames(imageCount);
//         break;
//       case 59: // Soft Light Merge
//         layoutName = 'Soft Light Merge ($imageCount)';
//         mode = nyotaBlendMode.dreamySoftLight;
//         primaryColor = Colors.lightBlue;
//         secondaryColor = Colors.purple;
//         frames = _generateSoftLightMergeFrames(imageCount);
//         break;
//       case 60: // Multiply Depth
//         layoutName = 'Multiply Depth ($imageCount)';
//         mode = nyotaBlendMode.gradientFused;
//         primaryColor = Colors.deepPurple;
//         secondaryColor = Colors.indigo;
//         frames = _generateMultiplyDepthFrames(imageCount);
//         break;
//       case 61: // Screen Luminosity
//         layoutName = 'Screen Luminosity ($imageCount)';
//         mode = nyotaBlendMode.luminousFlow;
//         primaryColor = Colors.yellow;
//         secondaryColor = Colors.lightBlue;
//         frames = _generateScreenLuminosityFrames(imageCount);
//         break;
//       case 62: // Color Dodge Artistic
//         layoutName = 'Artistic Dodge ($imageCount)';
//         mode = nyotaBlendMode.auraBurst;
//         primaryColor = Colors.deepPurple;
//         secondaryColor = Colors.pink;
//         frames = _generateColorDodgeArtisticFrames(imageCount);
//         break;
//       case 63: // Overlay Depth Merge
//         layoutName = 'Overlay Merge ($imageCount)';
//         mode = nyotaBlendMode.mysticalMerge;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.purple;
//         frames = _generateOverlayDepthMergeFrames(imageCount);
//         break;
//       case 64: // Custom Feathered Grid Blend
//         layoutName = 'Feathered Grid Blend ($imageCount)';
//         mode = nyotaBlendMode.seamlessGradient;
//         primaryColor = Colors.white;
//         secondaryColor = Colors.transparent;
//         frames = generateFeatheredGridBlendFrames(imageCount, canvasSize);
//         break;
//       case 65: // Melting Blend
//         layoutName = 'Melting Blend ($imageCount)';
//         mode = nyotaBlendMode.etherealBlend;
//         primaryColor = Colors.orange;
//         secondaryColor = Colors.purple;
//         frames = generateMeltingBlendFrames(imageCount);
//         break;
//       default:
//         layoutName = 'Default Blend ($imageCount)';
//         mode = nyotaBlendMode.seamlessFlow;
//         primaryColor = Colors.blue;
//         secondaryColor = Colors.cyan;
//         frames = _generateSeamlessCircularFrames(imageCount);
//         break;
//     }
//
//     return BlendLayout(
//       name: layoutName,
//       description: '$layoutName for $imageCount images',
//       mode: mode,
//       frames: frames,
//       hasSeamlessBlending: true,
//       hasLightEffect: false,
//       primaryColor: primaryColor,
//       secondaryColor: secondaryColor,
//       category: layoutIndex >= 20
//           ? 'nyota Square & Rectangle'
//           : (layoutIndex >= 10 ? 'Gradient Pro' : 'nyota Style'),
//       blendIntensity: 0.9,
//       blendGradients: [
//         LinearGradient(
//           colors: [
//             primaryColor.withOpacity(0.4),
//             secondaryColor.withOpacity(0.3),
//             Colors.transparent,
//           ],
//           stops: [0.0, 0.5, 1.0],
//         ),
//       ],
//     );
//   }
//
//   List<BlendFrame> generateMeltingBlendFrames(int imageCount) {
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 140.0;
//     final cellHeight = 110.0;
//     final overlap = 35.0; // Large overlap for melting
//     final feather = 55.0; // Heavy feathering
//
//     List<BlendFrame> frames = [];
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final x = (col * (cellWidth - overlap)) + (math.sin(i * math.pi / 7) * 7);
//       final y =
//           (row * (cellHeight - overlap)) + (math.cos(i * math.pi / 7) * 5);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode: i % 3 == 0
//               ? BlendMode.softLight
//               : (i % 3 == 1 ? BlendMode.overlay : BlendMode.screen),
//           opacity: 0.82 + (math.sin(i) * 0.08),
//           featherRadius: feather,
//           maskSoftness: 1.0,
//           hasGradientOverlay: true,
//           edgeBlendRadius: feather,
//           useAdvancedMasking: true,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(i * math.pi / 6) * 0.2,
//               math.cos(i * math.pi / 6) * 0.2,
//             ),
//             radius: 1.5,
//             colors: [
//               Colors.white.withOpacity(0.13),
//               Colors.transparent,
//               Colors.orange.withOpacity(0.09),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> generateFeatheredGridBlendFrames(
//     int imageCount,
//     Size canvasSize,
//   ) {
//     int rows = 3;
//     int cols = 4;
//     double cellWidth = canvasSize.width / cols;
//     double cellHeight = canvasSize.height / rows;
//     double feather = 40.0; // Large feather for seamless blend
//
//     List<BlendFrame> frames = [];
//     for (int i = 0; i < imageCount; i++) {
//       int row = i ~/ cols;
//       int col = i % cols;
//       Rect rect = Rect.fromLTWH(
//         col * cellWidth,
//         row * cellHeight,
//         cellWidth,
//         cellHeight,
//       );
//       frames.add(
//         BlendFrame(
//           rect: rect,
//           blendMode: BlendMode.softLight,
//           opacity: 1.0,
//           featherRadius: feather,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             colors: [Colors.white, Colors.transparent],
//             stops: [0.7, 1.0],
//           ),
//           maskSoftness: 1.0,
//           hasGradientOverlay: true,
//           edgeBlendRadius: feather,
//           useAdvancedMasking: true,
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generatePhotoshopOverlayGridFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 130.0; // Slightly larger cells for overlap
//     final cellHeight = 100.0;
//     final overlapX = 20.0; // Horizontal overlap for blending
//     final overlapY = 15.0; // Vertical overlap for blending
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//
//       final x = (col * (cellWidth - overlapX));
//       final y = (row * (cellHeight - overlapY));
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode: _getPhotoshopBlendMode(
//             i,
//           ), // Varied Photoshop-style blend modes
//           opacity: 0.75 +
//               (math.sin(i * math.pi / 4) * 0.15), // 60-90% artistic variation
//           cornerRadius: 0,
//           featherRadius: 35, // Heavy edge feathering for smooth transitions
//           rotation:
//               (i % 2 == 0 ? 1 : -1) * 0.01, // Subtle rotation for organic feel
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.85, // High softness for smooth edges
//           hasGradientOverlay: true,
//           edgeBlendRadius: 25, // Significant edge blending
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(i * math.pi / 6) * 0.2,
//               math.cos(i * math.pi / 6) * 0.2,
//             ),
//             radius: 1.8,
//             colors: [
//               Colors.white.withOpacity(0.12), // Soft highlight
//               Colors.transparent,
//               _getPhotoshopColor(i).withOpacity(0.08), // Color tint
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateSoftLightMergeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 125.0;
//     final cellHeight = 95.0;
//     final blendOverlap = 25.0; // Overlap for blending
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//
//       final x =
//           (col * (cellWidth - blendOverlap)) + (math.sin(i * math.pi / 8) * 5);
//       final y =
//           (row * (cellHeight - blendOverlap)) + (math.cos(i * math.pi / 8) * 3);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode:
//               BlendMode.softLight, // Consistent soft light for smooth merging
//           opacity: 0.82 + (i % 3) * 0.06, // 82-94% with variation
//           cornerRadius: 0,
//           featherRadius: 40, // Strong feathering
//           rotation: math.sin(i * math.pi / 10) * 0.02,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.elliptical, // Softer shape for better blending
//           maskSoftness: 0.90,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 30,
//           seamlessGradient: LinearGradient(
//             begin: Alignment(
//               _getGradientDirection(i, 'x'),
//               _getGradientDirection(i, 'y'),
//             ),
//             end: Alignment(
//               _getGradientDirection(i + 4, 'x'),
//               _getGradientDirection(i + 4, 'y'),
//             ),
//             colors: [
//               Colors.transparent,
//               Colors.white.withOpacity(0.08),
//               _getSoftLightColor(i).withOpacity(0.06),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateMultiplyDepthFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 135.0;
//     final cellHeight = 105.0;
//     final depthOverlap = 30.0;
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final depth = (i % 3) + 1; // Depth layers for artistic effect
//
//       final x = (col * (cellWidth - depthOverlap)) + (depth * 3);
//       final y = (row * (cellHeight - depthOverlap)) + (depth * 2);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode: BlendMode.multiply, // Rich, deep blending
//           opacity: 0.70 + (depth * 0.08), // Depth-based opacity
//           cornerRadius: 0,
//           featherRadius: 45 + (depth * 5), // Depth affects feathering
//           rotation: (depth - 2) * 0.015,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.88 + (depth * 0.03),
//           hasGradientOverlay: true,
//           edgeBlendRadius: 35 + (depth * 5),
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.cos(i * math.pi / 5) * 0.3,
//               math.sin(i * math.pi / 5) * 0.3,
//             ),
//             radius: 1.5 + (depth * 0.3),
//             colors: [
//               _getMultiplyColor(i).withOpacity(0.10),
//               Colors.transparent,
//               _getMultiplyColor(i + depth).withOpacity(0.06),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateScreenLuminosityFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 128.0;
//     final cellHeight = 98.0;
//     final lightOverlap = 22.0;
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final luminosity = (i % 4) + 1; // Luminosity variation
//
//       final x =
//           (col * (cellWidth - lightOverlap)) + (math.sin(i * math.pi / 7) * 8);
//       final y =
//           (row * (cellHeight - lightOverlap)) + (math.cos(i * math.pi / 7) * 6);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode: i % 2 == 0 ? BlendMode.screen : BlendMode.luminosity,
//           opacity: 0.78 + (luminosity * 0.05), // Luminosity affects opacity
//           cornerRadius: 0,
//           featherRadius: 32 + (luminosity * 4),
//           rotation: math.cos(i * math.pi / 9) * 0.02,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.circular,
//           maskSoftness: 0.86,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 28,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 2.0,
//             colors: [
//               Colors.white.withOpacity(0.15), // Bright center
//               Colors.transparent,
//               _getLuminosityColor(i).withOpacity(0.08),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.2, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateColorDodgeArtisticFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 132.0;
//     final cellHeight = 102.0;
//     final artisticOverlap = 28.0;
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final artisticIntensity = math.sin(i * math.pi / 3).abs();
//
//       final x =
//           (col * (cellWidth - artisticOverlap)) + (artisticIntensity * 10);
//       final y =
//           (row * (cellHeight - artisticOverlap)) + (artisticIntensity * 8);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode: BlendMode.colorDodge, // Dramatic artistic blending
//           opacity:
//               0.65 + (artisticIntensity * 0.25), // 65-90% artistic variation
//           cornerRadius: 0,
//           featherRadius: 50 + (artisticIntensity * 20),
//           rotation: artisticIntensity * 0.03,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.92,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 40,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(i * 1.618 * math.pi) * 0.4, // Golden ratio distribution
//               math.cos(i * 1.618 * math.pi) * 0.4,
//             ),
//             radius: 2.5,
//             colors: [
//               _getArtisticColor(i).withOpacity(0.12),
//               Colors.transparent,
//               _getArtisticColor(i + 2).withOpacity(0.08),
//               _getArtisticColor(i + 4).withOpacity(0.04),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.2, 0.5, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateOverlayDepthMergeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 140.0;
//     final cellHeight = 108.0;
//     final mergeOverlap = 35.0;
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final mergeDepth = (i % 5) + 1;
//
//       final x = (col * (cellWidth - mergeOverlap)) + (mergeDepth * 2);
//       final y = (row * (cellHeight - mergeOverlap)) + (mergeDepth * 1.5);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode: BlendMode.overlay, // Classic Photoshop overlay
//           opacity: 0.72 + (mergeDepth * 0.04), // Depth-based opacity
//           cornerRadius: 0,
//           featherRadius: 38 + (mergeDepth * 8),
//           rotation: (mergeDepth - 3) * 0.008,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.87,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 32,
//           seamlessGradient: LinearGradient(
//             begin: Alignment(
//               _getOverlayDirection(i, mergeDepth, 'x'),
//               _getOverlayDirection(i, mergeDepth, 'y'),
//             ),
//             end: Alignment(
//               _getOverlayDirection(i + 3, mergeDepth, 'x'),
//               _getOverlayDirection(i + 3, mergeDepth, 'y'),
//             ),
//             colors: [
//               _getOverlayColor(i).withOpacity(0.10),
//               Colors.transparent,
//               _getOverlayColor(i + mergeDepth).withOpacity(0.07),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   BlendMode _getPhotoshopBlendMode(int index) {
//     final modes = [
//       BlendMode.softLight,
//       BlendMode.overlay,
//       BlendMode.multiply,
//       BlendMode.screen,
//       BlendMode.colorDodge,
//       BlendMode.colorBurn,
//       BlendMode.hardLight,
//       BlendMode.luminosity,
//     ];
//     return modes[index % modes.length];
//   }
//
//   Color _getPhotoshopColor(int index) {
//     final colors = [
//       Colors.orange,
//       Colors.pink,
//       Colors.purple,
//       Colors.blue,
//       Colors.teal,
//       Colors.green,
//       Colors.amber,
//       Colors.red,
//       Colors.indigo,
//       Colors.cyan,
//       Colors.lime,
//       Colors.deepOrange,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getSoftLightColor(int index) {
//     final colors = [
//       Colors.lightBlue,
//       Colors.purple,
//       Colors.orange,
//       Colors.lightGreen,
//       Colors.pink,
//       Colors.cyan,
//       Colors.amber,
//       Colors.pink,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getMultiplyColor(int index) {
//     final colors = [
//       Colors.deepPurple,
//       Colors.indigo,
//       Colors.blue,
//       Colors.teal,
//       Colors.green,
//       Colors.brown,
//       Colors.deepOrange,
//       Colors.red,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getLuminosityColor(int index) {
//     final colors = [
//       Colors.yellow,
//       Colors.lightBlue,
//       Colors.white,
//       Colors.cyan,
//       Colors.lime,
//       Colors.yellow,
//       Colors.cyan,
//       Colors.amber,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getArtisticColor(int index) {
//     final colors = [
//       Colors.deepPurple,
//       Colors.pink,
//       Colors.orange,
//       Colors.teal,
//       Colors.indigo,
//       Colors.red,
//       Colors.cyan,
//       Colors.amber,
//       Colors.purple,
//       Colors.blue,
//       Colors.green,
//       Colors.yellow,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getOverlayColor(int index) {
//     final colors = [
//       Colors.orange,
//       Colors.purple,
//       Colors.blue,
//       Colors.teal,
//       Colors.pink,
//       Colors.indigo,
//       Colors.cyan,
//       Colors.amber,
//     ];
//     return colors[index % colors.length];
//   }
//
//   double _getGradientDirection(int index, String axis) {
//     final directions = [-0.8, -0.4, 0.0, 0.4, 0.8];
//     return directions[(index + (axis == 'y' ? 2 : 0)) % directions.length];
//   }
//
//   double _getOverlayDirection(int index, int depth, String axis) {
//     final base = math.sin(index * math.pi / 4) * 0.6;
//     final depthOffset = (depth - 3) * 0.2;
//     return (base + depthOffset).clamp(-1.0, 1.0);
//   }
//
//   List<BlendFrame> _generateSquareGridFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final cols = (imageCount <= 4)
//         ? 2
//         : (imageCount <= 9)
//             ? 3
//             : 4;
//     final rows = (imageCount / cols).ceil();
//     final baseSize = 140.0;
//     final padding = 15.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final x = padding + col * (baseSize + padding);
//       final y = padding + row * (baseSize + padding);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, baseSize, baseSize),
//           blendMode: BlendMode.softLight,
//           opacity: 0.95,
//           cornerRadius: 15,
//           featherRadius: 35,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.2,
//             colors: [
//               Colors.orange.withOpacity(0.4),
//               Colors.pink.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateRectangleGridFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final cols = imageCount <= 6 ? 2 : 3;
//     final rows = (imageCount / cols).ceil();
//     final baseWidth = 160.0;
//     final baseHeight = 120.0;
//     final padding = 12.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final x = padding + col * (baseWidth + padding);
//       final y = padding + row * (baseHeight + padding);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, baseWidth, baseHeight),
//           blendMode: BlendMode.screen,
//           opacity: 0.9,
//           cornerRadius: 12,
//           featherRadius: 40,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.purple.withOpacity(0.4),
//               Colors.blue.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateCircularClusterFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 300.0;
//     final centerY = 250.0;
//     final baseSize = 120.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final angle = i * 2 * math.pi / imageCount;
//       final radius = 80 + (i % 2) * 40;
//       final x = centerX + radius * math.cos(angle);
//       final y = centerY + radius * math.sin(angle);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: baseSize,
//             height: baseSize,
//           ),
//           blendMode: BlendMode.multiply,
//           opacity: 0.9,
//           cornerRadius: 60,
//           featherRadius: 35,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.teal.withOpacity(0.4),
//               Colors.cyan.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateVerticalStackFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final maxHeight = 450.0;
//     final baseHeight = maxHeight / imageCount;
//     final baseWidth = 220.0;
//     final padding = 20.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final y = padding + i * (baseHeight + 5);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(padding + 180, y, baseWidth, baseHeight),
//           blendMode: BlendMode.luminosity,
//           opacity: 0.9,
//           cornerRadius: 8,
//           featherRadius: 30,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Colors.lightBlue.withOpacity(0.4),
//               Colors.indigo.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateHorizontalWaveFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final maxWidth = 500.0;
//     final baseWidth = maxWidth / imageCount;
//     final baseHeight = 160.0;
//     final padding = 15.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final x = padding + i * (baseWidth + 5);
//       final y = 180 + 40 * math.sin(i * math.pi / 2);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, baseWidth, baseHeight),
//           blendMode: BlendMode.softLight,
//           opacity: 0.95,
//           cornerRadius: 15,
//           featherRadius: 45,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//             colors: [
//               Colors.amber.withOpacity(0.4),
//               Colors.orange.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateCentralFocusFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 300.0;
//     final centerY = 250.0;
//     final baseSize = 100.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final size = i == 0 ? 160.0 : baseSize;
//       final angle = i == 0 ? 0 : (i - 1) * 2 * math.pi / (imageCount - 1);
//       final radius = i == 0 ? 0 : 120.0;
//       final x = centerX + radius * math.cos(angle);
//       final y = centerY + radius * math.sin(angle);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: i == 0 ? BlendMode.srcOver : BlendMode.colorDodge,
//           opacity: i == 0 ? 1.0 : 0.9,
//           cornerRadius: 20,
//           featherRadius: 35,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.yellow.withOpacity(0.4),
//               Colors.amber.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateSpiralMergeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 300.0;
//     final centerY = 250.0;
//     final baseSize = 100.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final angle = i * 1.8;
//       final radius = 50 + i * 25;
//       final x = centerX + radius * math.cos(angle);
//       final y = centerY + radius * math.sin(angle);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: baseSize,
//             height: baseSize,
//           ),
//           blendMode: BlendMode.difference,
//           opacity: 0.85,
//           cornerRadius: 15,
//           featherRadius: 35,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.purple.withOpacity(0.4),
//               Colors.deepPurple.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateCloudOverlapFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final baseSize = 120.0;
//     final padding = 20.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final x = padding +
//           (i % 3) * (baseSize + padding) +
//           30 * math.sin(i * math.pi / 3);
//       final y = padding +
//           (i ~/ 3) * (baseSize + padding) +
//           20 * math.cos(i * math.pi / 4);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: baseSize,
//             height: baseSize,
//           ),
//           blendMode: BlendMode.screen,
//           opacity: 0.9,
//           cornerRadius: baseSize * 0.5,
//           featherRadius: 45,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.3,
//             colors: [
//               Colors.lightBlue.withOpacity(0.4),
//               Colors.white70.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateMosaicPatternFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final sizes = [
//       140.0,
//       100.0,
//       120.0,
//       110.0,
//     ]; // Varied sizes for mosaic effect
//
//     for (int i = 0; i < imageCount; i++) {
//       final size = sizes[i % sizes.length];
//       final x = 50 + (i % 4) * 130 + (i % 2) * 20;
//       final y = 50 + (i ~/ 4) * 140 + (i % 3) * 15;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x.toDouble(), y.toDouble(), size, size),
//           blendMode: BlendMode.colorDodge,
//           opacity: 0.9,
//           cornerRadius: 10 + (i % 3) * 5,
//           featherRadius: 30,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.pink.withOpacity(0.4),
//               Colors.purple.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateStaggeredGridFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final baseSize = 130.0;
//     final padding = 15.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final col = i % 3;
//       final row = i ~/ 3;
//       final offsetY = (col % 2) * 30; // Stagger effect
//       final x = padding + col * (baseSize + padding);
//       final y = padding + row * (baseSize + padding) + offsetY;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, baseSize, baseSize),
//           blendMode: BlendMode.overlay,
//           opacity: 0.9,
//           cornerRadius: 20,
//           featherRadius: 35,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.teal.withOpacity(0.4),
//               Colors.cyan.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generatePerfectGrid4x3Frames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final baseWidth = 120.0;
//     final baseHeight = 90.0;
//     final padding = 8.0;
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final x = padding + col * (baseWidth + padding);
//       final y = padding + row * (baseHeight + padding);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, baseWidth, baseHeight),
//           blendMode: BlendMode.softLight,
//           opacity: 0.95,
//           cornerRadius: 8,
//           featherRadius: 45,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.9,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.orange.withOpacity(0.4),
//               Colors.pink.withOpacity(0.3),
//               Colors.purple.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateHorizontalStripsFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final stripWidth = 140.0;
//     final stripHeight = 60.0;
//     final padding = 10.0;
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final x = padding + col * (stripWidth + padding);
//       final y = padding + row * (stripHeight + padding * 1.5);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, stripWidth, stripHeight),
//           blendMode: BlendMode.multiply,
//           opacity: 0.9,
//           cornerRadius: 4,
//           featherRadius: 35,
//           useAdvancedMasking: true,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//             colors: [
//               Colors.blue.withOpacity(0.4),
//               Colors.cyan.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateMixedSizeGridFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final positions = [
//       {'x': 20.0, 'y': 20.0, 'w': 100.0, 'h': 100.0},
//       {'x': 140.0, 'y': 20.0, 'w': 80.0, 'h': 80.0},
//       {'x': 240.0, 'y': 20.0, 'w': 120.0, 'h': 80.0},
//       {'x': 380.0, 'y': 20.0, 'w': 90.0, 'h': 90.0},
//       {'x': 20.0, 'y': 140.0, 'w': 80.0, 'h': 100.0},
//       {'x': 120.0, 'y': 140.0, 'w': 110.0, 'h': 90.0},
//       {'x': 250.0, 'y': 120.0, 'w': 100.0, 'h': 110.0},
//       {'x': 370.0, 'y': 130.0, 'w': 100.0, 'h': 100.0},
//       {'x': 20.0, 'y': 260.0, 'w': 90.0, 'h': 80.0},
//       {'x': 130.0, 'y': 250.0, 'w': 100.0, 'h': 90.0},
//       {'x': 250.0, 'y': 250.0, 'w': 110.0, 'h': 85.0},
//       {'x': 380.0, 'y': 250.0, 'w': 90.0, 'h': 95.0},
//     ];
//
//     for (int i = 0; i < imageCount && i < positions.length; i++) {
//       final pos = positions[i];
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(pos['x']!, pos['y']!, pos['w']!, pos['h']!),
//           blendMode: BlendMode.overlay,
//           opacity: 0.95,
//           cornerRadius: 12,
//           featherRadius: 40,
//           useAdvancedMasking: true,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.2,
//             colors: [
//               Colors.purple.withOpacity(0.4),
//               Colors.pink.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateLargeCenterFocusFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     frames.add(
//       BlendFrame(
//         rect: Rect.fromLTWH(140, 80, 200, 150),
//         blendMode: BlendMode.srcOver,
//         opacity: 1.0,
//         cornerRadius: 15,
//         featherRadius: 25,
//         useAdvancedMasking: true,
//       ),
//     );
//
//     final smallPositions = [
//       {'x': 20.0, 'y': 20.0},
//       {'x': 90.0, 'y': 20.0},
//       {'x': 360.0, 'y': 20.0},
//       {'x': 430.0, 'y': 20.0},
//       {'x': 20.0, 'y': 100.0},
//       {'x': 20.0, 'y': 160.0},
//       {'x': 360.0, 'y': 100.0},
//       {'x': 430.0, 'y': 160.0},
//       {'x': 20.0, 'y': 250.0},
//       {'x': 90.0, 'y': 280.0},
//       {'x': 360.0, 'y': 250.0},
//     ];
//
//     for (int i = 1; i < imageCount && i <= smallPositions.length; i++) {
//       final pos = smallPositions[i - 1];
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(pos['x']!, pos['y']!, 60, 60),
//           blendMode: BlendMode.softLight,
//           opacity: 0.9,
//           cornerRadius: 10,
//           featherRadius: 30,
//           useAdvancedMasking: true,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.yellow.withOpacity(0.3),
//               Colors.orange.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateDiagonalWaveFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final complexPositions = [
//       {'x': 20.0, 'y': 20.0, 'w': 80.0, 'h': 120.0}, // Left column - top
//       {'x': 20.0, 'y': 160.0, 'w': 80.0, 'h': 80.0}, // Left column - middle
//       {'x': 20.0, 'y': 260.0, 'w': 80.0, 'h': 100.0}, // Left column - bottom
//
//       {'x': 120.0, 'y': 20.0, 'w': 60.0, 'h': 90.0}, // Second column - top
//       {'x': 120.0, 'y': 130.0, 'w': 60.0, 'h': 110.0}, // Second column - center
//       {'x': 120.0, 'y': 260.0, 'w': 60.0, 'h': 100.0}, // Second column - bottom
//
//       {'x': 200.0, 'y': 20.0, 'w': 100.0, 'h': 80.0}, // Third column - top wide
//       {'x': 200.0, 'y': 120.0, 'w': 100.0, 'h': 120.0}, // Third column - center
//       {'x': 200.0, 'y': 260.0, 'w': 100.0, 'h': 100.0}, // Third column - bottom
//
//       {'x': 320.0, 'y': 20.0, 'w': 80.0, 'h': 100.0}, // Right column - top
//       {'x': 320.0, 'y': 140.0, 'w': 80.0, 'h': 90.0}, // Right column - middle
//       {'x': 320.0, 'y': 250.0, 'w': 80.0, 'h': 110.0}, // Right column - bottom
//     ];
//
//     for (int i = 0; i < imageCount && i < complexPositions.length; i++) {
//       final pos = complexPositions[i];
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(pos['x']!, pos['y']!, pos['w']!, pos['h']!),
//           blendMode: BlendMode.screen,
//           opacity: 0.9,
//           cornerRadius: 8,
//           featherRadius: 35,
//           rotation: math.sin(i * math.pi / 6) * 0.05,
//           useAdvancedMasking: true,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.teal.withOpacity(0.4),
//               Colors.cyan.withOpacity(0.3),
//               Colors.blue.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateCentralLargeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     frames.add(
//       BlendFrame(
//         rect: Rect.fromLTWH(150, 100, 180, 140),
//         blendMode: BlendMode.srcOver,
//         opacity: 1.0,
//         cornerRadius: 20,
//         featherRadius: 30,
//         useAdvancedMasking: true,
//       ),
//     );
//
//     final surroundPositions = [
//       {'x': 20.0, 'y': 20.0, 'w': 60.0, 'h': 80.0},
//       {'x': 100.0, 'y': 20.0, 'w': 60.0, 'h': 80.0},
//       {'x': 350.0, 'y': 20.0, 'w': 60.0, 'h': 80.0},
//       {'x': 430.0, 'y': 20.0, 'w': 60.0, 'h': 80.0},
//       {'x': 20.0, 'y': 120.0, 'w': 60.0, 'h': 100.0},
//       {'x': 430.0, 'y': 120.0, 'w': 60.0, 'h': 100.0},
//       {'x': 20.0, 'y': 280.0, 'w': 60.0, 'h': 80.0},
//       {'x': 100.0, 'y': 280.0, 'w': 60.0, 'h': 80.0},
//       {'x': 350.0, 'y': 280.0, 'w': 60.0, 'h': 80.0},
//       {'x': 430.0, 'y': 280.0, 'w': 60.0, 'h': 80.0},
//       {'x': 220.0, 'y': 280.0, 'w': 80.0, 'h': 80.0},
//     ];
//
//     for (int i = 1; i < imageCount && i <= surroundPositions.length; i++) {
//       final pos = surroundPositions[i - 1];
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(pos['x']!, pos['y']!, pos['w']!, pos['h']!),
//           blendMode: BlendMode.multiply,
//           opacity: 0.85,
//           cornerRadius: 10,
//           featherRadius: 25,
//           useAdvancedMasking: true,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.1,
//             colors: [
//               Colors.orange.withOpacity(0.3),
//               Colors.red.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateFlowingMosaicFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final angle = i * 2 * math.pi / 12;
//       final radiusX = 80 + (i % 3) * 40;
//       final radiusY = 60 + (i % 2) * 30;
//       final x = 250 + radiusX * math.cos(angle);
//       final y = 200 + radiusY * math.sin(angle);
//       final size = 90.0 + math.sin(i * math.pi / 4) * 20;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: BlendMode.colorDodge,
//           opacity: 0.9,
//           cornerRadius: size * 0.2,
//           featherRadius: 40,
//           rotation: angle,
//           useAdvancedMasking: true,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.3,
//             colors: [
//               Colors.purple.withOpacity(0.4),
//               Colors.pink.withOpacity(0.3),
//               Colors.orange.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateLayeredStackFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final layer = i ~/ 4;
//       final posInLayer = i % 4;
//       final x = 80 + posInLayer * 110 + layer * 10;
//       final y = 80 + layer * 100 + math.sin(posInLayer * math.pi / 2) * 15;
//       final width = 100.0 - layer * 5;
//       final height = 90.0 - layer * 3;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x.toDouble(), y.toDouble(), width, height),
//           blendMode: BlendMode.softLight,
//           opacity: 0.9 - layer * 0.05,
//           cornerRadius: 15,
//           featherRadius: 30 + layer * 5,
//           rotation: layer * 0.05,
//           useAdvancedMasking: true,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Colors.blue.withOpacity(0.4 - layer * 0.05),
//               Colors.cyan.withOpacity(0.3 - layer * 0.03),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateWavePatternFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final waveX = 50 + i * 35;
//       final waveY =
//           150 + 80 * math.sin(i * math.pi / 3) + 40 * math.cos(i * math.pi / 4);
//       final size = 95.0 + 20 * math.sin(i * math.pi / 2);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(waveX.toDouble(), waveY.toDouble()),
//             width: size,
//             height: size,
//           ),
//           blendMode: BlendMode.overlay,
//           opacity: 0.9,
//           cornerRadius: size * 0.25,
//           featherRadius: 35,
//           rotation: i * 0.1,
//           useAdvancedMasking: true,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.green.withOpacity(0.4),
//               Colors.teal.withOpacity(0.3),
//               Colors.blue.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateRadialBurstFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 350.0;
//     final centerY = 250.0;
//
//     frames.add(
//       BlendFrame(
//         rect: Rect.fromCenter(
//           center: Offset(centerX, centerY),
//           width: 120,
//           height: 120,
//         ),
//         blendMode: BlendMode.srcOver,
//         opacity: 1.0,
//         cornerRadius: 60,
//         featherRadius: 20,
//         useAdvancedMasking: true,
//       ),
//     );
//
//     for (int i = 1; i < imageCount && i < 12; i++) {
//       final angle = (i - 1) * 2 * math.pi / 11;
//       final radius = 90 + (i % 2) * 30;
//       final x = centerX + radius * math.cos(angle);
//       final y = centerY + radius * math.sin(angle);
//       final size = 85.0 - (i % 3) * 10;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: BlendMode.screen,
//           opacity: 0.85,
//           cornerRadius: size * 0.3,
//           featherRadius: 25,
//           rotation: angle,
//           useAdvancedMasking: true,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.yellow.withOpacity(0.4),
//               Colors.orange.withOpacity(0.3),
//               Colors.red.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateCollapsedSeamlessMergeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 350.0;
//     final centerY = 250.0;
//     final baseSize = 110.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       late double x, y, size;
//
//       if (imageCount <= 4) {
//         final angle = i * 2 * math.pi / imageCount;
//         final radius = 60.0;
//         x = centerX + radius * math.cos(angle);
//         y = centerY + radius * math.sin(angle);
//         size = baseSize + 20;
//       } else if (imageCount <= 8) {
//         if (i < 4) {
//           final angle = i * 2 * math.pi / 4;
//           final radius = 70.0;
//           x = centerX + radius * math.cos(angle);
//           y = centerY + radius * math.sin(angle);
//           size = baseSize + 15;
//         } else {
//           final angle = (i - 4) * 2 * math.pi / 4;
//           final radius = 130.0;
//           x = centerX + radius * math.cos(angle);
//           y = centerY + radius * math.sin(angle);
//           size = baseSize;
//         }
//       } else {
//         if (i < 3) {
//           final angle = i * 2 * math.pi / 3;
//           final radius = 50.0;
//           x = centerX + radius * math.cos(angle);
//           y = centerY + radius * math.sin(angle);
//           size = baseSize + 10;
//         } else if (i < 8) {
//           final angle = (i - 3) * 2 * math.pi / 5;
//           final radius = 100.0;
//           x = centerX + radius * math.cos(angle);
//           y = centerY + radius * math.sin(angle);
//           size = baseSize;
//         } else {
//           final angle = (i - 8) * 2 * math.pi / (imageCount - 8);
//           final radius = 150.0;
//           x = centerX + radius * math.cos(angle);
//           y = centerY + radius * math.sin(angle);
//           size = baseSize - 10;
//         }
//       }
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: BlendMode.softLight,
//           opacity: 0.95 - (i * 0.02),
//           cornerRadius: 15,
//           featherRadius: 50,
//           rotation: i * 0.1,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.9 - (i * 0.05),
//           hasGradientOverlay: true,
//           edgeBlendRadius: 45,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.8,
//             colors: [
//               Colors.orange.withOpacity(0.6),
//               Colors.pink.withOpacity(0.4),
//               Colors.purple.withOpacity(0.3),
//               Colors.blue.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.25, 0.5, 0.75, 1.0],
//           ),
//           maskStops: [0.0, 0.3, 0.6, 0.8, 1.0],
//           maskAlignment: Alignment(
//             math.sin(i * math.pi / 6) * 0.2,
//             math.cos(i * math.pi / 6) * 0.2,
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateSeamlessCircularFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 350.0;
//     final centerY = 250.0;
//
//     if (imageCount == 12) {
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(centerX, centerY),
//             width: 150,
//             height: 150,
//           ),
//           blendMode: BlendMode.srcOver,
//           opacity: 1.0,
//           cornerRadius: 20,
//           featherRadius: 25,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             colors: [
//               Colors.white,
//               Colors.white.withOpacity(0.8),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//
//       for (int i = 1; i <= 4; i++) {
//         final angle = (i - 1) * math.pi / 2;
//         final radius = 120.0;
//         final x = centerX + radius * math.cos(angle);
//         final y = centerY + radius * math.sin(angle);
//
//         frames.add(
//           BlendFrame(
//             rect: Rect.fromCenter(
//               center: Offset(x, y),
//               width: 100,
//               height: 100,
//             ),
//             blendMode: BlendMode.overlay,
//             opacity: 0.9,
//             cornerRadius: 15,
//             featherRadius: 20,
//             rotation: angle,
//             seamlessGradient: RadialGradient(
//               center: Alignment.center,
//               colors: [Colors.orange.withOpacity(0.3), Colors.transparent],
//               stops: [0.4, 1.0],
//             ),
//           ),
//         );
//       }
//
//       for (int i = 5; i <= 11; i++) {
//         final angle = (i - 5) * 2 * math.pi / 7;
//         final radius = 190.0;
//         final x = centerX + radius * math.cos(angle);
//         final y = centerY + radius * math.sin(angle);
//
//         frames.add(
//           BlendFrame(
//             rect: Rect.fromCenter(center: Offset(x, y), width: 85, height: 85),
//             blendMode: BlendMode.softLight,
//             opacity: 0.8,
//             cornerRadius: 12,
//             featherRadius: 18,
//             rotation: angle,
//             seamlessGradient: LinearGradient(
//               colors: [Colors.pink.withOpacity(0.2), Colors.transparent],
//               stops: [0.5, 1.0],
//             ),
//           ),
//         );
//       }
//     } else {
//       final angleStep = 2 * math.pi / imageCount;
//       final baseRadius = imageCount <= 6 ? 100.0 : 130.0;
//
//       for (int i = 0; i < imageCount; i++) {
//         final angle = i * angleStep;
//         final radius = i == 0 ? 0 : baseRadius + (i * 8);
//         final x = centerX + radius * math.cos(angle);
//         final y = centerY + radius * math.sin(angle);
//         final size = i == 0 ? 130.0 : (110.0 - i * 3).clamp(70.0, 110.0);
//
//         frames.add(
//           BlendFrame(
//             rect: Rect.fromCenter(
//               center: Offset(x, y),
//               width: size,
//               height: size,
//             ),
//             blendMode: i == 0
//                 ? BlendMode.srcOver
//                 : (i % 2 == 0 ? BlendMode.overlay : BlendMode.softLight),
//             opacity: (1.0 - i * 0.04).clamp(0.6, 1.0),
//             cornerRadius: size * 0.12,
//             featherRadius: 12 + i * 2,
//             rotation: angle,
//             seamlessGradient: RadialGradient(
//               center: Alignment.center,
//               colors: [
//                 i == 0 ? Colors.white : Colors.orange.withOpacity(0.3),
//                 Colors.transparent,
//               ],
//               stops: [0.5, 1.0],
//             ),
//           ),
//         );
//       }
//     }
//
//     return frames;
//   }
//
//   List<BlendFrame> _generateDreamyMergeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final overlapFactor = 0.4;
//
//     for (int i = 0; i < imageCount; i++) {
//       final row = i ~/ 3;
//       final col = i % 3;
//       final baseSize = 140.0;
//       final x = 80 + col * baseSize * (1 - overlapFactor);
//       final y = 80 + row * baseSize * (1 - overlapFactor);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, baseSize, baseSize),
//           blendMode: BlendMode.screen,
//           opacity: 0.85 - (i * 0.02),
//           cornerRadius: baseSize * 0.25,
//           featherRadius: 25,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             colors: [
//               Colors.purple.withOpacity(0.2),
//               Colors.blue.withOpacity(0.1),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateLightBurstFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final center = Offset(350, 250);
//
//     for (int i = 0; i < imageCount; i++) {
//       final angle = i * 2 * math.pi / imageCount;
//       final radius = i == 0 ? 0 : 70 + i * 12;
//       final x = center.dx + radius * math.cos(angle);
//       final y = center.dy + radius * math.sin(angle);
//       final size = i == 0 ? 120.0 : 90.0;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: i == 0 ? BlendMode.srcOver : BlendMode.colorDodge,
//           opacity: i == 0 ? 1.0 : 0.7,
//           cornerRadius: size * 0.4,
//           featherRadius: 20,
//           hasLightEffect: true,
//           rotation: angle,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             colors: [
//               Colors.amber.withOpacity(0.4),
//               Colors.orange.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateOrganicFlowFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final waveX = 80 + i * 70;
//       final waveY =
//           180 + 50 * math.sin(i * math.pi / 3) + 30 * math.cos(i * math.pi / 4);
//       final size = 110.0 + 15 * math.sin(i * math.pi / 2);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(waveX.toDouble(), waveY.toDouble()),
//             width: size,
//             height: size,
//           ),
//           blendMode: BlendMode.multiply,
//           opacity: 0.8,
//           cornerRadius: size * 0.3,
//           featherRadius: 18,
//           rotation: i * 0.15,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.green.withOpacity(0.3),
//               Colors.teal.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generatePrismEffectFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final angle = i * 2 * math.pi / imageCount;
//       final x = 350 + 90 * math.cos(angle) + i * 15;
//       final y = 250 + 90 * math.sin(angle);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(center: Offset(x, y), width: 100, height: 130),
//           blendMode: BlendMode.difference,
//           opacity: 0.7,
//           cornerRadius: 8,
//           featherRadius: 12,
//           rotation: angle,
//           tintColor: HSVColor.fromAHSV(
//             1.0,
//             i * 360.0 / imageCount,
//             0.7,
//             0.9,
//           ).toColor(),
//           seamlessGradient: LinearGradient(
//             colors: [
//               HSVColor.fromAHSV(
//                 0.3,
//                 i * 360.0 / imageCount,
//                 0.8,
//                 1.0,
//               ).toColor(),
//               Colors.transparent,
//             ],
//             stops: [0.3, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateSunlightGlowFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final center = Offset(350, 250);
//
//     for (int i = 0; i < imageCount; i++) {
//       final layer = i ~/ 4;
//       final posInLayer = i % 4;
//       final angle = posInLayer * math.pi / 2 + layer * math.pi / 8;
//       final radius = layer == 0 ? 40 : 80 + layer * 50;
//
//       final x = center.dx + radius * math.cos(angle);
//       final y = center.dy + radius * math.sin(angle);
//       final size = layer == 0 ? 140.0 : 120.0 - layer * 15;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: layer == 0 ? BlendMode.srcOver : BlendMode.screen,
//           opacity: layer == 0 ? 1.0 : 0.8 - layer * 0.08,
//           cornerRadius: size * 0.15,
//           featherRadius: 25,
//           hasLightEffect: true,
//           rotation: angle,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             colors: [
//               Colors.yellow.withOpacity(layer == 0 ? 0.1 : 0.25),
//               Colors.orange.withOpacity(0.15),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateOverlappingSeamlessGridFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     final positions = [
//       {'x': 50.0, 'y': 50.0, 'w': 180.0, 'h': 140.0, 'z': 1},
//       {'x': 150.0, 'y': 30.0, 'w': 160.0, 'h': 150.0, 'z': 2},
//       {'x': 250.0, 'y': 60.0, 'w': 170.0, 'h': 130.0, 'z': 1},
//       {'x': 350.0, 'y': 40.0, 'w': 150.0, 'h': 140.0, 'z': 3},
//
//       {'x': 30.0, 'y': 160.0, 'w': 190.0, 'h': 120.0, 'z': 2},
//       {
//         'x': 140.0,
//         'y': 140.0,
//         'w': 180.0,
//         'h': 140.0,
//         'z': 4,
//       }, // Center dominant
//       {'x': 260.0, 'y': 150.0, 'w': 170.0, 'h': 130.0, 'z': 2},
//       {'x': 370.0, 'y': 170.0, 'w': 160.0, 'h': 120.0, 'z': 1},
//
//       {'x': 60.0, 'y': 250.0, 'w': 170.0, 'h': 130.0, 'z': 1},
//       {'x': 160.0, 'y': 270.0, 'w': 180.0, 'h': 120.0, 'z': 2},
//       {'x': 280.0, 'y': 260.0, 'w': 160.0, 'h': 140.0, 'z': 1},
//       {'x': 380.0, 'y': 280.0, 'w': 150.0, 'h': 120.0, 'z': 3},
//     ];
//
//     for (int i = 0; i < imageCount && i < positions.length; i++) {
//       final pos = positions[i];
//       final zIndex = pos['z'] as int;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(
//             (pos['x']!).toDouble(),
//             (pos['y']!).toDouble(),
//             (pos['w']!).toDouble(),
//             (pos['h']!).toDouble(),
//           ),
//           blendMode: zIndex > 2 ? BlendMode.softLight : BlendMode.multiply,
//           opacity: 0.85 + (zIndex * 0.05),
//           cornerRadius: 15 + (zIndex * 3),
//           featherRadius:
//               60 + (zIndex * 10), // Heavy feathering for seamless blend
//           rotation: (i % 2 == 0 ? 1 : -1) * 0.02,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.95,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 50,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 2.0, // Extended radius for better blending
//             colors: [
//               Colors.transparent,
//               Colors.orange.withOpacity(0.15),
//               Colors.pink.withOpacity(0.12),
//               Colors.purple.withOpacity(0.08),
//               Colors.blue.withOpacity(0.05),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateArtisticSeamlessBlendFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     final artisticPositions = [
//       {
//         'x': 120.0,
//         'y': 80.0,
//         'w': 200.0,
//         'h': 160.0,
//         'z': 4,
//         'blend': 'screen',
//       },
//       {
//         'x': 200.0,
//         'y': 140.0,
//         'w': 180.0,
//         'h': 140.0,
//         'z': 3,
//         'blend': 'overlay',
//       },
//       {
//         'x': 40.0,
//         'y': 40.0,
//         'w': 160.0,
//         'h': 120.0,
//         'z': 2,
//         'blend': 'multiply',
//       },
//       {
//         'x': 300.0,
//         'y': 60.0,
//         'w': 150.0,
//         'h': 130.0,
//         'z': 2,
//         'blend': 'softLight',
//       },
//       {
//         'x': 60.0,
//         'y': 180.0,
//         'w': 140.0,
//         'h': 110.0,
//         'z': 1,
//         'blend': 'colorDodge',
//       },
//       {
//         'x': 320.0,
//         'y': 200.0,
//         'w': 150.0,
//         'h': 120.0,
//         'z': 1,
//         'blend': 'luminosity',
//       },
//       {
//         'x': 80.0,
//         'y': 300.0,
//         'w': 120.0,
//         'h': 100.0,
//         'z': 2,
//         'blend': 'screen',
//       },
//       {
//         'x': 250.0,
//         'y': 320.0,
//         'w': 130.0,
//         'h': 90.0,
//         'z': 1,
//         'blend': 'overlay',
//       },
//       {
//         'x': 400.0,
//         'y': 300.0,
//         'w': 110.0,
//         'h': 100.0,
//         'z': 3,
//         'blend': 'multiply',
//       },
//       {
//         'x': 180.0,
//         'y': 20.0,
//         'w': 100.0,
//         'h': 80.0,
//         'z': 1,
//         'blend': 'softLight',
//       },
//       {
//         'x': 20.0,
//         'y': 280.0,
//         'w': 90.0,
//         'h': 110.0,
//         'z': 2,
//         'blend': 'colorDodge',
//       },
//       {
//         'x': 450.0,
//         'y': 150.0,
//         'w': 80.0,
//         'h': 100.0,
//         'z': 1,
//         'blend': 'luminosity',
//       },
//     ];
//
//     for (int i = 0; i < imageCount && i < artisticPositions.length; i++) {
//       final pos = artisticPositions[i];
//       final zIndex = pos['z'] as int;
//       final blendType = pos['blend'] as String;
//
//       BlendMode blendMode;
//       switch (blendType) {
//         case 'screen':
//           blendMode = BlendMode.screen;
//           break;
//         case 'overlay':
//           blendMode = BlendMode.overlay;
//           break;
//         case 'multiply':
//           blendMode = BlendMode.multiply;
//           break;
//         case 'softLight':
//           blendMode = BlendMode.softLight;
//           break;
//         case 'colorDodge':
//           blendMode = BlendMode.colorDodge;
//           break;
//         case 'luminosity':
//           blendMode = BlendMode.luminosity;
//           break;
//         default:
//           blendMode = BlendMode.softLight;
//       }
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(
//             (pos['x']! as num).toDouble(),
//             (pos['y']! as num).toDouble(),
//             (pos['w']! as num).toDouble(),
//             (pos['h']! as num).toDouble(),
//           ),
//           blendMode: blendMode,
//           opacity: 0.80 + (zIndex * 0.05),
//           cornerRadius: 20 + (i % 3) * 5,
//           featherRadius: 70 + (zIndex * 15), // Very heavy feathering
//           rotation: math.sin(i * math.pi / 4) * 0.05,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.98, // Maximum softness
//           hasGradientOverlay: true,
//           edgeBlendRadius: 60,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(i * math.pi / 6) * 0.3,
//               math.cos(i * math.pi / 6) * 0.3,
//             ),
//             radius: 2.5, // Very extended radius
//             colors: [
//               Colors.transparent,
//               _getArtisticColor(i).withOpacity(0.20),
//               _getArtisticColor(i + 1).withOpacity(0.15),
//               _getArtisticColor(i + 2).withOpacity(0.10),
//               _getArtisticColor(i + 3).withOpacity(0.05),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.15, 0.35, 0.55, 0.75, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateDreamyFloatingBlendFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 300.0;
//     final centerY = 200.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final angle = i * 2 * math.pi / imageCount + (i * 0.5);
//       final radiusX = 80 + (i % 3) * 50 + math.sin(i * math.pi / 3) * 30;
//       final radiusY = 60 + (i % 2) * 40 + math.cos(i * math.pi / 4) * 25;
//
//       final x = centerX + radiusX * math.cos(angle);
//       final y = centerY + radiusY * math.sin(angle);
//       final size = 120.0 + math.sin(i * math.pi / 2) * 40;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size * 0.9,
//           ),
//           blendMode: i % 3 == 0
//               ? BlendMode.screen
//               : (i % 3 == 1 ? BlendMode.overlay : BlendMode.softLight),
//           opacity: 0.75 + (i % 3) * 0.08,
//           cornerRadius: size * 0.3,
//           featherRadius: 80 + (i % 4) * 20,
//           rotation: angle + (i * 0.1),
//           useAdvancedMasking: true,
//           blendShape: BlendShape.elliptical,
//           maskSoftness: 0.95,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 70,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 2.2,
//             colors: [
//               Colors.transparent,
//               Colors.blue.withOpacity(0.18),
//               Colors.purple.withOpacity(0.15),
//               Colors.pink.withOpacity(0.12),
//               Colors.orange.withOpacity(0.08),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateMagazineSeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     final magazinePositions = [
//       {'x': 50.0, 'y': 30.0, 'w': 220.0, 'h': 160.0, 'z': 3},
//       {'x': 200.0, 'y': 100.0, 'w': 200.0, 'h': 140.0, 'z': 4},
//       {'x': 320.0, 'y': 60.0, 'w': 180.0, 'h': 150.0, 'z': 2},
//       {'x': 20.0, 'y': 170.0, 'w': 150.0, 'h': 120.0, 'z': 2},
//       {'x': 130.0, 'y': 220.0, 'w': 160.0, 'h': 110.0, 'z': 1},
//       {'x': 250.0, 'y': 240.0, 'w': 140.0, 'h': 100.0, 'z': 3},
//       {'x': 350.0, 'y': 200.0, 'w': 150.0, 'h': 120.0, 'z': 1},
//       {'x': 80.0, 'y': 300.0, 'w': 120.0, 'h': 80.0, 'z': 2},
//       {'x': 220.0, 'y': 320.0, 'w': 100.0, 'h': 90.0, 'z': 1},
//       {'x': 340.0, 'y': 310.0, 'w': 110.0, 'h': 85.0, 'z': 2},
//       {'x': 450.0, 'y': 280.0, 'w': 90.0, 'h': 100.0, 'z': 1},
//       {'x': 480.0, 'y': 120.0, 'w': 80.0, 'h': 80.0, 'z': 1},
//     ];
//
//     for (int i = 0; i < imageCount && i < magazinePositions.length; i++) {
//       final pos = magazinePositions[i];
//       final zIndex = pos['z'] as int;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(
//             (pos['x']!).toDouble(),
//             (pos['y']!).toDouble(),
//             (pos['w']!).toDouble(),
//             (pos['h']!).toDouble(),
//           ),
//           blendMode: zIndex > 2 ? BlendMode.overlay : BlendMode.multiply,
//           opacity: 0.82 + (zIndex * 0.04),
//           cornerRadius: 12 + (zIndex * 4),
//           featherRadius: 55 + (zIndex * 12),
//           rotation: (i % 3 - 1) * 0.03,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.92,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 45,
//           seamlessGradient: LinearGradient(
//             begin: _getRandomAlignment(i),
//             end: _getRandomAlignment(i + 3),
//             colors: [
//               Colors.transparent,
//               Colors.indigo.withOpacity(0.12),
//               Colors.purple.withOpacity(0.10),
//               Colors.pink.withOpacity(0.08),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.25, 0.5, 0.75, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateOrganicFlowSeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final t = i / imageCount.toDouble();
//       final flowAngle1 = t * 4 * math.pi;
//       final flowAngle2 = t * 6 * math.pi + math.pi / 3;
//
//       final x = 300 + 120 * math.sin(flowAngle1) + 60 * math.cos(flowAngle2);
//       final y = 200 + 80 * math.cos(flowAngle1) + 40 * math.sin(flowAngle2);
//       final size = 100 + 50 * math.sin(t * 8 * math.pi);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size * 1.1,
//           ),
//           blendMode: _getFlowBlendMode(i),
//           opacity: 0.78 + math.sin(t * 4 * math.pi) * 0.15,
//           cornerRadius: size * 0.4,
//           featherRadius: 75 + (i % 4) * 18,
//           rotation: flowAngle1 * 0.1,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.96,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 65,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(flowAngle1) * 0.4,
//               math.cos(flowAngle2) * 0.4,
//             ),
//             radius: 2.0,
//             colors: [
//               Colors.transparent,
//               _getFlowColor(i).withOpacity(0.16),
//               _getFlowColor(i + 1).withOpacity(0.12),
//               _getFlowColor(i + 2).withOpacity(0.08),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateTrueSeamlessLayeredFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final canvasWidth = 600.0;
//     final canvasHeight = 400.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final offsetX = math.sin(i * math.pi / 6) * 30; // Slight random offset
//       final offsetY = math.cos(i * math.pi / 4) * 20;
//       final scaleVariation =
//           0.85 + (math.sin(i * math.pi / 3) * 0.25); // 60-110% scale
//       final rotation = (math.sin(i * math.pi / 8) * 0.1); // Slight rotation
//
//       final imageWidth = canvasWidth * scaleVariation;
//       final imageHeight = canvasHeight * scaleVariation;
//       final x = (canvasWidth - imageWidth) / 2 + offsetX;
//       final y = (canvasHeight - imageHeight) / 2 + offsetY;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, imageWidth, imageHeight),
//           blendMode: _getSeamlessBlendMode(i),
//           opacity: 0.25 + (math.sin(i * math.pi / 4) * 0.15), // 10-40% opacity
//           cornerRadius: 0, // No borders/corners
//           featherRadius: 100 + (i * 5), // Heavy edge feathering
//           rotation: rotation,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.98, // Maximum softness
//           hasGradientOverlay: true,
//           edgeBlendRadius: 80,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(i * math.pi / 5) * 0.3,
//               math.cos(i * math.pi / 5) * 0.3,
//             ),
//             radius: 2.5,
//             colors: [
//               Colors.transparent,
//               Colors.transparent,
//               Colors.white.withOpacity(0.03), // Very subtle overlay
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateArtisticDreamlikeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 300.0;
//     final centerY = 200.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final angle = i * 2 * math.pi / imageCount;
//       final radiusX = 40 + math.sin(i * math.pi / 3) * 60;
//       final radiusY = 30 + math.cos(i * math.pi / 4) * 40;
//
//       final x = centerX + radiusX * math.cos(angle) - 200;
//       final y = centerY + radiusY * math.sin(angle) - 150;
//
//       final width = 400 + math.sin(i * math.pi / 2) * 100;
//       final height = 300 + math.cos(i * math.pi / 3) * 80;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, width, height),
//           blendMode: _getArtisticBlendMode(i),
//           opacity: 0.20 + (i % 3) * 0.08, // 20-36% opacity range
//           cornerRadius: 0,
//           featherRadius: 120 + (i * 8), // Very heavy feathering
//           rotation: angle * 0.08 + (i * 0.05),
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.99,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 90,
//           seamlessGradient: RadialGradient(
//             center: Alignment(math.sin(angle) * 0.4, math.cos(angle) * 0.4),
//             radius: 3.0,
//             colors: [
//               Colors.transparent,
//               _getHarmoniousColor(i).withOpacity(0.08),
//               _getHarmoniousColor(i + 2).withOpacity(0.05),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateFlowingWatercolorFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final t = i / imageCount.toDouble();
//       final flowX = 300 +
//           150 * math.sin(t * 4 * math.pi) +
//           80 * math.cos(t * 6 * math.pi);
//       final flowY = 200 +
//           100 * math.cos(t * 3 * math.pi) +
//           60 * math.sin(t * 8 * math.pi);
//
//       final size = 350 + 100 * math.sin(t * 5 * math.pi);
//       final x = flowX - size / 2;
//       final y = flowY - size / 2;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, size, size * 0.9),
//           blendMode: _getWatercolorBlendMode(i),
//           opacity: 0.18 + math.sin(t * 6 * math.pi) * 0.12, // 6-30% opacity
//           cornerRadius: 0,
//           featherRadius: 150 + (i * 10),
//           rotation: t * 2 * math.pi * 0.1,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.99,
//           hasGradientOverlay: true,
//           edgeBlendRadius: 100,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(t * 8 * math.pi) * 0.5,
//               math.cos(t * 6 * math.pi) * 0.5,
//             ),
//             radius: 2.8,
//             colors: [
//               Colors.transparent,
//               _getWatercolorColor(i).withOpacity(0.06),
//               _getWatercolorColor(i + 1).withOpacity(0.04),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateEtherealMistFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final layer = i / 4;
//       final posInLayer = i % 4;
//
//       final centerX =
//           300 + (layer * 20) + math.sin(posInLayer * math.pi / 2) * 80;
//       final centerY =
//           200 + (layer * 15) + math.cos(posInLayer * math.pi / 3) * 60;
//
//       final size = 420 - (layer * 30) + math.sin(i * math.pi / 4) * 50;
//       final x = centerX - size / 2;
//       final y = centerY - size / 2;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, size, size),
//           blendMode: _getMistBlendMode(i),
//           opacity: 0.15 + (4 - layer) * 0.05, // Deeper layers more transparent
//           cornerRadius: 0,
//           featherRadius: 180 + (layer * 20),
//           rotation: (i * 0.08) + math.sin(layer * math.pi) * 0.05,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.995, // Maximum softness
//           hasGradientOverlay: true,
//           edgeBlendRadius: 120,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(i * math.pi / 7) * 0.6,
//               math.cos(i * math.pi / 7) * 0.6,
//             ),
//             radius: 3.5,
//             colors: [
//               Colors.transparent,
//               _getMistColor(i).withOpacity(0.04),
//               _getMistColor(i + 1).withOpacity(0.02),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 0.9, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generatePoeticOverlayFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final emotionalAngle = i * 1.618 * math.pi; // Golden ratio distribution
//       final depth = (i % 4) + 1;
//
//       final x = 300 + (120 / depth) * math.cos(emotionalAngle) - 250;
//       final y = 200 + (80 / depth) * math.sin(emotionalAngle) - 180;
//
//       final width = 500 + math.sin(i * math.pi / 3) * 100;
//       final height = 360 + math.cos(i * math.pi / 4) * 80;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, width, height),
//           blendMode: _getPoeticBlendMode(i),
//           opacity: 0.22 + (depth % 2) * 0.08, // Varied opacity for depth
//           cornerRadius: 0,
//           featherRadius: 200 + (depth * 15), // Extreme feathering
//           rotation: emotionalAngle * 0.03,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.organic,
//           maskSoftness: 0.997, // Near-maximum softness
//           hasGradientOverlay: true,
//           edgeBlendRadius: 140,
//           seamlessGradient: RadialGradient(
//             center: Alignment(
//               math.sin(emotionalAngle * 0.5) * 0.7,
//               math.cos(emotionalAngle * 0.5) * 0.7,
//             ),
//             radius: 4.0,
//             colors: [
//               Colors.transparent,
//               _getPoeticColor(i).withOpacity(0.05),
//               _getPoeticColor(i + 3).withOpacity(0.03),
//               _getPoeticColor(i + 6).withOpacity(0.02),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   BlendMode _getSeamlessBlendMode(int index) {
//     final modes = [
//       BlendMode.softLight,
//       BlendMode.overlay,
//       BlendMode.multiply,
//       BlendMode.screen,
//       BlendMode.colorDodge,
//       BlendMode.luminosity,
//       BlendMode.colorBurn,
//       BlendMode.hardLight,
//     ];
//     return modes[index % modes.length];
//   }
//
//   BlendMode _getArtisticBlendMode(int index) {
//     final modes = [
//       BlendMode.overlay,
//       BlendMode.softLight,
//       BlendMode.screen,
//       BlendMode.multiply,
//       BlendMode.colorDodge,
//       BlendMode.luminosity,
//     ];
//     return modes[index % modes.length];
//   }
//
//   BlendMode _getWatercolorBlendMode(int index) {
//     final modes = [
//       BlendMode.multiply,
//       BlendMode.overlay,
//       BlendMode.softLight,
//       BlendMode.colorBurn,
//       BlendMode.darken,
//       BlendMode.screen,
//     ];
//     return modes[index % modes.length];
//   }
//
//   BlendMode _getMistBlendMode(int index) {
//     final modes = [
//       BlendMode.screen,
//       BlendMode.softLight,
//       BlendMode.overlay,
//       BlendMode.lighten,
//       BlendMode.colorDodge,
//       BlendMode.plus,
//     ];
//     return modes[index % modes.length];
//   }
//
//   BlendMode _getPoeticBlendMode(int index) {
//     final modes = [
//       BlendMode.softLight,
//       BlendMode.overlay,
//       BlendMode.multiply,
//       BlendMode.screen,
//       BlendMode.luminosity,
//       BlendMode.color,
//     ];
//     return modes[index % modes.length];
//   }
//
//   Color _getHarmoniousColor(int index) {
//     final colors = [
//       Colors.deepPurple,
//       Colors.indigo,
//       Colors.blue,
//       Colors.teal,
//       Colors.purple,
//       Colors.pink,
//       Colors.orange,
//       Colors.amber,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getWatercolorColor(int index) {
//     final colors = [
//       Colors.blue,
//       Colors.purple,
//       Colors.teal,
//       Colors.indigo,
//       Colors.cyan,
//       Colors.lightBlue,
//       Colors.deepPurple,
//       Colors.blueGrey,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getMistColor(int index) {
//     final colors = [
//       Colors.white,
//       Colors.lightBlue,
//       Colors.cyan,
//       Colors.grey,
//       Colors.blueGrey,
//       Colors.grey,
//       Colors.blue,
//       Colors.indigo,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Color _getPoeticColor(int index) {
//     final colors = [
//       Colors.deepOrange,
//       Colors.purple,
//       Colors.indigo,
//       Colors.teal,
//       Colors.pink,
//       Colors.amber,
//       Colors.deepPurple,
//       Colors.blue,
//       Colors.orange,
//       Colors.red,
//       Colors.cyan,
//       Colors.green,
//     ];
//     return colors[index % colors.length];
//   }
//
//   Alignment _getRandomAlignment(int seed) {
//     final alignments = [
//       Alignment.topLeft,
//       Alignment.topRight,
//       Alignment.bottomLeft,
//       Alignment.bottomRight,
//       Alignment.centerLeft,
//       Alignment.centerRight,
//       Alignment.topCenter,
//       Alignment.bottomCenter,
//     ];
//     return alignments[seed % alignments.length];
//   }
//
//   BlendMode _getFlowBlendMode(int index) {
//     final blendModes = [
//       BlendMode.softLight,
//       BlendMode.overlay,
//       BlendMode.screen,
//       BlendMode.multiply,
//       BlendMode.colorDodge,
//       BlendMode.luminosity,
//     ];
//     return blendModes[index % blendModes.length];
//   }
//
//   Color _getFlowColor(int index) {
//     final colors = [
//       Colors.deepPurple,
//       Colors.indigo,
//       Colors.blue,
//       Colors.teal,
//       Colors.green,
//       Colors.lime,
//       Colors.yellow,
//       Colors.orange,
//       Colors.red,
//       Colors.pink,
//       Colors.purple,
//       Colors.cyan,
//     ];
//     return colors[index % colors.length];
//   }
//
//   List<BlendFrame> _generatePerfectGrid4x3SeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final cellWidth = 120.0;
//     final cellHeight = 90.0;
//     final spacing = 0.0; // No gaps like in your reference
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final x = col * cellWidth;
//       final y = row * cellHeight;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, cellWidth, cellHeight),
//           blendMode: BlendMode.srcOver, // Clear visibility
//           opacity: 0.85, // High opacity for visibility
//           cornerRadius: 0, // No rounded corners
//           featherRadius: 15, // Subtle edge softening only
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.7, // Moderate softness
//           hasGradientOverlay: false, // No overlay to keep images clear
//           edgeBlendRadius: 10, // Minimal edge blending
//           seamlessGradient: LinearGradient(
//             begin: Alignment.center,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.transparent,
//               Colors.white.withOpacity(0.05), // Very subtle overlay
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateHorizontalStripsSeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     const cols = 4;
//     const rows = 3;
//     final stripWidth = 120.0;
//     final stripHeight = 40.0; // Horizontal strips
//     final verticalSpacing = 50.0; // Space between rows
//
//     for (int i = 0; i < imageCount && i < 12; i++) {
//       final col = i % cols;
//       final row = i ~/ cols;
//       final x = col * stripWidth;
//       final y = row * verticalSpacing;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x, y, stripWidth, stripHeight),
//           blendMode: BlendMode.srcOver,
//           opacity: 0.90, // Very high opacity
//           cornerRadius: 0,
//           featherRadius: 12,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.6,
//           hasGradientOverlay: false,
//           edgeBlendRadius: 8,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//             colors: [
//               Colors.transparent,
//               Colors.blue.withOpacity(0.03),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateMixedCellSeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     final cellDefinitions = [
//       {'x': 0.0, 'y': 0.0, 'w': 120.0, 'h': 90.0}, // Top-left
//       {'x': 120.0, 'y': 0.0, 'w': 120.0, 'h': 90.0}, // Top row
//       {'x': 240.0, 'y': 0.0, 'w': 80.0, 'h': 90.0}, // Top row smaller
//       {'x': 320.0, 'y': 0.0, 'w': 160.0, 'h': 140.0}, // Top-right large
//
//       {'x': 0.0, 'y': 90.0, 'w': 80.0, 'h': 100.0}, // Middle-left
//       {'x': 80.0, 'y': 90.0, 'w': 160.0, 'h': 100.0}, // Middle center large
//       {'x': 240.0, 'y': 90.0, 'w': 80.0, 'h': 50.0}, // Middle small
//       {'x': 240.0, 'y': 140.0, 'w': 80.0, 'h': 50.0}, // Middle small 2
//
//       {'x': 0.0, 'y': 190.0, 'w': 120.0, 'h': 80.0}, // Bottom row
//       {'x': 120.0, 'y': 190.0, 'w': 120.0, 'h': 80.0}, // Bottom row
//       {'x': 240.0, 'y': 190.0, 'w': 120.0, 'h': 80.0}, // Bottom row
//       {'x': 360.0, 'y': 190.0, 'w': 120.0, 'h': 80.0}, // Bottom row
//     ];
//
//     for (int i = 0; i < imageCount && i < cellDefinitions.length; i++) {
//       final cell = cellDefinitions[i];
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(
//             (cell['x']! as num).toDouble(),
//             (cell['y']! as num).toDouble(),
//             (cell['w']! as num).toDouble(),
//             (cell['h']! as num).toDouble(),
//           ),
//           blendMode: BlendMode.srcOver,
//           opacity: 0.88,
//           cornerRadius: 0,
//           featherRadius: 10,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.5,
//           hasGradientOverlay: false,
//           edgeBlendRadius: 6,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.2,
//             colors: [
//               Colors.transparent,
//               Colors.purple.withOpacity(0.04),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateLargeCenterSeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     frames.add(
//       BlendFrame(
//         rect: Rect.fromLTWH(120, 60, 240, 160),
//         blendMode: BlendMode.srcOver,
//         opacity: 0.95, // Dominant center image
//         cornerRadius: 0,
//         featherRadius: 8,
//         useAdvancedMasking: true,
//         blendShape: BlendShape.rectangular,
//         maskSoftness: 0.3,
//         hasGradientOverlay: false,
//         edgeBlendRadius: 5,
//       ),
//     );
//
//     final surroundingCells = [
//       {'x': 0.0, 'y': 0.0, 'w': 120.0, 'h': 60.0}, // Top-left
//       {'x': 360.0, 'y': 0.0, 'w': 120.0, 'h': 60.0}, // Top-right
//       {'x': 0.0, 'y': 60.0, 'w': 120.0, 'h': 80.0}, // Left
//       {'x': 360.0, 'y': 60.0, 'w': 120.0, 'h': 80.0}, // Right
//       {'x': 0.0, 'y': 140.0, 'w': 120.0, 'h': 80.0}, // Left-bottom
//       {'x': 360.0, 'y': 140.0, 'w': 120.0, 'h': 80.0}, // Right-bottom
//       {'x': 0.0, 'y': 220.0, 'w': 80.0, 'h': 60.0}, // Bottom small
//       {'x': 80.0, 'y': 220.0, 'w': 80.0, 'h': 60.0}, // Bottom small
//       {'x': 280.0, 'y': 220.0, 'w': 80.0, 'h': 60.0}, // Bottom small
//       {'x': 360.0, 'y': 220.0, 'w': 80.0, 'h': 60.0}, // Bottom small
//       {'x': 400.0, 'y': 220.0, 'w': 80.0, 'h': 60.0}, // Bottom small
//     ];
//
//     for (int i = 1; i < imageCount && i <= surroundingCells.length; i++) {
//       final cell = surroundingCells[i - 1];
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(
//             (cell['x']! as num).toDouble(),
//             (cell['y']! as num).toDouble(),
//             (cell['w']! as num).toDouble(),
//             (cell['h']! as num).toDouble(),
//           ),
//           blendMode: BlendMode.srcOver,
//           opacity: 0.85,
//           cornerRadius: 0,
//           featherRadius: 8,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.4,
//           hasGradientOverlay: false,
//           edgeBlendRadius: 4,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.transparent,
//               Colors.yellow.withOpacity(0.02),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateComplexMosaicSeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     final mosaicCells = [
//       {'x': 0.0, 'y': 0.0, 'w': 80.0, 'h': 120.0},
//       {'x': 0.0, 'y': 120.0, 'w': 80.0, 'h': 80.0},
//       {'x': 0.0, 'y': 200.0, 'w': 80.0, 'h': 80.0},
//       {'x': 80.0, 'y': 0.0, 'w': 60.0, 'h': 80.0},
//       {'x': 80.0, 'y': 80.0, 'w': 60.0, 'h': 60.0},
//       {'x': 80.0, 'y': 140.0, 'w': 60.0, 'h': 60.0},
//       {'x': 80.0, 'y': 200.0, 'w': 60.0, 'h': 80.0},
//       {'x': 140.0, 'y': 0.0, 'w': 120.0, 'h': 120.0},
//       {'x': 140.0, 'y': 120.0, 'w': 120.0, 'h': 80.0},
//       {'x': 140.0, 'y': 200.0, 'w': 120.0, 'h': 80.0},
//       {'x': 260.0, 'y': 0.0, 'w': 80.0, 'h': 140.0},
//       {'x': 260.0, 'y': 140.0, 'w': 80.0, 'h': 140.0},
//     ];
//
//     for (int i = 0; i < imageCount && i < mosaicCells.length; i++) {
//       final cell = mosaicCells[i];
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(
//             (cell['x']! as num).toDouble(),
//             (cell['y']! as num).toDouble(),
//             (cell['w']! as num).toDouble(),
//             (cell['h']! as num).toDouble(),
//           ),
//           blendMode: BlendMode.srcOver,
//           opacity: 0.90,
//           cornerRadius: 0,
//           featherRadius: 6,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.4,
//           hasGradientOverlay: false,
//           edgeBlendRadius: 3,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.transparent,
//               Colors.teal.withOpacity(0.03),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateCenterDominantSeamlessFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     frames.add(
//       BlendFrame(
//         rect: Rect.fromLTWH(100, 80, 200, 140),
//         blendMode: BlendMode.srcOver,
//         opacity: 0.95,
//         cornerRadius: 0,
//         featherRadius: 8,
//         useAdvancedMasking: true,
//         blendShape: BlendShape.rectangular,
//         maskSoftness: 0.3,
//         hasGradientOverlay: false,
//         edgeBlendRadius: 4,
//       ),
//     );
//
//     final borderCells = [
//       {'x': 0.0, 'y': 0.0, 'w': 60.0, 'h': 80.0},
//       {'x': 60.0, 'y': 0.0, 'w': 60.0, 'h': 80.0},
//       {'x': 280.0, 'y': 0.0, 'w': 60.0, 'h': 80.0},
//       {'x': 340.0, 'y': 0.0, 'w': 60.0, 'h': 80.0},
//       {'x': 0.0, 'y': 80.0, 'w': 100.0, 'h': 70.0},
//       {'x': 300.0, 'y': 80.0, 'w': 100.0, 'h': 70.0},
//       {'x': 0.0, 'y': 150.0, 'w': 100.0, 'h': 70.0},
//       {'x': 300.0, 'y': 150.0, 'w': 100.0, 'h': 70.0},
//       {'x': 0.0, 'y': 220.0, 'w': 80.0, 'h': 60.0},
//       {'x': 80.0, 'y': 220.0, 'w': 80.0, 'h': 60.0},
//       {'x': 240.0, 'y': 220.0, 'w': 80.0, 'h': 60.0},
//     ];
//
//     for (int i = 1; i < imageCount && i <= borderCells.length; i++) {
//       final cell = borderCells[i - 1];
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(
//             (cell['x']! as num).toDouble(),
//             (cell['y']! as num).toDouble(),
//             (cell['w']! as num).toDouble(),
//             (cell['h']! as num).toDouble(),
//           ),
//           blendMode: BlendMode.srcOver,
//           opacity: 0.85,
//           cornerRadius: 0,
//           featherRadius: 8,
//           useAdvancedMasking: true,
//           blendShape: BlendShape.rectangular,
//           maskSoftness: 0.4,
//           hasGradientOverlay: false,
//           edgeBlendRadius: 4,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.transparent,
//               Colors.orange.withOpacity(0.02),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateFadeTransitionFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final progress = i / (imageCount - 1);
//       final x = 80 + progress * 420;
//       final y = 180 + 40 * math.sin(progress * math.pi);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(center: Offset(x, y), width: 120, height: 120),
//           blendMode: BlendMode.srcOver,
//           opacity: 1.0 - progress * 0.2,
//           cornerRadius: 15,
//           featherRadius: 15 + progress * 12,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//             colors: [
//               Colors.white.withOpacity(1.0 - progress * 0.4),
//               Colors.transparent,
//             ],
//             stops: [0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateColorHarmonyFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final hue = i * 360.0 / imageCount;
//       final angle = i * 2 * math.pi / imageCount;
//       final x = 350 + 100 * math.cos(angle);
//       final y = 250 + 100 * math.sin(angle);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(center: Offset(x, y), width: 110, height: 110),
//           blendMode: BlendMode.color,
//           opacity: 0.8,
//           cornerRadius: 55,
//           featherRadius: 20,
//           tintColor: HSVColor.fromAHSV(0.3, hue, 0.7, 1.0).toColor(),
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             colors: [
//               HSVColor.fromAHSV(0.2, hue, 0.8, 1.0).toColor(),
//               Colors.transparent,
//             ],
//             stops: [0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateArtisticBlendFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final x = 120 + (i % 3) * 160 + (i % 2) * 25;
//       final y = 120 + (i ~/ 3) * 130 + (i % 3) * 15;
//       final rotation = (i % 2 == 0 ? 0.08 : -0.08) + (i * 0.04);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x.toDouble(), y.toDouble()),
//             width: 130.0,
//             height: 130.0,
//           ),
//           blendMode: BlendMode.overlay,
//           opacity: 0.85,
//           cornerRadius: 25,
//           featherRadius: 25,
//           rotation: rotation,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.deepOrange.withOpacity(0.3),
//               Colors.red.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.5, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateMagazineStyleFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final col = i % 3;
//       final row = i ~/ 3;
//       final x = 70 + col * 180;
//       final y = 70 + row * 150;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromLTWH(x.toDouble(), y.toDouble(), 170.0, 140.0),
//           blendMode: BlendMode.srcOver,
//           opacity: 1.0,
//           cornerRadius: 10,
//           featherRadius: 4,
//           seamlessGradient: LinearGradient(
//             colors: [Colors.blue.withOpacity(0.08), Colors.transparent],
//             stops: [0.8, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateSeamlessGradientFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 350.0;
//     final centerY = 250.0;
//
//     if (imageCount >= 8) {
//       final cols = math.sqrt(imageCount).ceil();
//       final rows = (imageCount / cols).ceil();
//       final overlap = 0.5;
//
//       for (int i = 0; i < imageCount; i++) {
//         final col = i % cols;
//         final row = i ~/ cols;
//         final baseSize = 150.0;
//         final x = 120 + col * baseSize * (1 - overlap);
//         final y = 100 + row * baseSize * (1 - overlap);
//
//         frames.add(
//           BlendFrame(
//             rect: Rect.fromCenter(
//               center: Offset(x, y),
//               width: baseSize,
//               height: baseSize,
//             ),
//             blendMode: BlendMode.softLight,
//             opacity: 0.9 - (i * 0.015),
//             cornerRadius: baseSize * 0.25,
//             featherRadius: 35,
//             seamlessGradient: RadialGradient(
//               center: Alignment.center,
//               radius: 1.1,
//               colors: [
//                 Colors.deepPurple.withOpacity(0.4),
//                 Colors.indigo.withOpacity(0.3),
//                 Colors.purple.withOpacity(0.2),
//                 Colors.transparent,
//               ],
//               stops: [0.0, 0.3, 0.6, 1.0],
//             ),
//           ),
//         );
//       }
//     } else {
//       for (int i = 0; i < imageCount; i++) {
//         final angle = i * 2 * math.pi / imageCount;
//         final radius = 70 + i * 20;
//         final x = centerX + radius * math.cos(angle);
//         final y = centerY + radius * math.sin(angle);
//
//         frames.add(
//           BlendFrame(
//             rect: Rect.fromCenter(
//               center: Offset(x, y),
//               width: 140,
//               height: 140,
//             ),
//             blendMode: BlendMode.overlay,
//             opacity: 0.85,
//             cornerRadius: 70,
//             featherRadius: 30,
//             seamlessGradient: RadialGradient(
//               center: Alignment.center,
//               radius: 1.0,
//               colors: [Colors.deepPurple.withOpacity(0.3), Colors.transparent],
//               stops: [0.4, 1.0],
//             ),
//           ),
//         );
//       }
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateDreamySoftLightFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final cloudX = 90 + (i % 4) * 130 + (i % 2) * 40;
//       final cloudY = 90 + (i ~/ 4) * 110 + 25 * math.sin(i * math.pi / 3);
//       final size = 150.0 + 15 * math.sin(i * math.pi / 4);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(cloudX.toDouble(), cloudY.toDouble()),
//             width: size,
//             height: size,
//           ),
//           blendMode: BlendMode.screen,
//           opacity: 0.8 - (i * 0.015),
//           cornerRadius: size * 0.4,
//           featherRadius: 40,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.2,
//             colors: [
//               Colors.pinkAccent.withOpacity(0.3),
//               Colors.purpleAccent.withOpacity(0.2),
//               Colors.white.withOpacity(0.1),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateGradientFusedFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 350.0;
//     final centerY = 250.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final angle = i * 2 * math.pi / imageCount;
//       final radius = i == 0 ? 0 : 100;
//       final x = centerX + radius * math.cos(angle);
//       final y = centerY + radius * math.sin(angle);
//       final size = i == 0 ? 180.0 : 120.0;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: i == 0 ? BlendMode.srcOver : BlendMode.multiply,
//           opacity: i == 0 ? 1.0 : 0.8,
//           cornerRadius: size * 0.15,
//           featherRadius: 28,
//           rotation: angle,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.center,
//             end: Alignment(math.cos(angle), math.sin(angle)),
//             colors: [
//               Colors.tealAccent.withOpacity(0.4),
//               Colors.cyanAccent.withOpacity(0.3),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateEtherealBlendFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final floatX = 130 + (i % 3) * 170 + 35 * math.sin(i * math.pi / 2);
//       final floatY = 130 + (i ~/ 3) * 130 + 25 * math.cos(i * math.pi / 3);
//       final rotation = (i % 2 == 0 ? 0.08 : -0.08) + (i * 0.025);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(floatX, floatY),
//             width: 140,
//             height: 140,
//           ),
//           blendMode: BlendMode.luminosity,
//           opacity: 0.85,
//           cornerRadius: 25,
//           featherRadius: 25,
//           rotation: rotation,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.lightBlueAccent.withOpacity(0.3),
//               Colors.indigoAccent.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.3, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateSilkySmoothFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final waveX = 90 + i * 85;
//       final waveY =
//           180 + 65 * math.sin(i * math.pi / 2) + 35 * math.cos(i * math.pi / 3);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(waveX.toDouble(), waveY.toDouble()),
//             width: 130,
//             height: 155,
//           ),
//           blendMode: BlendMode.softLight,
//           opacity: 0.9,
//           cornerRadius: 20,
//           featherRadius: 20,
//           rotation: math.sin(i * math.pi / 4) * 0.12,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.amber.withOpacity(0.4),
//               Colors.deepOrange.withOpacity(0.3),
//               Colors.orange.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateLuminousFlowFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 350.0;
//     final centerY = 250.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final streamAngle = i * 2 * math.pi / imageCount;
//       final flowRadius = 85 + i * 12;
//       final x = centerX + flowRadius * math.cos(streamAngle);
//       final y = centerY + flowRadius * math.sin(streamAngle);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(center: Offset(x, y), width: 120, height: 120),
//           blendMode: BlendMode.colorDodge,
//           opacity: 0.8,
//           cornerRadius: 18,
//           featherRadius: 25,
//           hasLightEffect: true,
//           rotation: streamAngle,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.yellowAccent.withOpacity(0.4),
//               Colors.amberAccent.withOpacity(0.3),
//               Colors.yellow.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateMysticalMergeFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final mysticalAngle = i * 2.2;
//       final spiralRadius = 55 + i * 25;
//       final x = 350 + spiralRadius * math.cos(mysticalAngle);
//       final y = 250 + spiralRadius * math.sin(mysticalAngle);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(center: Offset(x, y), width: 115, height: 115),
//           blendMode: BlendMode.difference,
//           opacity: 0.75,
//           cornerRadius: 57.5,
//           featherRadius: 30,
//           rotation: mysticalAngle,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.1,
//             colors: [
//               Colors.deepPurpleAccent.withOpacity(0.4),
//               Colors.purpleAccent.withOpacity(0.3),
//               Colors.indigo.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateCloudDreamFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final cloudX = 110 + (i % 3) * 150 + 50 * math.sin(i * math.pi / 4);
//       final cloudY = 110 + (i ~/ 3) * 140 + 35 * math.cos(i * math.pi / 5);
//       final cloudSize = 140.0 + 25 * math.sin(i * math.pi / 3);
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(cloudX, cloudY),
//             width: cloudSize,
//             height: cloudSize,
//           ),
//           blendMode: BlendMode.screen,
//           opacity: 0.85,
//           cornerRadius: cloudSize * 0.35,
//           featherRadius: 35,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.2,
//             colors: [
//               Colors.lightBlue.withOpacity(0.3),
//               Colors.white70.withOpacity(0.2),
//               Colors.lightBlueAccent.withOpacity(0.1),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateAuraBurstFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//     final centerX = 350.0;
//     final centerY = 250.0;
//
//     for (int i = 0; i < imageCount; i++) {
//       final burstAngle = i * 2 * math.pi / imageCount;
//       final burstRadius = i == 0 ? 0 : 75 + i * 18;
//       final x = centerX + burstRadius * math.cos(burstAngle);
//       final y = centerY + burstRadius * math.sin(burstAngle);
//       final size = i == 0 ? 160.0 : 110.0;
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(
//             center: Offset(x, y),
//             width: size,
//             height: size,
//           ),
//           blendMode: i == 0 ? BlendMode.srcOver : BlendMode.colorDodge,
//           opacity: i == 0 ? 1.0 : 0.7,
//           cornerRadius: size * 0.08,
//           featherRadius: 20,
//           hasLightEffect: true,
//           rotation: burstAngle,
//           seamlessGradient: RadialGradient(
//             center: Alignment.center,
//             radius: 1.0,
//             colors: [
//               Colors.pinkAccent.withOpacity(0.4),
//               Colors.purpleAccent.withOpacity(0.3),
//               Colors.deepPurple.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   List<BlendFrame> _generateInfiniteBlendFrames(int imageCount) {
//     List<BlendFrame> frames = [];
//
//     for (int i = 0; i < imageCount; i++) {
//       final t = i * 2 * math.pi / imageCount;
//       final scale = 130.0;
//       final x = 350 + scale * math.cos(t) / (1 + math.sin(t) * math.sin(t));
//       final y = 250 +
//           scale * math.sin(t) * math.cos(t) / (1 + math.sin(t) * math.sin(t));
//
//       frames.add(
//         BlendFrame(
//           rect: Rect.fromCenter(center: Offset(x, y), width: 125, height: 125),
//           blendMode: BlendMode.overlay,
//           opacity: 0.85,
//           cornerRadius: 20,
//           featherRadius: 25,
//           rotation: t,
//           seamlessGradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.teal.withOpacity(0.4),
//               Colors.cyan.withOpacity(0.3),
//               Colors.lightBlueAccent.withOpacity(0.2),
//               Colors.transparent,
//             ],
//             stops: [0.0, 0.4, 0.7, 1.0],
//           ),
//         ),
//       );
//     }
//     return frames;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFF1a1a1a),
//       appBar: AppBar(
//         backgroundColor: Color(0xFF2d2d2d),
//         title: Text(
//           'nyota Blend Collage',
//           style: TextStyle(color: Colors.white),
//         ),
//         actions: [
//           Container(
//             margin: EdgeInsets.only(right: 8),
//             padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: Colors.orange.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(15),
//               border: Border.all(color: Colors.orange.withOpacity(0.5)),
//             ),
//             child: Text(
//               '${photos.length}/12',
//               style: TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.orange,
//               ),
//             ),
//           ),
//           IconButton(
//             icon: Icon(Icons.add_photo_alternate, color: Colors.white),
//             onPressed: _pickImages,
//             tooltip: 'Add Images (2-12)',
//           ),
//           IconButton(
//             icon: Icon(Icons.auto_awesome, color: Colors.white),
//             onPressed: _autoChangeLayout,
//             tooltip: 'Auto Change Layout',
//           ),
//           IconButton(
//             icon: Icon(Icons.file_download, color: Colors.white),
//             onPressed: _exportCollage,
//             tooltip: 'Export Collage',
//           ),
//         ],
//       ),
//       body: ResponsiveLayout(
//         child: Column(
//           children: [
//             Expanded(
//               child: FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: LayoutBuilder(
//                   builder: (context, constraints) {
//                     return Row(
//                       children: [
//                         Expanded(
//                           flex: constraints.maxWidth > 800 ? 3 : 2,
//                           child: Container(
//                             margin: EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: backgroundColor,
//                               borderRadius: BorderRadius.circular(20),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black54,
//                                   blurRadius: 25,
//                                   offset: Offset(0, 15),
//                                 ),
//                               ],
//                             ),
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(20),
//                               child: AnimatedBuilder(
//                                 animation: _blendAnimation,
//                                 builder: (context, child) {
//                                   canvasSize = Size(
//                                     constraints.maxWidth *
//                                         (constraints.maxWidth < 600
//                                             ? 0.85
//                                             : (constraints.maxWidth < 1200
//                                                 ? 0.65
//                                                 : 0.55)),
//                                     (constraints.maxWidth *
//                                             (constraints.maxWidth < 600
//                                                 ? 0.85
//                                                 : (constraints.maxWidth < 1200
//                                                     ? 0.65
//                                                     : 0.55))) /
//                                         aspectRatio,
//                                   );
//                                   return CustomPaint(
//                                     size: canvasSize,
//                                     painter: nyotaBlendPainter(
//                                       photos: photos,
//                                       blendLayout: currentLayout,
//                                       blendStrength: blendStrength,
//                                       showPreview: showPreview,
//                                       swapAnimation: _swapAnimation,
//                                       blendAnimation: _blendAnimation,
//                                     ),
//                                     child: GestureDetector(
//                                       onTapDown: _onCanvasTap,
//                                       onPanStart: _onCanvasPanStart,
//                                       onPanUpdate: _onCanvasPan,
//                                       onPanEnd: _onCanvasPanEnd,
//                                       child: SizedBox(
//                                         width: canvasSize.width,
//                                         height: canvasSize.height,
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           ),
//                         ),
//                         if (constraints.maxWidth > 600)
//                           Container(
//                             width: constraints.maxWidth > 800 ? 320 : 280,
//                             color: Color(0xFF2d2d2d),
//                             child: SingleChildScrollView(
//                               padding: EdgeInsets.all(16),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   _buildControlPanel(),
//                                   SizedBox(height: 20),
//                                   _buildPhotosList(),
//                                   if (showImageEditToolbar &&
//                                       selectedPhoto != null)
//                                     SizedBox(height: 20),
//                                   if (showImageEditToolbar &&
//                                       selectedPhoto != null)
//                                     _buildImageEditingToolbar(),
//                                 ],
//                               ),
//                             ),
//                           ),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//             ),
//             _buildBottomControls(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBottomControls() {
//     return Container(
//       height: 240,
//       decoration: BoxDecoration(
//         color: Color(0xFF1a1a1a),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black26,
//             blurRadius: 10,
//             offset: Offset(0, -5),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: EdgeInsets.symmetric(vertical: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _buildTabButton('Layout'),
//                 _buildTabButton('Blend'),
//                 _buildTabButton('Ratio'),
//               ],
//             ),
//           ),
//           Expanded(
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: _buildTabContent(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTabButton(String tabName) {
//     final isSelected = currentTab == tabName;
//     return GestureDetector(
//       onTap: () => setState(() => currentTab = tabName),
//       child: AnimatedContainer(
//         duration: Duration(milliseconds: 200),
//         padding: EdgeInsets.symmetric(vertical: 12, horizontal: 28),
//         decoration: BoxDecoration(
//           color:
//               isSelected ? Colors.orange.withOpacity(0.2) : Colors.transparent,
//           borderRadius: BorderRadius.circular(25),
//           border:
//               isSelected ? Border.all(color: Colors.orange, width: 2) : null,
//         ),
//         child: Text(
//           tabName,
//           style: TextStyle(
//             color: isSelected ? Colors.orange : Colors.grey,
//             fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//             fontSize: 16,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTabContent() {
//     switch (currentTab) {
//       case 'Layout':
//         return _buildLayoutSelector();
//       case 'Blend':
//         return _buildBlendSelector();
//       case 'Ratio':
//         return _buildRatioSelector();
//       default:
//         return Container();
//     }
//   }
//
//   Widget _buildLayoutSelector() {
//     var filteredLayouts = blendLayouts
//         .where((layout) => layout.frames.length == photos.length)
//         .toList();
//
//     if (_selectedCategory != null) {
//       filteredLayouts = filteredLayouts
//           .where((layout) => layout.category == _selectedCategory)
//           .toList();
//     }
//
//     if (filteredLayouts.isEmpty) {
//       return Center(
//         child: Text(
//           'Add ${photos.length < 2 ? "2 or more" : "images"} to see layouts',
//           style: TextStyle(color: Colors.grey[400], fontSize: 16),
//         ),
//       );
//     }
//
//     return Column(
//       children: [
//         SizedBox(
//           height: 40,
//           child: ListView(
//             scrollDirection: Axis.horizontal,
//             children: [
//               _buildCategoryButton('All', null),
//               _buildCategoryButton('nyota Style', 'nyota Style'),
//               _buildCategoryButton('Gradient Pro', 'Gradient Pro'),
//               _buildCategoryButton(
//                 'Square & Rectangle',
//                 'nyota Square & Rectangle',
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: 12),
//         Expanded(
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             itemCount: filteredLayouts.length,
//             itemBuilder: (context, index) {
//               final layout = filteredLayouts[index];
//               final isSelected = currentLayout == layout;
//
//               return Container(
//                 width: 140,
//                 margin: EdgeInsets.only(right: 12),
//                 child: Material(
//                   color: isSelected ? layout.primaryColor : Colors.grey[800],
//                   borderRadius: BorderRadius.circular(15),
//                   elevation: isSelected ? 12 : 4,
//                   child: InkWell(
//                     borderRadius: BorderRadius.circular(15),
//                     onTap: () => _selectLayout(layout),
//                     child: Container(
//                       padding: EdgeInsets.all(12),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             height: 80,
//                             width: double.infinity,
//                             decoration: BoxDecoration(
//                               color: Colors.black.withOpacity(0.3),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: CustomPaint(
//                               painter: LayoutPreviewPainterBlend(layout),
//                             ),
//                           ),
//                           SizedBox(height: 12),
//                           Text(
//                             layout.name.split(' ').take(2).join(' '),
//                             style: TextStyle(
//                               fontSize: 11,
//                               color:
//                                   isSelected ? Colors.white : Colors.grey[300],
//                               fontWeight: isSelected
//                                   ? FontWeight.bold
//                                   : FontWeight.normal,
//                             ),
//                             textAlign: TextAlign.center,
//                             maxLines: 2,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                           if (isSelected)
//                             Container(
//                               margin: EdgeInsets.only(top: 6),
//                               height: 3,
//                               width: 35,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(2),
//                               ),
//                             ),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               if (layout.category == 'Gradient Pro')
//                                 Container(
//                                   margin: EdgeInsets.only(top: 4),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 6,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: Colors.deepPurple.withOpacity(0.3),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Text(
//                                     'PRO',
//                                     style: TextStyle(
//                                       fontSize: 8,
//                                       color: Colors.deepPurple,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               if (layout.category ==
//                                   'nyota Square & Rectangle')
//                                 Container(
//                                   margin: EdgeInsets.only(top: 4),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 4,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: Colors.orange.withOpacity(0.3),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Text(
//                                     'GRID',
//                                     style: TextStyle(
//                                       fontSize: 7,
//                                       color: Colors.orange,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               if (layout.hasLightEffect)
//                                 Container(
//                                   margin: EdgeInsets.only(top: 4, left: 4),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 6,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: Colors.amber.withOpacity(0.3),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Text(
//                                     'GLOW',
//                                     style: TextStyle(
//                                       fontSize: 8,
//                                       color: Colors.amber,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildCategoryButton(String title, String? category) {
//     final isSelected = _selectedCategory == category;
//     return GestureDetector(
//       onTap: () => setState(() => _selectedCategory = category),
//       child: Container(
//         margin: EdgeInsets.only(right: 8),
//         padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         decoration: BoxDecoration(
//           color:
//               isSelected ? Colors.orange.withOpacity(0.2) : Colors.transparent,
//           borderRadius: BorderRadius.circular(20),
//           border: isSelected
//               ? Border.all(color: Colors.orange)
//               : Border.all(color: Colors.grey),
//         ),
//         child: Text(
//           title,
//           style: TextStyle(
//             color: isSelected ? Colors.orange : Colors.grey,
//             fontSize: 11,
//             fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBlendSelector() {
//     final blendModes = nyotaBlendMode.values;
//     return Column(
//       children: [
//         SizedBox(
//           height: 40,
//           child: Row(
//             children: [
//               Icon(Icons.tune, color: Colors.purple, size: 20),
//               SizedBox(width: 8),
//               Text(
//                 'Blend Strength: ${(blendStrength * 100).round()}%',
//                 style: TextStyle(color: Colors.white, fontSize: 12),
//               ),
//             ],
//           ),
//         ),
//         Slider(
//           value: blendStrength,
//           onChanged: (value) => setState(() => blendStrength = value),
//           min: 0.0,
//           max: 1.0,
//           activeColor: Colors.purple,
//           inactiveColor: Colors.grey.withOpacity(0.3),
//         ),
//         SizedBox(height: 8),
//         Expanded(
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             itemCount: blendModes.length,
//             itemBuilder: (context, index) {
//               final mode = blendModes[index];
//               final isSelected = currentBlendMode == mode;
//
//               return Container(
//                 width: 110,
//                 margin: EdgeInsets.only(right: 12),
//                 child: Material(
//                   color: isSelected ? Colors.deepPurple : Colors.grey[800],
//                   borderRadius: BorderRadius.circular(15),
//                   elevation: isSelected ? 12 : 4,
//                   child: InkWell(
//                     borderRadius: BorderRadius.circular(15),
//                     onTap: () => _selectBlendMode(mode),
//                     child: Container(
//                       padding: EdgeInsets.all(12),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             padding: EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               color: Colors.black.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Icon(
//                               _getBlendModeIcon(mode),
//                               color:
//                                   isSelected ? Colors.white : Colors.grey[300],
//                               size: 28,
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             _getBlendModeName(mode),
//                             style: TextStyle(
//                               fontSize: 10,
//                               color:
//                                   isSelected ? Colors.white : Colors.grey[300],
//                               fontWeight: isSelected
//                                   ? FontWeight.bold
//                                   : FontWeight.normal,
//                             ),
//                             textAlign: TextAlign.center,
//                             maxLines: 2,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildRatioSelector() {
//     return Column(
//       children: [
//         Container(
//           padding: EdgeInsets.all(8),
//           child: Text(
//             'Social Media Aspect Ratios',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         Expanded(
//           child: GridView.builder(
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4,
//               childAspectRatio: 0.8,
//               crossAxisSpacing: 8,
//               mainAxisSpacing: 8,
//             ),
//             itemCount: aspectRatioPresets.length,
//             itemBuilder: (context, index) {
//               final preset = aspectRatioPresets[index];
//               final isSelected = (aspectRatio - preset.ratio).abs() < 0.01;
//
//               return GestureDetector(
//                 onTap: () => setState(() => aspectRatio = preset.ratio),
//                 child: AnimatedContainer(
//                   duration: Duration(milliseconds: 200),
//                   decoration: BoxDecoration(
//                     color: isSelected ? preset.color : Colors.grey[800],
//                     borderRadius: BorderRadius.circular(12),
//                     border: isSelected
//                         ? Border.all(color: preset.color, width: 2)
//                         : null,
//                     boxShadow: isSelected
//                         ? [
//                             BoxShadow(
//                               color: preset.color.withOpacity(0.3),
//                               blurRadius: 8,
//                               offset: Offset(0, 4),
//                             ),
//                           ]
//                         : null,
//                   ),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         preset.icon,
//                         color: isSelected ? Colors.white : Colors.grey[400],
//                         size: 24,
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         preset.name,
//                         style: TextStyle(
//                           color: isSelected ? Colors.white : Colors.grey[400],
//                           fontSize: 11,
//                           fontWeight:
//                               isSelected ? FontWeight.bold : FontWeight.normal,
//                         ),
//                       ),
//                       SizedBox(height: 2),
//                       Text(
//                         preset.platform,
//                         style: TextStyle(
//                           color: isSelected ? Colors.white70 : Colors.grey[500],
//                           fontSize: 8,
//                         ),
//                         textAlign: TextAlign.center,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildControlPanel() {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.white.withOpacity(0.1),
//             Colors.white.withOpacity(0.05),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: Colors.green.withOpacity(0.3)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.tune, color: Colors.green, size: 20),
//               SizedBox(width: 8),
//               Text(
//                 'Blend Controls',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 18),
//           Text(
//             'Blend Strength: ${(blendStrength * 100).round()}%',
//             style: TextStyle(color: Colors.white, fontSize: 12),
//           ),
//           Slider(
//             value: blendStrength,
//             onChanged: (value) => setState(() => blendStrength = value),
//             min: 0.0,
//             max: 1.0,
//             activeColor: Colors.green,
//             inactiveColor: Colors.grey.withOpacity(0.3),
//           ),
//           SizedBox(height: 16),
//           Text(
//             'Background',
//             style: TextStyle(color: Colors.white, fontSize: 12),
//           ),
//           SizedBox(height: 8),
//           Wrap(
//             spacing: 8,
//             children: [
//               Color(0xFF1a1a1a),
//               Colors.white,
//               Colors.black,
//               Colors.grey[300]!,
//               Colors.blue[100]!,
//               Colors.pink[100]!,
//               Colors.purple[100]!,
//             ].map((color) {
//               return GestureDetector(
//                 onTap: () => setState(() => backgroundColor = color),
//                 child: Container(
//                   width: 30,
//                   height: 30,
//                   decoration: BoxDecoration(
//                     color: color,
//                     border: Border.all(
//                       color:
//                           backgroundColor == color ? Colors.white : Colors.grey,
//                       width: backgroundColor == color ? 3 : 1,
//                     ),
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//           SizedBox(height: 16),
//           Row(
//             children: [
//               Switch(
//                 value: showPreview,
//                 onChanged: (value) => setState(() => showPreview = value),
//                 activeColor: Colors.green,
//               ),
//               SizedBox(width: 8),
//               Text(
//                 'Preview Mode',
//                 style: TextStyle(color: Colors.white, fontSize: 12),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPhotosList() {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.white.withOpacity(0.1),
//             Colors.white.withOpacity(0.05),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: Colors.orange.withOpacity(0.3)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.photo_library, color: Colors.orange, size: 20),
//               SizedBox(width: 8),
//               Text(
//                 'Photos (${photos.length})',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               Spacer(),
//               if (photos.isNotEmpty)
//                 IconButton(
//                   icon: Icon(Icons.clear_all, color: Colors.red, size: 18),
//                   onPressed: _clearAll,
//                   tooltip: 'Clear All',
//                 ),
//             ],
//           ),
//           SizedBox(height: 12),
//           if (photos.isEmpty)
//             Container(
//               padding: EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.add_photo_alternate,
//                     color: Colors.grey[400],
//                     size: 40,
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     'Add 2-12 photos\nDouble tap to edit\nDrag to swap positions',
//                     style: TextStyle(color: Colors.grey[400], fontSize: 12),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             )
//           else
//             Column(
//               children: photos.asMap().entries.map((entry) {
//                 final index = entry.key;
//                 final photo = entry.value;
//                 return Card(
//                   color: photo.isSelected
//                       ? Colors.purple.withOpacity(0.3)
//                       : Colors.grey[800],
//                   margin: EdgeInsets.only(bottom: 8),
//                   child: ListTile(
//                     dense: true,
//                     leading: Container(
//                       width: 40,
//                       height: 40,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(6),
//                         image: DecorationImage(
//                           image: MemoryImage(photo.imageData),
//                           fit: BoxFit.cover,
//                         ),
//                         border: photo.isEditing
//                             ? Border.all(color: Colors.blue, width: 2)
//                             : null,
//                       ),
//                     ),
//                     title: Text(
//                       'Photo ${index + 1}',
//                       style: TextStyle(color: Colors.white, fontSize: 12),
//                     ),
//                     subtitle: Text(
//                       'Frame ${photo.frameIndex + 1}${photo.isEditing ? " (Editing)" : ""}',
//                       style: TextStyle(
//                         color: Colors.grey[400],
//                         fontSize: 10,
//                       ),
//                     ),
//                     trailing: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         if (photo.isEditing)
//                           IconButton(
//                             icon: Icon(
//                               Icons.edit,
//                               color: Colors.blue,
//                               size: 16,
//                             ),
//                             onPressed: () => setState(
//                               () =>
//                                   showImageEditToolbar = !showImageEditToolbar,
//                             ),
//                           ),
//                         IconButton(
//                           icon: Icon(
//                             Icons.delete,
//                             color: Colors.red,
//                             size: 16,
//                           ),
//                           onPressed: () => _removePhoto(index),
//                         ),
//                       ],
//                     ),
//                     onTap: () => _selectPhoto(index),
//                   ),
//                 );
//               }).toList(),
//             ),
//           if (photos.length >= 2)
//             Container(
//               margin: EdgeInsets.only(top: 12),
//               padding: EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Colors.blue.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: Colors.blue.withOpacity(0.3)),
//               ),
//               child: Text(
//                 'Tip: Double tap any photo to enter edit mode, then use the editing toolbar for adjustments',
//                 style: TextStyle(color: Colors.blue[300], fontSize: 11),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildImageEditingToolbar() {
//     if (selectedPhoto == null) return Container();
//
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.blue.withOpacity(0.2), Colors.blue.withOpacity(0.1)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: Colors.blue.withOpacity(0.5)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.edit, color: Colors.blue, size: 20),
//               SizedBox(width: 8),
//               Text(
//                 'Edit Photo ${photos.indexOf(selectedPhoto!) + 1}',
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               _buildEditButton(
//                 Icons.rotate_right,
//                 'Rotate',
//                 () => _rotateImage(),
//               ),
//               _buildEditButton(
//                 Icons.flip,
//                 'Flip H',
//                 () => _flipImageHorizontally(),
//               ),
//               _buildEditButton(
//                 Icons.flip_camera_android,
//                 'Flip V',
//                 () => _flipImageVertically(),
//               ),
//               _buildEditButton(Icons.crop, 'Crop', () => _cropImage()),
//             ],
//           ),
//           SizedBox(height: 16),
//           Text(
//             'Brightness: ${(selectedPhoto!.brightness * 100).round()}%',
//             style: TextStyle(color: Colors.white, fontSize: 11),
//           ),
//           Slider(
//             value: selectedPhoto!.brightness,
//             onChanged: (value) =>
//                 setState(() => selectedPhoto!.brightness = value),
//             min: -1.0,
//             max: 1.0,
//             activeColor: Colors.blue,
//             inactiveColor: Colors.grey.withOpacity(0.3),
//           ),
//           Text(
//             'Contrast: ${(selectedPhoto!.contrast * 100).round()}%',
//             style: TextStyle(color: Colors.white, fontSize: 11),
//           ),
//           Slider(
//             value: selectedPhoto!.contrast,
//             onChanged: (value) =>
//                 setState(() => selectedPhoto!.contrast = value),
//             min: 0.0,
//             max: 2.0,
//             activeColor: Colors.blue,
//             inactiveColor: Colors.grey.withOpacity(0.3),
//           ),
//           Text(
//             'Saturation: ${(selectedPhoto!.saturation * 100).round()}%',
//             style: TextStyle(color: Colors.white, fontSize: 11),
//           ),
//           Slider(
//             value: selectedPhoto!.saturation,
//             onChanged: (value) =>
//                 setState(() => selectedPhoto!.saturation = value),
//             min: 0.0,
//             max: 2.0,
//             activeColor: Colors.blue,
//             inactiveColor: Colors.grey.withOpacity(0.3),
//           ),
//           Text(
//             'Opacity: ${(selectedPhoto!.opacity * 100).round()}%',
//             style: TextStyle(color: Colors.white, fontSize: 11),
//           ),
//           Slider(
//             value: selectedPhoto!.opacity,
//             onChanged: (value) =>
//                 setState(() => selectedPhoto!.opacity = value),
//             min: 0.0,
//             max: 1.0,
//             activeColor: Colors.blue,
//             inactiveColor: Colors.grey.withOpacity(0.3),
//           ),
//           SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: () => _replaceImage(),
//                   icon: Icon(Icons.swap_horiz, size: 16),
//                   label: Text('Replace', style: TextStyle(fontSize: 11)),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.orange,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(vertical: 8),
//                   ),
//                 ),
//               ),
//               SizedBox(width: 8),
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: () => _removePhoto(photos.indexOf(selectedPhoto!)),
//                   icon: Icon(Icons.delete, size: 16),
//                   label: Text('Delete', style: TextStyle(fontSize: 11)),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(vertical: 8),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEditButton(IconData icon, String label, VoidCallback onPressed) {
//     return Column(
//       children: [
//         Material(
//           color: Colors.blue.withOpacity(0.2),
//           borderRadius: BorderRadius.circular(8),
//           child: InkWell(
//             borderRadius: BorderRadius.circular(8),
//             onTap: onPressed,
//             child: Container(
//               padding: EdgeInsets.all(8),
//               child: Icon(icon, color: Colors.blue, size: 20),
//             ),
//           ),
//         ),
//         SizedBox(height: 4),
//         Text(label, style: TextStyle(color: Colors.white, fontSize: 10)),
//       ],
//     );
//   }
//
//   void _rotateImage() {
//     if (selectedPhoto != null) {
//       setState(() {
//         selectedPhoto!.rotation += math.pi / 2;
//         if (selectedPhoto!.rotation >= 2 * math.pi) {
//           selectedPhoto!.rotation = 0;
//         }
//       });
//     }
//   }
//
//   void _flipImageHorizontally() {
//     if (selectedPhoto != null) {
//       setState(() {
//         selectedPhoto!.isFlippedHorizontally =
//             !selectedPhoto!.isFlippedHorizontally;
//       });
//     }
//   }
//
//   void _flipImageVertically() {
//     if (selectedPhoto != null) {
//       setState(() {
//         selectedPhoto!.isFlippedVertically =
//             !selectedPhoto!.isFlippedVertically;
//       });
//     }
//   }
//
//   void _cropImage() {}
//   void _replaceImage() async {
//     if (selectedPhoto == null) return;
//
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(
//         source: ImageSource.gallery,
//         imageQuality: 90,
//         maxHeight: 2000,
//         maxWidth: 2000,
//       );
//
//       if (image == null) return;
//
//       final bytes = await image.readAsBytes();
//       final imageData = Uint8List.fromList(bytes);
//
//       final codec = await ui.instantiateImageCodec(imageData);
//       final frame = await codec.getNextFrame();
//
//       setState(() {
//         final index = photos.indexOf(selectedPhoto!);
//         if (index >= 0) {
//           photos[index] = photos[index].copyWith(
//             imageData: imageData,
//             decodedImage: frame.image,
//           );
//         }
//       });
//     } catch (e) {}
//   }
//
//   IconData _getBlendModeIcon(nyotaBlendMode mode) {
//     switch (mode) {
//       case nyotaBlendMode.seamlessFlow:
//         return Icons.blur_on;
//       case nyotaBlendMode.dreamyMerge:
//         return Icons.cloud;
//       case nyotaBlendMode.lightBurst:
//         return Icons.wb_sunny;
//       case nyotaBlendMode.organicFlow:
//         return Icons.waves;
//       case nyotaBlendMode.prismEffect:
//         return Icons.diamond;
//       case nyotaBlendMode.sunlightGlow:
//         return Icons.flare;
//       case nyotaBlendMode.fadeTransition:
//         return Icons.gradient;
//       case nyotaBlendMode.colorHarmony:
//         return Icons.palette;
//       case nyotaBlendMode.artisticBlend:
//         return Icons.brush;
//       case nyotaBlendMode.magazineStyle:
//         return Icons.article;
//       case nyotaBlendMode.seamlessGradient:
//         return Icons.auto_awesome;
//       case nyotaBlendMode.dreamySoftLight:
//         return Icons.cloud_circle;
//       case nyotaBlendMode.gradientFused:
//         return Icons.merge_type;
//       case nyotaBlendMode.etherealBlend:
//         return Icons.bubble_chart;
//       case nyotaBlendMode.silkySmooth:
//         return Icons.water_drop;
//       case nyotaBlendMode.luminousFlow:
//         return Icons.emoji_objects;
//       case nyotaBlendMode.mysticalMerge:
//         return Icons.auto_fix_high;
//       case nyotaBlendMode.cloudDream:
//         return Icons.cloud_done;
//       case nyotaBlendMode.auraBurst:
//         return Icons.star_border;
//       case nyotaBlendMode.infiniteBlend:
//         return Icons.all_inclusive;
//     }
//   }
//
//   String _getBlendModeName(nyotaBlendMode mode) {
//     switch (mode) {
//       case nyotaBlendMode.seamlessFlow:
//         return 'Seamless';
//       case nyotaBlendMode.dreamyMerge:
//         return 'Dreamy';
//       case nyotaBlendMode.lightBurst:
//         return 'Light Burst';
//       case nyotaBlendMode.organicFlow:
//         return 'Organic';
//       case nyotaBlendMode.prismEffect:
//         return 'Prism';
//       case nyotaBlendMode.sunlightGlow:
//         return 'Sunlight';
//       case nyotaBlendMode.fadeTransition:
//         return 'Fade';
//       case nyotaBlendMode.colorHarmony:
//         return 'Harmony';
//       case nyotaBlendMode.artisticBlend:
//         return 'Artistic';
//       case nyotaBlendMode.magazineStyle:
//         return 'Magazine';
//       case nyotaBlendMode.seamlessGradient:
//         return 'Gradient Pro';
//       case nyotaBlendMode.dreamySoftLight:
//         return 'Soft Light';
//       case nyotaBlendMode.gradientFused:
//         return 'Fused';
//       case nyotaBlendMode.etherealBlend:
//         return 'Ethereal';
//       case nyotaBlendMode.silkySmooth:
//         return 'Silky';
//       case nyotaBlendMode.luminousFlow:
//         return 'Luminous';
//       case nyotaBlendMode.mysticalMerge:
//         return 'Mystical';
//       case nyotaBlendMode.cloudDream:
//         return 'Cloud Dream';
//       case nyotaBlendMode.auraBurst:
//         return 'Aura Burst';
//       case nyotaBlendMode.infiniteBlend:
//         return 'Infinite';
//     }
//   }
//
//   void _selectBlendMode(nyotaBlendMode mode) {
//     setState(() {
//       currentBlendMode = mode;
//       final layout = blendLayouts.firstWhere(
//         (l) => l.mode == mode && l.frames.length == photos.length,
//         orElse: () => blendLayouts.firstWhere(
//           (l) => l.frames.length == photos.length,
//         ),
//       );
//       currentLayout = layout;
//       _applyLayoutToPhotos();
//     });
//   }
//
//   void _selectLayout(BlendLayout layout) {
//     setState(() {
//       currentLayout = layout;
//       currentBlendMode = layout.mode;
//       _applyLayoutToPhotos();
//     });
//
//     _swapAnimationController.forward().then((_) {
//       _swapAnimationController.reset();
//     });
//   }
//
//   void _applyLayoutToPhotos() {
//     if (currentLayout == null || photos.isEmpty) return;
//
//     final availableFrames = currentLayout!.frames;
//
//     for (int i = 0; i < photos.length; i++) {
//       final frameIndex = i % availableFrames.length;
//       final frame = availableFrames[frameIndex];
//
//       photos[i] = photos[i].copyWith(
//         position: frame.rect.topLeft,
//         size: frame.rect.size,
//         blendMode: frame.blendMode,
//         opacity: frame.opacity * blendStrength,
//         cornerRadius: frame.cornerRadius,
//         frameIndex: i,
//         featherRadius: frame.featherRadius,
//         hasGradientMask: frame.seamlessGradient != null,
//         gradientColors: frame.transitionColors,
//       );
//     }
//   }
//
//   void _autoChangeLayout() {
//     if (photos.isEmpty) return;
//
//     final availableLayouts =
//         blendLayouts.where((l) => l.frames.length == photos.length).toList();
//     if (availableLayouts.isEmpty) return;
//
//     currentLayoutIndex = (currentLayoutIndex + 1) % availableLayouts.length;
//     _selectLayout(availableLayouts[currentLayoutIndex]);
//   }
//
//   void _pickImages() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final List<XFile> images = await picker.pickMultiImage(
//         imageQuality: 90,
//         maxHeight: 2000,
//         maxWidth: 2000,
//       );
//
//       if (images.isEmpty) return;
//
//       if (images.length > 12) {
//         return;
//       }
//       if (images.length < 2) {
//         return;
//       }
//
//       List<PhotoItem> newPhotos = [];
//
//       for (int i = 0; i < images.length; i++) {
//         final image = images[i];
//         final bytes = await image.readAsBytes();
//         final imageData = Uint8List.fromList(bytes);
//
//         final codec = await ui.instantiateImageCodec(imageData);
//         final frame = await codec.getNextFrame();
//
//         final photo = PhotoItem(
//           id: '${DateTime.now().millisecondsSinceEpoch}_$i',
//           imageData: imageData,
//           decodedImage: frame.image,
//           frameIndex: i,
//         );
//
//         newPhotos.add(photo);
//       }
//
//       setState(() {
//         photos = newPhotos;
//         currentLayoutIndex = 0;
//         final filteredLayouts = blendLayouts
//             .where((l) => l.frames.length == newPhotos.length)
//             .toList();
//         if (filteredLayouts.isNotEmpty) {
//           currentLayout = filteredLayouts[0];
//           currentBlendMode = currentLayout!.mode;
//           _applyLayoutToPhotos();
//         }
//       });
//     } catch (e) {}
//   }
//
//   void _onCanvasTap(TapDownDetails details) {
//     final now = DateTime.now();
//     final localPosition = details.localPosition;
//
//     if (lastTapTime != null &&
//         now.difference(lastTapTime!).inMilliseconds < 500) {
//       tapCount++;
//       if (tapCount == 2) {
//         _handleDoubleTap(localPosition);
//         tapCount = 0;
//         lastTapTime = null;
//         return;
//       }
//     } else {
//       tapCount = 1;
//     }
//     lastTapTime = now;
//
//     Future.delayed(Duration(milliseconds: 300), () {
//       if (tapCount == 1) {
//         _handleSingleTap(localPosition);
//         tapCount = 0;
//       }
//     });
//   }
//
//   void _handleSingleTap(Offset localPosition) {
//     for (int i = photos.length - 1; i >= 0; i--) {
//       final photo = photos[i];
//       final photoRect = Rect.fromLTWH(
//         photo.position.dx,
//         photo.position.dy,
//         photo.size.width,
//         photo.size.height,
//       );
//
//       if (photoRect.contains(localPosition)) {
//         _selectPhoto(i);
//         return;
//       }
//     }
//
//     setState(() {
//       for (var photo in photos) {
//         photo.isSelected = false;
//         photo.isEditing = false;
//       }
//       selectedPhoto = null;
//       showImageEditToolbar = false;
//     });
//   }
//
//   void _handleDoubleTap(Offset localPosition) {
//     for (int i = photos.length - 1; i >= 0; i--) {
//       final photo = photos[i];
//       final photoRect = Rect.fromLTWH(
//         photo.position.dx,
//         photo.position.dy,
//         photo.size.width,
//         photo.size.height,
//       );
//
//       if (photoRect.contains(localPosition)) {
//         setState(() {
//           for (var p in photos) {
//             if (p != photo) {
//               p.isEditing = false;
//               p.isSelected = false;
//             }
//           }
//
//           photos[i] = photos[i].copyWith(
//             isEditing: !photos[i].isEditing,
//             isSelected: true,
//           );
//           selectedPhoto = photos[i];
//           showImageEditToolbar = photos[i].isEditing;
//         });
//
//         break;
//       }
//     }
//   }
//
//   void _onCanvasPanStart(DragStartDetails details) {
//     final localPosition = details.localPosition;
//
//     for (int i = photos.length - 1; i >= 0; i--) {
//       final photo = photos[i];
//       final photoRect = Rect.fromLTWH(
//         photo.position.dx,
//         photo.position.dy,
//         photo.size.width,
//         photo.size.height,
//       );
//
//       if (photoRect.contains(localPosition)) {
//         setState(() {
//           draggedPhoto = photo;
//           dragStartPosition = localPosition;
//           photos[i] = photos[i].copyWith(isSelected: true);
//           selectedPhoto = photos[i];
//         });
//         break;
//       }
//     }
//   }
//
//   void _onCanvasPan(DragUpdateDetails details) {
//     if (draggedPhoto != null) {
//       setState(() {
//         draggedPhoto!.position += details.delta;
//
//         draggedPhoto!.position = Offset(
//           draggedPhoto!.position.dx.clamp(
//             0,
//             canvasSize.width - draggedPhoto!.size.width,
//           ),
//           draggedPhoto!.position.dy.clamp(
//             0,
//             canvasSize.height / aspectRatio - draggedPhoto!.size.height,
//           ),
//         );
//
//         final dragCenter = draggedPhoto!.position +
//             Offset(draggedPhoto!.size.width / 2, draggedPhoto!.size.height / 2);
//         swapTargetPhoto = null;
//
//         for (final photo in photos) {
//           if (photo == draggedPhoto) continue;
//
//           final targetRect = Rect.fromLTWH(
//             photo.position.dx,
//             photo.position.dy,
//             photo.size.width,
//             photo.size.height,
//           );
//
//           if (targetRect.contains(dragCenter)) {
//             swapTargetPhoto = photo;
//             break;
//           }
//         }
//       });
//     }
//   }
//
//   void _onCanvasPanEnd(DragEndDetails details) {
//     if (draggedPhoto != null && swapTargetPhoto != null) {
//       _performImageSwap(draggedPhoto!, swapTargetPhoto!);
//     }
//
//     setState(() {
//       draggedPhoto = null;
//       dragStartPosition = null;
//       swapTargetPhoto = null;
//     });
//   }
//
//   void _performImageSwap(PhotoItem photo1, PhotoItem photo2) {
//     setState(() {
//       isAutoSwapping = true;
//     });
//
//     _swapAnimationController.forward().then((_) {
//       setState(() {
//         final tempPosition = photo1.position;
//         final tempFrameIndex = photo1.frameIndex;
//         final tempSize = photo1.size;
//
//         photo1.position = photo2.position;
//         photo1.frameIndex = photo2.frameIndex;
//         photo1.size = photo2.size;
//
//         photo2.position = tempPosition;
//         photo2.frameIndex = tempFrameIndex;
//         photo2.size = tempSize;
//
//         final index1 = photos.indexOf(photo1);
//         final index2 = photos.indexOf(photo2);
//
//         if (index1 >= 0 && index2 >= 0) {
//           photos[index1] = photo1.copyWith(
//             position: photo1.position,
//             frameIndex: photo1.frameIndex,
//             size: photo1.size,
//           );
//           photos[index2] = photo2.copyWith(
//             position: photo2.position,
//             frameIndex: photo2.frameIndex,
//             size: photo2.size,
//           );
//         }
//
//         isAutoSwapping = false;
//       });
//
//       _swapAnimationController.reset();
//     });
//   }
//
//   void _selectPhoto(int index) {
//     setState(() {
//       for (var photo in photos) {
//         photo.isSelected = false;
//       }
//
//       if (index >= 0 && index < photos.length) {
//         photos[index].isSelected = true;
//         selectedPhoto = photos[index];
//         showImageEditToolbar = photos[index].isEditing;
//       } else {
//         selectedPhoto = null;
//         showImageEditToolbar = false;
//       }
//     });
//   }
//
//   void _removePhoto(int index) {
//     if (index >= 0 && index < photos.length) {
//       setState(() {
//         photos.removeAt(index);
//         selectedPhoto = null;
//         showImageEditToolbar = false;
//
//         for (int i = 0; i < photos.length; i++) {
//           photos[i].frameIndex = i;
//         }
//
//         if (photos.isNotEmpty && currentLayout != null) {
//           final filteredLayouts = blendLayouts
//               .where((l) => l.frames.length == photos.length)
//               .toList();
//           if (filteredLayouts.isNotEmpty) {
//             currentLayout = filteredLayouts[0];
//             currentBlendMode = currentLayout!.mode;
//             _applyLayoutToPhotos();
//           }
//         }
//       });
//     }
//   }
//
//   void _clearAll() {
//     setState(() {
//       photos.clear();
//       selectedPhoto = null;
//       currentLayout = null;
//       currentBlendMode = nyotaBlendMode.seamlessFlow;
//       currentLayoutIndex = 0;
//       showImageEditToolbar = false;
//     });
//   }
//
//   void _exportCollage() async {
//     if (photos.isEmpty) {
//       return;
//     }
//
//     try {
//       if (Platform.isAndroid || Platform.isIOS) {
//         var status = await Permission.storage.request();
//         if (!status.isGranted) {
//           return;
//         }
//       }
//
//       double minX = double.infinity;
//       double minY = double.infinity;
//       double maxX = double.negativeInfinity;
//       double maxY = double.negativeInfinity;
//
//       for (final photo in photos) {
//         final rect = Rect.fromLTWH(
//           photo.position.dx,
//           photo.position.dy,
//           photo.size.width,
//           photo.size.height,
//         );
//         minX = math.min(minX, rect.left);
//         minY = math.min(minY, rect.top);
//         maxX = math.max(maxX, rect.right);
//         maxY = math.max(maxY, rect.bottom);
//       }
//
//       const padding = 20.0;
//       minX = math.max(0, minX - padding);
//       minY = math.max(0, minY - padding);
//       maxX = math.min(canvasSize.width, maxX + padding);
//       maxY = math.min(canvasSize.height / aspectRatio, maxY + padding);
//
//       final collageWidth = (maxX - minX) * 5;
//       final collageHeight = (maxY - minY) * 5;
//
//       if (collageWidth <= 0 || collageHeight <= 0) {
//         return;
//       }
//
//       final recorder = ui.PictureRecorder();
//       final canvas = Canvas(recorder);
//
//       canvas.translate(-minX, -minY);
//       canvas.scale(5.0, 5.0);
//
//       final painter = nyotaBlendPainter(
//         photos: photos,
//         blendLayout: currentLayout,
//         blendStrength: blendStrength * 1.2, // Slightly increase for export
//         showPreview: false,
//         swapAnimation: _swapAnimation,
//         blendAnimation: _blendAnimation,
//         exportMode: true,
//       );
//
//       painter.paint(
//         canvas,
//         Size(canvasSize.width, canvasSize.height / aspectRatio),
//       );
//
//       final picture = recorder.endRecording();
//       final image = await picture.toImage(
//         collageWidth.round(),
//         collageHeight.round(),
//       );
//
//       final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//       final bytes = byteData!.buffer.asUint8List();
//
//       final directory = Platform.isAndroid
//           ? await getExternalStorageDirectory()
//           : await getApplicationDocumentsDirectory();
//
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final layoutName =
//           currentLayout?.name.replaceAll(' ', '_').toLowerCase() ?? 'blend';
//       final filename = 'seamless_blend_collage_${layoutName}_$timestamp.png';
//
//       final file = File('${directory!.path}/$filename');
//       await file.writeAsBytes(bytes);
//
//       await Share.shareXFiles([
//         XFile(file.path),
//       ], text: 'Check out my seamless blend collage!');
//     } catch (e) {}
//   }
// }
//
// class ResponsiveLayout extends StatelessWidget {
//   final Widget child;
//
//   const ResponsiveLayout({super.key, required this.child});
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         if (constraints.maxWidth < 600) {
//           return child;
//         } else if (constraints.maxWidth < 1200) {
//           return child;
//         } else {
//           return child;
//         }
//       },
//     );
//   }
// }
//
// class nyotaBlendPainter extends CustomPainter {
//   final List<PhotoItem> photos;
//   final BlendLayout? blendLayout;
//   final double blendStrength;
//   final bool showPreview;
//   final Animation<double> swapAnimation;
//   final Animation<double> blendAnimation;
//   final bool exportMode;
//
//   nyotaBlendPainter({
//     required this.photos,
//     this.blendLayout,
//     required this.blendStrength,
//     required this.showPreview,
//     required this.swapAnimation,
//     required this.blendAnimation,
//     this.exportMode = false,
//   });
//
//   void _drawAdvancedSeamlessImage(
//     Canvas canvas,
//     PhotoItem photo,
//     BlendFrame frame,
//     int imageIndex,
//   ) {
//     if (photo.decodedImage == null) return;
//
//     canvas.saveLayer(frame.rect, Paint());
//
//     _drawBaseImageLayer(canvas, photo, frame);
//
//     if (frame.useAdvancedMasking) {
//       _applyAdvancedGradientMask(canvas, frame, imageIndex);
//     }
//
//     _applyEdgeBlending(canvas, frame, imageIndex);
//
//     _applyColorHarmonyBlending(canvas, frame, imageIndex);
//
//     canvas.restore();
//   }
//
//   void _drawBaseImageLayer(Canvas canvas, PhotoItem photo, BlendFrame frame) {
//     final paint = Paint()
//       ..blendMode = frame.blendMode
//       ..color = Colors.white.withOpacity(frame.opacity * blendStrength);
//
//     if (photo.brightness != 0.0 ||
//         photo.contrast != 1.0 ||
//         photo.saturation != 1.0) {
//       paint.colorFilter = ColorFilter.matrix(
//         _buildAdvancedColorMatrix(
//           brightness: photo.brightness,
//           contrast: photo.contrast,
//           saturation: photo.saturation,
//         ),
//       );
//     }
//
//     final imageAspectRatio =
//         photo.decodedImage!.width / photo.decodedImage!.height;
//     final frameAspectRatio = frame.rect.width / frame.rect.height;
//
//     Rect srcRect, dstRect;
//
//     if (imageAspectRatio > frameAspectRatio) {
//       final cropWidth = photo.decodedImage!.height * frameAspectRatio;
//       final cropX = (photo.decodedImage!.width - cropWidth) / 2;
//       srcRect = Rect.fromLTWH(
//         cropX,
//         0,
//         cropWidth,
//         photo.decodedImage!.height.toDouble(),
//       );
//     } else {
//       final cropHeight = photo.decodedImage!.width / frameAspectRatio;
//       final cropY = (photo.decodedImage!.height - cropHeight) / 2;
//       srcRect = Rect.fromLTWH(
//         0,
//         cropY,
//         photo.decodedImage!.width.toDouble(),
//         cropHeight,
//       );
//     }
//
//     dstRect = frame.rect;
//
//     if (photo.isFlippedHorizontally || photo.isFlippedVertically) {
//       canvas.save();
//       canvas.translate(dstRect.center.dx, dstRect.center.dy);
//       canvas.scale(
//         photo.isFlippedHorizontally ? -1.0 : 1.0,
//         photo.isFlippedVertically ? -1.0 : 1.0,
//       );
//       canvas.translate(-dstRect.center.dx, -dstRect.center.dy);
//     }
//
//     canvas.drawImageRect(photo.decodedImage!, srcRect, dstRect, paint);
//
//     if (photo.isFlippedHorizontally || photo.isFlippedVertically) {
//       canvas.restore();
//     }
//   }
//
//   void _applyAdvancedGradientMask(
//     Canvas canvas,
//     BlendFrame frame,
//     int imageIndex,
//   ) {
//     Gradient maskGradient;
//
//     switch (frame.blendShape) {
//       case BlendShape.circular:
//         maskGradient = RadialGradient(
//           center: frame.maskAlignment,
//           radius: 1.2 + (imageIndex * 0.1),
//           colors: [
//             Colors.white,
//             Colors.white.withOpacity(frame.maskSoftness),
//             Colors.white.withOpacity(frame.maskSoftness * 0.5),
//             Colors.transparent,
//           ],
//           stops: frame.maskStops,
//         );
//         break;
//       case BlendShape.linear:
//         maskGradient = LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.white,
//             Colors.white.withOpacity(frame.maskSoftness),
//             Colors.transparent,
//           ],
//           stops: [0.0, 0.6, 1.0],
//         );
//         break;
//       case BlendShape.organic:
//         maskGradient = RadialGradient(
//           center: Alignment(
//             math.sin(imageIndex * math.pi / 3) * 0.3,
//             math.cos(imageIndex * math.pi / 3) * 0.3,
//           ),
//           radius: 1.5,
//           colors: [
//             Colors.white,
//             Colors.white.withOpacity(frame.maskSoftness),
//             Colors.white.withOpacity(frame.maskSoftness * 0.3),
//             Colors.transparent,
//           ],
//           stops: [0.0, 0.4, 0.7, 1.0],
//         );
//         break;
//       default:
//         maskGradient = RadialGradient(
//           center: Alignment.center,
//           radius: 1.0,
//           colors: [Colors.white, Colors.transparent],
//           stops: [0.5, 1.0],
//         );
//     }
//
//     final maskPaint = Paint()
//       ..shader = maskGradient.createShader(frame.rect)
//       ..blendMode = BlendMode.dstIn;
//
//     canvas.drawRect(frame.rect, maskPaint);
//   }
//
//   void _applyEdgeBlending(Canvas canvas, BlendFrame frame, int imageIndex) {
//     final edgeGradient = RadialGradient(
//       center: Alignment.center,
//       radius: 1.3,
//       colors: [
//         Colors.transparent,
//         Colors.white.withOpacity(0.1 * blendStrength),
//         Colors.white.withOpacity(0.05 * blendStrength),
//       ],
//       stops: [0.0, 0.8, 1.0],
//     );
//
//     final edgePaint = Paint()
//       ..shader = edgeGradient.createShader(frame.rect)
//       ..blendMode = BlendMode.softLight;
//
//     canvas.drawRect(frame.rect, edgePaint);
//   }
//
//   void _applyColorHarmonyBlending(
//     Canvas canvas,
//     BlendFrame frame,
//     int imageIndex,
//   ) {
//     if (!frame.hasGradientOverlay) return;
//
//     final harmonyColors = _generateHarmonyColors(imageIndex);
//
//     final harmonyGradient = LinearGradient(
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//       colors: harmonyColors,
//       stops: [0.0, 0.5, 1.0],
//     );
//
//     final harmonyPaint = Paint()
//       ..shader = harmonyGradient.createShader(frame.rect)
//       ..blendMode = BlendMode.overlay
//       ..color = Colors.white.withOpacity(0.15 * blendStrength);
//
//     canvas.drawRect(frame.rect, harmonyPaint);
//   }
//
//   List<Color> _generateHarmonyColors(int imageIndex) {
//     final hue = (imageIndex * 45.0) % 360;
//     return [
//       HSVColor.fromAHSV(0.2, hue, 0.3, 1.0).toColor(),
//       HSVColor.fromAHSV(0.1, (hue + 30) % 360, 0.4, 1.0).toColor(),
//       Colors.transparent,
//     ];
//   }
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     if (photos.isEmpty) return;
//
//     canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
//
//     if (blendLayout != null) {
//       _paintnyotaBlendLayout(canvas, size);
//     } else {
//       _paintStandardLayout(canvas, size);
//     }
//
//     canvas.restore();
//
//     _applyPostProcessingEffects(canvas, size);
//
//     if (showPreview && !exportMode) {
//       _drawSelectionIndicators(canvas);
//       _drawEditingControls(canvas);
//     }
//   }
//
//   void _paintnyotaBlendLayout(Canvas canvas, Size size) {
//     if (blendLayout == null) return;
//
//     canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
//
//     if (blendLayout!.hasLightEffect) {
//       _applyGlobalLightEffect(canvas, size);
//     }
//
//     _applyBaseBackgroundBlend(canvas, size);
//
//     for (int i = 0; i < photos.length && i < blendLayout!.frames.length; i++) {
//       final photo = photos[i];
//       final frame = blendLayout!.frames[i];
//
//       if (photo.decodedImage == null) continue;
//
//       canvas.save();
//
//       if (frame.rotation != 0) {
//         final center = frame.rect.center;
//         canvas.translate(center.dx, center.dy);
//         canvas.rotate(frame.rotation);
//         canvas.translate(-center.dx, -center.dy);
//       }
//
//       _drawAdvancedSeamlessImage(canvas, photo, frame, i);
//
//       canvas.restore();
//     }
//
//     _applyFinalSeamlessBlending(canvas, size);
//
//     canvas.restore();
//   }
//
//   void _applyBaseBackgroundBlend(Canvas canvas, Size size) {
//     final baseGradient = RadialGradient(
//       center: Alignment.center,
//       radius: 1.5,
//       colors: [
//         Colors.white.withOpacity(0.03 * blendStrength),
//         Colors.orange.withOpacity(0.02 * blendStrength),
//         Colors.pink.withOpacity(0.015 * blendStrength),
//         Colors.transparent,
//       ],
//       stops: [0.0, 0.4, 0.7, 1.0],
//     );
//
//     final basePaint = Paint()
//       ..shader = baseGradient.createShader(
//         Rect.fromLTWH(0, 0, size.width, size.height),
//       )
//       ..blendMode = BlendMode.softLight;
//
//     canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), basePaint);
//   }
//
//   void _applyFinalSeamlessBlending(Canvas canvas, Size size) {
//     final harmonyGradient = RadialGradient(
//       center: Alignment.center,
//       radius: 1.8,
//       colors: [
//         Colors.white.withOpacity(0.08 * blendStrength),
//         Colors.orange.withOpacity(0.05 * blendStrength),
//         Colors.pink.withOpacity(0.03 * blendStrength),
//         Colors.purple.withOpacity(0.02 * blendStrength),
//         Colors.transparent,
//       ],
//       stops: [0.0, 0.3, 0.5, 0.7, 1.0],
//     );
//
//     final harmonyPaint = Paint()
//       ..shader = harmonyGradient.createShader(
//         Rect.fromLTWH(0, 0, size.width, size.height),
//       )
//       ..blendMode = BlendMode.overlay;
//
//     canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), harmonyPaint);
//
//     _applyEdgeSoftening(canvas, size);
//
//     _applyColorTemperatureBlend(canvas, size);
//   }
//
//   void _applyEdgeSoftening(Canvas canvas, Size size) {
//     final softeningGradient = LinearGradient(
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//       colors: [
//         Colors.white.withOpacity(0.03 * blendStrength),
//         Colors.transparent,
//         Colors.white.withOpacity(0.02 * blendStrength),
//       ],
//       stops: [0.0, 0.5, 1.0],
//     );
//
//     final softeningPaint = Paint()
//       ..shader = softeningGradient.createShader(
//         Rect.fromLTWH(0, 0, size.width, size.height),
//       )
//       ..blendMode = BlendMode.softLight;
//
//     canvas.drawRect(
//       Rect.fromLTWH(0, 0, size.width, size.height),
//       softeningPaint,
//     );
//   }
//
//   void _applyColorTemperatureBlend(Canvas canvas, Size size) {
//     final temperatureGradient = LinearGradient(
//       begin: Alignment.topCenter,
//       end: Alignment.bottomCenter,
//       colors: [
//         Colors.blue.withOpacity(0.02 * blendStrength),
//         Colors.transparent,
//         Colors.orange.withOpacity(0.02 * blendStrength),
//       ],
//       stops: [0.0, 0.5, 1.0],
//     );
//
//     final temperaturePaint = Paint()
//       ..shader = temperatureGradient.createShader(
//         Rect.fromLTWH(0, 0, size.width, size.height),
//       )
//       ..blendMode = BlendMode.colorDodge;
//
//     canvas.drawRect(
//       Rect.fromLTWH(0, 0, size.width, size.height),
//       temperaturePaint,
//     );
//   }
//
//   void _drawSeamlessImage(Canvas canvas, PhotoItem photo, BlendFrame frame) {
//     if (photo.decodedImage == null) return;
//
//     final paint = Paint()
//       ..blendMode = frame.blendMode
//       ..color = Colors.white.withOpacity(frame.opacity * blendStrength);
//
//     if (photo.brightness != 0.0 ||
//         photo.contrast != 1.0 ||
//         photo.saturation != 1.0) {
//       paint.colorFilter = ColorFilter.matrix(
//         _buildAdvancedColorMatrix(
//           brightness: photo.brightness,
//           contrast: photo.contrast,
//           saturation: photo.saturation,
//         ),
//       );
//     }
//
//     if (frame.tintColor != Colors.transparent) {
//       paint.colorFilter = ColorFilter.mode(
//         frame.tintColor.withOpacity(0.3),
//         BlendMode.overlay,
//       );
//     }
//
//     final imageAspectRatio =
//         photo.decodedImage!.width / photo.decodedImage!.height;
//     final frameAspectRatio = frame.rect.width / frame.rect.height;
//
//     Rect srcRect, dstRect;
//
//     if (imageAspectRatio > frameAspectRatio) {
//       final cropWidth = photo.decodedImage!.height * frameAspectRatio;
//       final cropX = (photo.decodedImage!.width - cropWidth) / 2;
//       srcRect = Rect.fromLTWH(
//         cropX,
//         0,
//         cropWidth,
//         photo.decodedImage!.height.toDouble(),
//       );
//     } else {
//       final cropHeight = photo.decodedImage!.width / frameAspectRatio;
//       final cropY = (photo.decodedImage!.height - cropHeight) / 2;
//       srcRect = Rect.fromLTWH(
//         0,
//         cropY,
//         photo.decodedImage!.width.toDouble(),
//         cropHeight,
//       );
//     }
//
//     dstRect = frame.rect;
//
//     if (frame.cornerRadius > 0) {
//       final clipPath = Path()
//         ..addRRect(
//           RRect.fromRectAndRadius(
//             frame.rect,
//             Radius.circular(frame.cornerRadius),
//           ),
//         );
//       canvas.clipPath(clipPath);
//     }
//
//     if (photo.isFlippedHorizontally || photo.isFlippedVertically) {
//       canvas.save();
//       canvas.translate(dstRect.center.dx, dstRect.center.dy);
//       canvas.scale(
//         photo.isFlippedHorizontally ? -1.0 : 1.0,
//         photo.isFlippedVertically ? -1.0 : 1.0,
//       );
//       canvas.translate(-dstRect.center.dx, -dstRect.center.dy);
//     }
//
//     canvas.drawImageRect(photo.decodedImage!, srcRect, dstRect, paint);
//
//     if (photo.isFlippedHorizontally || photo.isFlippedVertically) {
//       canvas.restore();
//     }
//   }
//
//   void _applyFeatherEffect(Canvas canvas, BlendFrame frame) {
//     final featherGradient = RadialGradient(
//       center: Alignment.center,
//       radius: 1.0,
//       colors: [Colors.white, Colors.white.withOpacity(0.8), Colors.transparent],
//       stops: [0.0, 1.0 - (frame.featherRadius / 100), 1.0],
//     );
//
//     final featherPaint = Paint()
//       ..shader = featherGradient.createShader(frame.rect)
//       ..blendMode = BlendMode.dstIn;
//
//     canvas.drawRect(frame.rect, featherPaint);
//   }
//
//   void _applyGlobalLightEffect(Canvas canvas, Size size) {
//     final lightCenter = Offset(size.width * 0.5, size.height * 0.3);
//
//     final lightGradient = RadialGradient(
//       center: Alignment(
//         (lightCenter.dx - size.width / 2) / (size.width / 2),
//         (lightCenter.dy - size.height / 2) / (size.height / 2),
//       ),
//       radius: 1.8,
//       colors: [
//         Colors.yellow.withOpacity(0.2 * blendStrength),
//         Colors.orange.withOpacity(0.15 * blendStrength),
//         Colors.white.withOpacity(0.1 * blendStrength),
//         Colors.transparent,
//       ],
//       stops: [0.0, 0.4, 0.7, 1.0],
//     );
//
//     final lightPaint = Paint()
//       ..shader = lightGradient.createShader(
//         Rect.fromLTWH(0, 0, size.width, size.height),
//       )
//       ..blendMode = BlendMode.screen;
//
//     canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), lightPaint);
//   }
//
//   void _applySeamlessBlendingEffect(Canvas canvas, Size size) {
//     final seamlessGradient = RadialGradient(
//       center: Alignment.center,
//       radius: 1.5,
//       colors: [
//         Colors.white.withOpacity(0.1 * blendStrength),
//         Colors.orange.withOpacity(0.05 * blendStrength),
//         Colors.pink.withOpacity(0.03 * blendStrength),
//         Colors.transparent,
//       ],
//       stops: [0.0, 0.4, 0.7, 1.0],
//     );
//
//     final seamlessPaint = Paint()
//       ..shader = seamlessGradient.createShader(
//         Rect.fromLTWH(0, 0, size.width, size.height),
//       )
//       ..blendMode = BlendMode.overlay;
//
//     canvas.drawRect(
//       Rect.fromLTWH(0, 0, size.width, size.height),
//       seamlessPaint,
//     );
//   }
//
//   void _applyPostProcessingEffects(Canvas canvas, Size size) {
//     final animationValue = blendAnimation.value;
//
//     final breathingOpacity =
//         (math.sin(animationValue * 2 * math.pi) * 0.02 + 0.03) * blendStrength;
//     final breathingGradient = RadialGradient(
//       center: Alignment.center,
//       radius: 0.8 + animationValue * 0.2,
//       colors: [Colors.white.withOpacity(breathingOpacity), Colors.transparent],
//       stops: [0.5, 1.0],
//     );
//
//     final breathingPaint = Paint()
//       ..shader = breathingGradient.createShader(
//         Rect.fromLTWH(0, 0, size.width, size.height),
//       )
//       ..blendMode = BlendMode.softLight;
//
//     canvas.drawRect(
//       Rect.fromLTWH(0, 0, size.width, size.height),
//       breathingPaint,
//     );
//   }
//
//   void _paintStandardLayout(Canvas canvas, Size size) {
//     for (final photo in photos) {
//       if (photo.decodedImage == null) continue;
//
//       canvas.save();
//
//       canvas.translate(photo.position.dx, photo.position.dy);
//       if (photo.rotation != 0) {
//         canvas.translate(photo.size.width / 2, photo.size.height / 2);
//         canvas.rotate(photo.rotation);
//         canvas.translate(-photo.size.width / 2, -photo.size.height / 2);
//       }
//       canvas.scale(photo.scale);
//
//       final paint = Paint()
//         ..blendMode = photo.blendMode
//         ..color = Colors.white.withOpacity(photo.opacity);
//
//       if (photo.brightness != 0.0 ||
//           photo.contrast != 1.0 ||
//           photo.saturation != 1.0) {
//         paint.colorFilter = ColorFilter.matrix(
//           _buildAdvancedColorMatrix(
//             brightness: photo.brightness,
//             contrast: photo.contrast,
//             saturation: photo.saturation,
//           ),
//         );
//       }
//
//       if (photo.cornerRadius > 0) {
//         final clipPath = Path()
//           ..addRRect(
//             RRect.fromRectAndRadius(
//               Rect.fromLTWH(0, 0, photo.size.width, photo.size.height),
//               Radius.circular(photo.cornerRadius),
//             ),
//           );
//         canvas.clipPath(clipPath);
//       }
//
//       final srcRect = Rect.fromLTWH(
//         0,
//         0,
//         photo.decodedImage!.width.toDouble(),
//         photo.decodedImage!.height.toDouble(),
//       );
//       final dstRect = Rect.fromLTWH(0, 0, photo.size.width, photo.size.height);
//
//       canvas.drawImageRect(photo.decodedImage!, srcRect, dstRect, paint);
//
//       canvas.restore();
//     }
//   }
//
//   void _drawSelectionIndicators(Canvas canvas) {
//     for (final photo in photos) {
//       if (photo.isSelected || photo.isEditing) {
//         final selectionPaint = Paint()
//           ..color = photo.isEditing ? Colors.blue : Colors.purple
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 3;
//
//         final selectionRect = Rect.fromLTWH(
//           photo.position.dx - 3,
//           photo.position.dy - 3,
//           photo.size.width + 6,
//           photo.size.height + 6,
//         );
//
//         if (photo.cornerRadius > 0) {
//           canvas.drawRRect(
//             RRect.fromRectAndRadius(
//               selectionRect,
//               Radius.circular(photo.cornerRadius + 3),
//             ),
//             selectionPaint,
//           );
//         } else {
//           canvas.drawRect(selectionRect, selectionPaint);
//         }
//
//         final textPainter = TextPainter(
//           text: TextSpan(
//             text: '${photo.frameIndex + 1}',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               shadows: [Shadow(blurRadius: 2, color: Colors.black54)],
//             ),
//           ),
//           textDirection: TextDirection.ltr,
//         );
//         textPainter.layout();
//
//         final numberBg = Paint()
//           ..color = photo.isEditing ? Colors.blue : Colors.purple
//           ..style = PaintingStyle.fill;
//
//         final numberRect = Rect.fromLTWH(
//           photo.position.dx - 2,
//           photo.position.dy - 25,
//           26,
//           22,
//         );
//
//         canvas.drawRRect(
//           RRect.fromRectAndRadius(numberRect, Radius.circular(11)),
//           numberBg,
//         );
//
//         textPainter.paint(
//           canvas,
//           Offset(photo.position.dx + 6, photo.position.dy - 23),
//         );
//       }
//     }
//   }
//
//   void _drawEditingControls(Canvas canvas) {
//     for (final photo in photos) {
//       if (photo.isEditing) {
//         final rect = Rect.fromLTWH(
//           photo.position.dx,
//           photo.position.dy,
//           photo.size.width,
//           photo.size.height,
//         );
//
//         final handlePaint = Paint()
//           ..color = Colors.blue
//           ..style = PaintingStyle.fill;
//
//         final handleBorderPaint = Paint()
//           ..color = Colors.white
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 2;
//
//         final handleSize = 14.0;
//
//         final handles = [
//           Offset(rect.left, rect.top),
//           Offset(rect.right, rect.top),
//           Offset(rect.left, rect.bottom),
//           Offset(rect.right, rect.bottom),
//         ];
//
//         for (final handle in handles) {
//           canvas.drawCircle(handle, handleSize / 2, handlePaint);
//           canvas.drawCircle(handle, handleSize / 2, handleBorderPaint);
//         }
//
//         final rotationHandle = Offset(rect.center.dx, rect.top - 25);
//         canvas.drawCircle(
//           rotationHandle,
//           handleSize / 2,
//           Paint()..color = Colors.green,
//         );
//         canvas.drawCircle(rotationHandle, handleSize / 2, handleBorderPaint);
//       }
//     }
//   }
//
//   List<double> _buildAdvancedColorMatrix({
//     required double brightness,
//     required double contrast,
//     required double saturation,
//   }) {
//     final b = brightness * 255;
//     final c = contrast;
//     final s = saturation;
//
//     return [
//       c * (0.213 + 0.787 * s),
//       c * (0.715 - 0.715 * s),
//       c * (0.072 - 0.072 * s),
//       0,
//       b,
//       c * (0.213 - 0.213 * s),
//       c * (0.715 + 0.285 * s),
//       c * (0.072 - 0.072 * s),
//       0,
//       b,
//       c * (0.213 - 0.213 * s),
//       c * (0.715 - 0.715 * s),
//       c * (0.072 + 0.928 * s),
//       0,
//       b,
//       0,
//       0,
//       0,
//       1,
//       0,
//     ];
//   }
//
//   @override
//   bool shouldRepaint(CustomPainter oldDelegate) => true;
// }
//
// class LayoutPreviewPainterBlend extends CustomPainter {
//   final BlendLayout layout;
//
//   LayoutPreviewPainterBlend(this.layout);
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final scaleX = size.width / 700;
//     final scaleY = size.height / 500;
//     final scale = math.min(scaleX, scaleY);
//
//     for (int i = 0; i < math.min(layout.frames.length, 8); i++) {
//       final frame = layout.frames[i];
//       final scaledRect = Rect.fromLTWH(
//         frame.rect.left * scale,
//         frame.rect.top * scale,
//         frame.rect.width * scale,
//         frame.rect.height * scale,
//       );
//
//       final gradient = LinearGradient(
//         colors: [
//           layout.primaryColor.withOpacity(0.8 - (i * 0.08)),
//           layout.secondaryColor.withOpacity(0.6 - (i * 0.06)),
//         ],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       );
//
//       final paint = Paint()
//         ..shader = gradient.createShader(scaledRect)
//         ..style = PaintingStyle.fill;
//
//       if (frame.cornerRadius > 0) {
//         canvas.drawRRect(
//           RRect.fromRectAndRadius(
//             scaledRect,
//             Radius.circular(frame.cornerRadius * scale),
//           ),
//           paint,
//         );
//       } else {
//         canvas.drawRect(scaledRect, paint);
//       }
//
//       final borderPaint = Paint()
//         ..color = Colors.white.withOpacity(0.6)
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 1;
//
//       if (frame.cornerRadius > 0) {
//         canvas.drawRRect(
//           RRect.fromRectAndRadius(
//             scaledRect,
//             Radius.circular(frame.cornerRadius * scale),
//           ),
//           borderPaint,
//         );
//       } else {
//         canvas.drawRect(scaledRect, borderPaint);
//       }
//     }
//
//     final badgePaint = Paint()..color = layout.primaryColor.withOpacity(0.8);
//
//     final badgeRect = Rect.fromLTWH(2, size.height - 14, 60, 12);
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(badgeRect, Radius.circular(6)),
//       badgePaint,
//     );
//
//     final textPainter = TextPainter(
//       text: TextSpan(
//         text: layout.category.split(' ').first.toUpperCase(),
//         style: TextStyle(
//           color: Colors.white,
//           fontSize: 7,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//       textDirection: TextDirection.ltr,
//     );
//     textPainter.layout();
//     textPainter.paint(canvas, Offset(4, size.height - 12));
//   }
//
//   @override
//   bool shouldRepaint(CustomPainter oldDelegate) => false;
// }
