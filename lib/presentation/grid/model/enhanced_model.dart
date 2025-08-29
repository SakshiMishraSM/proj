import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/theme_helper.dart';
import '../controller.dart';
import 'enhanced_sticker_model.dart';
import 'model.dart';
import '../painter.dart';

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

enum LShapeDirection {
  rightThenDown, // Top arm: →↓
  leftThenUp, // Bottom arm: ←↑
  downThenLeft, // Right arm: ↓←
  upThenRight, // Left arm: ↑→
}

Path _createLShapedArm(LShapeDirection direction) {
  final path = Path();

  switch (direction) {
    case LShapeDirection.rightThenDown:
      path.moveTo(0.0, 0.3); // Start point
      path.lineTo(0.7, 0.3); // Go right (horizontal part)
      path.lineTo(0.7, 1.0); // Bend down (vertical part)
      path.lineTo(0.4, 1.0); // Thickness of vertical part
      path.lineTo(0.4, 0.6); // Inner corner
      path.lineTo(0.0, 0.6); // Back to start
      path.close();
      break;

    case LShapeDirection.leftThenUp:
      path.moveTo(1.0, 0.3); // Start point
      path.lineTo(0.3, 0.3); // Go left (horizontal part)
      path.lineTo(0.3, 0.0); // Bend up (vertical part)
      path.lineTo(0.6, 0.0); // Thickness of vertical part
      path.lineTo(0.6, 0.6); // Inner corner
      path.lineTo(1.0, 0.6); // Back to start
      path.close();
      break;

    case LShapeDirection.downThenLeft:
      path.moveTo(0.3, 0.0); // Start point
      path.lineTo(0.3, 0.7); // Go down (vertical part)
      path.lineTo(0.0, 0.7); // Bend left (horizontal part)
      path.lineTo(0.0, 0.4); // Thickness of horizontal part
      path.lineTo(0.6, 0.4); // Inner corner
      path.lineTo(0.6, 0.0); // Back to start
      path.close();
      break;

    case LShapeDirection.upThenRight:
      path.moveTo(0.3, 1.0); // Start point
      path.lineTo(0.3, 0.3); // Go up (vertical part)
      path.lineTo(1.0, 0.3); // Bend right (horizontal part)
      path.lineTo(1.0, 0.6); // Thickness of horizontal part
      path.lineTo(0.6, 0.6); // Inner corner
      path.lineTo(0.6, 1.0); // Back to start
      path.close();
      break;
  }

  return path;
}

enum LayoutType {
  grid,
  spiral,
  flower,
  heart,
  zigzag,
  staggered,
  shaped,
  asymmetrical,
  overlapping,
  polaroid,
  circle,
  triangle,
  star,
  blob,
  honeycomb,
  radial,
  wave,
  diamond,
  fusion,
  mosaic,
  symbolic,
}

enum ShapeType {
  rectangle,
  circle,
  heart,
  star,
  triangle,
  blob,
  polaroid,
  diamond,
  flower,
  hexagon,
  oval,
  symbolic,

  pentagon, // 5-sided shape
  roundedSquare, // square with rounded corners
  frame, // for the outlined rectangle
  starSix, // 6-point star
  triangleReverse, // upside down triangle
  landscape, // wide rectangle
  portrait, // tall rectangle
  hexagonSharp, // hexagon with sharp top/bottom
  hexagonSharpLR, // hexagon with sharp left/right
  triangleUpperLeft, // Upper-left triangle (diagonal split)
  triangleLowerRight, // Lower-right triangle (diagonal split)
  triangleUpperRight, // Upper-right triangle (reverse diagonal)
  triangleLowerLeft, // Lower-left triangle (reverse diagonal)
  slightSlashUpper, // Upper part of slight slash (/)
  slightSlashLower, // Lower part of slight slash (/)
  slightBackslashUpper, // Upper part of slight backslash (\)
  slightBackslashLower, // Lower part of slight backslash (\)
  verticalSlantLeft, // Left part of vertical slant
  verticalSlantRight, // Right part of vertical slant
  verticalSlantReverseLeft, // Left part of reverse vertical slant (65% to 35%)
  verticalSlantReverseRight, // Right part of reverse vertical slant (65% to 35%)
}

class EnhancedGridCell {
  final int photoIndex;
  final Rect bounds; // Relative bounds (0.0 to 1.0)
  final ShapeType shape;
  final double rotation;
  final bool isOverlapping;
  final int zIndex;
  final double opacity;
  final BorderRadius? borderRadius;
  final Path? customPath;

  final bool seamlessBlend;
  final double blendRadius;
  final BlendMode customBlendMode;
  final List<Color> gradientMask;
  final double maskSoftness;

  const EnhancedGridCell({
    required this.photoIndex,
    required this.bounds,
    this.shape = ShapeType.rectangle,
    this.rotation = 0.0,
    this.isOverlapping = false,
    this.zIndex = 0,
    this.opacity = 1.0,
    this.borderRadius,
    this.customPath,
    this.seamlessBlend = false,
    this.blendRadius = 20.0,
    this.customBlendMode = BlendMode.srcOver,
    this.gradientMask = const [],
    this.maskSoftness = 0.8,
  });

  EnhancedGridCell copyWith({
    int? photoIndex,
    Rect? bounds,
    ShapeType? shape,
    double? rotation,
    bool? isOverlapping,
    int? zIndex,
    double? opacity,
    BorderRadius? borderRadius,
    Path? customPath,
    bool? seamlessBlend,
    double? blendRadius,
    BlendMode? customBlendMode,
    List<Color>? gradientMask,
    double? maskSoftness,
  }) {
    return EnhancedGridCell(
      photoIndex: photoIndex ?? this.photoIndex,
      bounds: bounds ?? this.bounds,
      shape: shape ?? this.shape,
      rotation: rotation ?? this.rotation,
      isOverlapping: isOverlapping ?? this.isOverlapping,
      zIndex: zIndex ?? this.zIndex,
      opacity: opacity ?? this.opacity,
      borderRadius: borderRadius ?? this.borderRadius,
      customPath: customPath ?? this.customPath,
      seamlessBlend: seamlessBlend ?? this.seamlessBlend,
      blendRadius: blendRadius ?? this.blendRadius,
      customBlendMode: customBlendMode ?? this.customBlendMode,
      gradientMask: gradientMask ?? this.gradientMask,
      maskSoftness: maskSoftness ?? this.maskSoftness,
    );
  }
}

class EnhancedLayoutTemplate {
  final String id;
  final String name;
  final LayoutType type;
  final int imageCount;
  final List<EnhancedGridCell> cells;
  final Size preferredAspectRatio;
  final Widget Function()? previewBuilder;
  final bool isDynamic;
  final double minAspectRatio;
  final double maxAspectRatio;

  const EnhancedLayoutTemplate({
    required this.id,
    required this.name,
    required this.type,
    required this.imageCount,
    required this.cells,
    this.preferredAspectRatio = const Size(1.0, 1.0),
    this.previewBuilder,
    this.isDynamic = false,
    this.minAspectRatio = 0.5,
    this.maxAspectRatio = 2.0,
  });
}

class AdvancedLayoutLibrary {
  static final Map<int, List<EnhancedLayoutTemplate>> _layouts = {};

  static void initialize() {
    _layouts.clear();

    for (int i = 1; i <= 18; i++) {
      _layouts[i] = _generateLayoutsForCount(i);
    }
  }

  static List<EnhancedLayoutTemplate> getLayoutsForCount(int count) {
    return _layouts[count] ?? [];
  }

  static List<EnhancedLayoutTemplate> _generateLayoutsForCount(int count) {
    switch (count) {
      case 1:
        return _generateSingleImageLayouts();
      case 2:
        return _generateTwoImageLayouts();
      case 3:
        return _generateThreeImageLayouts();
      case 4:
        return _generateFourImageLayouts();
      case 5:
        return _generateFiveImageLayouts();
      case 6:
        return _generateSixImageLayouts();
      case 7:
        return _generateSevenImageLayouts();
      case 8:
        return _generateEightImageLayouts();
      case 9:
        return _generateNineImageLayouts();
      case 10:
        return _generateTenImageLayouts();
      case 11:
        return _generateElevenImageLayouts();
      case 12:
        return _generateTwelveImageLayouts();
      default:
        return [];
    }
  }

