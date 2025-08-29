import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'enhanced_model.dart';

extension GridPhotoItemCopyWith on GridPhotoItem {
  GridPhotoItem copyWith({
    String? id,
    Uint8List? originalImageBytes,
    ui.Image? originalImage,
    int? gridRow,
    int? gridCol,
    int? rowSpan,
    int? colSpan,
    double? scale,
    Offset? imageOffset,
    double? rotation,
    double? opacity,
    bool? isSelected,
    bool? isFlippedH,
    bool? isFlippedV,
    bool? isDragging,
    bool? isDragTarget,
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? tint,
    double? fade,
    double? sharpness,
    double? vignette,
    String? filterName,
    double? filterIntensity,
    ImageFitMode? fitMode,
  }) {
    return GridPhotoItem(
      id: id ?? this.id,
      originalImageBytes: originalImageBytes ?? this.originalImageBytes,
      originalImage: originalImage ?? this.originalImage,
      gridRow: gridRow ?? this.gridRow,
      gridCol: gridCol ?? this.gridCol,
      rowSpan: rowSpan ?? this.rowSpan,
      colSpan: colSpan ?? this.colSpan,
      scale: scale ?? this.scale,
      imageOffset: imageOffset ?? this.imageOffset,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      isSelected: isSelected ?? this.isSelected,
      isFlippedH: isFlippedH ?? this.isFlippedH,
      isFlippedV: isFlippedV ?? this.isFlippedV,
      isDragging: isDragging ?? this.isDragging,
      isDragTarget: isDragTarget ?? this.isDragTarget,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      warmth: warmth ?? this.warmth,
      tint: tint ?? this.tint,
      fade: fade ?? this.fade,
      sharpness: sharpness ?? this.sharpness,
      vignette: vignette ?? this.vignette,
      filterName: filterName ?? this.filterName,
      filterIntensity: filterIntensity ?? this.filterIntensity,
      fitMode: fitMode ?? this.fitMode,
    );
  }
}

extension GridTextItemCopyWith on GridTextItem {
  GridTextItem copyWith({
    String? id,
    String? text,
    Offset? position,
    double? fontSize,
    Color? color,
    String? fontFamily,
    FontWeight? fontWeight,
    TextAlign? alignment,
    bool? hasOutline,
    bool? hasShadow,
    bool? hasBackground,
    Color? outlineColor,
    Color? shadowColor,
    Color? backgroundColor,
    double? rotation,
    String? animation,
    bool? isSelected,
    bool? showControls,
    bool? isEditing,
    int? animationTrigger,
  }) {
    return GridTextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      fontFamily: fontFamily ?? this.fontFamily,
      fontWeight: fontWeight ?? this.fontWeight,
      alignment: alignment ?? this.alignment,
      hasOutline: hasOutline ?? this.hasOutline,
      hasShadow: hasShadow ?? this.hasShadow,
      hasBackground: hasBackground ?? this.hasBackground,
      outlineColor: outlineColor ?? this.outlineColor,
      shadowColor: shadowColor ?? this.shadowColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      rotation: rotation ?? this.rotation,
      animation: animation ?? this.animation,
      isSelected: isSelected ?? this.isSelected,
      showControls: showControls ?? this.showControls,
      isEditing: isEditing ?? this.isEditing,
      animationTrigger: animationTrigger ?? this.animationTrigger,
    );
  }
}

extension EffectItemCopyWith on EffectItem {
  EffectItem copyWith({
    String? id,
    String? type,
    String? name,
    bool? isActive,
    double? intensity,
  }) {
    return EffectItem(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      intensity: intensity ?? this.intensity,
    );
  }
}

