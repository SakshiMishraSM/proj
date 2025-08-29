import 'dart:ui';
import 'enhanced_model.dart';
import 'enhanced_sticker_model.dart';
import 'model.dart';
class AppStateForRedoUndo {
  final List<GridPhotoItem> photos;
  final List<GridTextItem> textItems;
  final List<StickerItem> stickers;
  final List<DoodlePath> doodlePaths;
  final EnhancedLayoutTemplate? currentLayout;
  final int currentLayoutIndex;
  final String globalFilter;
  final double globalFilterIntensity;
  final double globalBrightness;
  final double globalContrast;
  final double globalSaturation;
  final double globalWarmth;
  final double globalTint;
  final double globalFade;
  final double globalSharpness;
  final double globalVignette;
  final BackgroundType backgroundType;
  final Color backgroundColor;
  final List<Color> gradientColors;
  final String patternType;
  final bool showBorder;
  final double borderWidth;
  final Color borderColor;
  final double innerSpacing;
  final double outerSpacing;
  final double cornerRadius;
  final double borderThickness;
  final double borderRadius;
  final bool borderEnabled;
  final String frameType;
  final double frameOpacity;
  final double frameThickness;
  final Color frameColor;
  final double canvasWidth;
  final double canvasHeight;
  final String currentCanvasRatio;
  final double canvasRotation;
  final String actionDescription;
  final DateTime timestamp;

  AppStateForRedoUndo({
    required this.photos,
    required this.textItems,
    required this.stickers,
    required this.doodlePaths,
    required this.currentLayout,
    required this.currentLayoutIndex,
    required this.globalFilter,
    required this.globalFilterIntensity,
    required this.globalBrightness,
    required this.globalContrast,
    required this.globalSaturation,
    required this.globalWarmth,
    required this.globalTint,
    required this.globalFade,
    required this.globalSharpness,
    required this.globalVignette,
    required this.backgroundType,
    required this.backgroundColor,
    required this.gradientColors,
    required this.patternType,
    required this.showBorder,
    required this.borderWidth,
    required this.borderColor,
    required this.innerSpacing,
    required this.outerSpacing,
    required this.cornerRadius,
    required this.borderThickness,
    required this.borderRadius,
    required this.borderEnabled,
    required this.frameType,
    required this.frameOpacity,
    required this.frameThickness,
    required this.frameColor,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.currentCanvasRatio,
    required this.canvasRotation,
    required this.actionDescription,
    required this.timestamp,
  });

  AppStateForRedoUndo copyWith({
    List<GridPhotoItem>? photos,
    List<GridTextItem>? textItems,
    List<StickerItem>? stickers,
    List<DoodlePath>? doodlePaths,
    EnhancedLayoutTemplate? currentLayout,
    int? currentLayoutIndex,
    String? globalFilter,
    double? globalFilterIntensity,
    double? globalBrightness,
    double? globalContrast,
    double? globalSaturation,
    double? globalWarmth,
    double? globalTint,
    double? globalFade,
    double? globalSharpness,
    double? globalVignette,
    BackgroundType? backgroundType,
    Color? backgroundColor,
    List<Color>? gradientColors,
    String? patternType,
    bool? showBorder,
    double? borderWidth,
    Color? borderColor,
    double? innerSpacing,
    double? outerSpacing,
    double? cornerRadius,
    double? borderThickness,
    double? borderRadius,
    bool? borderEnabled,
    String? frameType,
    double? frameOpacity,
    double? frameThickness,
    Color? frameColor,
    double? canvasWidth,
    double? canvasHeight,
    String? currentCanvasRatio,
    double? canvasRotation,
    String? actionDescription,
    DateTime? timestamp,
  }) {
    return AppStateForRedoUndo(
      photos: photos ?? List.from(this.photos),
      textItems: textItems ?? List.from(this.textItems),
      stickers: stickers ?? List.from(this.stickers),
      doodlePaths: doodlePaths ?? List.from(this.doodlePaths),
      currentLayout: currentLayout ?? this.currentLayout,
      currentLayoutIndex: currentLayoutIndex ?? this.currentLayoutIndex,
      globalFilter: globalFilter ?? this.globalFilter,
      globalFilterIntensity: globalFilterIntensity ?? this.globalFilterIntensity,
      globalBrightness: globalBrightness ?? this.globalBrightness,
      globalContrast: globalContrast ?? this.globalContrast,
      globalSaturation: globalSaturation ?? this.globalSaturation,
      globalWarmth: globalWarmth ?? this.globalWarmth,
      globalTint: globalTint ?? this.globalTint,
      globalFade: globalFade ?? this.globalFade,
      globalSharpness: globalSharpness ?? this.globalSharpness,
      globalVignette: globalVignette ?? this.globalVignette,
      backgroundType: backgroundType ?? this.backgroundType,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      gradientColors: gradientColors ?? List.from(this.gradientColors),
      patternType: patternType ?? this.patternType,
      showBorder: showBorder ?? this.showBorder,
      borderWidth: borderWidth ?? this.borderWidth,
      borderColor: borderColor ?? this.borderColor,
      innerSpacing: innerSpacing ?? this.innerSpacing,
      outerSpacing: outerSpacing ?? this.outerSpacing,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      borderThickness: borderThickness ?? this.borderThickness,
      borderRadius: borderRadius ?? this.borderRadius,
      borderEnabled: borderEnabled ?? this.borderEnabled,
      frameType: frameType ?? this.frameType,
      frameOpacity: frameOpacity ?? this.frameOpacity,
      frameThickness: frameThickness ?? this.frameThickness,
      frameColor: frameColor ?? this.frameColor,
      canvasWidth: canvasWidth ?? this.canvasWidth,
      canvasHeight: canvasHeight ?? this.canvasHeight,
      currentCanvasRatio: currentCanvasRatio ?? this.currentCanvasRatio,
      canvasRotation: canvasRotation ?? this.canvasRotation,
      actionDescription: actionDescription ?? this.actionDescription,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