  static List<EnhancedLayoutTemplate> _generateSingleImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'single_star',
        name: 'Star',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.2, 0.15, 0.6, 0.7), // Portrait-like bounds
            shape: ShapeType.star,
          ),
        ],
        preferredAspectRatio: Size(0.8, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_pentagon',
        name: 'Circle',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_hexagon',
        name: 'Rectangle with curved edges',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.roundedSquare,
          ),
        ],
        preferredAspectRatio: Size(1.2, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_star_six',
        name: 'Heart',
        type: LayoutType.heart,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_oval_horizontal',
        name: 'Diamond',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_triangle_up',
        name: 'Triangle',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.triangle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_hexagon_sharp',
        name: 'Hexagon',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.hexagonSharp,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_triangle_reverse',
        name: 'Triangle ▽',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.triangleReverse,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_landscape',
        name: 'Landscape',
        type: LayoutType.grid,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.2, 1.0, 0.6),
            shape: ShapeType.rectangle,
          ),
        ],
        preferredAspectRatio: Size(1.6, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_portrait',
        name: 'Portrait',
        type: LayoutType.grid,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.2, 0.0, 0.6, 1.0),
            shape: ShapeType.rectangle,
          ),
        ],
        preferredAspectRatio: Size(0.75, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_pentagon_real',
        name: 'Pentagon',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.pentagon,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_hexagon_sharp_lr',
        name: 'Hex LR',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.hexagonSharpLR,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_star_six_real',
        name: 'Star 6',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.starSix,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_frame',
        name: 'Frame',
        type: LayoutType.grid,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.frame,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_rectangle',
        name: 'Rectangle',
        type: LayoutType.grid,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
            shape: ShapeType.rectangle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_oval_horizontal',
        name: 'Oval H',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.2, 0.9, 0.6),
            shape: ShapeType.oval,
          ),
        ],
        preferredAspectRatio: Size(1.5, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_oval_vertical',
        name: 'Oval V',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.2, 0.05, 0.6, 0.9),
            shape: ShapeType.oval,
          ),
        ],
        preferredAspectRatio: Size(0.75, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_flower',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.flower,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'single_blob',
        name: 'Blob',
        type: LayoutType.shaped,
        imageCount: 1,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
            shape: ShapeType.blob,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateTwoImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'two_horizontal',
        name: 'Split H',
        type: LayoutType.grid,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 1.0),
          ),
        ],
        preferredAspectRatio: Size(2.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_vertical',
        name: 'Split V',
        type: LayoutType.grid,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 2.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_large_small_h',
        name: 'Big-Small H',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.7, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 1.0),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_large_small_h_reversed',
        name: 'Small-Big H',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 1.0),
          ), // 30% on the left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.7, 1.0),
          ), // 70% on the right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_large_small_v',
        name: 'Big-Small V',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.7, 1.0, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'small_big_v',
        name: 'Small-Big V',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.3),
          ), // Smaller upper part
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.3, 1.0, 0.7),
          ), // Larger lower part
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_diagonal',
        name: 'Diagonal',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.7, 0.7),
            rotation: -10,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.7, 0.7),
            rotation: 10,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
     
      // EnhancedLayoutTemplate(
      //   id: 'two_diagonal_split',
      //   name: 'Diagonal Split',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperLeft,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleLowerRight,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      // EnhancedLayoutTemplate(
      //   id: 'two_diagonal_reverse',
      //   name: 'Diagonal Reverse',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperRight,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleLowerLeft,
      //       zIndex: 1,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      EnhancedLayoutTemplate(
        id: 'two_squares_diagonal',
        name: 'Squares Diagonal',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5), // Top-right square
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5), // Bottom-left square
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_portrait_diagonal',
        name: 'Portrait Diagonal',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.52,
              0.0,
              0.48,
              0.7,
            ), // Top-right portrait (closer)
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.0,
              0.3,
              0.48,
              0.7,
            ), // Bottom-left portrait (closer)
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_landscape_diagonal',
        name: 'Landscape Diagonal',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.3,
              0.0,
              0.7,
              0.48,
            ), // Top-right landscape (closer)
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.0,
              0.52,
              0.7,
              0.48,
            ), // Bottom-left landscape (closer)
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_squares_center',
        name: 'Center Squares',
        type: LayoutType.grid,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.125,
              0.25,
              0.365,
              0.5,
            ), // Left center square (with gap)
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.51,
              0.25,
              0.365,
              0.5,
            ), // Right center square (with gap)
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_squares_left_stack',
        name: 'Left Stack',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.0,
              0.0,
              0.5,
              0.48,
            ), // Top-left square (with gap)
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.0,
              0.52,
              0.5,
              0.48,
            ), // Bottom-left square (with gap)
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      // EnhancedLayoutTemplate(
      //   id: 'two_slight_slash',
      //   name: 'Slight /',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType.slightSlashUpper, // Upper area above the slant line
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType.slightSlashLower, // Lower area below the slant line
      //       zIndex: 1,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),
      // EnhancedLayoutTemplate(
      //   id: 'two_slight_backslash',
      //   name: 'Slight \\',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType
      //               .slightBackslashUpper, // Upper area above the slant line
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType
      //               .slightBackslashLower, // Lower area below the slant line
      //       zIndex: 1,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),
      // EnhancedLayoutTemplate(
      //   id: 'two_vertical_slant',
      //   name: 'Vertical Slant',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.verticalSlantLeft, // Left area of vertical slant
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.verticalSlantRight, // Right area of vertical slant
      //       zIndex: 1,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),
      // EnhancedLayoutTemplate(
      //   id: 'two_vertical_slant_reverse',
      //   name: 'Vertical Slant Reverse',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType
      //               .verticalSlantReverseLeft, // Left area of reverse vertical slant
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType
      //               .verticalSlantReverseRight, // Right area of reverse vertical slant
      //       zIndex: 1,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      EnhancedLayoutTemplate(
        id: 'two_full_overlay',
        name: 'Full + Overlay',
        type: LayoutType.overlapping,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0), // Full background
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.7,
              0.7,
              0.25,
              0.25,
            ), // Small overlay in bottom-right
            zIndex: 1,
            borderRadius: BorderRadius.circular(
              8,
            ), // Optional: rounded corners for overlay
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_full_overlay_large',
        name: 'Full + Large Overlay',
        type: LayoutType.overlapping,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0), // Full background
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.3, 0.3), // Larger overlay
            zIndex: 1,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_circles_overlap',
        name: 'Circles',
        type: LayoutType.overlapping,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.1, 0.7, 0.8),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.1, 0.7, 0.8),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_yin_yang',
        name: 'Yin Yang',
        type: LayoutType.shaped,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.8, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.1, 0.55, 0.8, 0.35),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'two_staggered',
        name: 'Stagger',
        type: LayoutType.staggered,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.3, 0.6, 0.7),
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_polaroid',
        name: 'Polaroid',
        type: LayoutType.polaroid,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.1, 0.4, 0.6),
            rotation: -10,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.3, 0.4, 0.6),
            rotation: 10,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_magazine',
        name: 'Magazine',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.35, 0.45),
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.2),
      ),
      // EnhancedLayoutTemplate(
      //   id: 'two_corner',
      //   name: 'Corner',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 0.75, 0.75),
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.6, 0.6, 0.4, 0.4),
      //       shape: ShapeType.circle,
      //       zIndex: 1,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),
      // EnhancedLayoutTemplate(
      //   id: 'two_horizontal',
      //   name: 'Split H',
      //   type: LayoutType.grid,
      //   imageCount: 2,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 1.0),
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 1.0),
      //     ),
      //   ],
      //   preferredAspectRatio: Size(2.0, 1.0),
      // ),
    
      EnhancedLayoutTemplate(
        id: 'two_vertical',
        name: 'Split V',
        type: LayoutType.grid,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 2.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_diagonal',
        name: 'Diagonal',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.7, 0.7),
            rotation: -15,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.7, 0.7),
            rotation: 15,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_circles',
        name: 'Circles',
        type: LayoutType.overlapping,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.1, 0.7, 0.8),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.1, 0.7, 0.8),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_large_small',
        name: 'Focus',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.75, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.5),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'two_heart',
        name: 'Heart Diagonal',
        type: LayoutType.shaped,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.05,
              0.0,
              0.6,
              0.6,
            ), // Top-left heart, larger
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.35,
              0.4,
              0.6,
              0.6,
            ), // Bottom-right heart, overlapping
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0), // Square for diagonal layout
      ),
      EnhancedLayoutTemplate(
        id: 'two_hearts',
        name: 'Hearts',
        type: LayoutType.shaped,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.0,
              0.1,
              0.6,
              0.8,
            ), // Left heart with 0.6 width
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.4,
              0.1,
              0.6,
              0.8,
            ), // Right heart with 0.6 width, reduced gap
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(
          1.0,
          1.0,
        ), // Square aspect ratio for centered appearance
      ),
      EnhancedLayoutTemplate(
        id: 'two_hearts_vertical',
        name: 'Hearts Vertical',
        type: LayoutType.heart,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.0, 0.8, 0.45),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.1, 0.55, 0.8, 0.45),
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 2.0),
      ),

      EnhancedLayoutTemplate(
        id: 'two_yinyang',
        name: 'Yin Yang',
        type: LayoutType.shaped,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.5),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.5),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_staggered',
        name: 'Stagger',
        type: LayoutType.staggered,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.3, 0.6, 0.7),
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_polaroid',
        name: 'Polaroid',
        type: LayoutType.polaroid,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.1, 0.4, 0.6),
            rotation: -10,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.3, 0.4, 0.6),
            rotation: 10,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'two_magazine',
        name: 'Magazine',
        type: LayoutType.asymmetrical,
        imageCount: 2,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.35, 0.45),
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.2),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateThreeImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'three_horizontal',
        name: 'Triple V',
        type: LayoutType.grid,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 1.0),
          ),
        ],
        preferredAspectRatio: Size(3.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_vertical',
        name: 'Triple H',
        type: LayoutType.grid,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.33),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.33, 1.0, 0.34),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.67, 1.0, 0.33),
          ),
        ],
        preferredAspectRatio: Size(1.0, 3.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_large_left',
        name: 'Large Left',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_large_right',
        name: 'Large Right',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.4, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 1.0),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_large_top',
        name: 'Large Top',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.6, 0.5, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_large_bottom',
        name: 'Large Bottom',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.4, 1.0, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_diagonal_squares',
        name: 'Diagonal',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.35, 0.35), // Top-left corner
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.325, 0.325, 0.35, 0.35), // Center
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.65,
              0.65,
              0.35,
              0.35,
            ), // Bottom-right corner
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_sixty_forty_columns',
        name: '60/40 Columns',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.6), // Top-left (60% height)
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.6), // Top-right (60% height)
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.0,
              0.6,
              1.0,
              0.4,
            ), // Bottom full (40% height)
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_columns_top_bg',
        name: 'Columns+BG',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 0.6), // Left column top
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 0.6), // Middle column top
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 0.6), // Right column top
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_staggered_blocks',
        name: 'Staggered',
        type: LayoutType.staggered,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 1.0), // Left tall column
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.45, 0.0, 0.35, 0.45), // Top-right block
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.55,
              0.55,
              0.45,
              0.45,
            ), // Bottom-right block (offset)
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_two_columns_bg',
        name: 'Two+BG',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0), // Background
            zIndex: -1,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.05, 0.1, 0.4, 0.8), // Left column
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.1, 0.4, 0.8), // Right column
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_diagonal_stripes',
        name: 'Diagonal Stripes',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.33), // Top diagonal stripe
            rotation: 15,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.0,
              0.33,
              1.0,
              0.34,
            ), // Middle diagonal stripe
            rotation: 15,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.0,
              0.67,
              1.0,
              0.33,
            ), // Bottom diagonal stripe
            rotation: 15,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      // EnhancedLayoutTemplate(
      //   id: 'three_x_cross',
      //   name: 'X-Cross',
      //   type: LayoutType.shaped,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperLeft, // Top triangle
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperRight, // Right triangle
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleLowerLeft, // Bottom triangle
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      EnhancedLayoutTemplate(
        id: 'three_vertical_clean',
        name: 'Vertical Clean',
        type: LayoutType.grid,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 1.0),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_columns_top_75',
        name: 'Top 75% Columns',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 0.75), // Left column, top 75%
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.33,
              0.0,
              0.34,
              0.75,
            ), // Middle column, top 75%
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.67,
              0.0,
              0.33,
              0.75,
            ), // Right column, top 75%
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_portrait_positioned',
        name: 'Portrait Positioned',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.66733,
              0.0,
              0.33267,
              0.75,
            ), // Top-right, 75% height
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.00,
              0.45,
              0.33267,
              0.75,
            ), // Bottom-left, 35% height
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.33367,
              0.2,
              0.33267,
              0.60,
            ), // Center between boxes
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_left_right_split',
        name: 'Left+Right Split',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 1.0), // Left column full
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.35), // Right top 35%
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.65), // Right bottom 65%
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      // EnhancedLayoutTemplate(
      //   id: 'three_parallel_diagonal_1',
      //   name: 'Parallel Diagonal 1',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType
      //               .slightSlashUpper, // Upper section above first diagonal
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType.slightSlashLower, // Middle section between diagonals
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType
      //               .slightBackslashLower, // Lower section below second diagonal
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      // EnhancedLayoutTemplate(
      //   id: 'three_parallel_diagonal_2',
      //   name: 'Parallel Diagonal 2',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.verticalSlantLeft, // Left section
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.verticalSlantRight, // Middle section
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.verticalSlantReverseRight, // Right section
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      // EnhancedLayoutTemplate(
      //   id: 'three_diagonal_triangle_split',
      //   name: 'Diagonal Triangle',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape:
      //           ShapeType.triangleUpperRight, // Upper triangle (main diagonal)
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleLowerLeft, // Left part of lower triangle
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
      //       shape: ShapeType.triangle, // Right part of lower triangle
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      EnhancedLayoutTemplate(
        id: 'three_columns_offset_first',
        name: 'Offset First Column',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.0,
              0.3,
              0.33,
              0.7,
            ), // First column starts at 30% height
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.33,
              0.0,
              0.34,
              1.0,
            ), // Second column full height
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.67,
              0.0,
              0.33,
              1.0,
            ), // Third column full height
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_columns_25_50_25',
        name: '25-50-25 Columns',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(
              0.0,
              0.0,
              0.20,
              1.0,
            ), // First column 25% width
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(
              0.20,
              0.0,
              0.6,
              1.0,
            ), // Second column 50% width
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(
              0.80,
              0.0,
              0.20,
              1.0,
            ), // Third column 25% width
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      // EnhancedLayoutTemplate(
      //   id: 'three_diagonal_strips_tlbr',
      //   name: 'Diagonal Strips ↘',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightSlashUpper, // Top diagonal strip
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightSlashLower, // Middle diagonal strip
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.2, 1.0, 0.8),
      //       shape: ShapeType.slightSlashLower, // Bottom diagonal strip
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      // EnhancedLayoutTemplate(
      //   id: 'three_diagonal_strips_bltr',
      //   name: 'Diagonal Strips ↗',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightBackslashUpper, // Top diagonal strip
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightBackslashLower, // Middle diagonal strip
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.2, 1.0, 0.8),
      //       shape: ShapeType.slightBackslashLower, // Bottom diagonal strip
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      // EnhancedLayoutTemplate(
      //   id: 'three_x_cross_diagonal',
      //   name: 'X-Cross',
      //   type: LayoutType.shaped,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperLeft, // Top triangle
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperRight, // Right triangle
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleLowerLeft, // Left triangle
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ), // Layout 4: Three diagonal parallel stripes (top-left to bottom-right)

      // EnhancedLayoutTemplate(
      //   id: 'three_diagonal_stripes_parallel',
      //   name: 'Diagonal Stripes',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightSlashUpper, // Top diagonal stripe
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightSlashLower, // Middle diagonal stripe
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightBackslashLower, // Bottom diagonal stripe
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      // EnhancedLayoutTemplate(
      //   id: 'three_parallel_diagonal_lines',
      //   name: 'Parallel Lines',
      //   type: LayoutType.asymmetrical,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightBackslashUpper, // Section above first line
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightBackslashLower, // Section between lines
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.slightSlashLower, // Section below second line
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      // EnhancedLayoutTemplate(
      //   id: 'three_x_diagonal_cross',
      //   name: 'X-Cross',
      //   type: LayoutType.shaped,
      //   imageCount: 3,
      //   cells: [
      //     EnhancedGridCell(
      //       photoIndex: 0,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperLeft, // Top triangle
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 1,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleUpperRight, // Right triangle
      //       zIndex: 1,
      //     ),
      //     EnhancedGridCell(
      //       photoIndex: 2,
      //       bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
      //       shape: ShapeType.triangleLowerLeft, // Left triangle
      //       zIndex: 2,
      //     ),
      //   ],
      //   preferredAspectRatio: Size(1.0, 1.0),
      // ),

      EnhancedLayoutTemplate(
        id: 'three_vertical_bordered',
        name: 'Vertical Bordered',
        type: LayoutType.grid,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.02, 0.02, 0.29, 0.96),
            borderRadius: BorderRadius.circular(4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.355, 0.02, 0.29, 0.96),
            borderRadius: BorderRadius.circular(4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.69, 0.02, 0.29, 0.96),
            borderRadius: BorderRadius.circular(4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_triangle',
        name: 'Triangle',
        type: LayoutType.shaped,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.6, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_l_shape',
        name: 'L-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.7, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.35, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_spiral',
        name: 'Spiral',
        type: LayoutType.spiral,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_zigzag',
        name: 'Zigzag',
        type: LayoutType.zigzag,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.4),
            rotation: -15,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
            rotation: 15,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_flower',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.4, 0.5),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.5, 0.4),
            shape: ShapeType.oval,
            rotation: -60,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.4),
            shape: ShapeType.oval,
            rotation: 60,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_cascade',
        name: 'Cascade',
        type: LayoutType.overlapping,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.8),
            rotation: -5,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.1, 0.6, 0.8),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.2, 0.6, 0.8),
            rotation: 5,
            zIndex: 2,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_diamond',
        name: 'Diamond',
        type: LayoutType.shaped,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_wave',
        name: 'Wave',
        type: LayoutType.wave,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.2, 0.35, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.325, 0.0, 0.35, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.4, 0.35, 0.6),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_t_shape',
        name: 'T-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_horizontal',
        name: 'Triple H',
        type: LayoutType.grid,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 1.0),
          ),
        ],
        preferredAspectRatio: Size(3.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_large_left',
        name: 'Large Left',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_triangle',
        name: 'Triangle',
        type: LayoutType.shaped,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.6, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_spiral',
        name: 'Spiral',
        type: LayoutType.spiral,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_zigzag',
        name: 'Zigzag',
        type: LayoutType.zigzag,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.4),
            rotation: -15,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
            rotation: 15,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_l_shape',
        name: 'L-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.7, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.35, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_flower',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.4, 0.5),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.5, 0.4),
            shape: ShapeType.oval,
            rotation: -60,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.4),
            shape: ShapeType.oval,
            rotation: 60,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_cascade',
        name: 'Cascade',
        type: LayoutType.overlapping,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.8),
            rotation: -5,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.1, 0.6, 0.8),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.2, 0.6, 0.8),
            rotation: 5,
            zIndex: 2,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_diamond',
        name: 'Diamond',
        type: LayoutType.shaped,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'three_wave',
        name: 'Wave',
        type: LayoutType.wave,
        imageCount: 3,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.2, 0.35, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.325, 0.0, 0.35, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.4, 0.35, 0.6),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateFourImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'four_grid_2x2',
        name: '2x2 Grid',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_horizontal_strips',
        name: '4H Strips',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 1.0, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_vertical_strips',
        name: '4V Strips',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 1.0),
          ),
        ],
        preferredAspectRatio: Size(4.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_big_left',
        name: 'Big Left',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.7, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.33),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.33, 0.3, 0.34),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.7, 0.67, 0.3, 0.33),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_big_top',
        name: 'Big Top',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.33, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.33, 0.7, 0.34, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.67, 0.7, 0.33, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_l_shape',
        name: 'L-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_corner_focus',
        name: 'Corner Focus',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.75, 0.75),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.25, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.75, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_t_shape',
        name: 'T-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.4, 0.5, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_cross',
        name: 'Cross',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.25, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.75, 0.5, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_diamond',
        name: 'Diamond',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.375),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.375, 0.375, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.625, 0.375, 0.375, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.625, 0.25, 0.375),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_windmill',
        name: 'Windmill',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.6, 0.6, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.4, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_stairs',
        name: 'Stairs',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 1.0, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_1',
        name: 'L-Shape 1',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.7),
          ), // Large left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.35),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.35),
          ), // Middle-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.5, 0.3),
          ), // Bottom-left
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_2',
        name: 'Mixed Bars',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ), // Top bar
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.5, 0.35),
          ), // Left middle
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.35),
          ), // Right middle
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 1.0, 0.4),
          ), // Bottom bar
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_3',
        name: 'Left+Right',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.35, 1.0),
          ), // Left bar
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.325, 0.5),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.675, 0.0, 0.325, 0.5),
          ), // Far top-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.5, 0.65, 0.5),
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_4',
        name: 'Right Dom',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.35, 0.5),
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.35, 0.5),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.65, 0.35),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.65, 0.65),
          ), // Large bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_5',
        name: 'H-Bars Split',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.3),
          ), // Top bar
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.3, 1.0, 0.25),
          ), // Second bar
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.5, 0.45),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.55, 0.5, 0.45),
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_6',
        name: '4H-Bars',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 1.0, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_7',
        name: '4V-Bars',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 1.0),
          ),
        ],
        preferredAspectRatio: Size(4.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_8',
        name: 'X-Cross',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.6, 0.4, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_9',
        name: 'Diagonal 1',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.3, 0.6, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_10',
        name: 'Z-Pattern',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.15, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 1.0, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_11',
        name: 'Steps',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.7, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_12',
        name: 'L-Corner',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_13',
        name: 'Circle-4',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.1, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.1, 0.5, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_14',
        name: 'Clover',
        type: LayoutType.flower,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.55, 0.55),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.45, 0.0, 0.55, 0.55),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.45, 0.55, 0.55),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.45, 0.45, 0.55, 0.55),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_15',
        name: 'Rounded-4',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
            borderRadius: BorderRadius.circular(15),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 0.6),
            borderRadius: BorderRadius.circular(15),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.6, 0.6),
            borderRadius: BorderRadius.circular(15),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.4, 0.4, 0.6, 0.6),
            borderRadius: BorderRadius.circular(15),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_16',
        name: 'Hearts-4',
        type: LayoutType.heart,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.05, 0.4, 0.4),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.05, 0.4, 0.4),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.55, 0.4, 0.4),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.4, 0.4),
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'exact_4_17',
        name: 'Diamonds',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_18',
        name: 'Stagger-H',
        type: LayoutType.staggered,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.75, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.75, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.75, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.75, 0.75, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_19',
        name: 'X-Form',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.45, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.0, 0.45, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.275, 0.275, 0.45, 0.45),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.45, 0.45),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_20',
        name: 'Diamond-X',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.65, 0.25, 0.35, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.65, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.35, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_21',
        name: 'Zigzag-1',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 1.0, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_22',
        name: 'Zigzag-2',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.25, 0.65, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.65, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_23',
        name: 'Triangle',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 1.0, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'exact_4_24',
        name: 'Cross-End',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 1.0, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row1_1',
        name: 'L-Shape 1',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ), // Big left square
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.25),
          ), // Small top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.25),
          ), // Small middle-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.5),
          ), // Wide bottom
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row1_2',
        name: 'H-Strips 1',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ), // Top strip
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.5, 0.25),
          ), // Middle-left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.25),
          ), // Middle-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.5),
          ), // Bottom strip
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row1_3',
        name: 'V-Left Dom',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 1.0),
          ), // Left column
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.35, 0.5),
          ), // Top-middle
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.0, 0.35, 0.5),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.7, 0.5),
          ), // Bottom-wide
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row1_4',
        name: 'R-Dominant',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.5),
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.3, 0.5),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.7, 0.3),
          ), // Top-right strip
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.7, 0.7),
          ), // Big bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row2_1',
        name: 'H-3Strip',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ), // Top strip
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 1.0, 0.25),
          ), // Middle strip
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row2_2',
        name: 'H-4Strip',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 1.0, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row2_3',
        name: 'V-4Strip',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 1.0),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row2_4',
        name: 'X-Cross',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ), // Top-left triangle
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 0.6),
          ), // Top-right triangle
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.6, 0.6),
          ), // Bottom-left triangle
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.4, 0.4, 0.6, 0.6),
          ), // Bottom-right triangle
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row3_1',
        name: 'Diagonal-1',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.4),
          ), // Top-left rectangle
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.3, 0.6, 0.4),
          ), // Middle overlap
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.4, 0.4),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.6),
          ), // Right column
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row3_2',
        name: 'N-Pattern',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.7),
          ), // Left column
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.15, 0.4, 0.4),
          ), // Middle diagonal
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.7),
          ), // Right column
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 1.0, 0.3),
          ), // Bottom strip
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row3_3',
        name: 'Steps',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.3),
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ), // Top-right bigger
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.7),
          ), // Left column
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.7, 0.5),
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row3_4',
        name: 'L-Corner',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ), // Big corner
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.3),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.3),
          ), // Middle-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.3, 0.4),
          ), // Bottom-left
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row4_1',
        name: 'Circle-2x2',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.05, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.05, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.55, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row4_2',
        name: 'Clover',
        type: LayoutType.flower,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.6, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.4, 0.4, 0.6, 0.6),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row4_3',
        name: 'Leaves',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.oval,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row4_4',
        name: 'Hearts',
        type: LayoutType.heart,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'four_row5_1',
        name: 'Diamonds',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row5_2',
        name: 'Stagger-H',
        type: LayoutType.staggered,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.8, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.25, 0.8, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.8, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.2, 0.75, 0.8, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row5_3',
        name: 'X-Formation',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.45, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.0, 0.45, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.275, 0.275, 0.45, 0.45),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.45, 0.45),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row5_4',
        name: 'Plus-Cross',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.65, 0.25, 0.35, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.65, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.35, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row6_1',
        name: 'Zigzag-1',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 1.0, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row6_2',
        name: 'Zigzag-2',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.25, 0.65, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.65, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row6_3',
        name: 'Triangle',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 1.0, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_row6_4',
        name: 'Final-Cross',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 1.0),
          ), // Vertical center strip
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 1.0, 0.4),
          ), // Bottom strip
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_1',
        name: 'L-Shape 1',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_2',
        name: 'H-Bars 1',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.2, 0.5, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.2, 0.5, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_3',
        name: 'V-Split 1',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.35, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.0, 0.35, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.7, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_4',
        name: 'R-Dominant',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.3, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.7, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.7, 0.7),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_5',
        name: 'H-Strips 1',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_6',
        name: 'H-Bars 2',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 1.0, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_7',
        name: 'V-Strips',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 1.0),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_8',
        name: 'Cross-X',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_9',
        name: 'Diagonal 1',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.3, 0.6, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_10',
        name: 'Z-Pattern',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.15, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 1.0, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_11',
        name: 'Steps',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.7, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_12',
        name: 'Corner-L',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_13',
        name: 'Circle-4',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.1, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.1, 0.5, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_14',
        name: 'Clover',
        type: LayoutType.flower,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_15',
        name: 'Rounded-4',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.05, 0.4, 0.4),
            borderRadius: BorderRadius.circular(20),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.05, 0.4, 0.4),
            borderRadius: BorderRadius.circular(20),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.55, 0.4, 0.4),
            borderRadius: BorderRadius.circular(20),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.4, 0.4),
            borderRadius: BorderRadius.circular(20),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_heart',
        name: 'Heart Formation',
        type: LayoutType.heart,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.05, 0.3, 0.35),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.05, 0.3, 0.35),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.4, 0.4, 0.55),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.4, 0.4, 0.55),
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'four_exact_17',
        name: 'Diamonds',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.05, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.05, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.55, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.4, 0.4),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_18',
        name: 'Stagger-H',
        type: LayoutType.staggered,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.8, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.25, 0.8, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.8, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.2, 0.75, 0.8, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_19',
        name: 'X-Cross',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.45, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.0, 0.45, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.275, 0.275, 0.45, 0.45),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.45, 0.45),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_20',
        name: 'Diamond-X',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.65, 0.25, 0.35, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.65, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.35, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_21',
        name: 'Zigzag-1',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 1.0, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_22',
        name: 'Zigzag-2',
        type: LayoutType.zigzag,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.25, 0.65, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.65, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_23',
        name: 'Triangle',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 1.0, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_exact_24',
        name: 'Cross-End',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 1.0, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_grid',
        name: '2x2 Grid',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_horizontal',
        name: '4H Strip',
        type: LayoutType.grid,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 1.0),
          ),
        ],
        preferredAspectRatio: Size(4.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_diamond',
        name: 'Diamond',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.7, 0.5, 0.3),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'four_clover',
        name: 'Clover',
        type: LayoutType.flower,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_l_shape',
        name: 'L-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_spiral',
        name: 'Spiral',
        type: LayoutType.spiral,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.0, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_windmill',
        name: 'Windmill',
        type: LayoutType.asymmetrical,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.7, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.3, 0.7, 0.7, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.7),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_cross',
        name: 'Cross',
        type: LayoutType.shaped,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'four_overlapping',
        name: 'Overlap',
        type: LayoutType.overlapping,
        imageCount: 4,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 0.6),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.6, 0.6),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.4, 0.4, 0.6, 0.6),
            shape: ShapeType.circle,
            zIndex: 3,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateFiveImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'five_center_corners',
        name: 'Center+4',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.75, 0.75, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_top_bottom_rows',
        name: 'Top+Bottom',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.33, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.33, 0.4, 0.34, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.67, 0.4, 0.33, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_big_left_column',
        name: 'Big Left+4',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.75, 0.4, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_cross_formation',
        name: 'Cross Form',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.35, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.35, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_pyramid',
        name: 'Pyramid',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.125, 0.3, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.625, 0.3, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.6, 0.5, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_linear_horizontal',
        name: 'Linear H',
        type: LayoutType.grid,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.8, 0.0, 0.2, 1.0),
          ),
        ],
        preferredAspectRatio: Size(5.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_domino',
        name: 'Domino',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.3, 0.3, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.7, 0.3, 0.3, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.5, 1.0, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_pentagon_form',
        name: 'Pentagon',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.75, 0.2, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.15, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.2, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_envelope',
        name: 'Envelope',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.2, 0.25, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.2, 0.5, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.2, 0.25, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.8, 1.0, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_flower_form',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row1_1',
        name: 'L-Big Left',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 1.0),
          ), // Big left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.25),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.25),
          ), // Upper-middle-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.25),
          ), // Lower-middle-right
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.75, 0.4, 0.25),
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row1_2',
        name: '2x2+1',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.25),
          ), // Bottom-right-upper
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ), // Bottom-right-lower
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row1_3',
        name: 'Big Top+4',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.6),
          ), // Big top
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.25, 0.4),
          ), // Bottom 1
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.25, 0.4),
          ), // Bottom 2
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.6, 0.25, 0.4),
          ), // Bottom 3
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.75, 0.6, 0.25, 0.4),
          ), // Bottom 4
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row1_4',
        name: 'V-Split Sub',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 1.0),
          ), // Left column
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.35, 0.5),
          ), // Middle-top
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.0, 0.35, 0.33),
          ), // Right-top
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.33, 0.35, 0.34),
          ), // Right-middle
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.7, 0.5),
          ), // Bottom wide
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row2_1',
        name: 'Strip+2x2',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.3),
          ), // Top strip
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.5, 0.35),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.3, 0.5, 0.35),
          ), // Bottom-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.65, 0.5, 0.35),
          ), // Bottom-left-2
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.65, 0.5, 0.35),
          ), // Bottom-right-2
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row2_2',
        name: '2x2+Center',
        type: LayoutType.overlapping,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ), // Bottom-right
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
            zIndex: 1,
          ), // Center overlap
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row2_3',
        name: 'R-Dominant',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.25),
          ), // Left-top
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.25),
          ), // Left-upper-mid
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.4, 0.25),
          ), // Left-lower-mid
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.4, 0.25),
          ), // Left-bottom
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 1.0),
          ), // Right big
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row2_4',
        name: 'Bottom Dom',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.4),
          ), // Top-1
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 0.4),
          ), // Top-2
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 0.4),
          ), // Top-3
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.4),
          ), // Top-4
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.4, 1.0, 0.6),
          ), // Bottom big
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_hearts_cross',
        name: 'Heart Cross',
        type: LayoutType.heart,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.4, 0.25),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.3, 0.75, 0.4, 0.25),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.25, 0.4),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.75, 0.3, 0.25, 0.4),
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row3_1',
        name: 'Heart Collection',
        type: LayoutType.heart,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.05, 0.0, 0.4, 0.45),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.0, 0.4, 0.45),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.3, 0.4),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.55, 0.3, 0.4),
            shape: ShapeType.heart,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.55, 0.3, 0.4),
            shape: ShapeType.heart,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'five_img2_row3_2',
        name: 'Diamond Star',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.3),
            shape: ShapeType.diamond,
          ), // Top
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.3, 0.3),
            shape: ShapeType.diamond,
          ), // Left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.35, 0.3, 0.3),
            shape: ShapeType.diamond,
          ), // Right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.7, 0.25, 0.3),
            shape: ShapeType.diamond,
          ), // Bottom
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.375, 0.35, 0.25, 0.3),
            shape: ShapeType.circle,
            zIndex: 1,
          ), // Center
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row3_3',
        name: 'Plus Cross',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ), // Center
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ), // Top arm
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.35, 0.35, 0.3),
          ), // Right arm
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ), // Bottom arm
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.35, 0.3),
          ), // Left arm
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row3_4',
        name: 'Circle+4',
        type: LayoutType.radial,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ), // Center circle
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.05, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Top
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.375, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.7, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Bottom
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.375, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Left
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row4_1',
        name: 'L-Complex',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ), // Big corner
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.3),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.3),
          ), // Middle-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.3, 0.4),
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.3, 0.6, 0.3, 0.4),
          ), // Bottom-middle
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row4_2',
        name: 'Staggered',
        type: LayoutType.staggered,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.25),
          ), // Top-right-upper
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.25),
          ), // Top-right-lower
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.5, 0.5, 0.5),
            zIndex: 1,
          ), // Center overlap
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.25, 0.25),
          ), // Bottom-left corner
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row4_3',
        name: 'Triple+2',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 1.0),
          ), // Left column
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 1.0),
          ), // Middle column
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 0.5),
          ), // Right-top
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.67, 0.5, 0.33, 0.25),
          ), // Right-middle
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.67, 0.75, 0.33, 0.25),
          ), // Right-bottom
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row4_4',
        name: 'Center+Corners',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ), // Center
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.3),
            shape: ShapeType.circle,
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.3),
            shape: ShapeType.circle,
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.3, 0.3),
            shape: ShapeType.circle,
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.7, 0.3, 0.3),
            shape: ShapeType.circle,
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row5_1',
        name: 'Inverted-T',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.5),
          ), // Top center
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.2, 0.5),
          ), // Bottom-1
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.2, 0.5, 0.2, 0.5),
          ), // Bottom-2
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.2, 0.5),
          ), // Bottom-3
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.8, 0.5, 0.2, 0.5),
          ), // Bottom-4
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row5_2',
        name: 'Spiral',
        type: LayoutType.spiral,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Center
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.15, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Bottom-right
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Bottom-left
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row5_3',
        name: 'Wave',
        type: LayoutType.wave,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.2, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.8, 0.6, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row5_4',
        name: 'Linear-H',
        type: LayoutType.grid,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.8, 0.0, 0.2, 1.0),
          ),
        ],
        preferredAspectRatio: Size(5.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row6_1',
        name: 'Pentagon',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.05, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Top
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.7, 0.25, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.65, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Bottom-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.25, 0.25, 0.25),
            shape: ShapeType.circle,
          ), // Top-left
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img2_row6_2',
        name: 'Overlapping',
        type: LayoutType.overlapping,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.1, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.1, 0.6, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.6, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_flower_1',
        name: 'Flower-4P',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ), // Center
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.oval,
          ), // Top petal
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ), // Right petal
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
            shape: ShapeType.oval,
          ), // Bottom petal
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ), // Left petal
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_flower_2',
        name: 'Flower-6P',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.05, 0.4, 0.35),
            shape: ShapeType.oval,
          ), // Top
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.2, 0.35, 0.4),
            shape: ShapeType.oval,
            rotation: 60,
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.55, 0.35, 0.4),
            shape: ShapeType.oval,
            rotation: 120,
          ), // Bottom-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.65, 0.4, 0.35),
            shape: ShapeType.oval,
            rotation: 180,
          ), // Bottom
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.2, 0.35, 0.4),
            shape: ShapeType.oval,
            rotation: 300,
          ), // Left
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_flower_3',
        name: 'Star-Flower',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.05, 0.4, 0.3),
            shape: ShapeType.diamond,
          ), // Top point
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.05, 0.3, 0.3, 0.4),
            shape: ShapeType.diamond,
          ), // Left point
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.3, 0.3, 0.4),
            shape: ShapeType.diamond,
          ), // Right point
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.3, 0.3),
            shape: ShapeType.diamond,
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.65, 0.3, 0.3),
            shape: ShapeType.diamond,
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_flower_4',
        name: 'Clover-5',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.35, 0.35),
            shape: ShapeType.circle,
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.1, 0.35, 0.35),
            shape: ShapeType.circle,
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.1, 0.55, 0.35, 0.35),
            shape: ShapeType.circle,
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.35, 0.35),
            shape: ShapeType.circle,
          ), // Bottom-right
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.325, 0.325, 0.35, 0.35),
            shape: ShapeType.circle,
            zIndex: 1,
          ), // Center overlap
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_honey_1',
        name: 'Honeycomb-5',
        type: LayoutType.honeycomb,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.05, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ), // Top
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.05, 0.3, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ), // Left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.3, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ), // Right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.2, 0.65, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.65, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ), // Bottom-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_radial_1',
        name: 'Radial-Burst',
        type: LayoutType.radial,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.8, 0.25, 0.15),
            shape: ShapeType.circle,
          ), // Bottom
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Bottom-left
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.35, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Left
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.05, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Top-left
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.15, 0.2, 0.2),
            shape: ShapeType.circle,
          ), // Top-right
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_cascade',
        name: 'Cascade',
        type: LayoutType.overlapping,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.6),
            rotation: -5,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.1, 0.4, 0.6),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.3, 0.2, 0.4, 0.6),
            rotation: 5,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.45, 0.3, 0.4, 0.6),
            zIndex: 3,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.4, 0.4, 0.6),
            rotation: -3,
            zIndex: 4,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_zigzag',
        name: 'Zigzag',
        type: LayoutType.zigzag,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.2, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.6, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.525, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_windmill',
        name: 'Windmill',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ), // Center
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.7),
          ), // Left arm
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.3),
          ), // Top-right
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.7, 0.7, 0.3),
          ), // Bottom arm
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.25, 0.7),
          ), // Left extension
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_cross_ext',
        name: 'Cross-Ext',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ), // Center
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.05, 0.25, 0.3),
          ), // Top arm
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.375, 0.25, 0.25),
          ), // Right arm
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.65, 0.25, 0.3),
          ), // Bottom arm
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.375, 0.3, 0.25),
          ), // Left arm
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_arc',
        name: 'Arc',
        type: LayoutType.radial,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.4, 0.85, 0.2, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.7, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.4, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.1, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.2, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_diamond_cluster',
        name: 'Diamond-Cluster',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
            shape: ShapeType.diamond,
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_asymmetric',
        name: 'Asymmetric',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.8),
          ), // Left tall
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.3, 0.4),
          ), // Top-middle
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.6),
          ), // Right tall
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.4, 0.4, 0.3, 0.4),
          ), // Bottom-middle
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.8, 1.0, 0.2),
          ), // Bottom strip
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_polaroid',
        name: 'Polaroid',
        type: LayoutType.polaroid,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.1, 0.35, 0.5),
            rotation: -15,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.35, 0.5),
            rotation: 10,
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.35, 0.5),
            rotation: -8,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.1, 0.5, 0.35, 0.5),
            rotation: 12,
            zIndex: 3,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.45, 0.35, 0.5),
            rotation: -5,
            zIndex: 4,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_star_burst',
        name: 'Star-Burst',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.star,
          ), // Center star
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.35),
            shape: ShapeType.triangle,
          ), // Top point
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.375, 0.35, 0.25),
            shape: ShapeType.triangle,
            rotation: 90,
          ), // Right point
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.65, 0.25, 0.35),
            shape: ShapeType.triangle,
            rotation: 180,
          ), // Bottom point
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.375, 0.35, 0.25),
            shape: ShapeType.triangle,
            rotation: 270,
          ), // Left point
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_img3_fusion_final',
        name: 'Fusion-Final',
        type: LayoutType.fusion,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.3),
          ), // Top-left rectangle
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
          ), // Top-right square
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.7),
          ), // Left column
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.4, 0.4, 0.6),
          ), // Center rectangle
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.4, 0.3, 0.6),
          ), // Right column
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_1',
        name: 'Big Left-4',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.75, 0.4, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_2',
        name: '2x2+1',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.3, 0.5, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.6, 0.5, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_3',
        name: 'Big Top-4',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.25, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.25, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.6, 0.25, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.75, 0.6, 0.25, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_4',
        name: 'T-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.5, 0.5, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_5',
        name: 'Strip+2x2',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.3, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.65, 0.5, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.65, 0.5, 0.35),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_6',
        name: '2x2+Center',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_7',
        name: 'Big Right-4',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.4, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.6, 1.0),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_8',
        name: 'Big Bottom-4',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.4, 1.0, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_9',
        name: 'Heart-5',
        type: LayoutType.heart,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.0, 0.35, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.0, 0.35, 0.4),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.5, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.35, 0.5, 0.45),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.7, 0.5, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),

      EnhancedLayoutTemplate(
        id: 'five_exact_10',
        name: 'Diamond-5',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.375, 0.25, 0.25),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.375, 0.25, 0.25),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.75, 0.25, 0.25),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_11',
        name: 'Plus-5',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.35, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.35, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_12',
        name: 'Circle-5',
        type: LayoutType.radial,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.375, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.75, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.375, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_13',
        name: 'L-5',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.4, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.3, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_14',
        name: 'Stagger-5',
        type: LayoutType.staggered,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.5, 0.5, 0.5),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_15',
        name: 'Triple+2',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.67, 0.5, 0.33, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.67, 0.75, 0.33, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_16',
        name: 'Corner-5',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.7, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_17',
        name: 'Inv-T',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.2, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.2, 0.5, 0.2, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.2, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.8, 0.5, 0.2, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_18',
        name: 'Spiral-5',
        type: LayoutType.spiral,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.15, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_19',
        name: 'Wave-5',
        type: LayoutType.wave,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.2, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.3, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.8, 0.6, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_20',
        name: 'Linear-5',
        type: LayoutType.grid,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.2, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.2, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.8, 0.0, 0.2, 1.0),
          ),
        ],
        preferredAspectRatio: Size(5.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_21',
        name: 'Pentagon',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.05, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.7, 0.25, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.65, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.25, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_22',
        name: 'Overlap-5',
        type: LayoutType.overlapping,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.1, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.1, 0.6, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.6, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_23',
        name: 'Flower-4P',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_24',
        name: 'Flower-6P',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.05, 0.4, 0.35),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.2, 0.35, 0.4),
            shape: ShapeType.oval,
            rotation: 60,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.55, 0.35, 0.4),
            shape: ShapeType.oval,
            rotation: 120,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.65, 0.4, 0.35),
            shape: ShapeType.oval,
            rotation: 180,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.2, 0.35, 0.4),
            shape: ShapeType.oval,
            rotation: 300,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_25',
        name: 'Star-Flower',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.05, 0.4, 0.3),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.05, 0.3, 0.3, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.3, 0.3, 0.4),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.3, 0.3),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.65, 0.3, 0.3),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_26',
        name: 'Clover-5',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.1, 0.1, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.1, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.1, 0.55, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.35, 0.35),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.325, 0.325, 0.35, 0.35),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_27',
        name: 'Honeycomb-5',
        type: LayoutType.honeycomb,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.05, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.05, 0.3, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.3, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.2, 0.65, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.65, 0.3, 0.3),
            shape: ShapeType.hexagon,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_28',
        name: 'Radial-5',
        type: LayoutType.radial,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.8, 0.25, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.35, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.05, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.15, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_29',
        name: 'Cascade-5',
        type: LayoutType.overlapping,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.6),
            rotation: -5,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.1, 0.4, 0.6),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.3, 0.2, 0.4, 0.6),
            rotation: 5,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.45, 0.3, 0.4, 0.6),
            zIndex: 3,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.4, 0.4, 0.6),
            rotation: -3,
            zIndex: 4,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_30',
        name: 'Zigzag-5',
        type: LayoutType.zigzag,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.2, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.6, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.525, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_30',
        name: 'Zigzag-5',
        type: LayoutType.zigzag,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.2, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.6, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.525, 0.6, 0.3, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_31',
        name: 'Windmill-5',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.7, 0.7, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.25, 0.7),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_32',
        name: 'Cross-Ext',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.05, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.65, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.375, 0.3, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_33',
        name: 'Arc-5',
        type: LayoutType.radial,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.4, 0.85, 0.2, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.7, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.4, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.1, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.2, 0.15, 0.15),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_34',
        name: 'Diamond-Cluster',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
            shape: ShapeType.diamond,
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_35',
        name: 'Asymmetric',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.8),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.3, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.4, 0.4, 0.3, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.8, 1.0, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_36',
        name: 'Polaroid-5',
        type: LayoutType.polaroid,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.1, 0.35, 0.5),
            rotation: -15,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.35, 0.5),
            rotation: 10,
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.35, 0.5),
            rotation: -8,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.1, 0.5, 0.35, 0.5),
            rotation: 12,
            zIndex: 3,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.45, 0.35, 0.5),
            rotation: -5,
            zIndex: 4,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_37',
        name: 'Star-Burst',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.star,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.35),
            shape: ShapeType.triangle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.375, 0.35, 0.25),
            shape: ShapeType.triangle,
            rotation: 90,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.375, 0.65, 0.25, 0.35),
            shape: ShapeType.triangle,
            rotation: 180,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.375, 0.35, 0.25),
            shape: ShapeType.triangle,
            rotation: 270,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_exact_38',
        name: 'Fusion-5',
        type: LayoutType.fusion,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.7),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.3, 0.4, 0.4, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.4, 0.3, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_flower_classic',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.0, 0.4, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.2, 0.4, 0.4),
            shape: ShapeType.oval,
            rotation: 72,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.6, 0.4, 0.4),
            shape: ShapeType.oval,
            rotation: 144,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.1, 0.6, 0.4, 0.4),
            shape: ShapeType.oval,
            rotation: 216,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.2, 0.4, 0.4),
            shape: ShapeType.oval,
            rotation: 288,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_daisy',
        name: 'Daisy',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 90,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_star',
        name: 'Star',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.35),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.35, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.25, 0.35, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.1, 0.65, 0.35, 0.35),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.65, 0.35, 0.35),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_plus',
        name: 'Plus',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.25, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.25, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_petal',
        name: 'Petals',
        type: LayoutType.flower,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.15, 0.15, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.15, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.15, 0.55, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
            zIndex: 1,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_honeycomb',
        name: 'Honeycomb',
        type: LayoutType.honeycomb,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.25, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.15, 0.5, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.5, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_center_focus',
        name: 'Focus',
        type: LayoutType.asymmetrical,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.2, 0.2, 0.6, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.75, 0.75, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_spiral',
        name: 'Spiral',
        type: LayoutType.spiral,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.15, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.1, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.6, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.1, 0.65, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_diamond_cluster',
        name: 'Diamond',
        type: LayoutType.shaped,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
            shape: ShapeType.diamond,
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
            shape: ShapeType.diamond,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'five_arc',
        name: 'Arc',
        type: LayoutType.radial,
        imageCount: 5,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.75, 0.3, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.55, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.05, 0.25, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.55, 0.05, 0.25, 0.25),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateSixImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'six_grid_3x2',
        name: '3x2 Grid',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 3) * 0.33, (i ~/ 3) * 0.5, 0.33, 0.5),
          ),
        ),
        preferredAspectRatio: Size(3.0, 2.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_grid_2x3',
        name: '2x3 Grid',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 2) * 0.5, (i ~/ 2) * 0.33, 0.5, 0.33),
          ),
        ),
        preferredAspectRatio: Size(2.0, 3.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_big_left_5',
        name: 'Big Left+5',
        type: LayoutType.asymmetrical,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.2, 0.4, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.4, 0.4, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.6, 0.4, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.6, 0.8, 0.4, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_hexagon',
        name: 'Hexagon',
        type: LayoutType.honeycomb,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.2, 0.3, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.2, 0.3, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.3, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.55, 0.3, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.35, 0.75, 0.3, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_two_rows_three',
        name: '2 Rows of 3',
        type: LayoutType.grid,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.33, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.33, 0.5, 0.34, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.67, 0.5, 0.33, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_linear_h',
        name: 'Linear H',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(i * 0.166, 0.0, 0.166, 1.0),
          ),
        ),
        preferredAspectRatio: Size(6.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_flower_center',
        name: 'Flower+Center',
        type: LayoutType.flower,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.15, 0.4, 0.5),
            rotation: 60,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.5),
            rotation: 120,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
            rotation: 180,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.15, 0.4, 0.5),
            rotation: 300,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_pyramid_base',
        name: 'Pyramid+Base',
        type: LayoutType.asymmetrical,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.125, 0.25, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.625, 0.25, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.33, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.33, 0.5, 0.34, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.67, 0.5, 0.33, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_l_extended',
        name: 'L-Extended',
        type: LayoutType.asymmetrical,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.25, 0.5, 0.25, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_circular',
        name: 'Circular',
        type: LayoutType.radial,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 3),
                0.5 + 0.35 * math.sin(i * math.pi / 3),
              ),
              width: 0.25,
              height: 0.25,
            ),
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_grid_3x2',
        name: '3x2 Grid',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 3) * 0.33, (i ~/ 3) * 0.5, 0.33, 0.5),
          ),
        ),
        preferredAspectRatio: Size(3.0, 2.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_grid_2x3',
        name: '2x3 Grid',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 2) * 0.5, (i ~/ 2) * 0.33, 0.5, 0.33),
          ),
        ),
        preferredAspectRatio: Size(2.0, 3.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_flower',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.15, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 60,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 120,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
            shape: ShapeType.oval,
            rotation: 180,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.15, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 300,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_honeycomb',
        name: 'Honeycomb',
        type: LayoutType.honeycomb,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.15, 0.0, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.0, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.3, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.3, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.225, 0.6, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_center_focus',
        name: 'Center Focus',
        type: LayoutType.asymmetrical,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.05, 0.05, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.05, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.75, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.05, 0.75, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.4, 0.05, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_l_shape',
        name: 'L-Shape',
        type: LayoutType.asymmetrical,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.5, 0.25, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.5, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.5, 0.5, 0.5, 0.5),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_linear_h',
        name: 'Linear H',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(i * 0.166, 0.0, 0.166, 1.0),
          ),
        ),
        preferredAspectRatio: Size(6.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_linear_v',
        name: 'Linear V',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(0.0, i * 0.166, 1.0, 0.166),
          ),
        ),
        preferredAspectRatio: Size(1.0, 6.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_circle',
        name: 'Circle',
        type: LayoutType.radial,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 3),
                0.5 + 0.35 * math.sin(i * math.pi / 3),
              ),
              width: 0.25,
              height: 0.25,
            ),
            shape: ShapeType.circle,
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_pyramid',
        name: 'Pyramid',
        type: LayoutType.asymmetrical,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.125, 0.35, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.625, 0.35, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.375, 0.7, 0.25, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.75, 0.7, 0.25, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_cross',
        name: 'Cross',
        type: LayoutType.shaped,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.7, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.15, 0.15, 0.2, 0.2),
            shape: ShapeType.circle,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_staggered',
        name: 'Staggered',
        type: LayoutType.staggered,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.1, 0.4, 0.4),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.4),
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.4, 0.4),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.6, 0.6, 0.4, 0.4),
            zIndex: 2,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_grid',
        name: '3x2 Grid',
        type: LayoutType.grid,
        imageCount: 6,
        cells: List.generate(
          6,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 3) * 0.33, (i ~/ 3) * 0.5, 0.33, 0.5),
          ),
        ),
        preferredAspectRatio: Size(3.0, 2.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_flower',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.4),
            shape: ShapeType.oval,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.15, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 60,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 120,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.25, 0.6, 0.5, 0.4),
            shape: ShapeType.oval,
            rotation: 180,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.15, 0.4, 0.5),
            shape: ShapeType.oval,
            rotation: 300,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'six_honeycomb',
        name: 'Honeycomb',
        type: LayoutType.honeycomb,
        imageCount: 6,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.15, 0.0, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.0, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.3, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.3, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.3, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.15, 0.6, 0.3, 0.35),
            shape: ShapeType.hexagon,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateSevenImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'seven_flower_center',
        name: 'Flower+Center',
        type: LayoutType.flower,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          ...List.generate(
            6,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * math.pi / 3),
                  0.5 + 0.35 * math.sin(i * math.pi / 3),
                ),
                width: 0.25,
                height: 0.25,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_big_top_6',
        name: 'Big Top+6',
        type: LayoutType.asymmetrical,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.4, 0.166, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.166, 0.4, 0.166, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.333, 0.4, 0.166, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.4, 0.166, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.666, 0.4, 0.166, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.833, 0.4, 0.166, 0.6),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_honeycomb',
        name: 'Honeycomb',
        type: LayoutType.honeycomb,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.55, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.15, 0.35, 0.3),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_linear_v',
        name: 'Linear V',
        type: LayoutType.grid,
        imageCount: 7,
        cells: List.generate(
          7,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(0.0, i * 0.142, 1.0, 0.142),
          ),
        ),
        preferredAspectRatio: Size(1.0, 7.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_pyramid',
        name: 'Pyramid',
        type: LayoutType.asymmetrical,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.25, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.25, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.75, 1.0, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_cross_extended',
        name: 'Cross+Ext',
        type: LayoutType.asymmetrical,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.35, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.35, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.35, 0.35),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_big_left_6',
        name: 'Big Left+6',
        type: LayoutType.asymmetrical,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.6, 1.0),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.6, 0.0, 0.4, 0.166),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.6, 0.166, 0.4, 0.166),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.6, 0.333, 0.4, 0.166),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.6, 0.5, 0.4, 0.166),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.6, 0.666, 0.4, 0.166),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.6, 0.833, 0.4, 0.166),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_windmill',
        name: 'Windmill',
        type: LayoutType.asymmetrical,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.75),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_star',
        name: 'Star',
        type: LayoutType.shaped,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.35, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.5, 0.35, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.35, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.15, 0.35, 0.35),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_diamond_cluster',
        name: 'Diamond Cluster',
        type: LayoutType.shaped,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.125, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.625, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.375, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.625, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.125, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_flower',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          ...List.generate(
            6,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * math.pi / 3),
                  0.5 + 0.35 * math.sin(i * math.pi / 3),
                ),
                width: 0.25,
                height: 0.25,
              ),
              shape: ShapeType.circle,
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> getEightImageAdvancedLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'eight_radial',
        name: 'Radial',
        type: LayoutType.radial,
        imageCount: 8,
        cells: List.generate(
          8,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 4),
                0.5 + 0.35 * math.sin(i * math.pi / 4),
              ),
              width: 0.2,
              height: 0.2,
            ),
            shape: ShapeType.circle,
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'seven_flower',
        name: 'Flower',
        type: LayoutType.flower,
        imageCount: 7,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
            shape: ShapeType.circle,
          ),
          ...List.generate(
            6,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * math.pi / 3),
                  0.5 + 0.35 * math.sin(i * math.pi / 3),
                ),
                width: 0.25,
                height: 0.25,
              ),
              shape: ShapeType.circle,
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateEightImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'eight_grid_4x2',
        name: '4x2 Grid',
        type: LayoutType.grid,
        imageCount: 8,
        cells: List.generate(
          8,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 4) * 0.25, (i ~/ 4) * 0.5, 0.25, 0.5),
          ),
        ),
        preferredAspectRatio: Size(4.0, 2.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_grid_2x4',
        name: '2x4 Grid',
        type: LayoutType.grid,
        imageCount: 8,
        cells: List.generate(
          8,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 2) * 0.5, (i ~/ 2) * 0.25, 0.5, 0.25),
          ),
        ),
        preferredAspectRatio: Size(2.0, 4.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_radial',
        name: 'Radial',
        type: LayoutType.radial,
        imageCount: 8,
        cells: List.generate(
          8,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 4),
                0.5 + 0.35 * math.sin(i * math.pi / 4),
              ),
              width: 0.2,
              height: 0.2,
            ),
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_center_7',
        name: 'Center+7',
        type: LayoutType.asymmetrical,
        imageCount: 8,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
          ),
          ...List.generate(
            7,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(i * 2 * math.pi / 7),
                  0.5 + 0.4 * math.sin(i * 2 * math.pi / 7),
                ),
                width: 0.15,
                height: 0.15,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_double_cross',
        name: 'Double Cross',
        type: LayoutType.asymmetrical,
        imageCount: 8,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.75, 0.125, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.625, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.625, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.375, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.625, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.125, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.0, 0.125, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_pyramid_full',
        name: 'Pyramid Full',
        type: LayoutType.asymmetrical,
        imageCount: 8,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.2, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.2, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.5, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.5, 0.6, 0.5, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_octagon',
        name: 'Octagon',
        type: LayoutType.shaped,
        imageCount: 8,
        cells: List.generate(
          8,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.3 * math.cos(i * math.pi / 4),
                0.5 + 0.3 * math.sin(i * math.pi / 4),
              ),
              width: 0.2,
              height: 0.2,
            ),
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_double_l',
        name: 'Double L',
        type: LayoutType.asymmetrical,
        imageCount: 8,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.25, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.75, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.75, 0.25, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_linear_h',
        name: 'Linear H',
        type: LayoutType.grid,
        imageCount: 8,
        cells: List.generate(
          8,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(i * 0.125, 0.0, 0.125, 1.0),
          ),
        ),
        preferredAspectRatio: Size(8.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_flower',
        name: 'Flower 8',
        type: LayoutType.flower,
        imageCount: 8,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          ...List.generate(
            7,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(i * 2 * math.pi / 7),
                  0.5 + 0.4 * math.sin(i * 2 * math.pi / 7),
                ),
                width: 0.2,
                height: 0.3,
              ),
              rotation: i * 51.43,
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eight_radial',
        name: 'Radial',
        type: LayoutType.radial,
        imageCount: 8,
        cells: List.generate(
          8,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 4),
                0.5 + 0.35 * math.sin(i * math.pi / 4),
              ),
              width: 0.2,
              height: 0.2,
            ),
            shape: ShapeType.circle,
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateNineImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'nine_grid_3x3',
        name: '3x3 Grid',
        type: LayoutType.grid,
        imageCount: 9,
        cells: List.generate(
          9,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 3) * 0.33, (i ~/ 3) * 0.33, 0.33, 0.33),
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_center_8',
        name: 'Center+8',
        type: LayoutType.asymmetrical,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          ...List.generate(
            8,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(i * math.pi / 4),
                  0.5 + 0.4 * math.sin(i * math.pi / 4),
                ),
                width: 0.15,
                height: 0.15,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_linear_v',
        name: 'Linear V',
        type: LayoutType.grid,
        imageCount: 9,
        cells: List.generate(
          9,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(0.0, i * 0.111, 1.0, 0.111),
          ),
        ),
        preferredAspectRatio: Size(1.0, 9.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_pyramid',
        name: 'Pyramid',
        type: LayoutType.asymmetrical,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.2, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.2, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.6, 0.33, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.33, 0.6, 0.34, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.67, 0.6, 0.33, 0.4),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_diamond',
        name: 'Diamond',
        type: LayoutType.shaped,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.75, 0.125, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.375, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.125, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.625, 0.25, 0.125, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.125, 0.25, 0.125, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_flower_petals',
        name: 'Flower Petals',
        type: LayoutType.flower,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          ...List.generate(
            8,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * math.pi / 4),
                  0.5 + 0.35 * math.sin(i * math.pi / 4),
                ),
                width: 0.18,
                height: 0.25,
              ),
              rotation: i * 45,
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_cross',
        name: 'Cross 9',
        type: LayoutType.asymmetrical,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.33, 0.33, 0.34, 0.34),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.33, 0.0, 0.34, 0.33),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.67, 0.33, 0.33, 0.34),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.33, 0.67, 0.34, 0.33),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.33, 0.33, 0.34),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.33, 0.33),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.67, 0.0, 0.33, 0.33),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.67, 0.67, 0.33, 0.33),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.0, 0.67, 0.33, 0.33),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_spiral',
        name: 'Spiral 9',
        type: LayoutType.spiral,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.15, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.85, 0.0, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.85, 0.85, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.0, 0.85, 0.15, 0.15),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_double_pyramid',
        name: 'Double Pyramid',
        type: LayoutType.asymmetrical,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.2, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.2, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.35, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.35, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.35, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.3, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.55, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.425, 0.75, 0.15, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_honeycomb',
        name: 'Honeycomb 9',
        type: LayoutType.honeycomb,
        imageCount: 9,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.55, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.55, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.15, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.15, 0.0, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.65, 0.8, 0.2, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_grid',
        name: '3x3 Grid',
        type: LayoutType.grid,
        imageCount: 9,
        cells: List.generate(
          9,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 3) * 0.33, (i ~/ 3) * 0.33, 0.33, 0.33),
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'nine_grid',
        name: '3x3 Grid',
        type: LayoutType.grid,
        imageCount: 9,
        cells: List.generate(
          9,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 3) * 0.33, (i ~/ 3) * 0.33, 0.33, 0.33),
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateTenImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'ten_pyramid_1234',
        name: 'Pyramid 1234',
        type: LayoutType.asymmetrical,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.25, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.25, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.05, 0.75, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.3, 0.75, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.55, 0.75, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.8, 0.75, 0.15, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_grid_5x2',
        name: '5x2 Grid',
        type: LayoutType.grid,
        imageCount: 10,
        cells: List.generate(
          10,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 5) * 0.2, (i ~/ 5) * 0.5, 0.2, 0.5),
          ),
        ),
        preferredAspectRatio: Size(5.0, 2.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_grid_2x5',
        name: '2x5 Grid',
        type: LayoutType.grid,
        imageCount: 10,
        cells: List.generate(
          10,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 2) * 0.5, (i ~/ 2) * 0.2, 0.5, 0.2),
          ),
        ),
        preferredAspectRatio: Size(2.0, 5.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_center_9',
        name: 'Center+9',
        type: LayoutType.asymmetrical,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          ...List.generate(
            9,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(i * 2 * math.pi / 9),
                  0.5 + 0.4 * math.sin(i * 2 * math.pi / 9),
                ),
                width: 0.12,
                height: 0.12,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_double_pentagon',
        name: 'Double Pentagon',
        type: LayoutType.shaped,
        imageCount: 10,
        cells: [
          ...List.generate(
            5,
            (i) => EnhancedGridCell(
              photoIndex: i,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.3 * math.cos(i * 2 * math.pi / 5),
                  0.5 + 0.3 * math.sin(i * 2 * math.pi / 5),
                ),
                width: 0.15,
                height: 0.15,
              ),
            ),
          ),
          ...List.generate(
            5,
            (i) => EnhancedGridCell(
              photoIndex: i + 5,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos((i + 0.5) * 2 * math.pi / 5),
                  0.5 + 0.4 * math.sin((i + 0.5) * 2 * math.pi / 5),
                ),
                width: 0.12,
                height: 0.12,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_linear_h',
        name: 'Linear H',
        type: LayoutType.grid,
        imageCount: 10,
        cells: List.generate(
          10,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(i * 0.1, 0.0, 0.1, 1.0),
          ),
        ),
        preferredAspectRatio: Size(10.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_star',
        name: 'Star 10',
        type: LayoutType.shaped,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ),
          ...List.generate(
            9,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * 2 * math.pi / 9),
                  0.5 + 0.35 * math.sin(i * 2 * math.pi / 9),
                ),
                width: 0.15,
                height: 0.15,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_windmill_ext',
        name: 'Windmill Ext',
        type: LayoutType.asymmetrical,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.75),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.75, 0.25, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.75, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_double_flower',
        name: 'Double Flower',
        type: LayoutType.flower,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.2, 0.2, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.55, 0.55, 0.25, 0.25),
          ),
          ...List.generate(
            4,
            (i) => EnhancedGridCell(
              photoIndex: i + 2,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.325 + 0.15 * math.cos(i * math.pi / 2),
                  0.325 + 0.15 * math.sin(i * math.pi / 2),
                ),
                width: 0.12,
                height: 0.12,
              ),
            ),
          ),
          ...List.generate(
            4,
            (i) => EnhancedGridCell(
              photoIndex: i + 6,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.675 + 0.15 * math.cos(i * math.pi / 2),
                  0.675 + 0.15 * math.sin(i * math.pi / 2),
                ),
                width: 0.12,
                height: 0.12,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_complex_cross',
        name: 'Complex Cross',
        type: LayoutType.asymmetrical,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.375, 0.25, 0.25, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.625, 0.375, 0.125, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.375, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.375, 0.625, 0.25, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.0, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.25, 0.375, 0.125, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.125, 0.125, 0.125, 0.125),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_pyramid',
        name: 'Pyramid',
        type: LayoutType.asymmetrical,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.25, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.25, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.5, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.05, 0.75, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.3, 0.75, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.55, 0.75, 0.15, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.8, 0.75, 0.15, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'ten_pyramid',
        name: 'Pyramid',
        type: LayoutType.asymmetrical,
        imageCount: 10,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.4, 0.0, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.25, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.1, 0.5, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.4, 0.5, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.7, 0.5, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.25, 0.75, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.2, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.75, 0.75, 0.2, 0.25),
          ),
        ],
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateElevenImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'eleven_center_10',
        name: 'Center+10',
        type: LayoutType.asymmetrical,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          ...List.generate(
            10,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(i * 2 * math.pi / 10),
                  0.5 + 0.4 * math.sin(i * 2 * math.pi / 10),
                ),
                width: 0.12,
                height: 0.12,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_linear_h',
        name: 'Linear H',
        type: LayoutType.grid,
        imageCount: 11,
        cells: List.generate(
          11,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(i * 0.09, 0.0, 0.09, 1.0),
          ),
        ),
        preferredAspectRatio: Size(11.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_flower',
        name: 'Flower 11',
        type: LayoutType.flower,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          ...List.generate(
            10,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * 2 * math.pi / 10),
                  0.5 + 0.35 * math.sin(i * 2 * math.pi / 10),
                ),
                width: 0.15,
                height: 0.18,
              ),
              rotation: i * 36,
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_pyramid_ext',
        name: 'Pyramid Ext',
        type: LayoutType.asymmetrical,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.2, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.2, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.4, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.05, 0.6, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.3, 0.6, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.55, 0.6, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.8, 0.6, 0.15, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.425, 0.8, 0.15, 0.2),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_double_hex',
        name: 'Double Hex',
        type: LayoutType.honeycomb,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          ...List.generate(
            6,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.25 * math.cos(i * math.pi / 3),
                  0.5 + 0.25 * math.sin(i * math.pi / 3),
                ),
                width: 0.15,
                height: 0.15,
              ),
            ),
          ),
          ...List.generate(
            4,
            (i) => EnhancedGridCell(
              photoIndex: i + 7,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos((i + 0.5) * math.pi / 2),
                  0.5 + 0.4 * math.sin((i + 0.5) * math.pi / 2),
                ),
                width: 0.12,
                height: 0.12,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_cross_clusters',
        name: 'Cross Clusters',
        type: LayoutType.asymmetrical,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.35, 0.0, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.35, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.35, 0.65, 0.3, 0.35),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.0, 0.35, 0.35, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.175, 0.175),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.175, 0.0, 0.175, 0.175),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.825, 0.0, 0.175, 0.175),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.825, 0.825, 0.175, 0.175),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.0, 0.825, 0.175, 0.175),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.175, 0.825, 0.175, 0.175),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_spiral_ext',
        name: 'Spiral Ext',
        type: LayoutType.spiral,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.15, 0.15, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.15, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.65, 0.65, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.15, 0.65, 0.2, 0.2),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.85, 0.0, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.85, 0.85, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.0, 0.85, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.425, 0.85, 0.15, 0.15),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_star_cluster',
        name: 'Star Cluster',
        type: LayoutType.shaped,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.3, 0.3, 0.4, 0.4),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.7, 0.15, 0.3, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.7, 0.425, 0.3, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.7, 0.7, 0.3, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.425, 0.7, 0.15, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.7, 0.3, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.0, 0.425, 0.3, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.0, 0.15, 0.3, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.15, 0.0, 0.15, 0.15),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.7, 0.0, 0.15, 0.15),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_diamond_ring',
        name: 'Diamond Ring',
        type: LayoutType.shaped,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ),
          ...List.generate(
            10,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * 2 * math.pi / 10),
                  0.5 + 0.35 * math.sin(i * 2 * math.pi / 10),
                ),
                width: 0.12,
                height: 0.12,
              ),
              shape: ShapeType.diamond,
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_windmill_complex',
        name: 'Windmill Complex',
        type: LayoutType.asymmetrical,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.75),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.75, 0.25, 0.125, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.875, 0.25, 0.125, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.75, 0.5, 0.125, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.875, 0.5, 0.125, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_mixed',
        name: 'Mixed',
        type: LayoutType.asymmetrical,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          ...List.generate(10, (i) {
            final angle = i * 2 * math.pi / 10;
            return EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(angle),
                  0.5 + 0.4 * math.sin(angle),
                ),
                width: 0.15,
                height: 0.15,
              ),
              shape: ShapeType.circle,
            );
          }),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'eleven_mixed',
        name: 'Mixed',
        type: LayoutType.asymmetrical,
        imageCount: 11,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          ...List.generate(10, (i) {
            final angle = i * 2 * math.pi / 10;
            return EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(angle),
                  0.5 + 0.4 * math.sin(angle),
                ),
                width: 0.15,
                height: 0.15,
              ),
              shape: ShapeType.circle,
            );
          }),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }

  static List<EnhancedLayoutTemplate> _generateTwelveImageLayouts() {
    return [
      EnhancedLayoutTemplate(
        id: 'twelve_grid_4x3',
        name: '4x3 Grid',
        type: LayoutType.grid,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 4) * 0.25, (i ~/ 4) * 0.33, 0.25, 0.33),
          ),
        ),
        preferredAspectRatio: Size(4.0, 3.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_grid_3x4',
        name: '3x4 Grid',
        type: LayoutType.grid,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 3) * 0.33, (i ~/ 3) * 0.25, 0.33, 0.25),
          ),
        ),
        preferredAspectRatio: Size(3.0, 4.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_clock',
        name: 'Clock',
        type: LayoutType.radial,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 6 - math.pi / 2),
                0.5 + 0.35 * math.sin(i * math.pi / 6 - math.pi / 2),
              ),
              width: 0.15,
              height: 0.15,
            ),
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_center_11',
        name: 'Center+11',
        type: LayoutType.asymmetrical,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          ...List.generate(
            11,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(i * 2 * math.pi / 11),
                  0.5 + 0.4 * math.sin(i * 2 * math.pi / 11),
                ),
                width: 0.1,
                height: 0.1,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_linear_h',
        name: 'Linear H',
        type: LayoutType.grid,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH(i * 0.083, 0.0, 0.083, 1.0),
          ),
        ),
        preferredAspectRatio: Size(12.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_double_hex_ext',
        name: 'Double Hex Ext',
        type: LayoutType.honeycomb,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          ...List.generate(
            6,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.25 * math.cos(i * math.pi / 3),
                  0.5 + 0.25 * math.sin(i * math.pi / 3),
                ),
                width: 0.15,
                height: 0.15,
              ),
            ),
          ),
          ...List.generate(
            5,
            (i) => EnhancedGridCell(
              photoIndex: i + 7,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.4 * math.cos(i * 2 * math.pi / 5),
                  0.5 + 0.4 * math.sin(i * 2 * math.pi / 5),
                ),
                width: 0.12,
                height: 0.12,
              ),
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_star_ext',
        name: 'Star Ext',
        type: LayoutType.shaped,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.375, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.375, 0.0, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.65, 0.125, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.65, 0.625, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.375, 0.75, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.125, 0.625, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.0, 0.375, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.125, 0.125, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.5, 0.0, 0.125, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.875, 0.5, 0.125, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 11,
            bounds: Rect.fromLTWH(0.0, 0.875, 0.125, 0.125),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_flower_complete',
        name: 'Flower Complete',
        type: LayoutType.flower,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.35, 0.35, 0.3, 0.3),
          ),
          ...List.generate(
            11,
            (i) => EnhancedGridCell(
              photoIndex: i + 1,
              bounds: Rect.fromCenter(
                center: Offset(
                  0.5 + 0.35 * math.cos(i * 2 * math.pi / 11),
                  0.5 + 0.35 * math.sin(i * 2 * math.pi / 11),
                ),
                width: 0.12,
                height: 0.18,
              ),
              rotation: i * 32.7,
            ),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_pyramid_ultimate',
        name: 'Pyramid Ultimate',
        type: LayoutType.asymmetrical,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.425, 0.0, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.3, 0.16, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.55, 0.16, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.175, 0.32, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.425, 0.32, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.675, 0.32, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.05, 0.48, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.3, 0.48, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.55, 0.48, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.8, 0.48, 0.15, 0.16),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.175, 0.64, 0.325, 0.36),
          ),
          EnhancedGridCell(
            photoIndex: 11,
            bounds: Rect.fromLTWH(0.5, 0.64, 0.325, 0.36),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_complex_windmill',
        name: 'Complex Windmill',
        type: LayoutType.asymmetrical,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.0, 0.0, 0.25, 0.5),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.25, 0.0, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.75, 0.0, 0.25, 0.75),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.5, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.0, 0.75, 0.5, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.0, 0.5, 0.25, 0.25),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.75, 0.25, 0.125, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.875, 0.25, 0.125, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.75, 0.375, 0.125, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.875, 0.375, 0.125, 0.125),
          ),
          EnhancedGridCell(
            photoIndex: 11,
            bounds: Rect.fromLTWH(0.75, 0.5, 0.25, 0.25),
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_grid',
        name: '4x3 Grid',
        type: LayoutType.grid,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 4) * 0.25, (i ~/ 4) * 0.33, 0.25, 0.33),
          ),
        ),
        preferredAspectRatio: Size(4.0, 3.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_clock',
        name: 'Clock',
        type: LayoutType.radial,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 6 - math.pi / 2),
                0.5 + 0.35 * math.sin(i * math.pi / 6 - math.pi / 2),
              ),
              width: 0.15,
              height: 0.15,
            ),
            shape: ShapeType.circle,
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_swastik_final',
        name: 'Swastik Final',
        type: LayoutType.symbolic,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
            shape: ShapeType.circle,
            zIndex: -1,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.45, 0.2, 0.1, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.2, 0.45, 0.6, 0.1),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.55, 0.2, 0.25, 0.35),
            shape: ShapeType.symbolic,
            customPath: _createLShapedArm(LShapeDirection.rightThenDown),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.2, 0.45, 0.25, 0.35),
            shape: ShapeType.symbolic,
            customPath: _createLShapedArm(LShapeDirection.leftThenUp),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.45, 0.55, 0.35, 0.25),
            shape: ShapeType.symbolic,
            customPath: _createLShapedArm(LShapeDirection.downThenLeft),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.2, 0.2, 0.35, 0.25),
            shape: ShapeType.symbolic,
            customPath: _createLShapedArm(LShapeDirection.upThenRight),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.57, 0.31, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.57, 0.57, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.31, 0.57, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.31, 0.31, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 11,
            bounds: Rect.fromLTWH(0.425, 0.425, 0.15, 0.15),
            shape: ShapeType.circle,
            zIndex: 3,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_swastik_final',
        name: 'Swastik Final',
        type: LayoutType.symbolic,
        imageCount: 12,
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
            shape: ShapeType.circle,
            zIndex: -1,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.45, 0.2, 0.1, 0.6),
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.2, 0.45, 0.6, 0.1),
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.25, 0.7, 0.3, 0.1),
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.45, 0.2, 0.3, 0.1),
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.7, 0.45, 0.1, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.2, 0.2, 0.1, 0.3),
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.57, 0.31, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.57, 0.57, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.31, 0.57, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.31, 0.31, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 11,
            bounds: Rect.fromLTWH(0.425, 0.425, 0.15, 0.15),
            shape: ShapeType.circle,
            zIndex: 3,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_swastik_final_enhanced_mirrored',
        name: 'Swastik Final Enhanced Mirrored',
        type: LayoutType.symbolic,
        imageCount: 16, // Same count as original
        cells: [
          EnhancedGridCell(
            photoIndex: 0,
            bounds: Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
            shape: ShapeType.circle,
            zIndex: -1,
          ),
          EnhancedGridCell(
            photoIndex: 1,
            bounds: Rect.fromLTWH(0.42, 0.18, 0.16, 0.64),
            zIndex: 0,
          ),
          EnhancedGridCell(
            photoIndex: 2,
            bounds: Rect.fromLTWH(0.18, 0.42, 0.64, 0.16),
            zIndex: 0,
          ),
          EnhancedGridCell(
            photoIndex: 3,
            bounds: Rect.fromLTWH(0.42, 0.18, 0.40, 0.16),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 4,
            bounds: Rect.fromLTWH(0.42, 0.18, 0.16, 0.24),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 5,
            bounds: Rect.fromLTWH(0.66, 0.42, 0.16, 0.40),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 6,
            bounds: Rect.fromLTWH(0.58, 0.42, 0.24, 0.16),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 7,
            bounds: Rect.fromLTWH(0.18, 0.66, 0.40, 0.16),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 8,
            bounds: Rect.fromLTWH(0.42, 0.58, 0.16, 0.24),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 9,
            bounds: Rect.fromLTWH(0.18, 0.18, 0.16, 0.40),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 10,
            bounds: Rect.fromLTWH(0.18, 0.42, 0.24, 0.16),
            shape: ShapeType.rectangle,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
            zIndex: 1,
          ),
          EnhancedGridCell(
            photoIndex: 11,
            bounds: Rect.fromLTWH(0.60, 0.28, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 12,
            bounds: Rect.fromLTWH(0.60, 0.60, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 13,
            bounds: Rect.fromLTWH(0.28, 0.60, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 14,
            bounds: Rect.fromLTWH(0.28, 0.28, 0.12, 0.12),
            shape: ShapeType.circle,
            zIndex: 2,
          ),
          EnhancedGridCell(
            photoIndex: 15,
            bounds: Rect.fromLTWH(0.40, 0.40, 0.20, 0.20),
            shape: ShapeType.circle,
            zIndex: 3,
          ),
        ],
        preferredAspectRatio: Size(1.0, 1.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_grid',
        name: '4x3 Grid',
        type: LayoutType.grid,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromLTWH((i % 4) * 0.25, (i ~/ 4) * 0.33, 0.25, 0.33),
          ),
        ),
        preferredAspectRatio: Size(4.0, 3.0),
      ),
      EnhancedLayoutTemplate(
        id: 'twelve_clock',
        name: 'Clock',
        type: LayoutType.radial,
        imageCount: 12,
        cells: List.generate(
          12,
          (i) => EnhancedGridCell(
            photoIndex: i,
            bounds: Rect.fromCenter(
              center: Offset(
                0.5 + 0.35 * math.cos(i * math.pi / 6 - math.pi / 2),
                0.5 + 0.35 * math.sin(i * math.pi / 6 - math.pi / 2),
              ),
              width: 0.15,
              height: 0.15,
            ),
            shape: ShapeType.circle,
          ),
        ),
        preferredAspectRatio: Size(1.0, 1.0),
      ),
    ];
  }
}