extension ListExtensions<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (T element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

enum CollageMode { grid, aiBlend, stitch }

enum CollageStep { selectMode, selectImages, gridEditor }

enum BackgroundType { color, image, transparent, gradient, pattern, blur }

enum CanvasMode {
  canvas,
  filter,
  adjust,
  effect,
  background,
  sticker,
  text,
  doodle,
  frame,
  rotate,
}

enum DrawingTool { pen, brush, marker, eraser }

enum ImageFitMode {
  fit, // Show complete image (like BoxFit.contain)
  fill, // Fill cell completely (like BoxFit.cover)
  stretch, // Stretch to fit (like BoxFit.fill)
}

class GridPhotoItem {
  final String id;
  Uint8List originalImageBytes;
  ui.Image? originalImage;

  int gridRow;
  int gridCol;
  int rowSpan;
  int colSpan;

  double scale;
  Offset imageOffset;
  double rotation;
  bool isFlippedH;
  bool isFlippedV;
  bool isSelected;
  bool isDragging;
  bool isDragTarget;

  String? filterName;
  double filterIntensity;
  double opacity;
  double brightness;
  double contrast;
  double saturation;
  double warmth;
  double tint;
  double fade;
  double sharpness;
  double vignette;

  double animationProgress;
  bool isSwapping;

  String? layoutCellId; // Links to EnhancedGridCell
  ShapeType cellShape; // Shape for this cell
  double cellRotation; // Additional rotation from layout
  int cellZIndex; // Z-order for overlapping layouts

  final ImageFitMode fitMode; // ADD this

  final Rect? cropRect;
  final bool isCropped;

  GridPhotoItem({
    required this.id,
    required this.originalImageBytes,
    this.originalImage,
    this.gridRow = 0,
    this.gridCol = 0,
    this.rowSpan = 1,
    this.colSpan = 1,
    this.scale = 1.0,
    this.imageOffset = Offset.zero,
    this.rotation = 0.0,
    this.isFlippedH = false,
    this.isFlippedV = false,
    this.isSelected = false,
    this.isDragging = false,
    this.isDragTarget = false,
    this.filterName,
    this.filterIntensity = 1.0,
    this.opacity = 1.0,
    this.brightness = 0.0,
    this.contrast = 0.0,
    this.saturation = 0.0,
    this.warmth = 0.0,
    this.tint = 0.0,
    this.fade = 0.0,
    this.sharpness = 0.0,
    this.vignette = 0.0,
    this.animationProgress = 0.0,
    this.isSwapping = false,
    this.layoutCellId,
    this.cellShape = ShapeType.rectangle,
    this.cellRotation = 0.0,
    this.cellZIndex = 0,
    this.fitMode =
        ImageFitMode.fit, // Provide a default value or require as a parameter
        this.cropRect,
        this.isCropped = false,
  });

  GridPhotoItem copyWith({
    String? id,
    Uint8List? originalImageBytes,
    ui.Image? originalImage,
    int? gridRow,
    int? gridCol,
    int? rowSpan,
    int? colSpan,
    double? scale,
    Offset? imageOffset,
    double? rotation,
    bool? isFlippedH,
    bool? isFlippedV,
    bool? isSelected,
    bool? isDragging,
    bool? isDragTarget,
    String? filterName,
    double? filterIntensity,
    double? opacity,
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? tint,
    double? fade,
    double? sharpness,
    double? vignette,
    double? animationProgress,
    bool? isSwapping,
    String? layoutCellId,
    ShapeType? cellShape,
    double? cellRotation,
    int? cellZIndex,
    ImageFitMode? fitMode,
    Rect? cropRect,
     bool? isCropped,
  }) {
    return GridPhotoItem(
      id: id ?? this.id,
      originalImageBytes: originalImageBytes ?? this.originalImageBytes,
      originalImage: originalImage ?? this.originalImage,
      gridRow: gridRow ?? this.gridRow,
      gridCol: gridCol ?? this.gridCol,
      rowSpan: rowSpan ?? this.rowSpan,
      colSpan: colSpan ?? this.colSpan,
      scale: scale ?? this.scale,
      imageOffset: imageOffset ?? this.imageOffset,
      rotation: rotation ?? this.rotation,
      isFlippedH: isFlippedH ?? this.isFlippedH,
      isFlippedV: isFlippedV ?? this.isFlippedV,
      isSelected: isSelected ?? this.isSelected,
      isDragging: isDragging ?? this.isDragging,
      isDragTarget: isDragTarget ?? this.isDragTarget,
      filterName: filterName ?? this.filterName,
      filterIntensity: filterIntensity ?? this.filterIntensity,
      opacity: opacity ?? this.opacity,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      warmth: warmth ?? this.warmth,
      tint: tint ?? this.tint,
      fade: fade ?? this.fade,
      sharpness: sharpness ?? this.sharpness,
      vignette: vignette ?? this.vignette,
      animationProgress: animationProgress ?? this.animationProgress,
      isSwapping: isSwapping ?? this.isSwapping,
      layoutCellId: layoutCellId ?? this.layoutCellId,
      cellShape: cellShape ?? this.cellShape,
      cellRotation: cellRotation ?? this.cellRotation,
      cellZIndex: cellZIndex ?? this.cellZIndex,
      fitMode: fitMode ?? this.fitMode,
      cropRect: cropRect ?? this.cropRect,
      isCropped: isCropped ?? this.isCropped,
    );
  }
}

class DoodlePath {
  final String id;
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final DrawingTool tool;
  final double opacity;
  final String brushType; // New
  final bool isComplete; // New

  const DoodlePath({
    required this.id,
    required this.points,
    required this.color,
    required this.strokeWidth,
    required this.tool,
    this.opacity = 1.0,
    this.brushType = 'pen',
    this.isComplete = true,
  });

  DoodlePath copyWith({
    String? id,
    List<Offset>? points,
    Color? color,
    double? strokeWidth,
    DrawingTool? tool,
    double? opacity,
    String? brushType,
    bool? isComplete,
  }) {
    return DoodlePath(
      id: id ?? this.id,
      points: points ?? this.points,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      tool: tool ?? this.tool,
      opacity: opacity ?? this.opacity,
      brushType: brushType ?? this.brushType,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

class GridTextItem {
  final String id;
  final String text;
  final Offset position;
  final double fontSize;
  final Color color;
  final String fontFamily;
  final FontWeight fontWeight;
  final TextAlign alignment;
  final bool hasOutline;
  final Color outlineColor;
  final bool hasShadow;
  final Color shadowColor;
  final bool hasBackground;
  final Color backgroundColor;
  final double rotation;
  final String animation;
  final int animationTrigger;
  final bool isSelected;
  final bool showControls;
  final bool isEditing;

  const GridTextItem({
    required this.id,
    this.text = 'Your Text',
    this.position = const Offset(100, 100),
    this.fontSize = 24.0,
    this.color = Colors.white,
    this.fontFamily = 'Roboto',
    this.fontWeight = FontWeight.w400,
    this.alignment = TextAlign.center,
    this.hasOutline = false,
    this.outlineColor = Colors.black,
    this.hasShadow = false,
    this.shadowColor = Colors.black,
    this.hasBackground = false,
    this.backgroundColor = Colors.black,
    this.rotation = 0.0,
    this.animation = 'None',
    this.animationTrigger = 0,
    this.isSelected = false,
    this.showControls = false,
    this.isEditing = false,
  });

  GridTextItem copyWith({
    String? id,
    String? text,
    Offset? position,
    double? fontSize,
    Color? color,
    String? fontFamily,
    FontWeight? fontWeight,
    TextAlign? alignment,
    bool? hasOutline,
    Color? outlineColor,
    bool? hasShadow,
    Color? shadowColor,
    bool? hasBackground,
    Color? backgroundColor,
    double? rotation,
    String? animation,
    int? animationTrigger,
    bool? isSelected,
    bool? showControls,
    bool? isEditing,
  }) {
    return GridTextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      fontFamily: fontFamily ?? this.fontFamily,
      fontWeight: fontWeight ?? this.fontWeight,
      alignment: alignment ?? this.alignment,
      hasOutline: hasOutline ?? this.hasOutline,
      outlineColor: outlineColor ?? this.outlineColor,
      hasShadow: hasShadow ?? this.hasShadow,
      shadowColor: shadowColor ?? this.shadowColor,
      hasBackground: hasBackground ?? this.hasBackground,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      rotation: rotation ?? this.rotation,
      animation: animation ?? this.animation,
      animationTrigger: animationTrigger ?? this.animationTrigger,
      isSelected: isSelected ?? this.isSelected,
      showControls: showControls ?? this.showControls,
      isEditing: isEditing ?? this.isEditing,
    );
  }

  @override
  String toString() {
    return 'GridTextItem(id: $id, text: $text, fontFamily: $fontFamily, fontWeight: $fontWeight, alignment: $alignment)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is GridTextItem &&
        other.id == id &&
        other.text == text &&
        other.position == position &&
        other.fontSize == fontSize &&
        other.color == color &&
        other.fontFamily == fontFamily &&
        other.fontWeight == fontWeight &&
        other.alignment == alignment;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        text.hashCode ^
        position.hashCode ^
        fontSize.hashCode ^
        color.hashCode ^
        fontFamily.hashCode ^
        fontWeight.hashCode ^
        alignment.hashCode;
  }
}

class GridLayoutTemplate {
  final String id;
  final String name;
  final int rows;
  final int cols;
  final int maxPhotos;
  final List<GridCell> cells;
  final Widget previewWidget;

  GridLayoutTemplate({
    required this.id,
    required this.name,
    required this.rows,
    required this.cols,
    required this.maxPhotos,
    required this.cells,
    required this.previewWidget,
  });
}

class GridCell {
  final int row;
  final int col;
  final int rowSpan;
  final int colSpan;
  final int photoIndex;

  GridCell({
    required this.row,
    required this.col,
    this.rowSpan = 1,
    this.colSpan = 1,
    required this.photoIndex,
  });
}

class EffectItem {
  final String id;
  final String type;
  final String name;
  final bool isActive;
  final double intensity;
  final String? selectedOption;
  final Map<String, dynamic>? optionData;
  final List<EffectSubOption> subOptions;

  EffectItem({
    required this.id,
    required this.type,
    required this.name,
    this.isActive = false,
    this.intensity = 0.5,
    this.selectedOption,
    this.optionData,
    this.subOptions = const [],
  });

  EffectItem copyWith({
    String? id,
    String? type,
    String? name,
    bool? isActive,
    double? intensity,
    String? selectedOption,
    Map<String, dynamic>? optionData,
    List<EffectSubOption>? subOptions,
  }) {
    return EffectItem(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      intensity: intensity ?? this.intensity,
      selectedOption: selectedOption ?? this.selectedOption,
      optionData: optionData ?? this.optionData,
      subOptions: subOptions ?? this.subOptions,
    );
  }
}

class EffectSubOption {
  final String id;
  final String name;
  final String
  type; // 'slider', 'dual_slider', 'layout', 'color', 'color_slider', 'firework'
  final bool isActive;
  final double intensity;
  final String? selectedColor;
  final String? selectedLayout;
  final Map<String, double>? dualValues;
  final List<String>? colors;
  final List<String>? layouts;

  EffectSubOption({
    required this.id,
    required this.name,
    required this.type,
    this.isActive = false,
    this.intensity = 0.5,
    this.selectedColor,
    this.selectedLayout,
    this.dualValues,
    this.colors,
    this.layouts,
  });

  EffectSubOption copyWith({
    String? id,
    String? name,
    String? type,
    bool? isActive,
    double? intensity,
    String? selectedColor,
    String? selectedLayout,
    Map<String, double>? dualValues,
    List<String>? colors,
    List<String>? layouts,
  }) {
    return EffectSubOption(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      intensity: intensity ?? this.intensity,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedLayout: selectedLayout ?? this.selectedLayout,
      dualValues: dualValues ?? this.dualValues,
      colors: colors ?? this.colors,
      layouts: layouts ?? this.layouts,
    );
  }
}

extension FirstWhereExt<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (T element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

extension GridPhotoItemExtensions on GridPhotoItem {
  GridPhotoItem toExportCopy() {
    return copyWith(isSelected: false, isDragging: false, isDragTarget: false);
  }

  GridPhotoItem toEditingCopy() {
    return copyWith(isDragging: false, isDragTarget: false);
  }
}

extension GridTextItemExtensions on GridTextItem {
  GridTextItem toExportCopy() {
    return copyWith(isSelected: false, isEditing: false, showControls: false);
  }

  GridTextItem toEditingCopy() {
    return copyWith(
      isEditing: false, // Not actively editing
    );
  }
}

enum ExportMode { editing, exporting, previewing }

enum ToolContentSize { small, medium, large, xlarge }

extension ToolContentSizeExtensions on ToolContentSize {
  double getHeightMultiplier(bool isMobile) {
    switch (this) {
      case ToolContentSize.small:
        return isMobile ? 0.15 : 0.12; // 15% mobile, 12% desktop
      case ToolContentSize.medium:
        return isMobile ? 0.25 : 0.20; // 25% mobile, 20% desktop
      case ToolContentSize.large:
        return isMobile ? 0.40 : 0.35; // 40% mobile, 35% desktop
      case ToolContentSize.xlarge:
        return isMobile ? 0.60 : 0.50; // 60% mobile, 50% desktop
    }
  }

  bool requiresScrolling(double screenHeight, bool isMobile) {
    final maxHeight = screenHeight * (isMobile ? 0.6 : 0.7);
    final calculatedHeight = screenHeight * getHeightMultiplier(isMobile);
    return calculatedHeight > maxHeight;
  }
}

Map<String, ToolContentSize> toolContentSizes = {
  'Background': ToolContentSize.small,
  'Border': ToolContentSize.small,
  'Canvas': ToolContentSize.small,
  'Text': ToolContentSize.medium,
  'Rotate': ToolContentSize.medium,
  'Stickers': ToolContentSize.medium,
  'Frame': ToolContentSize.medium,
  'Filter': ToolContentSize.large,
  'Adjust': ToolContentSize.large,
  'Effect': ToolContentSize.large,
  'Doodle': ToolContentSize.large,
  'Layout': ToolContentSize.xlarge,
  'Gallery': ToolContentSize.xlarge,
};

class ExportSettings {
  final String resolution;
  final String format;
  final bool removeIndicators;
  final bool removeControls;
  final bool removeSelections;
  final double pixelRatio;
  final ExportMode mode;

  const ExportSettings({
    this.resolution = '1080p',
    this.format = 'PNG',
    this.removeIndicators = true,
    this.removeControls = true,
    this.removeSelections = true,
    this.pixelRatio = 2.5,
    this.mode = ExportMode.exporting,
  });

  ExportSettings copyWith({
    String? resolution,
    String? format,
    bool? removeIndicators,
    bool? removeControls,
    bool? removeSelections,
    double? pixelRatio,
    ExportMode? mode,
  }) {
    return ExportSettings(
      resolution: resolution ?? this.resolution,
      format: format ?? this.format,
      removeIndicators: removeIndicators ?? this.removeIndicators,
      removeControls: removeControls ?? this.removeControls,
      removeSelections: removeSelections ?? this.removeSelections,
      pixelRatio: pixelRatio ?? this.pixelRatio,
      mode: mode ?? this.mode,
    );
  }

  double getPixelRatio() {
    switch (resolution) {
      case '720p':
        return 1.5;
      case '1080p':
        return 2.5;
      case '4K':
        return 4.0;
      default:
        return 2.5;
    }
  }
}

class DynamicNavState {
  final double currentHeight;
  final double targetHeight;
  final double minHeight;
  final double maxHeight;
  final bool isExpanded;
  final bool isScrollable;
  final String activeTab;
  final ToolContentSize contentSize;

  const DynamicNavState({
    this.currentHeight = 80.0,
    this.targetHeight = 80.0,
    this.minHeight = 80.0,
    this.maxHeight = 400.0,
    this.isExpanded = false,
    this.isScrollable = false,
    this.activeTab = 'Layout',
    this.contentSize = ToolContentSize.medium,
  });

  DynamicNavState copyWith({
    double? currentHeight,
    double? targetHeight,
    double? minHeight,
    double? maxHeight,
    bool? isExpanded,
    bool? isScrollable,
    String? activeTab,
    ToolContentSize? contentSize,
  }) {
    return DynamicNavState(
      currentHeight: currentHeight ?? this.currentHeight,
      targetHeight: targetHeight ?? this.targetHeight,
      minHeight: minHeight ?? this.minHeight,
      maxHeight: maxHeight ?? this.maxHeight,
      isExpanded: isExpanded ?? this.isExpanded,
      isScrollable: isScrollable ?? this.isScrollable,
      activeTab: activeTab ?? this.activeTab,
      contentSize: contentSize ?? this.contentSize,
    );
  }

  bool shouldScroll(double screenHeight, bool isMobile) {
    return contentSize.requiresScrolling(screenHeight, isMobile);
  }

  double getExpansionPercentage(double screenHeight) {
    return (currentHeight / screenHeight) * 100;
  }

  bool isSignificantlyExpanded(double screenHeight) {
    return getExpansionPercentage(screenHeight) > 25;
  }
}

class ResponsiveBreakpoints {
  static const double mobileMax = 767;
  static const double tabletMax = 1023;
  static const double desktopMin = 1024;

  static bool isMobile(double width) => width <= mobileMax;
  static bool isTablet(double width) => width > mobileMax && width <= tabletMax;
  static bool isDesktop(double width) => width > tabletMax;

  static double getDynamicSize(
    double width, {
    double mobile = 16.0,
    double tablet = 18.0,
    double desktop = 20.0,
  }) {
    if (isMobile(width)) return mobile;
    if (isTablet(width)) return tablet;
    return desktop;
  }

  static int getGridColumns(
    double width, {
    int mobile = 3,
    int tablet = 4,
    int desktop = 5,
  }) {
    if (isMobile(width)) return mobile;
    if (isTablet(width)) return tablet;
    return desktop;
  }
}