class ShapeClipper extends CustomClipper<Path> {
  final ShapeType shapeType;
  final double rotation;

  ShapeClipper(this.shapeType, {this.rotation = 0.0});

  @override
  Path getClip(Size size) {
    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);

    switch (shapeType) {
      case ShapeType.circle:
        path.addOval(
          Rect.fromCircle(
            center: center,
            radius: math.min(size.width, size.height) / 2,
          ),
        );
        break;

      case ShapeType.heart:
        _createHeartPath(path, size);
        break;

      case ShapeType.star:
        _createStarPath(path, size);
        break;

      case ShapeType.triangle:
        _createTrianglePath(path, size);
        break;

      case ShapeType.diamond:
        _createDiamondPath(path, size);
        break;

      case ShapeType.hexagon:
        _createHexagonPath(path, size);
        break;

      case ShapeType.blob:
        _createBlobPath(path, size);
        break;

      case ShapeType.oval:
        path.addOval(Rect.fromLTWH(0, 0, size.width, size.height));
        break;

      case ShapeType.flower:
        _createFlowerPath(path, size);
        break;
      case ShapeType.pentagon:
        _createPentagonPath(path, size);
        break;

      case ShapeType.roundedSquare:
        _createRoundedSquarePath(path, size);
        break;

      case ShapeType.frame:
        _createFramePath(path, size);
        break;
      case ShapeType.starSix:
        _createSixPointStarPath(path, size);
        break;

      case ShapeType.triangleReverse:
        _createReverseTrianglePath(path, size);
        break;

      case ShapeType.hexagonSharp:
        _createSharpHexagonPath(path, size);
        break;

      case ShapeType.hexagonSharpLR:
        _createSharpHexagonLRPath(path, size);
        break;
      case ShapeType.slightSlashUpper:
        _createSlightSlashUpperPath(path, size);
        break;

      case ShapeType.slightSlashLower:
        _createSlightSlashLowerPath(path, size);
        break;

      case ShapeType.slightBackslashUpper:
        _createSlightBackslashUpperPath(path, size);
        break;

      case ShapeType.slightBackslashLower:
        _createSlightBackslashLowerPath(path, size);
        break;
      case ShapeType.landscape:
      case ShapeType.portrait:
        path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
        break;
      case ShapeType.triangleUpperLeft:
        _createUpperLeftTrianglePath(path, size);
        break;

      case ShapeType.triangleLowerRight:
        _createLowerRightTrianglePath(path, size);
        break;
      case ShapeType.triangleUpperRight:
        _createUpperRightTrianglePath(path, size);
        break;

      case ShapeType.triangleLowerLeft:
        _createLowerLeftTrianglePath(path, size);
        break;
      case ShapeType.verticalSlantLeft:
        _createVerticalSlantLeftPath(path, size);
        break;

      case ShapeType.verticalSlantRight:
        _createVerticalSlantRightPath(path, size);
        break;
      case ShapeType.verticalSlantReverseLeft:
        _createVerticalSlantReverseLeftPath(path, size);
        break;

      case ShapeType.verticalSlantReverseRight:
        _createVerticalSlantReverseRightPath(path, size);
        break;

      default:
        path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    }

    if (rotation != 0) {
      final matrix =
          Matrix4.identity()
            ..translate(center.dx, center.dy)
            ..rotateZ(rotation * math.pi / 180)
            ..translate(-center.dx, -center.dy);
      path.transform(matrix.storage);
    }

    return path;
  }

  void _createVerticalSlantReverseLeftPath(Path path, Size size) {
    path.moveTo(0, 0); // Top-left corner
    path.lineTo(size.width * 0.65, 0); // 65% across on top edge
    path.lineTo(size.width * 0.35, size.height); // 35% across on bottom edge
    path.lineTo(0, size.height); // Bottom-left corner
    path.close();
  }

  void _createVerticalSlantReverseRightPath(Path path, Size size) {
    path.moveTo(size.width * 0.65, 0); // 65% across on top edge
    path.lineTo(size.width, 0); // Top-right corner
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.lineTo(size.width * 0.35, size.height); // 35% across on bottom edge
    path.close();
  }

  void _createSlightSlashUpperPath(Path path, Size size) {
    path.moveTo(0, 0); // Top-left corner
    path.lineTo(size.width, 0); // Top-right corner
    path.lineTo(size.width, size.height * 0.65); // 65% down on right edge
    path.lineTo(0, size.height * 0.35); // 35% down on left edge
    path.close();
  }

  void _createSlightSlashLowerPath(Path path, Size size) {
    path.moveTo(0, size.height * 0.35); // 35% down on left edge
    path.lineTo(size.width, size.height * 0.65); // 65% down on right edge
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.lineTo(0, size.height); // Bottom-left corner
    path.close();
  }

  void _createSlightBackslashUpperPath(Path path, Size size) {
    path.moveTo(0, 0); // Top-left corner
    path.lineTo(size.width, 0); // Top-right corner
    path.lineTo(size.width, size.height * 0.35); // 35% down on right edge
    path.lineTo(0, size.height * 0.65); // 65% down on left edge
    path.close();
  }

  void _createSlightBackslashLowerPath(Path path, Size size) {
    path.moveTo(0, size.height * 0.65); // 65% down on left edge
    path.lineTo(size.width, size.height * 0.35); // 35% down on right edge
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.lineTo(0, size.height); // Bottom-left corner
    path.close();
  }

  void _createVerticalSlantLeftPath(Path path, Size size) {
    path.moveTo(0, 0); // Top-left corner
    path.lineTo(size.width * 0.35, 0); // 35% across on top edge
    path.lineTo(size.width * 0.65, size.height); // 65% across on bottom edge
    path.lineTo(0, size.height); // Bottom-left corner
    path.close();
  }

  void _createVerticalSlantRightPath(Path path, Size size) {
    path.moveTo(size.width * 0.35, 0); // 35% across on top edge
    path.lineTo(size.width, 0); // Top-right corner
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.lineTo(size.width * 0.65, size.height); // 65% across on bottom edge
    path.close();
  }

  void _createUpperRightTrianglePath(Path path, Size size) {
    path.moveTo(0, 0); // Top-left corner
    path.lineTo(size.width, 0); // Top-right corner
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.close();
  }

  void _createLowerLeftTrianglePath(Path path, Size size) {
    path.moveTo(0, 0); // Top-left corner
    path.lineTo(0, size.height); // Bottom-left corner
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.close();
  }

  void _createUpperLeftTrianglePath(Path path, Size size) {
    path.moveTo(0, 0); // Top-left corner
    path.lineTo(size.width, 0); // Top-right corner
    path.lineTo(0, size.height); // Bottom-left corner
    path.close();
  }

  void _createLowerRightTrianglePath(Path path, Size size) {
    path.moveTo(size.width, 0); // Top-right corner
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.lineTo(0, size.height); // Bottom-left corner
    path.close();
  }

  void _createSixPointStarPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2;
    final innerRadius = outerRadius * 0.5;

    for (int i = 0; i < 6; i++) {
      final outerAngle = i * math.pi / 3 - math.pi / 2;
      final innerAngle = (i + 0.5) * math.pi / 3 - math.pi / 2;

      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(outerAngle),
        center.dy + outerRadius * math.sin(outerAngle),
      );

      final innerPoint = Offset(
        center.dx + innerRadius * math.cos(innerAngle),
        center.dy + innerRadius * math.sin(innerAngle),
      );

      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();
  }

  void _createReverseTrianglePath(Path path, Size size) {
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width / 2, size.height);
    path.close();
  }

  void _createSharpHexagonPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    final points = [
      Offset(center.dx, center.dy - radius), // Top point
      Offset(center.dx + radius * 0.866, center.dy - radius * 0.5), // Top right
      Offset(
        center.dx + radius * 0.866,
        center.dy + radius * 0.5,
      ), // Bottom right
      Offset(center.dx, center.dy + radius), // Bottom point
      Offset(
        center.dx - radius * 0.866,
        center.dy + radius * 0.5,
      ), // Bottom left
      Offset(center.dx - radius * 0.866, center.dy - radius * 0.5), // Top left
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();
  }

  void _createSharpHexagonLRPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    final points = [
      Offset(center.dx + radius, center.dy), // Right point
      Offset(
        center.dx + radius * 0.5,
        center.dy + radius * 0.866,
      ), // Bottom right
      Offset(
        center.dx - radius * 0.5,
        center.dy + radius * 0.866,
      ), // Bottom left
      Offset(center.dx - radius, center.dy), // Left point
      Offset(center.dx - radius * 0.5, center.dy - radius * 0.866), // Top left
      Offset(center.dx + radius * 0.5, center.dy - radius * 0.866), // Top right
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();
  }

  void _createPentagonPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    for (int i = 0; i < 5; i++) {
      final angle = i * 2 * math.pi / 5 - math.pi / 2; // Start from top
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
  }

  void _createRoundedSquarePath(Path path, Size size) {
    final radius =
        math.min(size.width, size.height) * 0.15; // 15% corner radius
    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(radius),
      ),
    );
  }

  void _createFramePath(Path path, Size size) {
    path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final borderWidth = math.min(size.width, size.height) * 0.1;
    path.addRect(
      Rect.fromLTWH(
        borderWidth,
        borderWidth,
        size.width - (borderWidth * 2),
        size.height - (borderWidth * 2),
      ),
    );

    path.fillType = PathFillType.evenOdd; // Create hole effect
  }

  void _createHeartPath(Path path, Size size) {
    final width = size.width;
    final height = size.height;
    path.moveTo(width * 0.5, height * 0.9); // Bottom point (moved up slightly)
    path.cubicTo(
      width * 0.05,
      height * 0.65, // Control point 1 (more curved)
      width * 0.05,
      height * 0.25, // Control point 2
      width * 0.25,
      height * 0.18, // End point (left top curve)
    );

    path.cubicTo(
      width * 0.35,
      height * 0.12, // Control point 1
      width * 0.42,
      height * 0.16, // Control point 2
      width * 0.5,
      height * 0.28, // Center top
    );
    path.cubicTo(
      width * 0.58,
      height * 0.16, // Control point 1
      width * 0.65,
      height * 0.12, // Control point 2
      width * 0.75,
      height * 0.18, // End point (right top curve)
    );

    path.cubicTo(
      width * 0.95,
      height * 0.25, // Control point 1
      width * 0.95,
      height * 0.65, // Control point 2
      width * 0.5,
      height * 0.9, // Back to bottom point
    );

    path.close();
  }

  void _createStarPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2;
    final innerRadius = outerRadius * 0.5;

    for (int i = 0; i < 5; i++) {
      final outerAngle = i * 2 * math.pi / 5 - math.pi / 2;
      final innerAngle = (i + 0.5) * 2 * math.pi / 5 - math.pi / 2;

      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(outerAngle),
        center.dy + outerRadius * math.sin(outerAngle),
      );

      final innerPoint = Offset(
        center.dx + innerRadius * math.cos(innerAngle),
        center.dy + innerRadius * math.sin(innerAngle),
      );

      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();
  }

  void _createTrianglePath(Path path, Size size) {
    path.moveTo(size.width / 2, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.close();
  }

  void _createDiamondPath(Path path, Size size) {
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height / 2);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(0, size.height / 2);
    path.close();
  }

  void _createHexagonPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
  }

  void _createBlobPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) / 2;

    final points = <Offset>[];

    for (int i = 0; i <= 16; i++) {
      final angle = i * 2 * math.pi / 16;

      final radiusVariation =
          0.7 +
          0.2 * math.sin(angle * 3) +
          0.1 * math.cos(angle * 5) +
          0.15 * math.sin(angle * 2);

      final radius = baseRadius * radiusVariation;

      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      points.add(point);
    }

    if (points.isNotEmpty) {
      path.moveTo(points.first.dx, points.first.dy);

      for (int i = 1; i < points.length; i++) {
        final current = points[i];
        final previous = points[i - 1];

        final controlPoint = Offset(
          (previous.dx + current.dx) / 2,
          (previous.dy + current.dy) / 2,
        );

        path.quadraticBezierTo(
          previous.dx,
          previous.dy,
          controlPoint.dx,
          controlPoint.dy,
        );
      }

      path.quadraticBezierTo(
        points.last.dx,
        points.last.dy,
        points.first.dx,
        points.first.dy,
      );
    }

    path.close();
  }

  void _createFlowerPath(Path path, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    for (int i = 0; i <= 100; i++) {
      final angle = i * 2 * math.pi / 100;
      final petalRadius = radius * (0.6 + 0.4 * math.sin(angle * 4).abs());

      final point = Offset(
        center.dx + petalRadius * math.cos(angle),
        center.dy + petalRadius * math.sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}

class SmartLayoutManager {
  static EnhancedLayoutTemplate? findBestLayoutForCount(int imageCount) {
    final layouts = AdvancedLayoutLibrary.getLayoutsForCount(imageCount);
    return layouts.isNotEmpty ? layouts.first : null;
  }

  static List<EnhancedLayoutTemplate> getCompatibleLayouts(int imageCount) {
    return AdvancedLayoutLibrary.getLayoutsForCount(imageCount);
  }

  static Size calculateOptimalCanvasSize(
    EnhancedLayoutTemplate layout,
    Size screenSize,
    double maxWidth,
    double maxHeight,
  ) {
    final aspectRatio = layout.preferredAspectRatio;
    final targetWidth = maxWidth;
    final targetHeight = maxWidth / aspectRatio.width * aspectRatio.height;

    if (targetHeight <= maxHeight) {
      return Size(targetWidth, targetHeight);
    } else {
      final adjustedHeight = maxHeight;
      final adjustedWidth = maxHeight / aspectRatio.height * aspectRatio.width;
      return Size(adjustedWidth, adjustedHeight);
    }
  }

  static bool canLayoutHandleImageCount(
    EnhancedLayoutTemplate layout,
    int imageCount,
  ) {
    return layout.imageCount == imageCount;
  }
}

class LayoutPreviewPainter extends CustomPainter {
  final EnhancedLayoutTemplate layout;
  final themeHelper = ThemeHelper();
  
  final bool isSelected;
  LayoutPreviewPainter(this.layout, {this.isSelected = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.transparent
          ..style = PaintingStyle.fill;

   final borderPaint = Paint()
      ..color = isSelected
          ?  themeHelper.primaryColor 
          : Color(0xFF865AEE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3 : 1;

    for (final cell in layout.cells) {
      final rect = Rect.fromLTWH(
        cell.bounds.left * size.width,
        cell.bounds.top * size.height,
        cell.bounds.width * size.width,
        cell.bounds.height * size.height,
      );

      switch (cell.shape) {
        case ShapeType.circle:
          canvas.drawOval(rect, paint);
          canvas.drawOval(rect, borderPaint);
          break;

        case ShapeType.heart:
          _drawHeartPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.star:
          _drawStarPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.triangle:
          _drawTrianglePreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.pentagon:
          _drawPentagonPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.roundedSquare:
          _drawRoundedSquarePreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.diamond:
          _drawDiamondPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.starSix:
          _drawSixPointStarPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.triangleReverse:
          _drawReverseTrianglePreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.hexagon:
          _drawHexagonPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.hexagonSharp:
          _drawSharpHexagonPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.hexagonSharpLR:
          _drawSharpHexagonLRPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.oval:
          _drawOvalPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.blob:
          _drawBlobPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.flower:
          _drawFlowerPreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.frame:
          _drawFramePreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.landscape:
          _drawLandscapePreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.portrait:
          _drawPortraitPreview(canvas, rect, paint, borderPaint);
          break;
        case ShapeType.triangleUpperLeft:
          _drawUpperLeftTrianglePreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.triangleLowerRight:
          _drawLowerRightTrianglePreview(canvas, rect, paint, borderPaint);
          break;
        case ShapeType.triangleUpperRight:
          _drawUpperRightTrianglePreview(canvas, rect, paint, borderPaint);
          break;

        case ShapeType.triangleLowerLeft:
          _drawLowerLeftTrianglePreview(canvas, rect, paint, borderPaint);
          break;
        case ShapeType.slightSlashUpper:
        case ShapeType.slightSlashLower:
        case ShapeType.slightBackslashUpper:
        case ShapeType.slightBackslashLower:
          _drawSlightSlantPreview(canvas, rect, paint, borderPaint, cell.shape);
          break;
        case ShapeType.verticalSlantLeft:
        case ShapeType.verticalSlantRight:
          _drawSlightSlantPreview(canvas, rect, paint, borderPaint, cell.shape);
          break;
        case ShapeType.verticalSlantReverseLeft:
          _drawVerticalSlantReverseLeftPreview(
            canvas,
            rect,
            paint,
            borderPaint,
          );
          break;

        case ShapeType.verticalSlantReverseRight:
          _drawVerticalSlantReverseRightPreview(
            canvas,
            rect,
            paint,
            borderPaint,
          );
          break;
        case ShapeType.symbolic:
        case ShapeType.polaroid:
        default:
          canvas.drawRect(rect, paint);
          canvas.drawRect(rect, borderPaint);
          break;
      }
    }
  }

  void _drawVerticalSlantReverseLeftPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.left, rect.top);
    path.lineTo(rect.left + rect.width * 0.65, rect.top); // 65% across on top
    path.lineTo(
      rect.left + rect.width * 0.35,
      rect.bottom,
    ); // 35% across on bottom
    path.lineTo(rect.left, rect.bottom);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawVerticalSlantReverseRightPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.left + rect.width * 0.65, rect.top); // 65% across on top
    path.lineTo(rect.right, rect.top);
    path.lineTo(rect.right, rect.bottom);
    path.lineTo(
      rect.left + rect.width * 0.35,
      rect.bottom,
    ); // 35% across on bottom
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawSlightSlantPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
    ShapeType shapeType,
  ) {
    final path = Path();

    switch (shapeType) {
      case ShapeType.slightSlashUpper:
        path.moveTo(rect.left, rect.top);
        path.lineTo(rect.right, rect.top);
        path.lineTo(
          rect.right,
          rect.top + rect.height * 0.65,
        ); // 65% down on right
        path.lineTo(
          rect.left,
          rect.top + rect.height * 0.35,
        ); // 35% down on left
        break;

      case ShapeType.slightSlashLower:
        path.moveTo(
          rect.left,
          rect.top + rect.height * 0.35,
        ); // 35% down on left
        path.lineTo(
          rect.right,
          rect.top + rect.height * 0.65,
        ); // 65% down on right
        path.lineTo(rect.right, rect.bottom);
        path.lineTo(rect.left, rect.bottom);
        break;

      case ShapeType.slightBackslashUpper:
        path.moveTo(rect.left, rect.top);
        path.lineTo(rect.right, rect.top);
        path.lineTo(
          rect.right,
          rect.top + rect.height * 0.35,
        ); // 35% down on right
        path.lineTo(
          rect.left,
          rect.top + rect.height * 0.65,
        ); // 65% down on left
        break;

      case ShapeType.slightBackslashLower:
        path.moveTo(
          rect.left,
          rect.top + rect.height * 0.65,
        ); // 65% down on left
        path.lineTo(
          rect.right,
          rect.top + rect.height * 0.35,
        ); // 35% down on right
        path.lineTo(rect.right, rect.bottom);
        path.lineTo(rect.left, rect.bottom);
        break;

      case ShapeType.verticalSlantLeft:
        path.moveTo(rect.left, rect.top);
        path.lineTo(
          rect.left + rect.width * 0.35,
          rect.top,
        ); // 35% across on top
        path.lineTo(
          rect.left + rect.width * 0.65,
          rect.bottom,
        ); // 65% across on bottom
        path.lineTo(rect.left, rect.bottom);
        break;

      case ShapeType.verticalSlantRight:
        path.moveTo(
          rect.left + rect.width * 0.35,
          rect.top,
        ); // 35% across on top
        path.lineTo(rect.right, rect.top);
        path.lineTo(rect.right, rect.bottom);
        path.lineTo(
          rect.left + rect.width * 0.65,
          rect.bottom,
        ); // 65% across on bottom
        break;

      case ShapeType.verticalSlantReverseLeft:
        path.moveTo(rect.left, rect.top);
        path.lineTo(
          rect.left + rect.width * 0.65,
          rect.top,
        ); // 65% across on top
        path.lineTo(
          rect.left + rect.width * 0.35,
          rect.bottom,
        ); // 35% across on bottom
        path.lineTo(rect.left, rect.bottom);
        break;

      case ShapeType.verticalSlantReverseRight:
        path.moveTo(
          rect.left + rect.width * 0.65,
          rect.top,
        ); // 65% across on top
        path.lineTo(rect.right, rect.top);
        path.lineTo(rect.right, rect.bottom);
        path.lineTo(
          rect.left + rect.width * 0.35,
          rect.bottom,
        ); // 35% across on bottom
        break;

      default:
        break;
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawUpperRightTrianglePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.left, rect.top); // Top-left
    path.lineTo(rect.right, rect.top); // Top-right
    path.lineTo(rect.right, rect.bottom); // Bottom-right
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawLowerLeftTrianglePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.left, rect.top); // Top-left
    path.lineTo(rect.left, rect.bottom); // Bottom-left
    path.lineTo(rect.right, rect.bottom); // Bottom-right
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawUpperLeftTrianglePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.left, rect.top);
    path.lineTo(rect.right, rect.top);
    path.lineTo(rect.left, rect.bottom);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawLowerRightTrianglePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.right, rect.top);
    path.lineTo(rect.right, rect.bottom);
    path.lineTo(rect.left, rect.bottom);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawTrianglePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.center.dx, rect.top);
    path.lineTo(rect.left, rect.bottom);
    path.lineTo(rect.right, rect.bottom);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawPentagonPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final radius = math.min(rect.width, rect.height) / 2 * 0.8;

    for (int i = 0; i < 5; i++) {
      final angle = i * 2 * math.pi / 5 - math.pi / 2;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawRoundedSquarePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(8));
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawRRect(rrect, borderPaint);
  }

  void _drawDiamondPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.center.dx, rect.top);
    path.lineTo(rect.right, rect.center.dy);
    path.lineTo(rect.center.dx, rect.bottom);
    path.lineTo(rect.left, rect.center.dy);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawSixPointStarPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final outerRadius = math.min(rect.width, rect.height) / 2 * 0.8;
    final innerRadius = outerRadius * 0.5;

    for (int i = 0; i < 6; i++) {
      final outerAngle = i * math.pi / 3 - math.pi / 2;
      final innerAngle = (i + 0.5) * math.pi / 3 - math.pi / 2;

      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(outerAngle),
        center.dy + outerRadius * math.sin(outerAngle),
      );

      final innerPoint = Offset(
        center.dx + innerRadius * math.cos(innerAngle),
        center.dy + innerRadius * math.sin(innerAngle),
      );

      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawReverseTrianglePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    path.moveTo(rect.left, rect.top);
    path.lineTo(rect.right, rect.top);
    path.lineTo(rect.center.dx, rect.bottom);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawSharpHexagonPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final radius = math.min(rect.width, rect.height) / 2 * 0.8;

    final points = [
      Offset(center.dx, center.dy - radius), // Top point
      Offset(center.dx + radius * 0.866, center.dy - radius * 0.5), // Top right
      Offset(
        center.dx + radius * 0.866,
        center.dy + radius * 0.5,
      ), // Bottom right
      Offset(center.dx, center.dy + radius), // Bottom point
      Offset(
        center.dx - radius * 0.866,
        center.dy + radius * 0.5,
      ), // Bottom left
      Offset(center.dx - radius * 0.866, center.dy - radius * 0.5), // Top left
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawSharpHexagonLRPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final radius = math.min(rect.width, rect.height) / 2 * 0.8;

    final points = [
      Offset(center.dx + radius, center.dy), // Right point
      Offset(
        center.dx + radius * 0.5,
        center.dy + radius * 0.866,
      ), // Bottom right
      Offset(
        center.dx - radius * 0.5,
        center.dy + radius * 0.866,
      ), // Bottom left
      Offset(center.dx - radius, center.dy), // Left point
      Offset(center.dx - radius * 0.5, center.dy - radius * 0.866), // Top left
      Offset(center.dx + radius * 0.5, center.dy - radius * 0.866), // Top right
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawHexagonPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final radius = math.min(rect.width, rect.height) / 2 * 0.8;

    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawOvalPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    canvas.drawOval(rect, fillPaint);
    canvas.drawOval(rect, borderPaint);
  }

  void _drawBlobPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final baseRadius = math.min(rect.width, rect.height) / 2 * 0.8;

    final points = <Offset>[];
    for (int i = 0; i <= 8; i++) {
      final angle = i * 2 * math.pi / 8;
      final radiusVariation = 0.7 + 0.3 * math.sin(angle * 3);
      final radius = baseRadius * radiusVariation;

      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      points.add(point);
    }

    if (points.isNotEmpty) {
      path.moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawFlowerPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final radius = math.min(rect.width, rect.height) / 2 * 0.8;

    for (int i = 0; i <= 50; i++) {
      final angle = i * 2 * math.pi / 50;
      final petalRadius = radius * (0.6 + 0.4 * math.sin(angle * 8).abs());

      final point = Offset(
        center.dx + petalRadius * math.cos(angle),
        center.dy + petalRadius * math.sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawFramePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    canvas.drawRect(rect, borderPaint);

    final innerRect = rect.deflate(4);
    final holePaint =
        Paint()
          ..color = const Color(0xFF3a3a3a)
          ..style = PaintingStyle.fill;
    canvas.drawRect(innerRect, holePaint);

    canvas.drawRect(innerRect, borderPaint);
  }

  void _drawLandscapePreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final landscapeRect = Rect.fromLTWH(
      rect.left,
      rect.top + rect.height * 0.25,
      rect.width,
      rect.height * 0.5,
    );
    canvas.drawRect(landscapeRect, fillPaint);
    canvas.drawRect(landscapeRect, borderPaint);
  }

  void _drawPortraitPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final portraitRect = Rect.fromLTWH(
      rect.left + rect.width * 0.25,
      rect.top,
      rect.width * 0.5,
      rect.height,
    );
    canvas.drawRect(portraitRect, fillPaint);
    canvas.drawRect(portraitRect, borderPaint);
  }

  void _drawHeartPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final width = rect.width;
    final height = rect.height;
    final left = rect.left;
    final top = rect.top;
    path.moveTo(left + width * 0.5, top + height * 0.85); // Bottom point

    path.cubicTo(
      left + width * 0.1,
      top + height * 0.6, // Control point 1
      left + width * 0.1,
      top + height * 0.2, // Control point 2
      left + width * 0.25,
      top + height * 0.15, // End point (left top curve)
    );

    path.cubicTo(
      left + width * 0.35,
      top + height * 0.1, // Control point 1
      left + width * 0.45,
      top + height * 0.15, // Control point 2
      left + width * 0.5,
      top + height * 0.25, // Center top
    );

    path.cubicTo(
      left + width * 0.55,
      top + height * 0.15, // Control point 1
      left + width * 0.65,
      top + height * 0.1, // Control point 2
      left + width * 0.75,
      top + height * 0.15, // End point (right top curve)
    );

    path.cubicTo(
      left + width * 0.9,
      top + height * 0.2, // Control point 1
      left + width * 0.9,
      top + height * 0.6, // Control point 2
      left + width * 0.5,
      top + height * 0.85, // Back to bottom point
    );

    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  void _drawStarPreview(
    Canvas canvas,
    Rect rect,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final path = Path();
    final center = rect.center;
    final outerRadius = math.min(rect.width, rect.height) / 2 * 0.8;
    final innerRadius = outerRadius * 0.5;

    for (int i = 0; i < 5; i++) {
      final outerAngle = i * 2 * math.pi / 5 - math.pi / 2;
      final innerAngle = (i + 0.5) * 2 * math.pi / 5 - math.pi / 2;

      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(outerAngle),
        center.dy + outerRadius * math.sin(outerAngle),
      );

      final innerPoint = Offset(
        center.dx + innerRadius * math.cos(innerAngle),
        center.dy + innerRadius * math.sin(innerAngle),
      );

      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

@override
  bool shouldRepaint(covariant LayoutPreviewPainter oldDelegate) {
    // Repaint if layout or selection changed
    return oldDelegate.layout != layout || oldDelegate.isSelected != isSelected;
  }
}

class EnhancedLayoutSelector extends StatelessWidget {
  final List<EnhancedLayoutTemplate> layouts;
  final int selectedIndex;
  final Function(int) onLayoutSelected;
  final bool isMobile;
  final NyotaGridController controller;

  const EnhancedLayoutSelector({
    Key? key,
    required this.layouts,
    required this.selectedIndex,
    required this.onLayoutSelected,
    this.isMobile = false, required this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 3 : 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: layouts.length,
      itemBuilder: (context, index) {
  final layout = controller.enhancedLayouts[index];

  return Obx(() {
    final isSelected = index == controller.currentLayoutIndex.value;
    print('Building layout item $index, isSelected: $isSelected');

    return GestureDetector(
      onTap: () {
        print('Tapped layout $index');
        controller.selectEnhancedLayout(index);
      },
      child: Container(
        key: ValueKey('${layout.name}_$isSelected'),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: Container(
                margin: const EdgeInsets.all(4),
                child: CustomPaint(
                  painter: LayoutPreviewPainter(
                    layout,
                    isSelected: isSelected,
                  ),
                  child: Container(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  });
}

//       itemBuilder: (context, index) {
//         // final layout = layouts[index];
//          final layout = controller.enhancedLayouts[index];
//         // final isSelected = index == selectedIndex;

//  return Obx(() {
//     final isSelected = index == controller.currentLayoutIndex.value;
//         return GestureDetector(
//           // onTap: () => onLayoutSelected(index),
//           onTap: () => controller.selectEnhancedLayout(index),
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.black.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(4),
//               // color:
//               //     isSelected
//               //         ? const Color(0xFFFF6B35)
//               //         : const Color(0xFF2a2a2a),
//               // borderRadius: BorderRadius.circular(8),
//               // border: Border.all(
//               //   color: isSelected ? const Color(0xFFFF6B35) : Colors.grey,
//               //   width: isSelected ? 2 : 1,
//               ),
            
//             child: Column(
//               children: [
//                 Expanded(
//                   flex: 1,
//                   child: Container(
//                     margin: const EdgeInsets.all(4),
//                     child: CustomPaint(
//                       painter: LayoutPreviewPainter(layout, isSelected: isSelected,),
//                       child: Container(),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 1,
//                   child: Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.symmetric(horizontal: 4),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           layout.name,
//                           style: TextStyle(
//                             color: isSelected ? Colors.white : Colors.grey,
//                             fontSize: isMobile ? 9 : 10,
//                             fontWeight:
//                                 isSelected
//                                     ? FontWeight.bold
//                                     : FontWeight.normal,
//                           ),
//                           textAlign: TextAlign.center,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         if (!isMobile)
//                           Text(
//                             layout.type.toString().split('.').last,
//                             style: TextStyle(
//                               color: isSelected ? Colors.white70 : Colors.grey,
//                               fontSize: 7,
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );});
//       },
    
    );
  }
}

mixin ExpandableNavigationMixin {
  dynamic get controller => Get.find();

  double calculateSmartToolContentHeight(String toolTab) {
    final screenHeight = Get.height;
    final screenWidth = Get.width;
    final isMobile = ResponsiveBreakpoints.isMobile(screenWidth);

    final contentSize = toolContentSizes[toolTab] ?? ToolContentSize.medium;

    final baseHeight = screenHeight * contentSize.getHeightMultiplier(isMobile);

    const tabsHeight = 50.0;
    const handleHeight = 20.0;
    const totalFixedHeight = tabsHeight + handleHeight;

    return baseHeight + totalFixedHeight;
  }

  void selectToolWithPreciseExpansion(String toolName) {
    controller.activeToolTab.value = toolName;

    if (toolName == 'Doodle') {
      controller.isDrawingMode.value = true;
    } else {
      controller.isDrawingMode.value = false;
    }

    final neededHeight = calculateSmartToolContentHeight(toolName);
    final maxAllowed =
        Get.height * (ResponsiveBreakpoints.isMobile(Get.width) ? 0.6 : 0.7);

    final finalHeight = neededHeight > maxAllowed ? maxAllowed : neededHeight;
    controller.isContentScrollable.value = neededHeight > maxAllowed;

    controller.animateBottomNavTo(finalHeight);

    controller.targetContentHeight.value =
        finalHeight - 70; // minus UI elements

    showSuccessMessage('$toolName tool selected');
  }

  void handleEnhancedCanvasTap() {
    if (controller.isBottomNavExpanded.value ||
        controller.dynamicBottomNavHeight.value > 120) {
      controller.animateBottomNavTo(80.0);
      controller.isContentScrollable.value = false;
    }

    controller.deselectAllItems();
  }

  Widget buildResponsiveToolTab(String title, IconData icon) {
    final isActive = controller.activeToolTab.value == title;
    final screenWidth = Get.width;
    final isMobile = ResponsiveBreakpoints.isMobile(screenWidth);

    return GestureDetector(
      onTap: () => selectToolWithPreciseExpansion(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width:
            controller.isBottomNavExpanded.value
                ? ResponsiveBreakpoints.getDynamicSize(
                  screenWidth,
                  mobile: 70,
                  tablet: 80,
                  desktop: 90,
                )
                : ResponsiveBreakpoints.getDynamicSize(
                  screenWidth,
                  mobile: 60,
                  tablet: 70,
                  desktop: 80,
                ),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFF6B35) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow:
              isActive
                  ? [
                    BoxShadow(
                      color: const Color(0xFFFF6B35).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                  : null,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : Colors.grey,
              size: ResponsiveBreakpoints.getDynamicSize(
                screenWidth,
                mobile: 16,
                tablet: 18,
                desktop: 20,
              ),
            ),
            if (controller.isBottomNavExpanded.value || isActive) ...[
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.grey,
                    fontSize: ResponsiveBreakpoints.getDynamicSize(
                      screenWidth,
                      mobile: 8,
                      tablet: 9,
                      desktop: 10,
                    ),
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildSmartContentContainer() {
    return Obx(
      () =>
          controller.isContentScrollable.value
              ? SingleChildScrollView(
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: controller.targetContentHeight.value,
                  ),
                  child: buildToolContent(),
                ),
              )
              : Container(
                height: controller.targetContentHeight.value,
                child: buildToolContent(),
              ),
    );
  }

  Widget buildEnhancedNavHeader() {
    return Container(
      height: 20,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 50,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Obx(
            () => Positioned(
              right: 16,
              top: 6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(controller.dynamicBottomNavHeight.value / Get.height * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (controller.isContentScrollable.value) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.unfold_more,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                  ],
                  if (controller.activeToolTab.value.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        toolContentSizes[controller.activeToolTab.value]?.name
                                .substring(12) ??
                            'M',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildResponsiveBottomPanel() {
    final screenWidth = Get.width;
    final isMobile = ResponsiveBreakpoints.isMobile(screenWidth);

    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: controller.dynamicBottomNavHeight.value,
        decoration: BoxDecoration(
          color: const Color(0xFF1a1a1a),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(isMobile ? 16 : 12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            buildEnhancedNavHeader(),
            Container(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 4 : 8),
                children: [
                  buildResponsiveToolTab('Gallery', Icons.photo_library),
                  buildResponsiveToolTab('Layout', Icons.grid_view),
                  buildResponsiveToolTab('Border', Icons.border_outer),
                  buildResponsiveToolTab('Canvas', Icons.crop),
                  buildResponsiveToolTab('Background', Icons.wallpaper),
                  buildResponsiveToolTab('Filter', Icons.filter),
                  buildResponsiveToolTab('Adjust', Icons.tune),
                  buildResponsiveToolTab('Effect', Icons.auto_awesome),
                  buildResponsiveToolTab('Text', Icons.text_fields),
                  buildResponsiveToolTab('Stickers', Icons.emoji_emotions),
                  buildResponsiveToolTab('Doodle', Icons.brush),
                  buildResponsiveToolTab('Frame', Icons.crop_portrait),
                  buildResponsiveToolTab('Rotate', Icons.rotate_right),
                ],
              ),
            ),
            Expanded(child: buildSmartContentContainer()),
          ],
        ),
      ),
    );
  }

  Widget buildToolContent() => Container();

  void showSuccessMessage(String message) {}
}

class ExpandableBottomNavigation extends StatelessWidget {
  final NyotaGridController controller;
  final Widget Function() contentBuilder;

  const ExpandableBottomNavigation({
    Key? key,
    required this.controller,
    required this.contentBuilder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AnimatedContainer(
        duration:
            controller.isBottomNavDragging.value
                ? Duration.zero
                : const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: controller.bottomNavHeight.value,
        decoration: BoxDecoration(
          color: const Color(0xFF1a1a1a),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: GestureDetector(
          onPanStart: (_) => controller.onBottomNavDragStart(),
          onPanUpdate:
              (details) => controller.onBottomNavDragUpdate(details.delta.dy),
          onPanEnd: (_) => controller.onBottomNavDragEnd(),
          child: Column(
            children: [
              _buildNavHeader(),
              _buildToolTabs(),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(top: 8),
                  child: contentBuilder(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavHeader() {
    return Container(
      height: 40,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 50,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Obx(
            () =>
                controller.showExpandButton.value
                    ? Positioned(
                      left: 16,
                      top: 8,
                      child: GestureDetector(
                        onTap: controller.expandBottomNav,
                        onDoubleTap: controller.onExpandButtonDoubleClick,
                        child: Container(
                          width: 32,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.keyboard_arrow_up,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          Obx(
            () =>
                controller.showCollapseButton.value
                    ? Positioned(
                      right: 16,
                      top: 8,
                      child: GestureDetector(
                        onTap: controller.collapseBottomNav,
                        onDoubleTap: controller.onCollapseButtonDoubleClick,
                        child: Container(
                          width: 32,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          Obx(
            () => Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    controller.isBottomNavExpanded.value
                        ? '${(controller.bottomNavHeight.value / Get.height * 100).round()}% expanded'
                        : 'Collapsed',
                    style: const TextStyle(color: Colors.white70, fontSize: 8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolTabs() {
    return Container(
      height: controller.isBottomNavExpanded.value ? 50 : 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _buildToolTab('Gallery', Icons.photo_library),
          _buildToolTab('Layout', Icons.grid_view),
          _buildToolTab('Border', Icons.border_outer),
          _buildToolTab('Canvas', Icons.crop),
          _buildToolTab('Background', Icons.wallpaper),
          _buildToolTab('Filter', Icons.filter),
          _buildToolTab('Adjust', Icons.tune),
          _buildToolTab('Effect', Icons.auto_awesome),
          _buildToolTab('Text', Icons.text_fields),
          _buildToolTab('Stickers', Icons.emoji_emotions),
          _buildToolTab('Doodle', Icons.brush),
          _buildToolTab('Frame', Icons.crop_portrait),
          _buildToolTab('Rotate', Icons.rotate_right),
        ],
      ),
    );
  }

  Widget _buildToolTab(String title, IconData icon) {
    final isActive = controller.activeToolTab.value == title;
    final tabWidth = controller.isBottomNavExpanded.value ? 70.0 : 60.0;

    return GestureDetector(
      onTap: () => controller.selectToolWithExpand(title),
      child: Container(
        width: tabWidth,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFF6B35) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : Colors.grey,
              size: controller.isBottomNavExpanded.value ? 18 : 16,
            ),
            if (controller.isBottomNavExpanded.value || isActive) ...[
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey,
                  fontSize: controller.isBottomNavExpanded.value ? 9 : 8,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

mixin CanvasExportMixin {
  dynamic get controller => Get.find();

  bool get isExportingValue => controller.isSaving.value;
  bool get isSavingValue => controller.isSaving.value;

  void showErrorMessage(String message) {}

  void showSuccessMessage(String message) {}

  Future<void> _hideAllUIElementsForExport() async {
    try {
      controller.isExporting.value = true;
      controller.showPhotoNumbers.value = false;

      for (int i = 0; i < controller.photos.length; i++) {
        controller.photos[i] = controller.photos[i].copyWith(
          isSelected: false, // Remove selection borders
          showNumbers: false,
        );
      }

      for (int i = 0; i < controller.textItems.length; i++) {
        controller.textItems[i] = controller.textItems[i].copyWith(
          isSelected: false,
          showControls: false,
        );
      }

      for (int i = 0; i < controller.stickers.length; i++) {
        controller.stickers[i] = controller.stickers[i].copyWith(
          isSelected: false,
          showControls: false,
        );
      }

      controller.photos.refresh();
      controller.textItems.refresh();
      controller.stickers.refresh();
      controller.update();

      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('Error hiding UI elements: $e');
    }
  }

  Future<void> _restoreUIElementsAfterExport() async {
    try {
      controller.isExporting.value = false;
      controller.showPhotoNumbers.value = true;

      for (int i = 0; i < controller.photos.length; i++) {
        controller.photos[i] = controller.photos[i].copyWith(showNumbers: true);
      }

      controller.photos.refresh();
      controller.textItems.refresh();
      controller.stickers.refresh();
      controller.update();
    } catch (e) {
      print('Error restoring UI elements: $e');
    }
  }

  Future<void> exportCollageClean({
    String resolution = '1080p',
    String format = 'PNG',
    bool directShare = false,
    String? platform,
  }) async {
    if (controller.photos.isEmpty) {
      showErrorMessage('Add photos first!');
      return;
    }

    controller.isSaving.value = true;

    try {
      await _hideAllUIElementsForExport();

      double pixelRatio;
      switch (resolution) {
        case '720p':
          pixelRatio = 1.5;
          break;
        case '1080p':
          pixelRatio = 2.5;
          break;
        case '4K':
          pixelRatio = 4.0;
          break;
        default:
          pixelRatio = 2.5;
      }

      final imageBytes = await captureCanvas(pixelRatio);

      await _restoreUIElementsAfterExport();

      if (imageBytes != null) {
        if (directShare && platform != null) {
          await shareToPlateform(imageBytes, platform, format);
        } else {
          await downloadImage(imageBytes, resolution, format);
        }

        showSuccessMessage('Clean collage exported successfully! 🎉');
      } else {
        showErrorMessage('Failed to capture canvas');
      }
    } catch (e) {
      showErrorMessage('Export failed: $e');
      await _restoreUIElementsAfterExport();
    } finally {
      controller.isSaving.value = false;
    }
  }

  Widget buildEnhancedPhotoNumberIndicator(int index, bool isExporting) {
    if (isExporting ||
        !controller.showPhotoNumbers.value ||
        controller.isExporting.value) {
      return const SizedBox.shrink();
    }

    final isMobile = Get.width < 768;
    final size = isMobile ? 16.0 : 18.0; // Smaller size

    return Positioned(
      top: 3,
      left: 3,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6B35), Color(0xFFFF8A50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(size / 2),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '${index + 1}',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 8 : 9, // Smaller font
              fontWeight: FontWeight.bold,
              shadows: const [
                Shadow(
                  offset: Offset(0.5, 0.5),
                  blurRadius: 1,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<Uint8List?> captureCanvas(double pixelRatio) async {
    try {
      final boundary =
          controller.canvasKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        showErrorMessage('Canvas not found for export');
        return null;
      }

      if (!boundary.attached) {
        showErrorMessage('Canvas not ready for export');
        return null;
      }

      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      showErrorMessage('Error capturing canvas: $e');
      return null;
    }
  }

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true; // iOS doesn't need explicit permission for app documents
  }

  Future<void> downloadImage(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        showErrorMessage('Storage permission required');
        return;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'collage_${resolution}_${timestamp}.$extension';

      final directory = await getExternalStorageDirectory();
      if (directory != null) {
        final filePath = '${directory.path}/$filename';
        final file = File(filePath);
        await file.writeAsBytes(imageBytes);

        showSuccessMessage('Saved: $filename');
      } else {
        showErrorMessage('Could not access storage');
      }
    } catch (e) {
      showErrorMessage('Download failed: $e');
    }
  }

  Future<void> shareToPlateform(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'collage_${resolution}_${timestamp}.$extension';

      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/$filename';
      final file = File(filePath);
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Check out my collage!');

      showSuccessMessage('Sharing collage...');
    } catch (e) {
      showErrorMessage('Share failed: $e');
    }
  }
}

class ExportOptionsDialog extends StatelessWidget {
  final NyotaGridController controller;

  const ExportOptionsDialog({Key? key, required this.controller})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1a1a1a),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.download, color: Color(0xFFFF6B35)),
          const SizedBox(width: 8),
          const Text(
            'Export Clean Collage',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
      content: SizedBox(
        width: controller.isMobile.value ? 300 : 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2a2a2a),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFF6B35), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_fix_high,
                    color: Color(0xFFFF6B35),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Export will automatically remove all numbers, borders, and controls for a clean, beautiful collage.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: controller.isMobile.value ? 11 : 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildExportSection('Quality', [
              _buildExportOption(
                '720p • JPG',
                'Good quality, smaller file',
                () => _exportWithOptions('720p', 'JPG'),
              ),
              _buildExportOption(
                '1080p • PNG',
                'High quality, recommended',
                () => _exportWithOptions('1080p', 'PNG'),
              ),
              _buildExportOption(
                '4K • PNG',
                'Ultra quality, large file',
                () => _exportWithOptions('4K', 'PNG'),
              ),
            ]),
            const SizedBox(height: 16),
            _buildExportSection('Quick Share', [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareButton(
                    'Instagram',
                    Icons.camera_alt,
                    () => _shareToPlateform('instagram'),
                  ),
                  _buildShareButton(
                    'WhatsApp',
                    Icons.chat,
                    () => _shareToPlateform('whatsapp'),
                  ),
                  _buildShareButton(
                    'Twitter',
                    Icons.alt_route,
                    () => _shareToPlateform('twitter'),
                  ),
                ],
              ),
            ]),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }

  Widget _buildExportSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildExportOption(
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () {
            Get.back();
            onTap();
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShareButton(String platform, IconData icon, VoidCallback onTap) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Get.back();
            onTap();
          },
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF2a2a2a),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.grey[700]!, width: 1),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          platform,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    );
  }

  void _exportWithOptions(String resolution, String format) {
    controller.exportCollageClean(resolution: resolution, format: format);
  }

  void _shareToPlateform(String platform) {
    controller.exportCollageClean(
      resolution: '1080p',
      format: 'PNG',
      directShare: true,
      platform: platform,
    );
  }
}
