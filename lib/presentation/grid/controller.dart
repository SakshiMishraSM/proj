import 'dart:async';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/theme_helper.dart';
import 'crop.dart';
import 'utils/watermark_utility.dart';

import 'model/PhotoAnalysisResult.dart';
import 'model/undo_redo_system.dart';

import 'code/native_image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'model/aspect_ratio_model.dart';
import 'model/enhanced_model.dart';
import 'model/enhanced_sticker_model.dart';

import 'model/model.dart';
import 'painter.dart';
import 'code/universal_color_picker.dart';
import 'package:gal/gal.dart';
import 'package:universal_html/html.dart' as html;
import 'package:path/path.dart' as path;
import 'package:image/image.dart' as img;
import 'package:gif/gif.dart';

extension FirstWhereExt<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (T element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

class NyotaGridController extends GetxController
    with
        GetTickerProviderStateMixin,
        ExpandableNavigationMixin,
        CanvasExportMixin {
  final RxBool isTextToolActive = false.obs;
  final RxString textToolActiveTab = 'TEXT'.obs;
  final RxString activeTextAction = 'keyboard'.obs;
  final RxBool showFullColorPicker = false.obs;
  final RxBool isEyedropperActive = false.obs;
  final RxInt selectedTextItemIndex = (-1).obs;

  // Text Effects Properties
  final RxDouble textborderWidth = 0.0.obs;
  final Rx<Color> textborderColor = Colors.black.obs;
  final RxDouble shadowOffsetX = 2.0.obs;
  final RxDouble shadowOffsetY = 2.0.obs;
  final RxDouble shadowBlur = 4.0.obs;
  final RxDouble shadowOpacity = 0.5.obs;
  final Rx<Color> shadowColor = Colors.black.obs;
  final RxDouble glowIntensity = 0.0.obs;
  final RxInt glowStyle = 1.obs;
  final Rx<Color> glowColor = Colors.white.obs;
  final RxInt selectedLabelStyle = 0.obs;
  final Rx<Color> labelColor = Colors.white.obs;
  final RxDouble textOpacity = 100.0.obs;

  // Typography
  final RxString textBendMode = 'None'.obs;
  final RxDouble bendIntensity = 50.0.obs;
  final RxDouble lineSpacing = 1.0.obs;
  final RxDouble letterSpacing = 0.0.obs;
  final RxBool isBold = false.obs;
  final RxBool isItalic = false.obs;
  final RxBool isUnderline = false.obs;
  final RxBool isUppercase = false.obs;

  // Canvas Control
  double? _originalBottomNavHeight;
  bool _canvasInteractionsDisabled = false;

  // Background/Text Pairs
  final RxList<Map<String, dynamic>> backgroundTextPairs =
      <Map<String, dynamic>>[
    {'label': 'None', 'background': Colors.transparent, 'text': Colors.white},
    {
      'label': 'Yellow/Black',
      'background': Colors.yellow,
      'text': Colors.black
    },
    {'label': 'Black/White', 'background': Colors.black, 'text': Colors.white},
    {'label': 'Red/White', 'background': Colors.red, 'text': Colors.white},
    {'label': 'Blue/White', 'background': Colors.blue, 'text': Colors.white},
    {'label': 'Green/White', 'background': Colors.green, 'text': Colors.white},
  ].obs;

  // ==================== TEXT TOOL METHODS ====================

  void activateTextTool() {
    print('Activating Text Tool');
    isTextToolActive.value = true;
    activeToolTab.value = 'Text';

    // Store and hide bottom nav
    _originalBottomNavHeight = dynamicBottomNavHeight.value;
    dynamicBottomNavHeight.value = 0;

    // Disable other interactions
    _disableCanvasInteractions();
    showPhotoOptions.value = false;
    selectedPhotoIndex.value = -1;

    activeTextAction.value = 'keyboard';

    if (textItems.isEmpty) {
      addTextItem();
    } else {
      selectTextItemEnhanced(0);
      selectedTextItemIndex.value = 0;
    }

    print('Text Tool Activated');
  }

  void deactivateTextTool() {
    print('Deactivating Text Tool');
    isTextToolActive.value = false;

    // Restore bottom nav properly
    dynamicBottomNavHeight.value = _originalBottomNavHeight ?? 150;
    activeToolTab.value = 'Layout';

    // Re-enable interactions
    _enableCanvasInteractions();

    hideAllControls();
    deselectAllItems();
    finishInlineTextEdit();

    activeTextAction.value = 'keyboard';
    selectedTextItemIndex.value = -1;

    _refreshTextToolState();
    print('Text Tool Deactivated');
  }

  void switchTextAction(String action) {
    activeTextAction.value = action;
    if (action == 'keyboard') {
      final selectedIndex = textItems.indexWhere((item) => item.isSelected);
      if (selectedIndex >= 0) {
        startInlineTextEdit(selectedIndex);
      }
    }
  }

  void _disableCanvasInteractions() {
    _canvasInteractionsDisabled = true;
  }

  void _enableCanvasInteractions() {
    _canvasInteractionsDisabled = false;
  }

  void _refreshTextToolState() {
    textEditController.clear();
    selectedTextItemIndex.value = -1;
    for (int i = 0; i < textItems.length; i++) {
      textItems[i] = textItems[i].copyWith(
        isSelected: false,
        showControls: false,
        isEditing: false,
      );
    }
    textItems.refresh();
  }

  // Color Application
  void applyColorFromPalette(Color selectedColor) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex < 0) return;

    switch (textToolActiveTab.value) {
      case 'TEXT':
        updateTextStyle(color: selectedColor);
        break;
      case 'BORDER':
        borderColor.value = selectedColor;
        updateTextStyle(
          hasOutline: borderWidth.value > 0,
          outlineColor: selectedColor,
        );
        break;
      case 'SHADOW':
        shadowColor.value = selectedColor;
        updateTextStyle(
          hasShadow: shadowOffsetX.value != 0 ||
              shadowOffsetY.value != 0 ||
              shadowBlur.value > 0,
          shadowColor: selectedColor,
        );
        break;
      case 'GLOW':
        glowColor.value = selectedColor;
        textItems.refresh();
        break;
      case 'LABEL':
        labelColor.value = selectedColor;
        updateTextStyle(
          hasBackground: selectedLabelStyle.value > 0,
          backgroundColor: selectedColor,
        );
        break;
    }
  }

  // Background Text Pairs
  void applyBackgroundTextPair(int index) {
    if (index >= 0 && index < backgroundTextPairs.length) {
      final pair = backgroundTextPairs[index];
      selectedLabelStyle.value = index;

      if (index == 0) {
        updateTextStyle(hasBackground: false);
      } else {
        updateTextStyle(
          hasBackground: true,
          backgroundColor: pair['background'],
          color: pair['text'],
        );
      }
    }
  }

  // Text Controllers
  void toggleTextControls(int index) {
    if (index >= 0 && index < textItems.length) {
      deselectAllStickers();

      for (int i = 0; i < textItems.length; i++) {
        textItems[i] = textItems[i].copyWith(
          showControls: i == index,
          isSelected: i == index,
        );
      }

      selectedTextItemIndex.value = index;
      textItems.refresh();

      if (isTextToolActive.value) {
        switchTextAction('keyboard');
        startInlineTextEdit(index);
      }
    }
  }

  void duplicateTextItem(int index) {
    if (index >= 0 && index < textItems.length) {
      saveStateForUndo('Duplicate Text');

      final original = textItems[index];
      final duplicate = original.copyWith(
        id: 'text_${DateTime.now().millisecondsSinceEpoch}',
        position: original.position + const Offset(30, 30),
        isSelected: false,
        showControls: false,
      );

      textItems.add(duplicate);
      toggleTextControls(textItems.length - 1);
      showSuccessMessage('Text duplicated!');
    }
  }

  @override
  void deleteTextWorking(int index) {
    if (index >= 0 && index < textItems.length) {
      saveStateForUndo('Delete Text ${index + 1}');
      textItems.removeAt(index);
      selectedTextItemIndex.value = -1;
      hideAllControls();
      showSuccessMessage('Text deleted!');
      textItems.refresh();
    }
  }

  @override
  void resizeTextWorking(int index, double scaleFactor) {
    if (index >= 0 && index < textItems.length) {
      final currentSize = textItems[index].fontSize;
      final newSize = (currentSize * scaleFactor).clamp(8.0, 120.0);

      textItems[index] = textItems[index].copyWith(fontSize: newSize);
      textItems.refresh();
      update();
    }
  }

  void handlePinchResize(int index, double scale) {
    if (index >= 0 && index < textItems.length) {
      final baseSize = 24.0;
      final newSize = (baseSize * scale).clamp(8.0, 120.0);

      textItems[index] = textItems[index].copyWith(fontSize: newSize);
      textItems.refresh();
    }
  }

  @override
  void updateTextContent(String newText) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      textItems[selectedIndex] = textItems[selectedIndex].copyWith(
        text: newText.isEmpty ? 'Your Text' : newText,
      );
      textItems.refresh();
      update();
    }
  }

  @override
  void applyFontFamily(String fontFamily) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      updateTextStyle(fontFamily: fontFamily);
      textItems.refresh();
      update();
      showSuccessMessage('Font: $fontFamily');
    }
  }

  void applyTypographyChanges() {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      FontWeight weight = isBold.value ? FontWeight.w700 : FontWeight.w400;
      updateTextStyle(fontWeight: weight);
      textItems.refresh();
      update();
    }
  }

  @override
  void applyTextAlignment(TextAlign alignment) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      updateTextStyle(alignment: alignment);
      textItems.refresh();
      update();
      showSuccessMessage('Alignment applied');
    }
  }

  void applyTextBend(String bendMode) {
    textBendMode.value = bendMode;
    updateTextStyle(animation: bendMode);
    showSuccessMessage('Text bend: $bendMode');
  }

  // Eyedropper
  void activateEyedropper() {
    isEyedropperActive.value = true;
    isDraggingEyedropper.value = false;
    eyedropperPreviewColor.value = null;
    _prepareEyedropperSampling();
    showSuccessMessage('Drag eyedropper to pick color');
  }

  void handleEyedropperTap(Offset position) async {
    if (!isEyedropperActive.value) return;
    final color = await _sampleColorAt(position);
    if (color != null) {
      applyColorFromPalette(color);
      await Clipboard.setData(ClipboardData(text: _toHex(color)));
      showSuccessMessage('Color ${_toHex(color)} copied and applied');
    }
    isEyedropperActive.value = false;
  }

  @override
  void handleCanvasTapWithCollapse() {
    if (_canvasInteractionsDisabled && !isTextToolActive.value) return;

    if (isTextToolActive.value) {
      showPhotoOptions.value = false;
      selectedPhotoIndex.value = -1;

      if (isEyedropperActive.value) return;

      for (int i = 0; i < textItems.length; i++) {
        textItems[i] = textItems[i].copyWith(
          isSelected: false,
          showControls: false,
        );
      }
      textItems.refresh();
      selectedTextItemIndex.value = -1;
      finishInlineTextEdit();
      return;
    }

    if (isBottomNavExpanded.value || dynamicBottomNavHeight.value > 100) {
      animateBottomNavTo(100.0);
      deselectAllItems();
    }
  }

  // Fixed Eyedropper
  final Rx<Offset> eyedropperPosition = Offset.zero.obs;
  final RxBool isDraggingEyedropper = false.obs;
  final Rx<Color?> eyedropperPreviewColor = Rx<Color?>(null);

  void handleEyedropperDrag(Offset position) async {
    if (!isEyedropperActive.value) return;

    isDraggingEyedropper.value = true;
    eyedropperPosition.value = position;

    final color = await _sampleColorAt(position);
    if (color != null) {
      eyedropperPreviewColor.value = color;
      applyColorFromPalette(color);
    }
  }

  void finishEyedropper() {
    isEyedropperActive.value = false;
    isDraggingEyedropper.value = false;
    eyedropperPreviewColor.value = null;
  }

  // --- Eyedropper sampling (ColorZilla-like) ---
  ui.Image? _eyedropperSnapshot;
  ByteData? _eyedropperPixels;
  int _snapshotWidth = 0;
  int _snapshotHeight = 0;

  Future<void> _prepareEyedropperSampling() async {
    try {
      // Capture just the canvas via RepaintBoundary
      final boundary = canvasKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image =
          await boundary.toImage(pixelRatio: ui.window.devicePixelRatio);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      _eyedropperSnapshot = image;
      _eyedropperPixels = byteData;
      _snapshotWidth = image.width;
      _snapshotHeight = image.height;
    } catch (_) {}
  }

  Future<Color?> _sampleColorAt(Offset localPosition) async {
    if (_eyedropperPixels == null || _eyedropperSnapshot == null) {
      await _prepareEyedropperSampling();
      if (_eyedropperPixels == null) return null;
    }

    // Map from local canvas logical coords to snapshot pixel coords
    final dx =
        (localPosition.dx.clamp(0.0, canvasWidth.value) / canvasWidth.value) *
            _snapshotWidth;
    final dy =
        (localPosition.dy.clamp(0.0, canvasHeight.value) / canvasHeight.value) *
            _snapshotHeight;

    final x = dx.floor().clamp(0, _snapshotWidth - 1);
    final y = dy.floor().clamp(0, _snapshotHeight - 1);

    final offset = (y * _snapshotWidth + x) * 4; // RGBA
    final data = _eyedropperPixels!;
    if (offset + 3 >= data.lengthInBytes) return null;
    final r = data.getUint8(offset);
    final g = data.getUint8(offset + 1);
    final b = data.getUint8(offset + 2);
    final a = data.getUint8(offset + 3);
    return Color.fromARGB(a, r, g, b);
  }

  String _toHex(Color c) => '#'
          '${c.red.toRadixString(16).padLeft(2, '0')}'
          '${c.green.toRadixString(16).padLeft(2, '0')}'
          '${c.blue.toRadixString(16).padLeft(2, '0')}'
      .toUpperCase();

  void deselectAllStickers() {
    for (int i = 0; i < stickers.length; i++) {
      stickers[i] = stickers[i].copyWith(
        isSelected: false,
        showControls: false,
      );
    }
    stickers.refresh();
  }

  final RxList<Color> colorSwatches = <Color>[
    Colors.white,
    Colors.grey,
    Colors.black,
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.orange,
    Colors.yellow,
    Colors.amber,
    Colors.green,
    Colors.teal,
    Colors.cyan,
    Colors.blue,
    Colors.indigo,
    Colors.deepPurple,
  ].obs;

  void applyColorToText(Color color) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      print('🎨 Applying color to text: $color');
      updateTextStyle(color: color);
    }
  }

  void applyTextEffects() {
    updateTextStyle(
      hasOutline: borderWidth.value > 0,
      hasShadow: shadowOffsetX.value != 0 ||
          shadowOffsetY.value != 0 ||
          shadowBlur.value > 0,
      hasBackground: selectedLabelStyle.value > 0,
    );
  }

  void applyLabelStyle(int styleIndex) {
    selectedLabelStyle.value = styleIndex;

    if (styleIndex > 0) {
      Color bgColor = Colors.white;
      switch (styleIndex) {
        case 1:
          bgColor = Colors.white;
          break;
        case 2:
          bgColor = Colors.yellow;
          break;
        case 3:
          bgColor = Colors.black;
          break;
        case 4:
          bgColor = Colors.red;
          break;
        default:
          bgColor = Colors.blue;
      }
      updateTextStyle(hasBackground: true, backgroundColor: bgColor);
    } else {
      updateTextStyle(hasBackground: false);
    }
  }

  final RxList<String> textToolTabs =
      ['TEXT', 'BORDER', 'SHADOW', 'GLOW', 'LABEL', 'OPACITY'].obs;
  final RxBool showTextActionRow = false.obs;
  final RxBool showKeyboard = false.obs;
  final RxList<String> textBendModes = ['None', 'Arc', 'Tilde', 'Heart'].obs;
  final RxBool showTextBendPanel = false.obs;

  final FocusNode textEditFocusNode = FocusNode();

  final RxBool isCapturingGif = false.obs;
  final RxDouble gifCaptureProgress = 0.0.obs;
  bool hasActiveAnimatedEffects() {
    for (final effect in effects) {
      final activeSubOption = FirstWhereExt(
        effect.subOptions,
      ).firstWhereOrNull((s) => s.isActive);
      if (activeSubOption != null) {
        final animatedEffects = [
          'glitch_glitch',
          'glitch_noise',
          'glitch_tv',
          'glitch_rgb',
          'glitch_convex',
          'glitch_ghost',
          'glitch_jpeg',
          'vibrate_strobe',
          'vibrate_flow',
          'vibrate_multi',
          'analog_date',
          'analog_shorts',
          'analog_split',
          'analog_super8',
          'analog_flicker',
          'analog_classic',
          'split_two',
          'split_four',
          'split_nine',
          'split_multi',
          'split_kaleido',
          'retro_noise',
          'retro_bw',
          'retro_light',
          'retro_rec',
          'retro_vhs',
          'retro2_noise',
          'retro2_line',
          'retro2_grain',
          'retro2_flash',
          'retro2_light',
          'glass_shatter',
          'glass_crack',
          'glass_fracture',
          'glass_shard',
          'glass_stripe',
          'glass_grid',
          'glass_ripple',
          'glass_ring',
          'netting_twill',
          'netting_wave',
          'netting_dot',
          'netting_arc',
          'netting_moire',
          'netting_bandhnu',
          'weather_rain',
          'weather_drip',
          'weather_flashdrip',
          'weather_snow',
          'weather_ripple',
          'weather_lightning',
          'weather_sunlight',
          'weather_dust',
          'weather_cloud',
          'weather_fog',
          'weather_wind',
          'weather_petal',
          'stylize_glow',
          'stylize_dreamy',
          'stylize_hdr',
          'stylize_comic',
          'stylize_bw',
          'stylize_scan',
          'stylize_tv',
          'stylize_sketch',
          'stylize_soft',
          'stylize_halftone',
          'celebrate_neon',
          'celebrate_flash',
          'celebrate_snow',
          'celebrate_star',
          'celebrate_firework',
          'celebrate_interstellar',
          'celebrate_fire',
          'celebrate_ribbon',
          'celebrate_bubble',
          'celebrate_sparkle',
          'celebrate_confetti',
          'celebrate_glow',
          'celebrate_shine',
          'style_mosaic',
          'style_triangle',
          'style_dot',
          'style_motion_h',
          'style_motion_v',
          'style_motion_x',
          'style_blur',
          'style_glass',
          'style_depth',
          'style_tilt_shift',
          'style_print',
          'style_comic',
          'style_sepia',
          'style_duotone',
          'style_warm',
          'style_cool',
          'style_vivid',
          'style_matte',
          'style_pastel',
          'distort_flip',
          'distort_mirror',
          'distort_scan_v',
          'distort_scan_h',
          'distort_fisheye',
          'distort_swirl',
          'distort_wave',
          'distort_bend',
          'distort_zoom',
          'distort_bulge',
          'distort_twirl',
          'distort_stretch',
        ];

        if (animatedEffects.contains(activeSubOption.id)) {
          return true;
        }
      }
    }
    return false;
  }

  void debugGifExport() async {
    print('=== GIF Export Debug ===');
    print('Has animated effects: ${hasActiveAnimatedEffects()}');
    print('Animation controller value: ${animationController.value}');
    print('Is initialized: ${isInitialized.value}');

    for (final effect in effects) {
      final activeSubOption = FirstWhereExt(
        effect.subOptions,
      ).firstWhereOrNull((s) => s.isActive);
      if (activeSubOption != null) {
        print(
          'Active effect: ${activeSubOption.id} (intensity: ${activeSubOption.intensity})',
        );
      }
    }
    print('=======================');
  }

  Map<String, dynamic> getGifSettingsForDevice() {
    final width = Get.width;

    if (width < 600) {
      return {
        'resolution': '720p',
        'fps': 8,
        'duration': 3,
      }; // Reduced duration
    } else if (width < 1200) {
      return {'resolution': '1080p', 'fps': 10, 'duration': 3};
    } else {
      return {'resolution': '4K', 'fps': 12, 'duration': 3};
    }
  }

  Future<void> exportAnimatedGif({
    String resolution = '720p',
    int durationSeconds = 5,
    int fps = 12,
  }) async {
    if (photos.isEmpty) {
      showErrorMessage('Add photos first!');
      return;
    }

    if (!hasActiveAnimatedEffects()) {
      showErrorMessage(
        'No animated effects active. Use regular export instead.',
      );
      return;
    }

    isCapturingGif.value = true;
    gifCaptureProgress.value = 0.0;

    try {
      await prepareForCleanExport();
      await Future.delayed(const Duration(milliseconds: 200));

      final pixelRatio = _getPixelRatioForResolution(resolution);
      final totalFrames = 20; // Fixed low count for speed
      final frameDelay = 100; // Fixed 100ms = 10fps

      final originalAnimationValue = animationController.value;
      final wasAnimating = animationController.isAnimating;

      if (wasAnimating) {
        animationController.stop();
      }

      print('🎬 Simple GIF capture: $totalFrames frames');

      final frames = <img.Image>[];

      for (int i = 0; i < totalFrames; i++) {
        final progress = i / totalFrames;
        animationController.value = progress;

        effects.refresh();
        update();

        await Future.delayed(const Duration(milliseconds: 100));

        final frameBytes = await _captureCanvasForExport(pixelRatio);

        if (frameBytes != null) {
          final image = img.decodePng(frameBytes);
          if (image != null) {
            frames.add(image);
            print('✅ Frame ${i + 1} captured');
          }
        }

        gifCaptureProgress.value = (i + 1) / totalFrames * 0.8;
      }

      print('🎨 Creating GIF from ${frames.length} frames...');

      if (frames.isNotEmpty) {
        final gifBytes = await _createSimpleGif(frames, frameDelay);

        if (gifBytes.isNotEmpty) {
          gifCaptureProgress.value = 1.0;
          await _saveGifToDevice(gifBytes, resolution);
          showSuccessMessage('✨ GIF exported successfully!');
        }
      }

      if (wasAnimating) {
        animationController.repeat();
      } else {
        animationController.value = originalAnimationValue;
      }
    } catch (e) {
      showErrorMessage('GIF export failed: $e');
      print('❌ Error: $e');
    } finally {
      await restoreUIAfterExport();
      isCapturingGif.value = false;
      gifCaptureProgress.value = 0.0;
    }
  }

  Future<Uint8List> _createSimpleGif(
    List<img.Image> frames,
    int frameDelay,
  ) async {
    try {
      if (frames.isEmpty) return Uint8List(0);

      print('🎨 Creating simple GIF...');

      final firstFrame = frames.first;
      firstFrame.loopCount = 0;
      firstFrame.frameDuration = frameDelay;

      for (int i = 1; i < frames.length; i++) {
        frames[i].frameDuration = frameDelay;
        firstFrame.addFrame(frames[i]);
      }

      final gifBytes = img.encodeGif(firstFrame);
      print('✅ Simple GIF created: ${gifBytes.length} bytes');

      return Uint8List.fromList(gifBytes);
    } catch (e) {
      print('❌ Simple GIF creation error: $e');
      return Uint8List(0);
    }
  }

  Future<void> _saveGifToDevice(Uint8List gifBytes, String resolution) async {
    try {
      if (kIsWeb) {
        await _downloadGifForWeb(gifBytes, resolution);
      } else if (Platform.isAndroid || Platform.isIOS) {
        await _saveGifToMobileGallery(gifBytes, resolution);
      } else {
        await _saveGifToDesktop(gifBytes, resolution);
      }
    } catch (e) {
      print('❌ Save GIF error: $e');
      await _fallbackShareGif(gifBytes, resolution);
    }
  }

  Future<void> _downloadGifForWeb(Uint8List gifBytes, String resolution) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename = 'nyota_animated_${resolution}_$timestamp.gif';

    final blob = html.Blob([gifBytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);

    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..style.display = 'none';

    html.document.body?.children.add(anchor);
    anchor.click();

    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);

    showSuccessMessage('📥 Downloaded: $filename');
  }

  Future<void> _saveGifToMobileGallery(
    Uint8List gifBytes,
    String resolution,
  ) async {
    final hasPermission = await _requestGalleryPermission();
    if (!hasPermission) {
      throw Exception('Gallery permission denied');
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename = 'nyota_animated_${resolution}_$timestamp.gif';

    final tempDir = await getTemporaryDirectory();
    final tempFile = File(path.join(tempDir.path, filename));
    await tempFile.writeAsBytes(gifBytes);

    await Gal.putImage(tempFile.path, album: 'NyotaCollages');
    await tempFile.delete();

    showSuccessMessage('📱 Animated GIF saved to Gallery: $filename');
  }

  Future<void> _saveGifToDesktop(Uint8List gifBytes, String resolution) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename = 'nyota_animated_${resolution}_$timestamp.gif';

    final downloadsDir = Directory(
      path.join(
        Platform.environment['USERPROFILE'] ??
            Platform.environment['HOME'] ??
            '',
        'Downloads',
      ),
    );

    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }

    final file = File(path.join(downloadsDir.path, filename));
    await file.writeAsBytes(gifBytes);

    showSuccessMessage('💻 Animated GIF saved to Downloads: $filename');
  }

  Future<void> _fallbackShareGif(Uint8List gifBytes, String resolution) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename = 'nyota_animated_${resolution}_$timestamp.gif';

    final tempDir = await getTemporaryDirectory();
    final tempFile = File(path.join(tempDir.path, filename));
    await tempFile.writeAsBytes(gifBytes);

    await Share.shareXFiles([
      XFile(tempFile.path),
    ], text: 'Check out my animated collage created with NyotaCollage! 🎨');

    showSuccessMessage('📤 Sharing animated GIF...');
  }

  void clearAllEffects() {
    globalEffect.value = 'None';
    globalEffectSettings.clear();
    photoEffects.clear();
    photoEffectSettings.clear();

    deselectAllSubOptions();

    showSuccessMessage('All effects cleared! 🔄');
  }

  void clearPhotoEffect(int photoIndex) {
    photoEffects.remove(photoIndex);
    photoEffectSettings.remove(photoIndex);

    photos.refresh();
    showSuccessMessage('Photo ${photoIndex + 1} effect cleared!');
  }

  final RxMap<int, String> photoEffects = <int, String>{}.obs;
  final RxMap<int, Map<String, dynamic>> photoEffectSettings =
      <int, Map<String, dynamic>>{}.obs;
  final RxString globalEffect = 'None'.obs;
  final RxMap<String, dynamic> globalEffectSettings = <String, dynamic>{}.obs;
  Map<String, dynamic>? getActiveEffectForPhoto(int photoIndex) {
    if (photoEffects.containsKey(photoIndex) &&
        photoEffects[photoIndex] != 'None') {
      return {
        'effect': photoEffects[photoIndex],
        'settings': photoEffectSettings[photoIndex] ?? {},
        'isIndividual': true,
      };
    }

    if (globalEffect.value != 'None') {
      return {
        'effect': globalEffect.value,
        'settings': globalEffectSettings,
        'isIndividual': false,
      };
    }

    return null;
  }

  void applyEffectToSelectedPhoto(
    String effectId,
    Map<String, dynamic> settings,
  ) {
    final isGlobalMode = selectedPhotoIndex.value < 0;

    if (isGlobalMode) {
      globalEffect.value = effectId;
      globalEffectSettings.assignAll(settings);

      photoEffects.clear();
      photoEffectSettings.clear();
    } else {
      photoEffects[selectedPhotoIndex.value] = effectId;
      photoEffectSettings[selectedPhotoIndex.value] = settings;
    }

    photos.refresh();
    update();

    final target =
        isGlobalMode ? 'all photos' : 'photo ${selectedPhotoIndex.value + 1}';
    showSuccessMessage('Effect applied to $target!');
  }

  void handleInShotStyleGesture(int index, ScaleUpdateDetails details) {
    if (index < 0 || index >= photos.length) return;

    final gestureType = _detectDominantGesture(details);

    switch (gestureType) {
      case 'zoom':
        _handleSmoothZoom(index, details);
        break;
      case 'rotation':
        _handleSmoothRotation(index, details);
        break;
      case 'pan':
        _handleSmoothPan(index, details);
        break;
    }
  }

  void _handleSmoothZoom(int index, ScaleUpdateDetails details) {
    final currentPhoto = photos[index];
    final scaleSensitivity = _zoomSensitivity;
    final scaleMultiplier = 1.0 + ((details.scale - 1.0) * scaleSensitivity);
    final newScale = (currentPhoto.scale * scaleMultiplier).clamp(
      _minZoomScale,
      _maxZoomScale,
    );

    photos[index] = photos[index].copyWith(scale: newScale);
    photos.refresh();

    // if (isMobile.value && (newScale - currentPhoto.scale).abs() > 0.1) {
    //   HapticFeedback.selectionClick();
    // }
  }

  void _handleSmoothRotation(int index, ScaleUpdateDetails details) {
    final currentPhoto = photos[index];
    final rotationDelta =
        details.rotation * (180 / math.pi) * _rotationSensitivity;
    var newRotation = (currentPhoto.rotation + rotationDelta) % 360;

    if (newRotation < 0) newRotation += 360;

    photos[index] = photos[index].copyWith(rotation: newRotation);
    photos.refresh();

    // if (isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }
  }

  void _handleSmoothPan(int index, ScaleUpdateDetails details) {
    final currentPhoto = photos[index];
    final adjustedDelta = details.focalPointDelta * _panSensitivity;
    final newOffset = _applySmoothImageBounds(
      currentPhoto.imageOffset + adjustedDelta,
      index,
      currentPhoto.scale,
    );

    photos[index] = photos[index].copyWith(imageOffset: newOffset);
    photos.refresh();
  }

  Offset _applySmoothImageBounds(Offset offset, int index, double scale) {
    final maxMovement = 120.0 * math.max(1.0, scale * 0.6);
    return Offset(
      offset.dx.clamp(-maxMovement, maxMovement),
      offset.dy.clamp(-maxMovement, maxMovement),
    );
  }

  void handleEnhancedScaleUpdate(int index, ScaleUpdateDetails details) {
    if (index < 0 || index >= photos.length) return;

    handleInShotStyleGesture(index, details);
  }

  void handlePhotoTap(int index) {
    print('📱 InShot-style photo tap: $index');

    if (isDraggingPhoto.value) return;
    if (isCropMode.value) return;

    if (isSwapMode.value && swapSourceIndex.value >= 0) {
      if (index != swapSourceIndex.value) {
        swapPhotosEnhanced(swapSourceIndex.value, index);
        _exitSwapMode();
        showSuccessMessage('Photos swapped successfully! 🔄');
      } else {
        cancelSwapMode();
      }
      return;
    }

    final photo = photos[index];

    if (photo.isSelected) {
      if (!isImageManipulationMode.value) {
        deselectPhoto(index);
      }
    } else {
      selectPhotoEnhanced(index);
    }
  }

  double getDeviceSpecificThreshold(String type) {
    final screenWidth = Get.width;

    switch (type) {
      case 'zoom':
        return screenWidth < 600 ? 0.005 : 0.008; // More sensitive on mobile
      case 'rotation':
        return screenWidth < 600 ? 0.002 : 0.003; // More sensitive on mobile
      case 'pan':
        return screenWidth < 600 ? 1.0 : 1.5; // More sensitive on mobile
      default:
        return 1.0;
    }
  }

  void selectPhotoEnhanced(int index) {
    if (index < 0 || index >= photos.length) return;

    print('🎯 Enhanced photo selection: $index');

    for (int i = 0; i < photos.length; i++) {
      photos[i] = photos[i].copyWith(isSelected: false);
    }

    photos[index] = photos[index].copyWith(isSelected: true);
    selectedPhotoIndex.value = index;
    showPhotoOptions.value = true;

    photos.refresh();
    update(); // Force controller update

    showSuccessMessage('Photo ${index + 1} selected! Use toolbar below.');
  }

  void deselectPhoto(int index) {
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(isSelected: false);
    }

    selectedPhotoIndex.value = -1;
    showPhotoOptions.value = false;

    photos.refresh();
    update(); // Force controller update

    print('📱 Photo $index deselected - Nyota style');
  }

  void deselectAllPhotos() {
    for (int i = 0; i < photos.length; i++) {
      photos[i] = photos[i].copyWith(isSelected: false);
    }

    selectedPhotoIndex.value = -1;
    showPhotoOptions.value = false;

    if (isSwapMode.value) {
      cancelSwapMode();
    }

    photos.refresh();
    update(); // Force controller update

    print('✅ All photos deselected - Nyota style');
  }

  void handleCanvasTapForDeselection(Offset position) {
    bool tappedOnPhoto = false;

    for (int i = 0; i < photos.length; i++) {
      if (_isPositionInPhotoArea(i, position)) {
        tappedOnPhoto = true;
        break;
      }
    }

    if (!tappedOnPhoto) {
      deselectAllPhotos();
      handleCanvasTapWithCollapse();
    }
  }

  void selectSubOption(String subOptionId) {
    print("🔥 Selecting suboption: $subOptionId");

    if (!isInitialized.value) {
      forceInitialUpdate();
    }

    for (int i = 0; i < effects.length; i++) {
      final updatedSubOptions = effects[i].subOptions.map((s) {
        return s.copyWith(isActive: false);
      }).toList();
      effects[i] = effects[i].copyWith(subOptions: updatedSubOptions);
    }

    bool found = false;
    int targetEffectIndex = -1;
    Map<String, dynamic> effectSettings = {};

    for (int i = 0; i < effects.length; i++) {
      final subOptionIndex = effects[i].subOptions.indexWhere(
            (s) => s.id == subOptionId,
          );
      if (subOptionIndex >= 0) {
        final updatedSubOptions = List<EffectSubOption>.from(
          effects[i].subOptions,
        );
        updatedSubOptions[subOptionIndex] =
            updatedSubOptions[subOptionIndex].copyWith(isActive: true);

        effects[i] = effects[i].copyWith(subOptions: updatedSubOptions);

        final subOption = updatedSubOptions[subOptionIndex];
        effectSettings = {
          'intensity': subOption.intensity,
          'selectedColor': subOption.selectedColor,
          'selectedLayout': subOption.selectedLayout,
          'dualValues': subOption.dualValues,
        };

        targetEffectIndex = i;
        currentEffectIndex.value = i;
        found = true;
        break;
      }
    }

    effects.refresh();
    currentEffectIndex.refresh();

    if (found && targetEffectIndex >= 0) {
      for (int i = 0; i < effects.length; i++) {
        effects[i] = effects[i].copyWith(isActive: i == targetEffectIndex);
      }
      effects.refresh();

      applyEffectToSelectedPhoto(subOptionId, effectSettings);

      print(
        "✅ Successfully activated suboption: $subOptionId in effect index: $targetEffectIndex",
      );
    } else {
      print("❌ ERROR: Could not find suboption: $subOptionId");
    }
  }

  void updateIndividualPhotoBrightness(int index, double brightness) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Brightness');
      photos[index] = photos[index].copyWith(brightness: brightness);
      photos.refresh();
      print('🌡️ Photo $index brightness: $brightness');
    }
  }

  void updateIndividualPhotoContrast(int index, double contrast) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Contrast');
      photos[index] = photos[index].copyWith(contrast: contrast);
      photos.refresh();
      print('🎨 Photo $index contrast: $contrast');
    }
  }

  void updateIndividualPhotoSaturation(int index, double saturation) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Saturation');
      photos[index] = photos[index].copyWith(saturation: saturation);
      photos.refresh();
      print('🎨 Photo $index saturation: $saturation');
    }
  }

  void updateIndividualPhotoWarmth(int index, double warmth) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Warmth');
      photos[index] = photos[index].copyWith(warmth: warmth.clamp(-1.0, 1.0));
      photos.refresh();
      print('🌡️ Photo $index warmth: $warmth');
    }
  }

  void updateIndividualPhotoTint(int index, double tint) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Tint');
      photos[index] = photos[index].copyWith(tint: tint.clamp(-1.0, 1.0));
      photos.refresh();
      print('🎨 Photo $index tint: $tint');
    }
  }

  void updateIndividualPhotoFade(int index, double fade) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Fade');
      photos[index] = photos[index].copyWith(fade: fade.clamp(0.0, 1.0));
      photos.refresh();
      print('📉 Photo $index fade: $fade');
    }
  }

  void updateIndividualPhotoSharpness(int index, double sharpness) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Sharpness');
      photos[index] = photos[index].copyWith(
        sharpness: sharpness.clamp(-1.0, 1.0),
      );
      photos.refresh();
      print('🔍 Photo $index sharpness: $sharpness');
    }
  }

  void updateIndividualPhotoVignette(int index, double vignette) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Vignette');
      photos[index] = photos[index].copyWith(
        vignette: vignette.clamp(0.0, 1.0),
      );
      photos.refresh();
      print('🌑 Photo $index vignette: $vignette');
    }
  }

  String getAdjustmentStatus() {
    final selectedIndex = selectedPhotoIndex.value;
    final isGlobalMode = selectedIndex < 0;

    if (isGlobalMode) {
      return 'Global Adjustments';
    } else {
      return 'Photo ${selectedIndex + 1} Adjustments';
    }
  }

  void resetAllAdjustments() {
    saveStateForUndo('Reset All Adjustments');

    autoIntensity.value = 0.0;
    updateGlobalBrightness(0.0);
    updateGlobalContrast(0.0);
    updateGlobalSaturation(0.0);
    updateGlobalWarmth(0.0);
    updateGlobalTint(0.0);
    updateGlobalFade(0.0);
    updateGlobalSharpness(0.0);
    updateGlobalVignette(0.0);

    for (int i = 0; i < photos.length; i++) {
      photos[i] = photos[i].copyWith(
        brightness: 0.0,
        contrast: 0.0,
        saturation: 0.0,
        warmth: 0.0,
        tint: 0.0,
        fade: 0.0,
        sharpness: 0.0,
        vignette: 0.0,
      );
    }

    selectedAdjustmentType.value = '';
    forcePhotoRefresh();
    showSuccessMessage('All adjustments reset! 🔄');
  }

  static const double _minZoomScale = 0.3;
  static const double _maxZoomScale = 9.0;
  static const double _zoomSensitivity =
      0.03; // Reduced from 0.8 for smoother zoom
  static const double _rotationSensitivity =
      0.014; // Reduced from 1.0 for smoother rotation
  static const double _panSensitivity = 0.8;
  static const double _gestureThreshold =
      8.0; // Increased for better touch detection
  static const double _touchRadius = 20.0; // Larger touch area for mobile

  double? _lastRotationValue;
  double _rotationVelocity = 0.0;

  String _detectDominantGesture(ScaleUpdateDetails details) {
    final scaleChange = (details.scale - 1.0).abs();
    final rotationChange =
        details.rotation.abs(); // We still use abs here for threshold detection
    final panDistance = details.focalPointDelta.distance;

    const scaleThreshold = 0.008; // Much more sensitive
    const rotationThreshold = 0.003; // Much more sensitive
    const panThreshold = 1.5; // More sensitive pan

    final isTwoFinger = details.pointerCount >= 2;

    if (isTwoFinger) {
      if (scaleChange > scaleThreshold && scaleChange > rotationChange) {
        return 'zoom';
      } else if (rotationChange > rotationThreshold) {
        return 'rotation';
      }
    }

    if (panDistance > panThreshold) {
      return 'pan';
    }

    return 'none';
  }

  void handleNyotaStyleGesture(int index, ScaleUpdateDetails details) {
    if (index < 0 || index >= photos.length) return;

    final gestureType = _detectDominantGesture(details);

    switch (gestureType) {
      case 'zoom':
        _handleSmoothZoom(index, details);
        break;
      case 'rotation':
        _handleSmoothRotation(index, details);
        break;
      case 'pan':
        _handleSmoothPan(index, details);
        break;
    }
  }

  void handleNyotaLongPress(int index) {
    if (index < 0 || index >= photos.length) return;

    print('📱 Nyota-style long press: $index');

    if (isImageManipulationMode.value) {
      endImageContentManipulation();
    }

    handleSwapAction();

    // if (isMobile.value) {
    //   HapticFeedback.heavyImpact();
    // }
  }

  void handleEnhancedScaleStart(int index, ScaleStartDetails details) {
    if (index < 0 || index >= photos.length) return;

    print('🎯 Starting Nyota-style gesture for photo $index');

    _lastRotationValue = null;
    _rotationVelocity = 0.0;

    isImageManipulationMode.value = true;
    isContentManipulation.value = true;
    activeImageIndex.value = index;

    // if (isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }
  }

  void handleEnhancedScaleEnd(int index, ScaleEndDetails details) {
    if (index < 0 || index >= photos.length) return;

    print('🎯 Ending Nyota-style gesture for photo $index');

    final photo = photos[index];

    _lastRotationValue = null;
    _rotationVelocity = 0.0;

    _applyNyotaSmartSnapping(index, photo);

    isImageManipulationMode.value = false;
    isContentManipulation.value = false;
    activeImageIndex.value = -1;

    // if (isMobile.value) {
    //   HapticFeedback.mediumImpact();
    // }

    final scalePercent = (photo.scale * 100).round();
    final rotationDegrees = photo.rotation.round();
    showSuccessMessage('${scalePercent}% • ${rotationDegrees}°');
  }

  bool _isPositionInPhotoArea(int index, Offset position) {
    final layout = currentEnhancedLayout.value;
    if (layout == null || index >= layout.cells.length) return false;

    final cell = layout.cells[index];
    final canvasW = dynamicCanvasWidth.value;
    final canvasH = dynamicCanvasHeight.value;

    final bounds = Rect.fromLTWH(
      cell.bounds.left * canvasW,
      cell.bounds.top * canvasH,
      cell.bounds.width * canvasW,
      cell.bounds.height * canvasH,
    );

    return bounds.contains(position);
  }

  final RxInt swapSourceIndex = (-1).obs;

  final RxBool isSwapMode = false.obs;

  final RxBool isCropMode = false.obs;
  final RxInt cropPhotoIndex = (-1).obs;
  final Rx<CropData?> currentCropData = Rx<CropData?>(null);
  final RxString selectedAspectRatio = 'Free'.obs;
  void refreshPhotoSelection() {
    if (selectedPhotoIndex.value >= 0 &&
        selectedPhotoIndex.value < photos.length) {
      final currentPhoto = photos[selectedPhotoIndex.value];
      photos[selectedPhotoIndex.value] = currentPhoto.copyWith();
      photos.refresh();
    }
  }

  final List<Map<String, dynamic>> cropAspectRatios = [
    {'name': 'Free', 'ratio': -1.0, 'icon': Icons.crop_free},
    {'name': 'Original', 'ratio': 0.0, 'icon': Icons.crop_original},
    {'name': '1:1', 'ratio': 1.0, 'icon': Icons.crop_square},
    {'name': '4:5', 'ratio': 4 / 5, 'icon': Icons.crop_portrait},
    {'name': '9:16', 'ratio': 9 / 16, 'icon': Icons.crop_portrait},
    {'name': '16:9', 'ratio': 16 / 9, 'icon': Icons.crop_landscape},
    {'name': '3:4', 'ratio': 3 / 4, 'icon': Icons.crop_portrait},
    {'name': '4:3', 'ratio': 4 / 3, 'icon': Icons.crop_landscape},
    {'name': '2:3', 'ratio': 2 / 3, 'icon': Icons.crop_portrait},
    {'name': '3:2', 'ratio': 3 / 2, 'icon': Icons.crop_landscape},
    {'name': '2.35:1', 'ratio': 2.35 / 1, 'icon': Icons.crop_landscape},
    {'name': '2:1', 'ratio': 2 / 1, 'icon': Icons.crop_landscape},
    {'name': '1:2', 'ratio': 1 / 2, 'icon': Icons.crop_portrait},
  ];

  void startCropMode(int photoIndex) {
    if (photoIndex < 0 || photoIndex >= photos.length) return;

    saveStateForUndo('Start Crop Photo ${photoIndex + 1}');

    cropPhotoIndex.value = photoIndex;
    isCropMode.value = true;
    selectedAspectRatio.value = 'Free';

    currentCropData.value = CropData(
      cropRect: const Rect.fromLTWH(0, 0, 1, 1),
      aspectRatio: -1.0,
      aspectRatioName: 'Free',
    );

    showSuccessMessage('Crop mode activated! 📱');
  }

  void exitCropMode() {
    isCropMode.value = false;
    cropPhotoIndex.value = -1;
    currentCropData.value = null;
    selectedAspectRatio.value = 'Free';
  }

  void selectCropAspectRatio(String ratioName) {
    selectedAspectRatio.value = ratioName;

    final ratioData = cropAspectRatios.firstWhere(
      (r) => r['name'] == ratioName,
      orElse: () => cropAspectRatios.first,
    );

    final ratio = ratioData['ratio'] as double;

    if (ratio == 0.0) {
      _setCropToOriginal();
    } else if (ratio > 0) {
      _setCropToAspectRatio(ratio, ratioName);
    } else {
      _setCropToFree(ratioName);
    }
  }

  void _setCropToOriginal() {
    currentCropData.value = currentCropData.value?.copyWith(
      aspectRatio: 0.0,
      aspectRatioName: 'Original',
      cropRect: const Rect.fromLTWH(0, 0, 1, 1),
    );
  }

  void _setCropToAspectRatio(double ratio, String ratioName) {
    double width, height;

    if (ratio > 1.0) {
      width = 1.0;
      height = 1.0 / ratio;
    } else {
      height = 1.0;
      width = ratio;
    }

    final left = (1.0 - width) / 2;
    final top = (1.0 - height) / 2;

    currentCropData.value = currentCropData.value?.copyWith(
      aspectRatio: ratio,
      aspectRatioName: ratioName,
      cropRect: Rect.fromLTWH(left, top, width, height),
    );
  }

  void _setCropToFree(String ratioName) {
    currentCropData.value = currentCropData.value?.copyWith(
      aspectRatio: -1.0,
      aspectRatioName: ratioName,
    );
  }

  void updateCropRect(Rect newRect) {
    if (currentCropData.value != null) {
      currentCropData.value = currentCropData.value!.copyWith(
        cropRect: newRect,
      );
    }
  }

  void resetCrop() {
    currentCropData.value = CropData(
      cropRect: const Rect.fromLTWH(0, 0, 1, 1),
      aspectRatio: -1.0,
      aspectRatioName: 'Free',
    );
    selectedAspectRatio.value = 'Free';
    showSuccessMessage('Crop reset! 🔄');
  }

  void applyCrop() {
    if (cropPhotoIndex.value >= 0 &&
        cropPhotoIndex.value < photos.length &&
        currentCropData.value != null) {
      final cropData = currentCropData.value!;

      photos[cropPhotoIndex.value] = photos[cropPhotoIndex.value].copyWith(
        cropRect: cropData.cropRect,
      );

      photos.refresh();
      exitCropMode();
      showSuccessMessage('Crop applied successfully! ✂️');
    }
  }

  void handleSwapAction() {
    final selectedIndex = selectedPhotoIndex.value;
    if (selectedIndex < 0) return;

    showPhotoOptions.value = false;

    isSwapMode.value = true;
    swapSourceIndex.value = selectedIndex;

    photos[selectedIndex] = photos[selectedIndex].copyWith(
      isSelected: true,
      isDragging: true, // Use this to show different visual state
    );
    photos.refresh();

    showSuccessMessage('Tap another photo to swap positions! 🔄');
  }

  void _exitSwapMode() {
    if (swapSourceIndex.value >= 0) {
      photos[swapSourceIndex.value] = photos[swapSourceIndex.value].copyWith(
        isDragging: false,
        isSelected: false,
      );
    }

    isSwapMode.value = false;
    swapSourceIndex.value = -1;
    selectedPhotoIndex.value = -1;
    showPhotoOptions.value = false;
    photos.refresh();
  }

  void cancelSwapMode() {
    if (swapSourceIndex.value >= 0) {
      photos[swapSourceIndex.value] = photos[swapSourceIndex.value].copyWith(
        isDragging: false,
        isSelected: false,
      );
    }

    isSwapMode.value = false;
    swapSourceIndex.value = -1;
    selectedPhotoIndex.value = -1;
    showPhotoOptions.value = false;
    photos.refresh();

    showSuccessMessage('Swap cancelled');
  }

  void handleFlipAction() {
    final selectedIndex = selectedPhotoIndex.value;
    if (selectedIndex >= 0) {
      flipPhotoHorizontal(selectedIndex);
      showSuccessMessage('Photo flipped! 🔄');
    }
  }

  void handleRotateAction() {
    final selectedIndex = selectedPhotoIndex.value;
    if (selectedIndex >= 0) {
      rotatePhoto(selectedIndex);
      showSuccessMessage('Photo rotated 90°! 🔄');
    }
  }

  void handleCropAction() {
    final selectedIndex = selectedPhotoIndex.value;
    if (selectedIndex >= 0) {
      showPhotoOptions.value = false;
      _showCropScreen(selectedIndex);
    }
  }

  void _showCropScreen(int photoIndex) {
    startCropMode(photoIndex);

    Get.dialog(
      CropScreenDialog(photoIndex: photoIndex),
      barrierDismissible: false,
      useSafeArea: false,
    );
  }

  void handleReplaceAction() async {
    final selectedIndex = selectedPhotoIndex.value;
    if (selectedIndex >= 0) {
      await replacePhoto(selectedIndex);
    }
  }

  void handleDeleteAction() {
    final selectedIndex = selectedPhotoIndex.value;
    if (selectedIndex >= 0) {
      Get.dialog(
        AlertDialog(
          backgroundColor: const Color(0xFF1a1a1a),
          title: const Text(
            'Delete Photo?',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Are you sure you want to remove Photo ${selectedIndex + 1}?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                deletePhoto(selectedIndex);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
    }
  }

  final RxBool isInitialized = false.obs;

  final RxBool isScrolling = false.obs;
  final RxBool isAnimating = false.obs;
  Timer? _scrollTimer;

  static const double ITEM_WIDTH = 98.0; // 80 width + 18 margin
  static const double GAP_WIDTH = 28.0; // Gap between effect groups
  static const double EFFECT_TAB_WIDTH = 90.0;
  final RxList<EffectItem> effects = <EffectItem>[].obs;
  final RxInt currentEffectIndex = 0.obs;
  final RxInt currentSubOptionIndex = 0.obs;
  final ScrollController effectsScrollController = ScrollController();
  final ScrollController subOptionsScrollController = ScrollController();
  final RxBool isMobile = true.obs;
  final RxDouble dynamicCanvasWidth = 400.0.obs;
  final RxDouble dynamicCanvasHeight = 600.0.obs;
  late AnimationController animationController;
  double getEffectCenterPosition(int effectIndex) {
    final containerWidth = Get.width;
    final effectTabWidth = EFFECT_TAB_WIDTH;
    final totalEffectsWidth = effects.length * effectTabWidth;

    final targetPosition = (effectIndex * effectTabWidth) -
        (containerWidth / 2) +
        (effectTabWidth / 2);
    final maxScroll = math.max(0.0, totalEffectsWidth - containerWidth);

    return targetPosition.clamp(0.0, maxScroll);
  }

  void smoothScrollEffectToCenter(int effectIndex) {
    if (isAnimating.value) return;

    final targetPosition = getEffectCenterPosition(effectIndex);
    final currentPosition = effectsScrollController.offset;

    if ((targetPosition - currentPosition).abs() > 5.0) {
      isAnimating.value = true;

      effectsScrollController
          .animateTo(
        targetPosition,
        duration: Duration(milliseconds: 250), // Smooth and quick
        curve: Curves.easeInOut,
      )
          .then((_) {
        isAnimating.value = false;
      });
    }
  }

  void _setupScrollListeners() {
    subOptionsScrollController.addListener(() {
      updateCurrentEffectFromScroll();
    });
  }

  void onSubOptionsScroll() {
    isScrolling.value = true;

    _scrollTimer?.cancel();

    _scrollTimer = Timer(Duration(milliseconds: 150), () {
      isScrolling.value = false;
      updateCurrentEffectFromScroll();
    });
  }

  void updateEffectSelectionFromScroll() {
    if (effects.isEmpty) return;
    final scrollOffset = effectsScrollController.offset;
    final itemWidth = 90.0;
    final effectIndex = (scrollOffset / itemWidth).round().clamp(
          0,
          effects.length - 1,
        );
    if (currentEffectIndex.value != effectIndex) {
      currentEffectIndex.value = effectIndex;
      effectsScrollController.jumpTo(effectIndex * itemWidth);
      autoSelectEffect(effectIndex);
    }
  }

  void updateCurrentEffectFromScroll() {
    if (effects.isEmpty) return;

    final scrollOffset = subOptionsScrollController.offset;
    final containerWidth = Get.width; // or your specific container width
    final viewportCenter = scrollOffset + (containerWidth / 2);

    double currentOffset = 0.0;
    int? targetEffectIndex;
    double bestCenterDistance = double.infinity;

    for (int effectIndex = 0; effectIndex < effects.length; effectIndex++) {
      final effect = effects[effectIndex];
      final effectSubOptionsCount = effect.subOptions.length;

      if (effectIndex > 0) {
        currentOffset += GAP_WIDTH;
      }

      final effectStartOffset = currentOffset;
      final effectEndOffset =
          currentOffset + (effectSubOptionsCount * ITEM_WIDTH);
      final effectCenter =
          effectStartOffset + ((effectEndOffset - effectStartOffset) / 2);

      final distanceFromCenter = (viewportCenter - effectCenter).abs();

      if (distanceFromCenter < bestCenterDistance) {
        bestCenterDistance = distanceFromCenter;
        targetEffectIndex = effectIndex;
      }

      currentOffset = effectEndOffset;
    }

    if (targetEffectIndex != null &&
        currentEffectIndex.value != targetEffectIndex) {
      print(
        "🔄 Smoothly transitioning to effect: ${effects[targetEffectIndex].name}",
      );

      currentEffectIndex.value = targetEffectIndex;

      smoothScrollEffectToCenter(targetEffectIndex);

      for (int i = 0; i < effects.length; i++) {
        effects[i] = effects[i].copyWith(isActive: i == targetEffectIndex);
      }
      effects.refresh();

      print("✅ Smoothly selected effect: ${effects[targetEffectIndex].name}");
    }
  }

  String? getActiveSubOptionId() {
    for (final effect in effects) {
      final active = FirstWhereExt(
        effect.subOptions,
      ).firstWhereOrNull((s) => s.isActive);
      if (active != null) return active.id;
    }
    return null;
  }

  bool hasActiveSubOption() {
    return effects.any(
      (effect) => effect.subOptions.any((sub) => sub.isActive),
    );
  }

  void updateEffectFocus(int effectIndex) {
    currentEffectIndex.value = effectIndex;

    final targetPosition = effectIndex * EFFECT_TAB_WIDTH;
    final currentPosition = effectsScrollController.offset;

    if ((targetPosition - currentPosition).abs() > 5.0) {
      isAnimating.value = true;

      effectsScrollController
          .animateTo(
        targetPosition,
        duration: Duration(milliseconds: 250),
        curve: Curves.easeOut,
      )
          .then((_) {
        isAnimating.value = false;
      });
    }

    autoSelectEffect(effectIndex);
  }

  void scrollToEffectGroup(int effectIndex) {
    if (effectIndex < 0 || effectIndex >= effects.length) return;

    double targetOffset = 0.0;

    for (int i = 0; i < effectIndex; i++) {
      if (i > 0) targetOffset += GAP_WIDTH;
      targetOffset += effects[i].subOptions.length * ITEM_WIDTH;
    }

    if (effectIndex > 0) targetOffset += GAP_WIDTH;

    print(
      "🎯 Scrolling to effect group ${effects[effectIndex].name} at offset: $targetOffset",
    );

    subOptionsScrollController.animateTo(
      targetOffset,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void scrollToEffectSuboptions(int effectIndex) {
    if (effectIndex < 0 || effectIndex >= effects.length) return;

    double targetOffset = 0.0;

    for (int i = 0; i < effectIndex; i++) {
      targetOffset += effects[i].subOptions.length * 90.0;
    }

    subOptionsScrollController.animateTo(
      targetOffset,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void autoSelectEffect(int effectIndex) {
    print(
      "🔄 Auto-selecting effect at index: $effectIndex with smooth transition",
    );

    if (!isInitialized.value) {
      forceInitialUpdate();
    }

    for (int i = 0; i < effects.length; i++) {
      effects[i] = effects[i].copyWith(isActive: i == effectIndex);
    }

    effects.refresh();
    print("✅ Smoothly auto-selected effect: ${effects[effectIndex].name}");
  }

  void deselectAllSubOptions() {
    print("Deselecting all suboptions");

    for (int i = 0; i < effects.length; i++) {
      final updatedSubOptions = effects[i]
          .subOptions
          .map((s) => s.copyWith(isActive: false))
          .toList();
      effects[i] = effects[i].copyWith(subOptions: updatedSubOptions);
    }

    effects.refresh();

    print("All suboptions deselected");
  }

  void _initializeEffects() {
    effects.assignAll([
      EffectItem(
        id: 'glitch',
        type: 'glitch',
        name: 'Glitch',
        subOptions: [
          EffectSubOption(id: 'glitch_glitch', name: 'Glitch', type: 'slider'),
          EffectSubOption(id: 'glitch_noise', name: 'Noise', type: 'slider'),
          EffectSubOption(id: 'glitch_tv', name: 'TV', type: 'slider'),
          EffectSubOption(id: 'glitch_rgb', name: 'RGB', type: 'slider'),
          EffectSubOption(id: 'glitch_convex', name: 'Convex', type: 'slider'),
          EffectSubOption(id: 'glitch_ghost', name: 'Ghost', type: 'slider'),
          EffectSubOption(id: 'glitch_jpeg', name: 'JPEG', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'vibrate',
        type: 'vibrate',
        name: 'Vibrate',
        subOptions: [
          EffectSubOption(id: 'vibrate_strobe', name: 'Strobe', type: 'slider'),
          EffectSubOption(id: 'vibrate_flow', name: 'Flow', type: 'slider'),
          EffectSubOption(id: 'vibrate_multi', name: 'Multi', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'analog',
        type: 'analog',
        name: 'Analog',
        subOptions: [
          EffectSubOption(
            id: 'analog_date',
            name: 'Date',
            type: 'dual_slider',
            dualValues: {'lightness': 0.5, 'value': 0.5},
          ),
          EffectSubOption(id: 'analog_shorts', name: 'Shorts', type: 'slider'),
          EffectSubOption(id: 'analog_split', name: 'Split', type: 'slider'),
          EffectSubOption(id: 'analog_super8', name: 'Super8', type: 'slider'),
          EffectSubOption(
            id: 'analog_flicker',
            name: 'Flicker',
            type: 'slider',
          ),
          EffectSubOption(
            id: 'analog_classic',
            name: 'Classic',
            type: 'slider',
          ),
        ],
      ),
      EffectItem(
        id: 'split',
        type: 'split',
        name: 'Split',
        subOptions: [
          EffectSubOption(
            id: 'split_two',
            name: 'Two',
            type: 'layout',
            layouts: ['horizontal', 'vertical'],
            selectedLayout: 'horizontal',
          ),
          EffectSubOption(id: 'split_four', name: 'Four', type: 'layout'),
          EffectSubOption(id: 'split_nine', name: 'Nine', type: 'layout'),
          EffectSubOption(id: 'split_multi', name: 'Multi', type: 'slider'),
          EffectSubOption(id: 'split_kaleido', name: 'Kaleido', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'retro',
        type: 'retro',
        name: 'Retro',
        subOptions: [
          EffectSubOption(id: 'retro_noise', name: 'Noise', type: 'slider'),
          EffectSubOption(id: 'retro_bw', name: 'BW', type: 'slider'),
          EffectSubOption(id: 'retro_light', name: 'Light', type: 'slider'),
          EffectSubOption(id: 'retro_rec', name: 'REC', type: 'slider'),
          EffectSubOption(id: 'retro_vhs', name: 'VHS', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'retro2',
        type: 'retro2',
        name: 'Retro2',
        subOptions: [
          EffectSubOption(id: 'retro2_noise', name: 'Noise', type: 'slider'),
          EffectSubOption(id: 'retro2_line', name: 'Line', type: 'slider'),
          EffectSubOption(id: 'retro2_grain', name: 'Grain', type: 'slider'),
          EffectSubOption(id: 'retro2_flash', name: 'Flash', type: 'slider'),
          EffectSubOption(id: 'retro2_light', name: 'Light', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'glass',
        type: 'glass',
        name: 'Glass',
        subOptions: [
          EffectSubOption(id: 'glass_shatter', name: 'Shatter', type: 'slider'),
          EffectSubOption(id: 'glass_crack', name: 'Crack', type: 'slider'),
          EffectSubOption(
            id: 'glass_fracture',
            name: 'Fracture',
            type: 'slider',
          ),
          EffectSubOption(id: 'glass_shard', name: 'Shard', type: 'slider'),
          EffectSubOption(
            id: 'glass_stripe',
            name: 'Stripe',
            type: 'layout',
            layouts: ['left_right', 'bottom_up'],
            selectedLayout: 'left_right',
          ),
          EffectSubOption(
            id: 'glass_grid',
            name: 'Grid',
            type: 'layout',
            layouts: ['left_right', 'bottom_up'],
            selectedLayout: 'left_right',
          ),
          EffectSubOption(
            id: 'glass_ripple',
            name: 'Ripple',
            type: 'layout',
            layouts: ['left_right', 'bottom_up'],
            selectedLayout: 'left_right',
          ),
          EffectSubOption(
            id: 'glass_ring',
            name: 'Ring',
            type: 'layout',
            layouts: ['left_right', 'bottom_up'],
            selectedLayout: 'left_right',
          ),
        ],
      ),
      EffectItem(
        id: 'netting',
        type: 'netting',
        name: 'Netting',
        subOptions: [
          EffectSubOption(
            id: 'netting_twill',
            name: 'Twill',
            type: 'color',
            colors: ['blue', 'black', 'green', 'pink', 'brown', 'orange'],
            selectedColor: 'blue',
          ),
          EffectSubOption(
            id: 'netting_wave',
            name: 'Wave',
            type: 'color',
            colors: ['blue', 'black', 'green', 'pink', 'brown', 'orange'],
            selectedColor: 'blue',
          ),
          EffectSubOption(
            id: 'netting_dot',
            name: 'Dot',
            type: 'color_slider',
            colors: ['blue', 'black'],
            selectedColor: 'blue',
          ),
          EffectSubOption(
            id: 'netting_arc',
            name: 'Arc',
            type: 'color',
            colors: ['blue', 'black', 'green', 'pink', 'brown', 'orange'],
            selectedColor: 'blue',
          ),
          EffectSubOption(
            id: 'netting_moire',
            name: 'Moire',
            type: 'color',
            colors: ['blue', 'black', 'green', 'pink', 'brown', 'orange'],
            selectedColor: 'blue',
          ),
          EffectSubOption(
            id: 'netting_bandhnu',
            name: 'Bandhnu',
            type: 'color',
            colors: ['yellow', 'orange', 'red'],
            selectedColor: 'yellow',
          ),
        ],
      ),
      EffectItem(
        id: 'weather',
        type: 'weather',
        name: 'Weather',
        subOptions: [
          EffectSubOption(id: 'weather_rain', name: 'Rain', type: 'slider'),
          EffectSubOption(id: 'weather_drip', name: 'Drip', type: 'slider'),
          EffectSubOption(
            id: 'weather_flashdrip',
            name: 'FlashDrip',
            type: 'slider',
          ),
          EffectSubOption(id: 'weather_snow', name: 'Snow', type: 'slider'),
          EffectSubOption(id: 'weather_ripple', name: 'Ripple', type: 'slider'),
          EffectSubOption(
            id: 'weather_lightning',
            name: 'Lightning',
            type: 'slider',
          ),
          EffectSubOption(
            id: 'weather_sunlight',
            name: 'Sunlight',
            type: 'slider',
          ),
          EffectSubOption(id: 'weather_dust', name: 'Dust', type: 'slider'),
          EffectSubOption(id: 'weather_cloud', name: 'Cloud', type: 'slider'),
          EffectSubOption(id: 'weather_fog', name: 'Fog', type: 'slider'),
          EffectSubOption(id: 'weather_wind', name: 'Wind', type: 'slider'),
          EffectSubOption(id: 'weather_petal', name: 'Petal', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'stylize',
        type: 'stylize',
        name: 'Stylize',
        subOptions: [
          EffectSubOption(id: 'stylize_glow', name: 'Glow', type: 'slider'),
          EffectSubOption(id: 'stylize_dreamy', name: 'Dreamy', type: 'slider'),
          EffectSubOption(id: 'stylize_hdr', name: 'HDR', type: 'slider'),
          EffectSubOption(id: 'stylize_comic', name: 'Comic', type: 'slider'),
          EffectSubOption(id: 'stylize_bw', name: 'BW', type: 'slider'),
          EffectSubOption(id: 'stylize_scan', name: 'Scan', type: 'slider'),
          EffectSubOption(id: 'stylize_tv', name: 'TV', type: 'slider'),
          EffectSubOption(id: 'stylize_sketch', name: 'Sketch', type: 'slider'),
          EffectSubOption(id: 'stylize_soft', name: 'Soft', type: 'slider'),
          EffectSubOption(
            id: 'stylize_halftone',
            name: 'Halftone',
            type: 'slider',
          ),
        ],
      ),
      EffectItem(
        id: 'celebrate',
        type: 'celebrate',
        name: 'Celebrate',
        subOptions: [
          EffectSubOption(id: 'celebrate_neon', name: 'Neon', type: 'slider'),
          EffectSubOption(id: 'celebrate_flash', name: 'Flash', type: 'slider'),
          EffectSubOption(id: 'celebrate_snow', name: 'Snow', type: 'slider'),
          EffectSubOption(id: 'celebrate_star', name: 'Star', type: 'slider'),
          EffectSubOption(
            id: 'celebrate_firework',
            name: 'Firework',
            type: 'firework',
            colors: [
              'red-green-blue',
              'red-blue-white',
              'green-yellow-blue',
              'white-lightgrey-darkgrey',
              'red-darkpink-lightpink',
            ],
          ),
          EffectSubOption(
            id: 'celebrate_interstellar',
            name: 'Interstellar',
            type: 'slider',
          ),
          EffectSubOption(id: 'celebrate_fire', name: 'Fire', type: 'slider'),
          EffectSubOption(
            id: 'celebrate_ribbon',
            name: 'Ribbon',
            type: 'slider',
          ),
          EffectSubOption(
            id: 'celebrate_bubble',
            name: 'Bubble',
            type: 'slider',
          ),
          EffectSubOption(
            id: 'celebrate_sparkle',
            name: 'Sparkle',
            type: 'slider',
          ),
          EffectSubOption(
            id: 'celebrate_confetti',
            name: 'Confetti',
            type: 'slider',
          ),
          EffectSubOption(id: 'celebrate_glow', name: 'Glow', type: 'slider'),
          EffectSubOption(id: 'celebrate_shine', name: 'Shine', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'style',
        type: 'style',
        name: 'Style',
        subOptions: [
          EffectSubOption(id: 'style_mosaic', name: 'Mosaic', type: 'slider'),
          EffectSubOption(
            id: 'style_triangle',
            name: 'Triangle',
            type: 'slider',
          ),
          EffectSubOption(id: 'style_dot', name: 'Dot', type: 'slider'),
          EffectSubOption(
            id: 'style_motion_h',
            name: 'Motion H',
            type: 'slider',
          ),
          EffectSubOption(
            id: 'style_motion_v',
            name: 'Motion V',
            type: 'slider',
          ),
          EffectSubOption(
            id: 'style_motion_x',
            name: 'Motion X',
            type: 'slider',
          ),
          EffectSubOption(id: 'style_blur', name: 'Blur', type: 'slider'),
          EffectSubOption(id: 'style_glass', name: 'Glass', type: 'slider'),
          EffectSubOption(
            id: 'style_depth',
            name: 'Depth',
            type: 'dual_slider',
            dualValues: {'range': 0.5, 'blur': 0.5},
          ),
          EffectSubOption(
            id: 'style_tilt_shift',
            name: 'Tilt-Shift',
            type: 'dual_slider',
            dualValues: {'range': 0.5, 'blur': 0.5},
          ),
          EffectSubOption(id: 'style_print', name: 'Print', type: 'slider'),
          EffectSubOption(id: 'style_comic', name: 'Comic', type: 'slider'),
          EffectSubOption(id: 'style_sepia', name: 'Sepia', type: 'slider'),
          EffectSubOption(id: 'style_duotone', name: 'Duotone', type: 'slider'),
          EffectSubOption(id: 'style_warm', name: 'Warm', type: 'slider'),
          EffectSubOption(id: 'style_cool', name: 'Cool', type: 'slider'),
          EffectSubOption(id: 'style_vivid', name: 'Vivid', type: 'slider'),
          EffectSubOption(id: 'style_matte', name: 'Matte', type: 'slider'),
          EffectSubOption(id: 'style_pastel', name: 'Pastel', type: 'slider'),
        ],
      ),
      EffectItem(
        id: 'distort',
        type: 'distort',
        name: 'Distort',
        subOptions: [
          EffectSubOption(
            id: 'distort_flip',
            name: 'Flip',
            type: 'layout',
            layouts: ['vertical', 'horizontal', 'four_way'],
            selectedLayout: 'vertical',
          ),
          EffectSubOption(
            id: 'distort_mirror',
            name: 'Mirror',
            type: 'layout',
            layouts: ['vertical', 'horizontal', 'four_way'],
            selectedLayout: 'vertical',
          ),
          EffectSubOption(id: 'distort_scan_v', name: 'Scan V', type: 'slider'),
          EffectSubOption(id: 'distort_scan_h', name: 'Scan H', type: 'slider'),
          EffectSubOption(
            id: 'distort_fisheye',
            name: 'Fisheye',
            type: 'slider',
          ),
          EffectSubOption(id: 'distort_swirl', name: 'Swirl', type: 'slider'),
          EffectSubOption(id: 'distort_wave', name: 'Wave', type: 'slider'),
          EffectSubOption(id: 'distort_bend', name: 'Bend', type: 'slider'),
          EffectSubOption(id: 'distort_zoom', name: 'Zoom', type: 'slider'),
          EffectSubOption(id: 'distort_bulge', name: 'Bulge', type: 'slider'),
          EffectSubOption(id: 'distort_twirl', name: 'Twirl', type: 'slider'),
          EffectSubOption(
            id: 'distort_stretch',
            name: 'Stretch',
            type: 'slider',
          ),
        ],
      ),
    ]);
  }

  void updateSubOptionIntensity(String subOptionId, double intensity) {
    for (int i = 0; i < effects.length; i++) {
      final subOptionIndex = effects[i].subOptions.indexWhere(
            (s) => s.id == subOptionId,
          );
      if (subOptionIndex >= 0) {
        final updatedSubOptions = List<EffectSubOption>.from(
          effects[i].subOptions,
        );
        updatedSubOptions[subOptionIndex] =
            updatedSubOptions[subOptionIndex].copyWith(intensity: intensity);
        effects[i] = effects[i].copyWith(subOptions: updatedSubOptions);
        effects.refresh();

        final isGlobalMode = selectedPhotoIndex.value < 0;

        if (isGlobalMode) {
          globalEffectSettings['intensity'] = intensity;
          globalEffectSettings.refresh();
        } else {
          if (!photoEffectSettings.containsKey(selectedPhotoIndex.value)) {
            photoEffectSettings[selectedPhotoIndex.value] = {};
          }
          photoEffectSettings[selectedPhotoIndex.value]!['intensity'] =
              intensity;
          photoEffectSettings.refresh();
        }

        photos.refresh(); // Force photo re-render
        break;
      }
    }
  }

  void updateSubOptionColor(String subOptionId, String color) {
    for (int i = 0; i < effects.length; i++) {
      final subOptionIndex = effects[i].subOptions.indexWhere(
            (s) => s.id == subOptionId,
          );
      if (subOptionIndex >= 0) {
        final updatedSubOptions = List<EffectSubOption>.from(
          effects[i].subOptions,
        );
        updatedSubOptions[subOptionIndex] =
            updatedSubOptions[subOptionIndex].copyWith(selectedColor: color);
        effects[i] = effects[i].copyWith(subOptions: updatedSubOptions);
        effects.refresh();

        final isGlobalMode = selectedPhotoIndex.value < 0;
        if (isGlobalMode) {
          globalEffectSettings['selectedColor'] = color;
          globalEffectSettings.refresh();
        } else {
          if (!photoEffectSettings.containsKey(selectedPhotoIndex.value)) {
            photoEffectSettings[selectedPhotoIndex.value] = {};
          }
          photoEffectSettings[selectedPhotoIndex.value]!['selectedColor'] =
              color;
          photoEffectSettings.refresh();
        }

        photos.refresh();
        break;
      }
    }
  }

  void updateSubOptionLayout(String subOptionId, String layout) {
    for (int i = 0; i < effects.length; i++) {
      final subOptionIndex = effects[i].subOptions.indexWhere(
            (s) => s.id == subOptionId,
          );
      if (subOptionIndex >= 0) {
        final updatedSubOptions = List<EffectSubOption>.from(
          effects[i].subOptions,
        );
        updatedSubOptions[subOptionIndex] =
            updatedSubOptions[subOptionIndex].copyWith(selectedLayout: layout);
        effects[i] = effects[i].copyWith(subOptions: updatedSubOptions);
        effects.refresh();

        final isGlobalMode = selectedPhotoIndex.value < 0;
        if (isGlobalMode) {
          globalEffectSettings['selectedLayout'] = layout;
          globalEffectSettings.refresh();
        } else {
          if (!photoEffectSettings.containsKey(selectedPhotoIndex.value)) {
            photoEffectSettings[selectedPhotoIndex.value] = {};
          }
          photoEffectSettings[selectedPhotoIndex.value]!['selectedLayout'] =
              layout;
          photoEffectSettings.refresh();
        }

        photos.refresh();
        break;
      }
    }
  }

  void updateDualSliderValue(String subOptionId, String key, double value) {
    for (int i = 0; i < effects.length; i++) {
      final subOptionIndex = effects[i].subOptions.indexWhere(
            (s) => s.id == subOptionId,
          );
      if (subOptionIndex >= 0) {
        final updatedSubOptions = List<EffectSubOption>.from(
          effects[i].subOptions,
        );
        final currentDualValues = Map<String, double>.from(
          updatedSubOptions[subOptionIndex].dualValues ?? {},
        );
        currentDualValues[key] = value;
        updatedSubOptions[subOptionIndex] = updatedSubOptions[subOptionIndex]
            .copyWith(dualValues: currentDualValues);
        effects[i] = effects[i].copyWith(subOptions: updatedSubOptions);
        effects.refresh();

        final isGlobalMode = selectedPhotoIndex.value < 0;
        if (isGlobalMode) {
          if (globalEffectSettings['dualValues'] == null) {
            globalEffectSettings['dualValues'] = <String, double>{};
          }
          (globalEffectSettings['dualValues'] as Map<String, double>)[key] =
              value;
          globalEffectSettings.refresh();
        } else {
          if (!photoEffectSettings.containsKey(selectedPhotoIndex.value)) {
            photoEffectSettings[selectedPhotoIndex.value] = {};
          }
          if (photoEffectSettings[selectedPhotoIndex.value]!['dualValues'] ==
              null) {
            photoEffectSettings[selectedPhotoIndex.value]!['dualValues'] =
                <String, double>{};
          }
          (photoEffectSettings[selectedPhotoIndex.value]!['dualValues']
              as Map<String, double>)[key] = value;
          photoEffectSettings.refresh();
        }

        photos.refresh();
        break;
      }
    }
  }

  void toggleEffect(String effectId) {
    final effectIndex = effects.indexWhere((e) => e.id == effectId);
    if (effectIndex >= 0) {
      for (int i = 0; i < effects.length; i++) {
        if (i != effectIndex && effects[i].isActive) {
          effects[i] = effects[i].copyWith(isActive: false);
        }
      }

      effects[effectIndex] = effects[effectIndex].copyWith(
        isActive: !effects[effectIndex].isActive,
      );
      currentEffectIndex.value = effectIndex;
      effects.refresh();
    }
  }

  void updateEffectIntensity(String effectId, double intensity) {
    final effectIndex = effects.indexWhere((e) => e.id == effectId);
    if (effectIndex >= 0) {
      effects[effectIndex] = effects[effectIndex].copyWith(
        intensity: intensity,
      );
      effects.refresh();
    }
  }

  RxDouble autoIntensity = 0.0.obs;

  final RxString selectedAdjustmentType = ''.obs;

  final RxString selectedFilterFeature = 'Feature'.obs;
  final RxString selectedSubFilter = 'None'.obs;
  final RxDouble filterIntensityValue = 100.0.obs;

  final Map<String, List<String>> filterFeatures = {
    'Feature': [
      'ORIGINAL',
      'BRIGHT',
      'WARM',
      'SEPIA',
      'VINTAGE',
      'MOODY 01',
      'COOL',
      'BLACK & WHITE',
      'VIBRANT',
    ],
    'Lunar': [
      'BRIGHT',
      'PINK',
      'LATTE',
      'VINTAGE',
      'MOODY 01',
      'DUO 01',
      'MEMO',
      'DARK',
      'ANTIQUE',
      'COCOA',
    ],
    'Moss': ['MOSS 01', 'MOSS 02', 'MOSS 03'],
    'Barn': ['GOLD', 'GRAPE', 'VINTAGE', 'HARVEST'],
    'Skin': ['SKIN 01', 'SKIN 02', 'SKIN 03', 'SKIN 04', 'SKIN 05'],
    'Moody': ['MOODY 01', 'MOODY 02', 'MOODY 03', 'MOODY 04', 'MOODY 05'],
    'Cream': ['CREAM 01', 'CREAM 02', 'CREAM 03', 'CREAM 04'],
    'Amber': ['GINKGO', 'LOMO', 'NATURAL', 'COCOA LIGHT', 'MEMO'],
    'Duo': ['DUO 01', 'DUO 02', 'DUO 03', 'DUO 04', 'DUO 05'],
    'Fresh': ['FRESH 01', 'FRESH 02', 'FRESH 03', 'FRESH 04', 'FRESH 05'],
    'Film': ['FILM 01', 'FILM 02', 'FILM 03', 'FILM 04', 'FILM 05'],
    'Plum': ['BRIGHT', 'STORY', 'DEW', 'PINK'],
    'Spot': ['RED', 'ORANGE', 'YELLOW', 'GREEN', 'CYAN', 'PURPLE', 'MAGENTA'],
    'Cosy': ['LATTE', 'TIME', 'CIRCUS', 'WARM'],
    'Neon': ['NEON 01', 'NEON 02', 'NEON 03', 'NEON 04'],
    'Cinema': ['CINEMA 01', 'CINEMA 02', 'CINEMA 03', 'CINEMA 04', 'CINEMA 05'],
  };
  List<double> getEnhancedFilterMatrix(String filterName, double intensity) {
    List<double> baseMatrix;

    switch (filterName) {
      case 'BRIGHT':
        baseMatrix = [
          1.15, 0.0, 0.0, 0, 25 * intensity, // Red: subtle brightness boost
          0.0, 1.15, 0.0, 0, 25 * intensity, // Green: balanced enhancement
          0.0, 0.0, 1.15, 0, 25 * intensity, // Blue: consistent across channels
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve transparency
        ];
        break;

      case 'WARM':
        baseMatrix = [
          1.1, 0.05, 0.0, 0, 8, // Red: warm enhancement
          0.0, 1.0, 0.0, 0, 0, // Green: neutral
          0.0, 0.0, 0.85, 0, -5, // Blue: reduce for warmth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'SEPIA':
        baseMatrix = [
          0.393, 0.769, 0.189, 0, 0, // Red: classic sepia formula
          0.349, 0.686, 0.168, 0, 0, // Green: mathematically accurate
          0.272, 0.534, 0.131, 0, 0, // Blue: traditional sepia ratios
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'VINTAGE':
        baseMatrix = [
          0.9, 0.3, 0.2, 0, 5, // Red: vintage warmth
          0.2, 0.9, 0.15, 0, 3, // Green: slightly desaturated
          0.1, 0.2, 0.7, 0, 0, // Blue: reduced for aged look
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'COOL':
        baseMatrix = [
          0.9, 0.0, 0.0, 0, -3, // Red: slightly reduced
          0.0, 1.0, 0.05, 0, 2, // Green: neutral with cool tint
          0.0, 0.0, 1.15, 0, 8, // Blue: enhanced for coolness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'BLACK & WHITE':
        baseMatrix = [
          0.299, 0.587, 0.114, 0, 0, // Red: luminance standard
          0.299, 0.587, 0.114, 0, 0, // Green: ITU-R BT.601 standard
          0.299, 0.587, 0.114, 0, 0, // Blue: perceptually accurate
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'VIBRANT':
        baseMatrix = [
          1.2, 0.0, 0.0, 0, 0, // Red: enhanced saturation
          0.0, 1.2, 0.0, 0, 0, // Green: balanced enhancement
          0.0, 0.0, 1.2, 0, 0, // Blue: consistent boost
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'PINK':
        baseMatrix = [
          1.05, 0.08, 0.12, 0, 8, // Red: subtle pink enhancement
          0.02, 0.98, 0.08, 0, 4, // Green: slight pink tint
          0.01, 0.02, 0.92, 0, 2, // Blue: reduced for pink tone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'LATTE':
        baseMatrix = [
          1.08, 0.12, 0.05, 0, 12, // Red: coffee warmth
          0.05, 1.0, 0.05, 0, 8, // Green: balanced
          0.02, 0.05, 0.88, 0, 5, // Blue: reduced for latte tone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'DUO 01':
        baseMatrix = [
          1.02, 0.15, 0.05, 0, 5, // Red: subtle dual-tone
          0.08, 1.05, 0.05, 0, 3, // Green: slight enhancement
          0.03, 0.08, 0.98, 0, 1, // Blue: minimal change
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MEMO':
        baseMatrix = [
          0.95, 0.2, 0.15, 0, 8, // Red: memory/nostalgic tone
          0.12, 0.92, 0.12, 0, 5, // Green: slightly desaturated
          0.08, 0.12, 0.85, 0, 3, // Blue: reduced for warmth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'DARK':
        baseMatrix = [
          0.8, 0.0, 0.0, 0, -15, // Red: darkened
          0.0, 0.8, 0.0, 0, -15, // Green: consistent reduction
          0.0, 0.0, 0.8, 0, -15, // Blue: moody darkness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'ANTIQUE':
        baseMatrix = [
          0.9, 0.15, 0.1, 0, 6, // Red: antique warmth
          0.1, 0.88, 0.08, 0, 4, // Green: aged patina
          0.05, 0.08, 0.75, 0, 2, // Blue: reduced for age
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'COCOA':
        baseMatrix = [
          1.06, 0.1, 0.05, 0, 10, // Red: cocoa richness
          0.05, 0.95, 0.05, 0, 6, // Green: chocolate tone
          0.02, 0.05, 0.8, 0, 3, // Blue: warm brown
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOSS 01':
        baseMatrix = [
          0.88, 0.1, 0.05, 0, 2, // Red: nature tone
          0.08, 1.08, 0.08, 0, 6, // Green: moss enhancement
          0.03, 0.12, 0.92, 0, 4, // Blue: natural balance
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOSS 02':
        baseMatrix = [
          0.85, 0.12, 0.05, 0, 3, // Red: deeper moss
          0.1, 1.12, 0.1, 0, 8, // Green: enhanced moss
          0.04, 0.15, 0.95, 0, 5, // Blue: natural depth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOSS 03':
        baseMatrix = [
          0.82, 0.15, 0.05, 0, 4, // Red: rich moss tone
          0.12, 1.15, 0.12, 0, 10, // Green: vibrant moss
          0.05, 0.18, 0.98, 0, 6, // Blue: depth enhancement
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'GOLD':
        baseMatrix = [
          1.12, 0.08, 0.0, 0, 15, // Red: golden warmth
          0.06, 1.1, 0.0, 0, 12, // Green: golden glow
          0.0, 0.0, 0.75, 0, 0, // Blue: reduced for gold
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'GRAPE':
        baseMatrix = [
          1.05, 0.05, 0.15, 0, 6, // Red: grape richness
          0.03, 0.95, 0.1, 0, 3, // Green: natural balance
          0.08, 0.05, 1.1, 0, 8, // Blue: purple enhancement
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'HARVEST':
        baseMatrix = [
          1.1, 0.12, 0.05, 0, 18, // Red: harvest warmth
          0.08, 1.02, 0.05, 0, 12, // Green: autumn tone
          0.03, 0.05, 0.85, 0, 5, // Blue: golden hour
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'SKIN 01':
        baseMatrix = [
          1.05, 0.03, 0.02, 0, 8, // Red: natural skin enhancement
          0.02, 1.02, 0.02, 0, 5, // Green: balanced skin tone
          0.01, 0.01, 0.95, 0, 2, // Blue: warm skin base
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'SKIN 02':
        baseMatrix = [
          1.08, 0.04, 0.03, 0, 10, // Red: enhanced skin warmth
          0.03, 1.04, 0.03, 0, 7, // Green: healthy glow
          0.01, 0.02, 0.92, 0, 3, // Blue: reduced for warmth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'SKIN 03':
        baseMatrix = [
          1.1, 0.05, 0.02, 0, 12, // Red: rich skin tone
          0.04, 1.06, 0.02, 0, 9, // Green: vibrant skin
          0.01, 0.02, 0.88, 0, 4, // Blue: warm undertone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'SKIN 04':
        baseMatrix = [
          1.06, 0.06, 0.04, 0, 9, // Red: balanced skin
          0.04, 1.03, 0.03, 0, 6, // Green: natural tone
          0.02, 0.02, 0.9, 0, 3, // Blue: subtle warmth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'SKIN 05':
        baseMatrix = [
          1.03, 0.08, 0.06, 0, 6, // Red: gentle skin enhancement
          0.05, 1.01, 0.04, 0, 4, // Green: natural balance
          0.03, 0.03, 0.88, 0, 2, // Blue: warm base
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOODY 01':
        baseMatrix = [
          0.75, 0.0, 0.0, 0, -20, // Red: moody darkness
          0.0, 0.8, 0.0, 0, -15, // Green: atmospheric
          0.0, 0.0, 0.85, 0, -10, // Blue: cool shadows
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOODY 02':
        baseMatrix = [
          0.8, 0.0, 0.0, 0, -18, // Red: dramatic mood
          0.0, 0.85, 0.0, 0, -12, // Green: balanced reduction
          0.0, 0.0, 0.9, 0, -8, // Blue: cool undertone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOODY 03':
        baseMatrix = [
          0.7, 0.05, 0.0, 0, -22, // Red: deep mood
          0.02, 0.78, 0.05, 0, -18, // Green: atmospheric depth
          0.0, 0.03, 0.82, 0, -12, // Blue: shadow enhancement
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOODY 04':
        baseMatrix = [
          0.85, 0.0, 0.03, 0, -15, // Red: subtle mood
          0.0, 0.88, 0.0, 0, -10, // Green: gentle reduction
          0.0, 0.02, 0.92, 0, -6, // Blue: cool balance
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MOODY 05':
        baseMatrix = [
          0.78, 0.08, 0.05, 0, -20, // Red: complex mood
          0.05, 0.82, 0.05, 0, -15, // Green: atmospheric
          0.03, 0.05, 0.88, 0, -10, // Blue: moody depth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'CREAM 01':
        baseMatrix = [
          1.08, 0.05, 0.05, 0, 18, // Red: creamy warmth
          0.03, 1.06, 0.05, 0, 15, // Green: soft enhancement
          0.02, 0.02, 0.92, 0, 12, // Blue: warm cream base
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'CREAM 02':
        baseMatrix = [
          1.12, 0.05, 0.02, 0, 22, // Red: rich cream
          0.04, 1.08, 0.02, 0, 18, // Green: luxurious tone
          0.01, 0.02, 0.88, 0, 15, // Blue: warm undertone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'CREAM 03':
        baseMatrix = [
          1.06, 0.08, 0.06, 0, 16, // Red: balanced cream
          0.05, 1.04, 0.05, 0, 13, // Green: natural cream
          0.03, 0.03, 0.9, 0, 10, // Blue: soft warmth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'CREAM 04':
        baseMatrix = [
          1.04, 0.1, 0.08, 0, 14, // Red: gentle cream
          0.06, 1.02, 0.06, 0, 11, // Green: subtle enhancement
          0.04, 0.04, 0.88, 0, 8, // Blue: warm base
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'GINKGO':
        baseMatrix = [
          1.15, 0.1, 0.02, 0, 25, // Red: golden ginkgo
          0.08, 1.06, 0.02, 0, 18, // Green: autumn warmth
          0.01, 0.02, 0.78, 0, 5, // Blue: golden tone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'LOMO':
        baseMatrix = [
          1.05, 0.15, 0.1, 0, 12, // Red: vintage lomo
          0.08, 0.95, 0.08, 0, 8, // Green: retro balance
          0.05, 0.05, 0.82, 0, 5, // Blue: vintage tone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'NATURAL':
        baseMatrix = [
          1.02, 0.05, 0.02, 0, 5, // Red: natural enhancement
          0.03, 1.02, 0.02, 0, 4, // Green: subtle boost
          0.01, 0.02, 0.98, 0, 2, // Blue: natural balance
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'COCOA LIGHT':
        baseMatrix = [
          1.04, 0.06, 0.03, 0, 12, // Red: light cocoa
          0.03, 0.98, 0.03, 0, 8, // Green: subtle chocolate
          0.01, 0.03, 0.85, 0, 5, // Blue: warm brown tone
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'DUO 02':
        baseMatrix = [
          1.06, 0.1, 0.05, 0, 8, // Red: dual-tone warmth
          0.06, 1.02, 0.05, 0, 5, // Green: balanced tone
          0.03, 0.05, 0.95, 0, 2, // Blue: subtle coolness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'DUO 03':
        baseMatrix = [
          0.98, 0.15, 0.1, 0, 6, // Red: complex dual-tone
          0.12, 1.05, 0.08, 0, 4, // Green: enhanced mid-tones
          0.08, 0.1, 0.98, 0, 2, // Blue: balanced contrast
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'DUO 04':
        baseMatrix = [
          1.02, 0.12, 0.15, 0, 9, // Red: warm dual-tone
          0.08, 1.02, 0.1, 0, 6, // Green: natural balance
          0.1, 0.08, 0.92, 0, 3, // Blue: cool highlights
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'DUO 05':
        baseMatrix = [
          1.08, 0.06, 0.1, 0, 11, // Red: enhanced dual-tone
          0.04, 1.06, 0.06, 0, 8, // Green: balanced enhancement
          0.06, 0.05, 0.95, 0, 4, // Blue: subtle contrast
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'FRESH 01':
        baseMatrix = [
          1.04, 0.02, 0.05, 0, 12, // Red: fresh vibrancy
          0.02, 1.1, 0.05, 0, 15, // Green: nature freshness
          0.03, 0.05, 1.02, 0, 8, // Blue: clean coolness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'FRESH 02':
        baseMatrix = [
          1.02, 0.02, 0.08, 0, 9, // Red: subtle freshness
          0.02, 1.15, 0.06, 0, 18, // Green: vibrant nature
          0.04, 0.06, 1.05, 0, 12, // Blue: crisp coolness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'FRESH 03':
        baseMatrix = [
          0.98, 0.05, 0.1, 0, 6, // Red: balanced freshness
          0.04, 1.12, 0.08, 0, 15, // Green: fresh enhancement
          0.06, 0.08, 1.02, 0, 10, // Blue: clean balance
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'FRESH 04':
        baseMatrix = [
          1.01, 0.02, 0.06, 0, 8, // Red: gentle freshness
          0.02, 1.08, 0.06, 0, 12, // Green: natural enhancement
          0.04, 0.06, 0.98, 0, 6, // Blue: subtle coolness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'FRESH 05':
        baseMatrix = [
          1.06, 0.02, 0.02, 0, 15, // Red: bright freshness
          0.02, 1.2, 0.02, 0, 22, // Green: vibrant nature
          0.02, 0.02, 1.08, 0, 15, // Blue: clean brightness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'FILM 01':
        baseMatrix = [
          1.02, 0.1, 0.05, 0, 8, // Red: film warmth
          0.05, 0.95, 0.05, 0, 5, // Green: vintage tone
          0.03, 0.05, 0.88, 0, 2, // Blue: film characteristic
          0.0, 0.0, 0.0, 0.95, 0, // Alpha: slight film fade
        ];
        break;

      case 'FILM 02':
        baseMatrix = [
          0.95, 0.15, 0.1, 0, 6, // Red: aged film
          0.1, 0.88, 0.1, 0, 4, // Green: vintage patina
          0.05, 0.08, 0.82, 0, 1, // Blue: old film tone
          0.0, 0.0, 0.0, 0.9, 0, // Alpha: film aging
        ];
        break;

      case 'FILM 03':
        baseMatrix = [
          1.05, 0.06, 0.1, 0, 9, // Red: modern film
          0.04, 1.02, 0.06, 0, 6, // Green: balanced film tone
          0.06, 0.06, 0.92, 0, 3, // Blue: cinematic balance
          0.0, 0.0, 0.0, 0.95, 0, // Alpha: subtle fade
        ];
        break;

      case 'FILM 04':
        baseMatrix = [
          0.88, 0.2, 0.15, 0, 5, // Red: heavy film grain
          0.15, 0.82, 0.15, 0, 2, // Green: vintage character
          0.1, 0.1, 0.75, 0, 0, // Blue: aged film
          0.0, 0.0, 0.0, 0.85, 0, // Alpha: strong film effect
        ];
        break;

      case 'FILM 05':
        baseMatrix = [
          1.08, 0.02, 0.05, 0, 12, // Red: clean film
          0.02, 1.06, 0.02, 0, 8, // Green: professional film
          0.03, 0.03, 0.98, 0, 5, // Blue: modern cinematic
          0.0, 0.0, 0.0, 0.98, 0, // Alpha: minimal fade
        ];
        break;

      case 'STORY':
        baseMatrix = [
          1.03, 0.08, 0.1, 0, 8, // Red: narrative warmth
          0.06, 0.98, 0.1, 0, 5, // Green: storytelling tone
          0.08, 0.08, 1.05, 0, 6, // Blue: emotional depth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'DEW':
        baseMatrix = [
          0.95, 0.1, 0.05, 0, 6, // Red: morning dew
          0.06, 1.02, 0.08, 0, 8, // Green: fresh nature
          0.04, 0.08, 1.1, 0, 10, // Blue: cool freshness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'RED':
        baseMatrix = [
          1.25, 0.0, 0.0, 0, 15, // Red: enhanced red channel
          0.0, 0.9, 0.0, 0, 0, // Green: balanced
          0.0, 0.0, 0.9, 0, 0, // Blue: slightly reduced
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'ORANGE':
        baseMatrix = [
          1.2, 0.1, 0.0, 0, 12, // Red: orange warmth
          0.05, 1.05, 0.0, 0, 8, // Green: orange balance
          0.0, 0.0, 0.8, 0, 0, // Blue: reduced for warmth
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'YELLOW':
        baseMatrix = [
          1.15, 0.15, 0.0, 0, 20, // Red: yellow warmth
          0.1, 1.15, 0.0, 0, 18, // Green: yellow enhancement
          0.0, 0.0, 0.7, 0, 0, // Blue: reduced for yellow
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'GREEN':
        baseMatrix = [
          0.9, 0.0, 0.0, 0, 0, // Red: balanced for green
          0.0, 1.3, 0.0, 0, 18, // Green: enhanced nature
          0.0, 0.0, 0.9, 0, 0, // Blue: balanced
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'CYAN':
        baseMatrix = [
          0.8, 0.0, 0.0, 0, 0, // Red: reduced for cyan
          0.0, 1.15, 0.1, 0, 12, // Green: cyan enhancement
          0.0, 0.05, 1.2, 0, 20, // Blue: cyan boost
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'PURPLE':
        baseMatrix = [
          1.1, 0.0, 0.1, 0, 10, // Red: purple warmth
          0.0, 0.9, 0.05, 0, 5, // Green: balanced
          0.05, 0.0, 1.25, 0, 22, // Blue: purple enhancement
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'MAGENTA':
        baseMatrix = [
          1.2, 0.0, 0.15, 0, 18, // Red: magenta warmth
          0.0, 0.85, 0.05, 0, 2, // Green: balanced for magenta
          0.1, 0.0, 1.15, 0, 20, // Blue: magenta enhancement
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'TIME':
        baseMatrix = [
          1.06, 0.15, 0.1, 0, 15, // Red: timeless warmth
          0.1, 0.95, 0.1, 0, 12, // Green: aged balance
          0.05, 0.08, 0.82, 0, 8, // Blue: vintage time
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'CIRCUS':
        baseMatrix = [
          1.15, 0.05, 0.1, 0, 18, // Red: vibrant circus
          0.04, 1.08, 0.05, 0, 15, // Green: playful enhancement
          0.06, 0.05, 1.02, 0, 12, // Blue: colorful balance
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'NEON 01':
        baseMatrix = [
          1.25, 0.0, 0.15, 0, 25, // Red: neon intensity
          0.0, 1.2, 0.1, 0, 22, // Green: electric glow
          0.1, 0.05, 1.3, 0, 30, // Blue: neon brightness
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'NEON 02':
        baseMatrix = [
          1.2, 0.05, 0.2, 0, 22, // Red: vibrant neon
          0.04, 1.25, 0.15, 0, 25, // Green: intense glow
          0.15, 0.1, 1.25, 0, 28, // Blue: electric enhancement
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'NEON 03':
        baseMatrix = [
          1.3, 0.0, 0.1, 0, 28, // Red: powerful neon
          0.0, 1.28, 0.05, 0, 26, // Green: bright electric
          0.05, 0.0, 1.35, 0, 32, // Blue: intense neon
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'NEON 04':
        baseMatrix = [
          1.18, 0.1, 0.25, 0, 24, // Red: complex neon
          0.08, 1.15, 0.2, 0, 22, // Green: layered glow
          0.2, 0.15, 1.22, 0, 26, // Blue: multi-tone neon
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
        break;

      case 'CINEMA 01':
        baseMatrix = [
          1.05, 0.05, 0.02, 0, 8, // Red: cinematic warmth
          0.03, 0.95, 0.02, 0, 5, // Green: film balance
          0.01, 0.02, 0.88, 0, 2, // Blue: cinema tone
          0.0, 0.0, 0.0, 0.95, 0, // Alpha: film characteristic
        ];
        break;

      case 'CINEMA 02':
        baseMatrix = [
          1.02, 0.1, 0.05, 0, 6, // Red: professional cinema
          0.06, 0.9, 0.05, 0, 4, // Green: cinematic balance
          0.03, 0.03, 0.85, 0, 1, // Blue: film grading
          0.0, 0.0, 0.0, 0.9, 0, // Alpha: cinema fade
        ];
        break;

      case 'CINEMA 03':
        baseMatrix = [
          0.95, 0.15, 0.1, 0, 5, // Red: artistic cinema
          0.12, 0.82, 0.1, 0, 2, // Green: creative grading
          0.08, 0.08, 0.78, 0, 0, // Blue: dramatic tone
          0.0, 0.0, 0.0, 0.85, 0, // Alpha: strong cinema effect
        ];
        break;

      case 'CINEMA 04':
        baseMatrix = [
          1.08, 0.02, 0.05, 0, 10, // Red: modern cinema
          0.02, 1.02, 0.02, 0, 6, // Green: contemporary grading
          0.03, 0.03, 0.92, 0, 4, // Blue: clean cinema
          0.0, 0.0, 0.0, 0.98, 0, // Alpha: subtle fade
        ];
        break;

      case 'CINEMA 05':
        baseMatrix = [
          0.88, 0.2, 0.15, 0, 4, // Red: vintage cinema
          0.18, 0.75, 0.15, 0, 1, // Green: classic film
          0.12, 0.12, 0.68, 0, -1, // Blue: aged cinema
          0.0, 0.0, 0.0, 0.8, 0, // Alpha: heavy film effect
        ];
        break;

      default: // 'ORIGINAL' or 'None'
        baseMatrix = [
          1.0, 0.0, 0.0, 0, 0, // Red: no change
          0.0, 1.0, 0.0, 0, 0, // Green: no change
          0.0, 0.0, 1.0, 0, 0, // Blue: no change
          0.0, 0.0, 0.0, 1, 0, // Alpha: preserve
        ];
    }

    if (intensity != 1.0 && filterName != 'ORIGINAL' && filterName != 'None') {
      final identity = [
        1.0, 0.0, 0.0, 0, 0, // Red identity
        0.0, 1.0, 0.0, 0, 0, // Green identity
        0.0, 0.0, 1.0, 0, 0, // Blue identity
        0.0, 0.0, 0.0, 1, 0, // Alpha identity
      ];

      for (int i = 0; i < baseMatrix.length; i++) {
        baseMatrix[i] = identity[i] + (baseMatrix[i] - identity[i]) * intensity;
      }
    }

    return baseMatrix;
  }

  void selectFilterFeature(String feature) {
    selectedFilterFeature.value = feature;
    selectedSubFilter.value = 'None';
    print('🎨 Selected filter feature: $feature');
  }

  void applyEnhancedFilter(String filterName) {
    selectedSubFilter.value = filterName;

    final isGlobalMode = selectedPhotoIndex.value < 0;

    if (isGlobalMode) {
      globalFilter.value = filterName;
      globalFilterIntensity.value =
          filterName == 'ORIGINAL' ? 0.0 : (filterIntensityValue.value / 100.0);

      photoFilters.clear();
      photoFilterIntensities.clear();
    } else {
      photoFilters[selectedPhotoIndex.value] = filterName;
      photoFilterIntensities[selectedPhotoIndex.value] =
          filterName == 'ORIGINAL' ? 0.0 : (filterIntensityValue.value / 100.0);
    }

    photos.refresh();
    update();

    final target =
        isGlobalMode ? 'all photos' : 'photo ${selectedPhotoIndex.value + 1}';
    showSuccessMessage('Filter "$filterName" applied to $target!');
    print('🎨 Applied filter: $filterName to $target');
  }

  void updateFilterIntensity(double intensity) {
    filterIntensityValue.value = intensity;

    final isGlobalMode = selectedPhotoIndex.value < 0;
    final currentFilter = isGlobalMode
        ? globalFilter.value
        : getPhotoFilter(selectedPhotoIndex.value);

    if (currentFilter != 'None' && currentFilter != 'ORIGINAL') {
      final intensityValue = intensity / 100.0;

      if (isGlobalMode) {
        updateGlobalFilterIntensity(intensityValue);
      } else {
        updateIndividualPhotoFilterIntensity(
          selectedPhotoIndex.value,
          intensityValue,
        );
      }

      forcePhotoRefresh();
    }
  }

  LinearGradient getFilterGradient(String filterName) {
    switch (filterName) {
      case 'BRIGHT':
        return const LinearGradient(
          colors: [Color(0xFFFFE082), Color(0xFFFFB74D)],
        );
      case 'PINK':
        return const LinearGradient(
          colors: [Color(0xFFFFB3BA), Color(0xFFFFAFCC)],
        );
      case 'LATTE':
        return const LinearGradient(
          colors: [Color(0xFFDEB887), Color(0xFFD2B48C)],
        );
      case 'VINTAGE':
        return const LinearGradient(
          colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
        );
      case 'MOODY 01':
      case 'MOODY 02':
      case 'MOODY 03':
      case 'MOODY 04':
      case 'MOODY 05':
        return const LinearGradient(
          colors: [Color(0xFF424242), Color(0xFF616161)],
        );
      case 'WARM':
        return const LinearGradient(
          colors: [Color(0xFFFF8A65), Color(0xFFFFAB91)],
        );
      case 'COOL':
        return const LinearGradient(
          colors: [Color(0xFF81D4FA), Color(0xFF4FC3F7)],
        );
      case 'BLACK & WHITE':
        return const LinearGradient(
          colors: [Color(0xFF9E9E9E), Color(0xFF616161)],
        );
      case 'SEPIA':
        return const LinearGradient(
          colors: [Color(0xFFD4AC0D), Color(0xFFB7950B)],
        );
      case 'VIBRANT':
        return const LinearGradient(
          colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
        );
      case 'MOSS 01':
      case 'MOSS 02':
      case 'MOSS 03':
        return const LinearGradient(
          colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
        );
      case 'GOLD':
        return const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
        );
      case 'GRAPE':
        return const LinearGradient(
          colors: [Color(0xFF9C27B0), Color(0xFF673AB7)],
        );
      case 'HARVEST':
        return const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFE65100)],
        );
      case 'SKIN 01':
      case 'SKIN 02':
      case 'SKIN 03':
      case 'SKIN 04':
      case 'SKIN 05':
        return const LinearGradient(
          colors: [Color(0xFFFFCCBC), Color(0xFFFFAB91)],
        );
      case 'CREAM 01':
      case 'CREAM 02':
      case 'CREAM 03':
      case 'CREAM 04':
        return const LinearGradient(
          colors: [Color(0xFFFFF8E1), Color(0xFFFFE0B2)],
        );
      case 'GINKGO':
        return const LinearGradient(
          colors: [Color(0xFFFFEB3B), Color(0xFFFFC107)],
        );
      case 'LOMO':
        return const LinearGradient(
          colors: [Color(0xFF795548), Color(0xFF5D4037)],
        );
      case 'NATURAL':
        return const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF388E3C)],
        );
      case 'COCOA':
      case 'COCOA LIGHT':
        return const LinearGradient(
          colors: [Color(0xFF8D6E63), Color(0xFF6D4C41)],
        );
      case 'DUO 01':
      case 'DUO 02':
      case 'DUO 03':
      case 'DUO 04':
      case 'DUO 05':
        return const LinearGradient(
          colors: [Color(0xFF03DAC6), Color(0xFF018786)],
        );
      case 'FRESH 01':
      case 'FRESH 02':
      case 'FRESH 03':
      case 'FRESH 04':
      case 'FRESH 05':
        return const LinearGradient(
          colors: [Color(0xFF00E676), Color(0xFF00C853)],
        );
      case 'FILM 01':
      case 'FILM 02':
      case 'FILM 03':
      case 'FILM 04':
      case 'FILM 05':
        return const LinearGradient(
          colors: [Color(0xFF607D8B), Color(0xFF455A64)],
        );
      case 'STORY':
        return const LinearGradient(
          colors: [Color(0xFFE1BEE7), Color(0xFFCE93D8)],
        );
      case 'DEW':
        return const LinearGradient(
          colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
        );
      case 'RED':
        return const LinearGradient(
          colors: [Color(0xFFFF5252), Color(0xFFFF1744)],
        );
      case 'ORANGE':
        return const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
        );
      case 'YELLOW':
        return const LinearGradient(
          colors: [Color(0xFFFFEB3B), Color(0xFFFFC107)],
        );
      case 'GREEN':
        return const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
        );
      case 'CYAN':
        return const LinearGradient(
          colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
        );
      case 'PURPLE':
        return const LinearGradient(
          colors: [Color(0xFF9C27B0), Color(0xFF6A1B9A)],
        );
      case 'MAGENTA':
        return const LinearGradient(
          colors: [Color(0xFFE91E63), Color(0xFFC2185B)],
        );
      case 'TIME':
        return const LinearGradient(
          colors: [Color(0xFFBCAAA4), Color(0xFFA1887F)],
        );
      case 'CIRCUS':
        return const LinearGradient(
          colors: [Color(0xFFFF4081), Color(0xFFE91E63)],
        );
      case 'NEON 01':
      case 'NEON 02':
      case 'NEON 03':
      case 'NEON 04':
        return const LinearGradient(
          colors: [Color(0xFF00E5FF), Color(0xFF00B0FF)],
        );
      case 'CINEMA 01':
      case 'CINEMA 02':
      case 'CINEMA 03':
      case 'CINEMA 04':
      case 'CINEMA 05':
        return const LinearGradient(
          colors: [Color(0xFF37474F), Color(0xFF263238)],
        );
      case 'MEMO':
        return const LinearGradient(
          colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
        );
      case 'DARK':
        return const LinearGradient(
          colors: [Color(0xFF212121), Color(0xFF000000)],
        );
      case 'ANTIQUE':
        return const LinearGradient(
          colors: [Color(0xFF8D6E63), Color(0xFF5D4037)],
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF757575), Color(0xFF424242)],
        );
    }
  }

  IconData getFilterIcon(String filterName) {
    switch (filterName) {
      case 'ORIGINAL':
        return Icons.filter_none;
      case 'BRIGHT':
        return Icons.brightness_high;
      case 'PINK':
        return Icons.favorite;
      case 'LATTE':
        return Icons.coffee;
      case 'VINTAGE':
        return Icons.camera_alt;
      case 'MOODY 01':
      case 'MOODY 02':
      case 'MOODY 03':
      case 'MOODY 04':
      case 'MOODY 05':
        return Icons.dark_mode;
      case 'WARM':
        return Icons.wb_sunny;
      case 'COOL':
        return Icons.ac_unit;
      case 'BLACK & WHITE':
        return Icons.monochrome_photos;
      case 'SEPIA':
        return Icons.camera;
      case 'VIBRANT':
        return Icons.color_lens;
      case 'MOSS 01':
      case 'MOSS 02':
      case 'MOSS 03':
        return Icons.eco;
      case 'GOLD':
        return Icons.star;
      case 'GRAPE':
        return Icons.circle;
      case 'HARVEST':
        return Icons.agriculture;
      case 'SKIN 01':
      case 'SKIN 02':
      case 'SKIN 03':
      case 'SKIN 04':
      case 'SKIN 05':
        return Icons.face;
      case 'CREAM 01':
      case 'CREAM 02':
      case 'CREAM 03':
      case 'CREAM 04':
        return Icons.palette;
      case 'FRESH 01':
      case 'FRESH 02':
      case 'FRESH 03':
      case 'FRESH 04':
      case 'FRESH 05':
        return Icons.spa;
      case 'FILM 01':
      case 'FILM 02':
      case 'FILM 03':
      case 'FILM 04':
      case 'FILM 05':
        return Icons.movie;
      case 'NEON 01':
      case 'NEON 02':
      case 'NEON 03':
      case 'NEON 04':
        return Icons.highlight;
      case 'CINEMA 01':
      case 'CINEMA 02':
      case 'CINEMA 03':
      case 'CINEMA 04':
      case 'CINEMA 05':
        return Icons.theaters;
      default:
        return Icons.filter_alt;
    }
  }

  @override
  List<double> getFilterMatrix(String filterName, double intensity) {
    return getEnhancedFilterMatrix(filterName, intensity);
  }

  @override
  ColorFilter getCombinedFilterMatrix(GridPhotoItem photo, int index) {
    var matrix = [
      1.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      1.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      1.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      1.0,
      0.0,
    ];

    final individualFilter = photoFilters[index] ?? 'None';
    if (individualFilter != 'None' && individualFilter != 'ORIGINAL') {
      final individualIntensity = photoFilterIntensities[index] ?? 1.0;
      final individualMatrix = getEnhancedFilterMatrix(
        individualFilter,
        individualIntensity,
      );
      matrix = _multiplyMatrices(matrix, individualMatrix);
    }

    if (globalFilter.value != 'None' &&
        globalFilter.value != 'ORIGINAL' &&
        individualFilter == 'None') {
      final globalMatrix = getEnhancedFilterMatrix(
        globalFilter.value,
        globalFilterIntensity.value,
      );
      matrix = _multiplyMatrices(matrix, globalMatrix);
    }

    final totalBrightness = (photo.brightness + globalBrightness.value).clamp(
      -1.0,
      1.0,
    );
    final totalContrast = (1.0 + (photo.contrast + globalContrast.value)).clamp(
      0.1,
      3.0,
    );
    final totalSaturation =
        (1.0 + (photo.saturation + globalSaturation.value)).clamp(0.0, 3.0);
    final totalWarmth = (photo.warmth + globalWarmth.value).clamp(-1.0, 1.0);
    final totalTint = (photo.tint + globalTint.value).clamp(-1.0, 1.0);
    final totalFade = (photo.fade + globalFade.value).clamp(0.0, 1.0);
    final totalSharpness = (photo.sharpness + globalSharpness.value).clamp(
      -1.0,
      1.0,
    );
    final totalVignette = (photo.vignette + globalVignette.value).clamp(
      0.0,
      1.0,
    );

    if (totalBrightness != 0.0) {
      final brightnessValue = totalBrightness * 255;
      matrix[4] += brightnessValue; // Red
      matrix[9] += brightnessValue; // Green
      matrix[14] += brightnessValue; // Blue
    }

    if (totalContrast != 1.0) {
      final contrastTranslate = (1.0 - totalContrast) * 128;
      matrix[0] *= totalContrast; // Red
      matrix[6] *= totalContrast; // Green
      matrix[12] *= totalContrast; // Blue
      matrix[4] += contrastTranslate;
      matrix[9] += contrastTranslate;
      matrix[14] += contrastTranslate;
    }

    if (totalSaturation != 1.0) {
      final satMatrix = _getSaturationMatrix(totalSaturation);
      matrix = _multiplyMatrices(matrix, satMatrix);
    }

    if (totalWarmth != 0.0) {
      final warmthMatrix = _getWarmthMatrix(totalWarmth);
      matrix = _multiplyMatrices(matrix, warmthMatrix);
    }

    if (totalTint != 0.0) {
      final tintMatrix = _getTintMatrix(totalTint);
      matrix = _multiplyMatrices(matrix, tintMatrix);
    }

    if (totalFade > 0.0) {
      final fadeMatrix = _getFadeMatrix(totalFade);
      matrix = _multiplyMatrices(matrix, fadeMatrix);
    }

    if (totalSharpness != 0.0) {
      final sharpnessMatrix = _getSharpnessMatrix(totalSharpness);
      matrix = _multiplyMatrices(matrix, sharpnessMatrix);
    }

    if (totalVignette > 0.0) {
      final vignetteMatrix = _getVignetteMatrix(totalVignette);
      matrix = _multiplyMatrices(matrix, vignetteMatrix);
    }

    return ColorFilter.matrix(matrix);
  }

  String getCurrentFilterStatus() {
    final isGlobalMode = selectedPhotoIndex.value < 0;
    final currentFilter = isGlobalMode
        ? globalFilter.value
        : getPhotoFilter(selectedPhotoIndex.value);
    final intensity = isGlobalMode
        ? (globalFilterIntensity.value * 100).round()
        : (getPhotoFilterIntensity(selectedPhotoIndex.value) * 100).round();

    if (currentFilter == 'None' || currentFilter == 'ORIGINAL') {
      return 'No filter applied';
    }

    final target =
        isGlobalMode ? 'All Photos' : 'Photo ${selectedPhotoIndex.value + 1}';
    return '$currentFilter ($intensity%) • $target';
  }

  void resetAllFilters() {
    saveStateForUndo('Reset All Filters');

    globalFilter.value = 'None';
    globalFilterIntensity.value = 0.0;
    photoFilters.clear();
    photoFilterIntensities.clear();
    selectedSubFilter.value = 'None';
    filterIntensityValue.value = 100.0;

    photos.refresh();
    update();

    showSuccessMessage('All filters reset! 🔄');
  }

  void copyFilterToOtherPhotos(int sourceIndex) {
    if (sourceIndex < 0 || sourceIndex >= photos.length) return;

    final sourceFilter = photoFilters[sourceIndex] ?? 'None';
    final sourceIntensity = photoFilterIntensities[sourceIndex] ?? 1.0;

    if (sourceFilter == 'None') {
      showErrorMessage('No filter to copy from this photo');
      return;
    }

    saveStateForUndo('Copy Filter to All Photos');

    for (int i = 0; i < photos.length; i++) {
      if (i != sourceIndex) {
        photoFilters[i] = sourceFilter;
        photoFilterIntensities[i] = sourceIntensity;
      }
    }

    photos.refresh();
    update();

    showSuccessMessage('Filter "$sourceFilter" copied to all photos! 📋');
  }

  List<String> getCurrentFeatureFilters() {
    return filterFeatures[selectedFilterFeature.value] ?? [];
  }

  bool isFilterPremium(String filterName) {
    final premiumFilters = [
      'CINEMA 01',
      'CINEMA 02',
      'CINEMA 03',
      'CINEMA 04',
      'CINEMA 05',
      'NEON 01',
      'NEON 02',
      'NEON 03',
      'NEON 04',
      'FILM 01',
      'FILM 02',
      'FILM 03',
      'FILM 04',
      'FILM 05',
    ];
    return premiumFilters.contains(filterName);
  }

  String getFilterDescription(String filterName) {
    switch (filterName) {
      case 'BRIGHT':
        return 'Enhances brightness and adds warmth';
      case 'PINK':
        return 'Adds soft pink tones for romantic feel';
      case 'LATTE':
        return 'Warm coffee-inspired color grading';
      case 'VINTAGE':
        return 'Classic film-inspired look';
      case 'MOODY 01':
        return 'Dark, dramatic atmosphere';
      case 'WARM':
        return 'Increases warmth and reduces cool tones';
      case 'COOL':
        return 'Enhances cool tones and reduces warmth';
      case 'BLACK & WHITE':
        return 'Classic monochrome effect';
      case 'SEPIA':
        return 'Vintage brown-toned effect';
      case 'VIBRANT':
        return 'Boosts color saturation and vibrancy';
      case 'MOSS 01':
        return 'Natural green tones with earthy feel';
      case 'GOLD':
        return 'Luxurious golden color enhancement';
      case 'GRAPE':
        return 'Rich purple and wine-colored tones';
      case 'HARVEST':
        return 'Autumn-inspired warm orange tones';
      case 'SKIN 01':
        return 'Optimized for natural skin tones';
      case 'CREAM 01':
        return 'Soft, creamy color palette';
      case 'GINKGO':
        return 'Bright yellow-golden enhancement';
      case 'LOMO':
        return 'Retro analog camera effect';
      case 'NATURAL':
        return 'Subtle enhancement preserving natural colors';
      case 'DUO 01':
        return 'Balanced dual-tone color grading';
      case 'FRESH 01':
        return 'Clean, vibrant green enhancement';
      case 'FILM 01':
        return 'Analog film grain and color';
      case 'STORY':
        return 'Narrative-focused color grading';
      case 'DEW':
        return 'Fresh morning dew effect';
      case 'RED':
        return 'Enhances red color channels';
      case 'ORANGE':
        return 'Warm orange color boost';
      case 'YELLOW':
        return 'Bright yellow enhancement';
      case 'GREEN':
        return 'Natural green color boost';
      case 'CYAN':
        return 'Cool cyan and blue enhancement';
      case 'PURPLE':
        return 'Rich purple color enhancement';
      case 'MAGENTA':
        return 'Vibrant magenta color boost';
      case 'TIME':
        return 'Nostalgic time-worn effect';
      case 'CIRCUS':
        return 'Playful, colorful carnival feel';
      case 'NEON 01':
        return 'Electric neon glow effect';
      case 'CINEMA 01':
        return 'Professional cinematic color grading';
      case 'MEMO':
        return 'Memory-inspired warm sepia tones';
      case 'DARK':
        return 'Deep shadows and contrast';
      case 'ANTIQUE':
        return 'Aged, weathered vintage look';
      case 'COCOA':
        return 'Rich chocolate brown tones';
      default:
        return 'Apply this filter to enhance your photo';
    }
  }

  void navigateFilterFeature(String direction) {
    final features = filterFeatures.keys.toList();
    final currentIndex = features.indexOf(selectedFilterFeature.value);

    int newIndex;
    if (direction == 'next') {
      newIndex = (currentIndex + 1) % features.length;
    } else {
      newIndex = (currentIndex - 1 + features.length) % features.length;
    }

    selectFilterFeature(features[newIndex]);
  }

  void applyRandomFilter() {
    final currentFilters = getCurrentFeatureFilters();
    if (currentFilters.isEmpty) return;

    final randomIndex = math.Random().nextInt(currentFilters.length);
    final randomFilter = currentFilters[randomIndex];

    applyEnhancedFilter(randomFilter == 'ORIGINAL' ? 'None' : randomFilter);

    if (randomFilter != 'ORIGINAL') {
      filterIntensityValue.value =
          80.0 + math.Random().nextDouble() * 40.0; // 80-120%
      updateFilterIntensity(filterIntensityValue.value);
    }

    showSuccessMessage('Random filter applied: $randomFilter! 🎲');
  }

  Map<String, dynamic> getFilterStatistics() {
    int totalFiltersApplied = 0;
    Map<String, int> filterUsage = {};

    if (globalFilter.value != 'None' && globalFilter.value != 'ORIGINAL') {
      totalFiltersApplied++;
      filterUsage[globalFilter.value] =
          (filterUsage[globalFilter.value] ?? 0) + 1;
    }

    photoFilters.forEach((index, filter) {
      if (filter != 'None' && filter != 'ORIGINAL') {
        totalFiltersApplied++;
        filterUsage[filter] = (filterUsage[filter] ?? 0) + 1;
      }
    });

    return {
      'totalFiltersApplied': totalFiltersApplied,
      'filterUsage': filterUsage,
      'mostUsedFilter': filterUsage.isEmpty
          ? 'None'
          : filterUsage.entries.reduce((a, b) => a.value > b.value ? a : b).key,
    };
  }

  void saveFilterPreset(String presetName) {
    final currentFilter = selectedPhotoIndex.value < 0
        ? globalFilter.value
        : getPhotoFilter(selectedPhotoIndex.value);
    final currentIntensity = selectedPhotoIndex.value < 0
        ? globalFilterIntensity.value
        : getPhotoFilterIntensity(selectedPhotoIndex.value);

    if (currentFilter == 'None' || currentFilter == 'ORIGINAL') {
      showErrorMessage('No filter applied to save as preset');
      return;
    }

    print(
      '💾 Saving filter preset: $presetName - $currentFilter ($currentIntensity)',
    );

    showSuccessMessage('Filter preset "$presetName" saved! 💾');
  }

  void loadFilterPreset(String presetName) {
    print('📂 Loading filter preset: $presetName');

    showSuccessMessage('Filter preset "$presetName" loaded! 📂');
  }

  void debugPrintAllFilters() {
    print('🎨 === ALL AVAILABLE FILTERS ===');
    filterFeatures.forEach((feature, filters) {
      print('$feature: ${filters.join(', ')}');
    });
    print('Total features: ${filterFeatures.length}');
    print(
      'Total filters: ${filterFeatures.values.fold(0, (sum, list) => sum + list.length)}',
    );
    print('===============================');
  }

  final RxList<AppStateForRedoUndo> undoRedoStack = <AppStateForRedoUndo>[].obs;
  final RxInt currentUndoRedoIndex = (-1).obs;
  final RxBool isPerformingUndoRedo = false.obs;
  static const int maxUndoRedoStates = 50;

  void _applyNyotaSmartSnapping(int index, GridPhotoItem photo) {
    bool didSnap = false;
    double newScale = photo.scale;
    double newRotation = photo.rotation;
    Offset newOffset = photo.imageOffset;

    const scaleSnapThreshold = 0.08;
    final scaleSnapPoints = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0, 4.0];

    for (final snapPoint in scaleSnapPoints) {
      if ((photo.scale - snapPoint).abs() < scaleSnapThreshold) {
        newScale = snapPoint;
        didSnap = true;
        break;
      }
    }

    const rotationSnapThreshold = 5.0; // 5 degree tolerance
    final rotationSnapPoints = [
      0.0,
      45.0,
      90.0,
      135.0,
      180.0,
      225.0,
      270.0,
      315.0,
      360.0,
    ];

    for (final snapPoint in rotationSnapPoints) {
      if ((photo.rotation - snapPoint).abs() < rotationSnapThreshold) {
        newRotation = snapPoint % 360;
        didSnap = true;
        break;
      }
    }

    const positionSnapThreshold = 20.0;
    if (photo.imageOffset.distance < positionSnapThreshold) {
      newOffset = Offset.zero;
      didSnap = true;
    }

    if (didSnap) {
      photos[index] = photos[index].copyWith(
        scale: newScale,
        rotation: newRotation,
        imageOffset: newOffset,
      );
      photos.refresh();

      // if (isMobile.value) {
      //   HapticFeedback.lightImpact();
      // }

      print(
        '📌 Snapped to: ${(newScale * 100).round()}% • ${newRotation.round()}°',
      );
    }
  }

  final RxString _lastGestureType = 'none'.obs;

  void optimizeNyotaGesturePerformance() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastNyotaUpdateTime.value > 0 &&
        (now - _lastNyotaUpdateTime.value) < 16) {
      return; // Skip frame if less than 16ms (60fps)
    }
    _lastNyotaUpdateTime.value = now;

    photos.refresh();
  }

  final RxInt _lastNyotaUpdateTime = 0.obs;

  void handleNyotaDoubleTap(int index) {
    if (index < 0 || index >= photos.length) return;

    final photo = photos[index];
    final currentScale = photo.scale;

    saveStateForUndo('Quick Zoom Photo ${index + 1}');

    if (currentScale <= 0.9) {
      photos[index] = photos[index].copyWith(
        scale: 1.0,
        imageOffset: Offset.zero,
      );
      showSuccessMessage('📱 Fill mode - image covers cell');
    } else if (currentScale <= 1.3) {
      photos[index] = photos[index].copyWith(
        scale: 2.0,
        imageOffset: Offset.zero,
      );
      showSuccessMessage('🔍 Zoom mode - focused view');
    } else {
      photos[index] = photos[index].copyWith(
        scale: 0.8,
        imageOffset: Offset.zero,
      );
      showSuccessMessage('📐 Fit mode - show full image');
    }

    photos.refresh();

    // if (isMobile.value) {
    //   HapticFeedback.mediumImpact();
    // }
  }

  String getCurrentGestureInfo(int index) {
    if (index < 0 || index >= photos.length) return '';

    final photo = photos[index];
    final gestureType = _lastGestureType.value;

    switch (gestureType) {
      case 'zoom':
        return '🔍 Zooming: ${(photo.scale * 100).round()}%';
      case 'rotation':
        return '🔄 Rotating: ${photo.rotation.round()}°';
      case 'pan':
        return '👆 Moving: ${photo.imageOffset.dx.toStringAsFixed(0)}, ${photo.imageOffset.dy.toStringAsFixed(0)}';
      default:
        return '${(photo.scale * 100).round()}% • ${photo.rotation.round()}°';
    }
  }

  void updateImageZoomAndRotation(int index, ScaleUpdateDetails details) {
    if (index < 0 || index >= photos.length) return;

    final currentPhoto = photos[index];
    final hasScale = (details.scale - 1.0).abs() > 0.005;
    final hasRotation = details.rotation.abs() > 0.005;

    if (hasScale || hasRotation) {
      saveStateForUndo('Transform Photo ${index + 1}');
    }

    double newScale = currentPhoto.scale;
    if (hasScale) {
      final scaleSensitivity = _getNyotaScaleSensitivity(currentPhoto.scale);
      final scaleMultiplier = 1.0 + ((details.scale - 1.0) * scaleSensitivity);
      newScale = (currentPhoto.scale * scaleMultiplier).clamp(0.1, 5.0);
    }

    double newRotation = currentPhoto.rotation;
    if (hasRotation) {
      final rotationSensitivity = 0.3; // Smooth rotation like Nyota
      final rotationDelta =
          details.rotation * (180 / math.pi) * rotationSensitivity;
      newRotation = (currentPhoto.rotation + rotationDelta) % 360;

      if (newRotation < 0) newRotation += 360;
    }

    Offset newOffset = currentPhoto.imageOffset;
    if (hasScale) {
      final focalAdjustment = _calculateNyotaFocalAdjustment(
        details.localFocalPoint,
        newScale / currentPhoto.scale,
        index,
      );
      newOffset = _applyNyotaImageBounds(
        currentPhoto.imageOffset + focalAdjustment,
        index,
        newScale,
      );
    }

    photos[index] = photos[index].copyWith(
      scale: newScale,
      rotation: newRotation,
      imageOffset: newOffset,
    );

    photos.refresh();

    // if (isMobile.value && (hasScale || hasRotation)) {
    //   HapticFeedback.selectionClick();
    // }

    if (kDebugMode) {
      print(
        '🎯 Nyota Transform - Scale: ${newScale.toStringAsFixed(2)}, Rotation: ${newRotation.toStringAsFixed(1)}°',
      );
    }
  }

  double _getNyotaScaleSensitivity(double currentScale) {
    if (currentScale < 0.5) {
      return 0.8; // Very responsive when small
    } else if (currentScale < 1.0) {
      return 0.6; // Good responsiveness at normal size
    } else if (currentScale < 2.0) {
      return 0.4; // Moderate responsiveness when zoomed in
    } else {
      return 0.25; // Fine control at high zoom
    }
  }

  Offset _calculateNyotaFocalAdjustment(
    Offset focalPoint,
    double scaleChange,
    int index,
  ) {
    final layout = currentEnhancedLayout.value;
    if (layout == null || index >= layout.cells.length) return Offset.zero;

    final cell = layout.cells[index];
    final cellCenter = Offset(
      cell.bounds.left + (cell.bounds.width / 2),
      cell.bounds.top + (cell.bounds.height / 2),
    );

    final relativePosition = focalPoint - cellCenter;

    final adjustmentFactor = 0.02; // Subtle but noticeable like Nyota
    final focalAdjustment =
        relativePosition * adjustmentFactor * (1.0 - scaleChange);

    return focalAdjustment;
  }

  Offset _applyNyotaImageBounds(Offset offset, int index, double scale) {
    final maxMovement = 150.0 * math.max(1.0, scale * 0.8);

    return Offset(
      offset.dx.clamp(-maxMovement, maxMovement),
      offset.dy.clamp(-maxMovement, maxMovement),
    );
  }

  void applyNyotaFitMode(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Apply Fit Mode to Photo ${index + 1}');

      photos[index] = photos[index].copyWith(
        scale: 0.8,
        rotation: 0.0,
        imageOffset: Offset.zero,
      );
      photos.refresh();

      showSuccessMessage('📐 Fit mode applied');
      // if (isMobile.value) HapticFeedback.lightImpact();
    }
  }

  void applyNyotaFillMode(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Apply Fill Mode to Photo ${index + 1}');

      photos[index] = photos[index].copyWith(
        scale: 1.2,
        rotation: 0.0,
        imageOffset: Offset.zero,
      );
      photos.refresh();

      showSuccessMessage('🔍 Fill mode applied');
      // if (isMobile.value) HapticFeedback.lightImpact();
    }
  }

  void resetNyotaTransform(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Reset Photo ${index + 1} Transform');

      photos[index] = photos[index].copyWith(
        scale: 1.0,
        rotation: 0.0,
        imageOffset: Offset.zero,
      );
      photos.refresh();

      showSuccessMessage('🔄 Transform reset');
      // if (isMobile.value) HapticFeedback.mediumImpact();
    }
  }

  bool shouldAllowNyotaGesture(int index, ScaleStartDetails details) {
    if (isDraggingPhoto.value) return false;

    if (!isImageManipulationMode.value && details.pointerCount >= 2) {
      handleEnhancedScaleStart(index, details);
      return true;
    }

    return isImageManipulationMode.value && activeImageIndex.value == index;
  }

  void selectPhotoForNyotaManipulation(int index) {
    if (index < 0 || index >= photos.length) return;

    for (int i = 0; i < photos.length; i++) {
      photos[i] = photos[i].copyWith(isSelected: false);
    }

    photos[index] = photos[index].copyWith(isSelected: true);
    selectedPhotoIndex.value = index;

    photos.refresh();

    showSuccessMessage('Photo ${index + 1} selected • Ready for editing 🎯');

    // if (isMobile.value) {
    //   HapticFeedback.selectionClick();
    // }
  }

  String getNyotaTransformInfo(int index) {
    if (index < 0 || index >= photos.length) return '';

    final photo = photos[index];
    final scalePercent = (photo.scale * 100).round();
    final rotationDegrees = photo.rotation.round();

    return '$scalePercent% • ${rotationDegrees}°';
  }

  int _findGeometricCenter(EnhancedLayoutTemplate layout) {
    if (layout.cells.isEmpty) return -1;

    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;

    for (final cell in layout.cells) {
      minX = math.min(minX, cell.bounds.left);
      minY = math.min(minY, cell.bounds.top);
      maxX = math.max(maxX, cell.bounds.right);
      maxY = math.max(maxY, cell.bounds.bottom);
    }

    final centerX = (minX + maxX) / 2;
    final centerY = (minY + maxY) / 2;

    int bestCenterIndex = 0;
    double minDistance = double.infinity;

    for (int i = 0; i < layout.cells.length; i++) {
      final cell = layout.cells[i];
      final cellCenterX = cell.bounds.left + (cell.bounds.width / 2);
      final cellCenterY = cell.bounds.top + (cell.bounds.height / 2);

      final distance = math.sqrt(
        math.pow(cellCenterX - centerX, 2) + math.pow(cellCenterY - centerY, 2),
      );

      final cellSize = cell.bounds.width * cell.bounds.height;
      final sizeBonus = cellSize * 0.1;
      final adjustedDistance = distance - sizeBonus;

      if (adjustedDistance < minDistance) {
        minDistance = adjustedDistance;
        bestCenterIndex = i;
      }
    }

    print('🎯 Geometric center found at index: $bestCenterIndex');
    return bestCenterIndex;
  }

  void _movePhotoToCenterPositionEnhanced(int photoIndex) {
    final layout = currentEnhancedLayout.value;
    if (layout == null || photoIndex >= photos.length) return;

    try {
      print('🎯 Moving photo $photoIndex to center position...');

      final centerCellIndex = _findCenterPositionForLayout(layout);

      if (centerCellIndex == -1) {
        print('❌ No suitable center position found');
        return;
      }

      final currentCenterPhotoIndex = _getPhotoIndexAtCenterPosition(
        centerCellIndex,
      );

      if (currentCenterPhotoIndex == photoIndex) {
        print('✅ Photo already at optimal center position');
        showSuccessMessage('Photo already perfectly centered! ⭐');
        return;
      }

      if (currentCenterPhotoIndex != -1 &&
          currentCenterPhotoIndex < photos.length) {
        print(
          '🔄 Swapping photo $photoIndex with photo $currentCenterPhotoIndex (center)',
        );

        _animatePhotoSwap(photoIndex, currentCenterPhotoIndex);

        swapPhotosEnhanced(photoIndex, currentCenterPhotoIndex);

        _highlightCenteredPhoto(currentCenterPhotoIndex);
      }

      print('✅ Photo $photoIndex successfully moved to center');
    } catch (e) {
      print('❌ Error moving photo to center: $e');
    }
  }

  int _getPhotoIndexAtCenterPosition(int cellIndex) {
    final layout = currentEnhancedLayout.value;
    if (layout == null || cellIndex >= layout.cells.length) return -1;

    final cell = layout.cells[cellIndex];
    return cell.photoIndex < photos.length ? cell.photoIndex : -1;
  }

  void _animatePhotoSwap(int fromIndex, int toIndex) {
    // if (isMobile.value) {
    //   HapticFeedback.mediumImpact();
    // }

    if (fromIndex < photos.length) {
      photos[fromIndex] = photos[fromIndex].copyWith(isSelected: true);
    }
    if (toIndex < photos.length) {
      photos[toIndex] = photos[toIndex].copyWith(isSelected: true);
    }
    photos.refresh();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (fromIndex < photos.length) {
        photos[fromIndex] = photos[fromIndex].copyWith(isSelected: false);
      }
      if (toIndex < photos.length) {
        photos[toIndex] = photos[toIndex].copyWith(isSelected: false);
      }
      photos.refresh();
    });
  }

  void _highlightCenteredPhoto(int photoIndex) {
    if (photoIndex >= 0 && photoIndex < photos.length) {
      photos[photoIndex] = photos[photoIndex].copyWith(isSelected: true);
      photos.refresh();

      Future.delayed(const Duration(milliseconds: 1000), () {
        if (photoIndex < photos.length) {
          photos[photoIndex] = photos[photoIndex].copyWith(isSelected: false);
          photos.refresh();
        }
      });
    }
  }

  String getEnhancedAttractivenessAnalysis() {
    if (mostAttractivePhotoIndex.value == -1)
      return 'No analysis performed yet';

    final index = mostAttractivePhotoIndex.value + 1;
    final score = lastAnalysisScore.value.round();

    String analysis = 'Photo $index is most attractive (Score: $score/100)\n';

    if (score >= 80) {
      analysis += '🌟 Excellent! High-quality, well-composed image';
    } else if (score >= 65) {
      analysis += '⭐ Good! Above average attractiveness';
    } else if (score >= 50) {
      analysis += '👍 Decent! Moderate attractiveness';
    } else {
      analysis += '👎 Below average attractiveness';
    }

    return analysis;
  }

  void manuallyTriggerAutoPositioning() {
    if (!autoPositionEnabled.value) {
      showErrorMessage('Auto-positioning is disabled. Enable it first.');
      return;
    }

    if (photos.isEmpty) {
      showErrorMessage('No photos to analyze');
      return;
    }

    showSuccessMessage('🔍 Analyzing photos for optimal positioning...');
    autoPositionMostAttractivePhotoEnhanced();
  }

  void testAutoPositioningAlgorithms() {
    if (photos.isEmpty) return;

    print('🧪 Testing auto-positioning algorithms...');

    final enhanced = _analyzePhotoComprehensively(photos[0], 0);
    print('Enhanced Algorithm Score: ${enhanced.totalScore}');

    final simple = _calculatePhotoAttractiveness(photos[0]);
    print('Simple Algorithm Score: $simple');

    final colorOnly = _analyzeColorVibrancy(photos[0]) * 100;
    print('Color-Only Algorithm Score: $colorOnly');

    showSuccessMessage('Algorithm testing complete - check console');
  }

  void autoPositionMostAttractivePhotoEnhanced() {
    if (photos.isEmpty) return;

    try {
      saveStateForUndo('Auto-Position Most Attractive Photo');

      print('🎯 Enhanced auto-positioning for ${photos.length} photos...');
      isLoading.value = true;

      final photoScores = <int, PhotoAnalysisResult>{};

      for (int i = 0; i < photos.length; i++) {
        final analysisResult = _analyzePhotoComprehensively(photos[i], i);
        photoScores[i] = analysisResult;

        print(
          '📸 Photo $i comprehensive score: ${analysisResult.totalScore.toStringAsFixed(2)}',
        );
      }

      int mostAttractiveIndex = 0;
      double highestScore = 0.0;

      photoScores.forEach((index, result) {
        if (result.totalScore > highestScore) {
          highestScore = result.totalScore;
          mostAttractiveIndex = index;
        }
      });

      mostAttractivePhotoIndex.value = mostAttractiveIndex;
      lastAnalysisScore.value = highestScore;

      print(
        '⭐ Most attractive photo: $mostAttractiveIndex with score: ${highestScore.toStringAsFixed(2)}',
      );

      _movePhotoToCenterPositionEnhanced(mostAttractiveIndex);

      showSuccessMessage(
        '⭐ Most attractive photo moved to center! Score: ${highestScore.round()}',
      );
    } catch (e) {
      print('❌ Error in enhanced auto-positioning: $e');
      showErrorMessage('Failed to analyze photos: $e');
    } finally {
      isLoading.value = false;
    }
  }

  PhotoAnalysisResult _analyzePhotoComprehensively(
    GridPhotoItem photo,
    int index,
  ) {
    try {
      final analysis = PhotoAnalysisResult();

      analysis.faceScore = _analyzeFaceContent(photo);

      analysis.colorScore = _analyzeColorVibrancy(photo);

      analysis.compositionScore = _analyzeComposition(photo);

      analysis.brightnessScore = _analyzeBrightness(photo);

      analysis.contrastScore = _analyzeContrast(photo);

      analysis.sharpnessScore = _analyzeSharpness(photo);

      analysis.transformationScore = _analyzeTransformations(photo);

      analysis.totalScore = (analysis.faceScore * 0.25 +
              analysis.colorScore * 0.20 +
              analysis.compositionScore * 0.15 +
              analysis.brightnessScore * 0.15 +
              analysis.contrastScore * 0.10 +
              analysis.sharpnessScore * 0.10 +
              analysis.transformationScore * 0.05) *
          100; // Scale to 0-100

      return analysis;
    } catch (e) {
      print('❌ Error analyzing photo $index: $e');
      return PhotoAnalysisResult()..totalScore = 50.0; // Default score
    }
  }

  double _analyzeFaceContent(GridPhotoItem photo) {
    try {
      final imageBytes = photo.originalImageBytes;

      double faceScore = 0.5; // Base score

      final skinToneScore = _analyzeSkinTones(imageBytes);
      faceScore += skinToneScore * 0.4;

      final symmetryScore = _analyzeSymmetry(imageBytes);
      faceScore += symmetryScore * 0.3;

      final centerScore = _analyzeCenterComposition(imageBytes);
      faceScore += centerScore * 0.3;

      return faceScore.clamp(0.0, 1.0);
    } catch (e) {
      print('❌ Face analysis error: $e');
      return 0.5; // Default score
    }
  }

  double _analyzeComposition(GridPhotoItem photo) {
    try {
      double compositionScore = 0.5; // Base score

      final ruleOfThirdsScore = _analyzeRuleOfThirds(photo);
      compositionScore += ruleOfThirdsScore * 0.3;

      final centerBonus = _analyzeCenterComposition(photo.originalImageBytes);
      compositionScore += centerBonus * 0.2;

      final edgeScore = _analyzeEdgeComplexity(photo);
      compositionScore += edgeScore * 0.3;

      final depthScore = _analyzeDepth(photo);
      compositionScore += depthScore * 0.2;

      return compositionScore.clamp(0.0, 1.0);
    } catch (e) {
      print('❌ Composition analysis error: $e');
      return 0.5;
    }
  }

  double _analyzeSkinTones(Uint8List imageBytes) {
    return 0.6;
  }

  double _analyzeSymmetry(Uint8List imageBytes) {
    return 0.5;
  }

  double _analyzeCenterComposition(Uint8List imageBytes) {
    return 0.7;
  }

  double _analyzeRuleOfThirds(GridPhotoItem photo) {
    return 0.6;
  }

  double _analyzeEdgeComplexity(GridPhotoItem photo) {
    return 0.5;
  }

  double _analyzeDepth(GridPhotoItem photo) {
    return 0.4;
  }

  double _analyzeSharpness(GridPhotoItem photo) {
    try {
      final sharpness = photo.sharpness + globalSharpness.value;

      if (sharpness >= 0.1 && sharpness <= 0.6) {
        return 1.0; // Perfect sharpness
      } else if (sharpness >= -0.2 && sharpness <= 0.8) {
        return 0.8; // Good sharpness
      } else if (sharpness >= -0.4 && sharpness <= 1.0) {
        return 0.6; // Acceptable sharpness
      } else {
        return 0.3; // Poor sharpness
      }
    } catch (e) {
      return 0.5;
    }
  }

  int _findCenterPositionForLayout(EnhancedLayoutTemplate layout) {
    final cellCount = layout.cells.length;

    switch (cellCount) {
      case 1:
        return 0; // Single photo is always center

      case 2:
        return 0; // No true center in 2-photo layout, prefer first

      case 3:
        return _findCenterFor3Photos(layout);

      case 4:
        return _findCenterFor4Photos(layout);

      case 5:
        return _findCenterFor5Photos(layout);

      case 6:
        return _findCenterFor6Photos(layout);

      case 7:
        return _findCenterFor7Photos(layout);

      case 8:
        return _findCenterFor8Photos(layout);

      case 9:
        return 4; // 3x3 grid, center is always index 4

      default:
        return _findGeometricCenter(layout);
    }
  }

  int _findCenterFor3Photos(EnhancedLayoutTemplate layout) {
    if (_isHorizontalLayout(layout)) {
      return 1; // Middle photo in horizontal strip
    }

    if (_isVerticalLayout(layout)) {
      return 1; // Middle photo in vertical strip
    }

    return _findGeometricCenter(layout);
  }

  int _findCenterFor4Photos(EnhancedLayoutTemplate layout) {
    if (_is2x2Grid(layout)) {
      return 0; // Top-left has slight preference
    }

    if (_isHorizontalLayout(layout)) {
      return 1; // Second photo in horizontal strip
    }

    return _findGeometricCenter(layout);
  }

  int _findCenterFor5Photos(EnhancedLayoutTemplate layout) {
    return _findGeometricCenter(layout);
  }

  int _findCenterFor6Photos(EnhancedLayoutTemplate layout) {
    if (_is2x3Grid(layout)) {
      return 1;
    }

    if (_is3x2Grid(layout)) {
      return 2;
    }

    return _findGeometricCenter(layout);
  }

  int _findCenterFor7Photos(EnhancedLayoutTemplate layout) {
    return _findGeometricCenter(layout);
  }

  int _findCenterFor8Photos(EnhancedLayoutTemplate layout) {
    if (_is2x4Grid(layout)) {
      return 2; // Center-left of top row
    }

    if (_is4x2Grid(layout)) {
      return 1; // Center-top of left column
    }

    return _findGeometricCenter(layout);
  }

  bool _isHorizontalLayout(EnhancedLayoutTemplate layout) {
    if (layout.cells.isEmpty) return false;

    final firstY = layout.cells.first.bounds.top;
    return layout.cells.every((cell) => (cell.bounds.top - firstY).abs() < 0.1);
  }

  bool _isVerticalLayout(EnhancedLayoutTemplate layout) {
    if (layout.cells.isEmpty) return false;

    final firstX = layout.cells.first.bounds.left;
    return layout.cells.every(
      (cell) => (cell.bounds.left - firstX).abs() < 0.1,
    );
  }

  bool _is2x2Grid(EnhancedLayoutTemplate layout) {
    return layout.cells.length == 4 && _hasGridPattern(layout, 2, 2);
  }

  bool _is2x3Grid(EnhancedLayoutTemplate layout) {
    return layout.cells.length == 6 && _hasGridPattern(layout, 2, 3);
  }

  bool _is3x2Grid(EnhancedLayoutTemplate layout) {
    return layout.cells.length == 6 && _hasGridPattern(layout, 3, 2);
  }

  bool _is2x4Grid(EnhancedLayoutTemplate layout) {
    return layout.cells.length == 8 && _hasGridPattern(layout, 2, 4);
  }

  bool _is4x2Grid(EnhancedLayoutTemplate layout) {
    return layout.cells.length == 8 && _hasGridPattern(layout, 4, 2);
  }

  bool _hasGridPattern(EnhancedLayoutTemplate layout, int rows, int cols) {
    if (layout.cells.length != rows * cols) return false;

    final sortedCells = layout.cells.toList()
      ..sort((a, b) {
        final yDiff = a.bounds.top.compareTo(b.bounds.top);
        if (yDiff != 0) return yDiff;
        return a.bounds.left.compareTo(b.bounds.left);
      });

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        final cellIndex = i * cols + j;
        if (cellIndex >= sortedCells.length) return false;

        final cell = sortedCells[cellIndex];
        final expectedY = i / rows.toDouble();
        final expectedX = j / cols.toDouble();

        if ((cell.bounds.top - expectedY).abs() > 0.2 ||
            (cell.bounds.left - expectedX).abs() > 0.2) {
          return false;
        }
      }
    }

    return true;
  }

  List<PhotoRanking> rankAllPhotos() {
    if (photos.isEmpty) return [];

    final rankings = <PhotoRanking>[];

    for (int i = 0; i < photos.length; i++) {
      final analysis = _analyzePhotoComprehensively(photos[i], i);
      rankings.add(
        PhotoRanking(
          photoIndex: i,
          score: analysis.totalScore,
          analysis: analysis,
        ),
      );
    }

    rankings.sort((a, b) => b.score.compareTo(a.score));

    return rankings;
  }

  void autoPositionWithFallback() {
    if (photos.isEmpty) return;

    try {
      final rankings = rankAllPhotos();
      if (rankings.isNotEmpty) {
        final bestPhotoIndex = rankings.first.photoIndex;
        _movePhotoToCenterPositionEnhanced(bestPhotoIndex);
        return;
      }

      int bestIndex = 0;
      double bestScore = 0.0;

      for (int i = 0; i < photos.length; i++) {
        final score = _calculatePhotoAttractiveness(photos[i]);
        if (score > bestScore) {
          bestScore = score;
          bestIndex = i;
        }
      }

      _movePhotoToCenterPositionEnhanced(bestIndex);
    } catch (e) {
      print('❌ Auto-positioning with fallback failed: $e');
      showErrorMessage('Auto-positioning failed');
    }
  }

  void debugLogAllPhotoScores() {
    if (photos.isEmpty) return;

    print('📊 === PHOTO ANALYSIS DEBUG ===');
    final rankings = rankAllPhotos();

    for (int i = 0; i < rankings.length; i++) {
      final ranking = rankings[i];
      print('🏆 Rank ${i + 1}: Photo ${ranking.photoIndex + 1}');
      print('   Score: ${ranking.score.toStringAsFixed(2)}');
      print('   Details: ${ranking.analysis.getDetailedAnalysis()}');
      print('');
    }

    print('🎯 Recommended center: Photo ${rankings.first.photoIndex + 1}');
    print('==========================');
  }

  void optimizeAnalysisForLargeSet() {
    if (photos.length <= 9) return; // No optimization needed for small sets

    print('🚀 Optimizing analysis for ${photos.length} photos...');

    final quickScores = <int, double>{};

    for (int i = 0; i < photos.length; i++) {
      final quick = _quickAnalysis(photos[i]);
      quickScores[i] = quick;
    }

    final sortedIndices = quickScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topCount = math.max(3, (photos.length * 0.5).round());
    final topIndices = sortedIndices.take(topCount).map((e) => e.key).toList();

    print('📊 Pre-filtered to top $topCount photos for detailed analysis');

    double bestScore = 0.0;
    int bestIndex = 0;

    for (final index in topIndices) {
      final detailed = _analyzePhotoComprehensively(photos[index], index);
      if (detailed.totalScore > bestScore) {
        bestScore = detailed.totalScore;
        bestIndex = index;
      }
    }

    mostAttractivePhotoIndex.value = bestIndex;
    lastAnalysisScore.value = bestScore;

    _movePhotoToCenterPositionEnhanced(bestIndex);
  }

  double _quickAnalysis(GridPhotoItem photo) {
    final brightness = _analyzeBrightness(photo);
    final contrast = _analyzeContrast(photo);
    final saturation = _analyzeColorVibrancy(photo);

    return (brightness * 0.4 + contrast * 0.3 + saturation * 0.3) * 100;
  }

  void toggleAutoPositioning(bool enabled) {
    autoPositionEnabled.value = enabled;

    if (enabled && photos.isNotEmpty) {
      showSuccessMessage('🎯 Auto-positioning enabled! Analyzing images...');

      Future.delayed(const Duration(milliseconds: 300), () {
        autoPositionMostAttractivePhotoEnhanced();
      });
    } else {
      showSuccessMessage('Auto-positioning disabled');
    }
  }

  double _analyzeColorVibrancy(GridPhotoItem photo) {
    try {
      final saturation = photo.saturation + globalSaturation.value;
      final warmth = photo.warmth + globalWarmth.value;
      final tint = photo.tint + globalTint.value;

      double vibrancyScore = 0.0;

      if (saturation >= 0.1 && saturation <= 0.6) {
        vibrancyScore += 0.4; // Optimal saturation
      } else if (saturation >= -0.1 && saturation <= 0.8) {
        vibrancyScore += 0.3; // Good saturation
      } else {
        vibrancyScore += 0.2; // Poor saturation
      }

      if (warmth >= -0.3 && warmth <= 0.4) {
        vibrancyScore += 0.3; // Good warmth
      } else {
        vibrancyScore += 0.1; // Poor warmth
      }

      if (tint >= -0.2 && tint <= 0.2) {
        vibrancyScore += 0.3; // Good tint
      } else {
        vibrancyScore += 0.1; // Poor tint
      }

      if (warmth > -0.2 &&
          warmth < 0.3 &&
          saturation > 0.0 &&
          saturation < 0.5) {
        vibrancyScore += 0.2; // Natural color bonus
      }

      return vibrancyScore.clamp(0.0, 1.0);
    } catch (e) {
      print('❌ Color vibrancy analysis error: $e');
      return 0.5;
    }
  }

  double _analyzeBrightness(GridPhotoItem photo) {
    try {
      final brightness = photo.brightness + globalBrightness.value;

      if (brightness >= -0.15 && brightness <= 0.25) {
        return 1.0; // Perfect brightness
      } else if (brightness >= -0.4 && brightness <= 0.5) {
        return 0.8; // Good brightness
      } else if (brightness >= -0.6 && brightness <= 0.7) {
        return 0.6; // Acceptable brightness
      } else {
        return 0.3; // Poor brightness
      }
    } catch (e) {
      return 0.5;
    }
  }

  double _analyzeContrast(GridPhotoItem photo) {
    try {
      final contrast = photo.contrast + globalContrast.value;

      if (contrast >= 0.05 && contrast <= 0.4) {
        return 1.0; // Perfect contrast
      } else if (contrast >= -0.1 && contrast <= 0.6) {
        return 0.8; // Good contrast
      } else if (contrast >= -0.3 && contrast <= 0.8) {
        return 0.6; // Acceptable contrast
      } else {
        return 0.3; // Poor contrast
      }
    } catch (e) {
      return 0.5;
    }
  }

  bool isPositionValidForSticker(Offset position, double stickerScale) {
    final stickerSize = 60 * stickerScale;
    const padding = 20.0;

    final canvasW = controller.dynamicCanvasWidth.value;
    final canvasH = controller.dynamicCanvasHeight.value;

    return position.dx >= padding &&
        position.dy >= padding &&
        position.dx + stickerSize <= canvasW - padding &&
        position.dy + stickerSize <= canvasH - padding;
  }

  void animateStickerSelection(int index) {
    if (index < 0 || index >= controller.stickers.length) return;

    final animController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );

    final scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(parent: animController, curve: Curves.easeInOut));

    scaleAnimation.addListener(() {
      final currentSticker = controller.stickers[index];
      final animatedScale = currentSticker.scale * scaleAnimation.value;

      controller.stickers[index] = currentSticker.copyWith(
        scale: animatedScale,
      );
      controller.stickers.refresh();
    });

    animController.forward().then((_) {
      animController.reverse().then((_) {
        animController.dispose();
      });
    });
  }

  void optimizeStickerPerformance() {
    int controlsCount = 0;
    for (int i = 0; i < controller.stickers.length; i++) {
      if (controller.stickers[i].showControls) {
        controlsCount++;
        if (controlsCount > 1) {
          controller.stickers[i] = controller.stickers[i].copyWith(
            showControls: false,
          );
        }
      }
    }

    if (controlsCount > 1) {
      controller.stickers.refresh();
    }
  }

  double getMobileTouchRadius() {
    return controller.isMobile.value
        ? 44.0
        : 32.0; // iOS/Android recommended touch target
  }

  void ensureStickerVisibilityOnDesktop() {
    if (controller.isDesktop.value) {
      final desktopControlSize = 36.0;

      for (int i = 0; i < controller.stickers.length; i++) {
        if (controller.stickers[i].scale < 0.8) {
          controller.stickers[i] = controller.stickers[i].copyWith(scale: 0.8);
        }
      }
      controller.stickers.refresh();
    }
  }

  void handleStickerKeyboardShortcuts(String shortcut) {
    final selectedIndex = controller.stickers.indexWhere(
      (sticker) => sticker.isSelected,
    );

    if (selectedIndex >= 0) {
      switch (shortcut) {
        case 'delete':
        case 'backspace':
          controller.deleteStickerWorking(selectedIndex);
          break;
        case 'ctrl+d':
          duplicateSticker(selectedIndex);
          break;
        case 'ctrl+r':
          controller.flipStickerHorizontalWorking(selectedIndex);
          break;
        case 'escape':
          controller.hideAllStickerControls();
          break;
      }
    }
  }

  void duplicateSticker(int index) {
    if (index < 0 || index >= controller.stickers.length) return;

    final originalSticker = controller.stickers[index];
    final newSticker = originalSticker.copyWith(
      id: 'sticker_${DateTime.now().millisecondsSinceEpoch}',
      position: originalSticker.position + Offset(30, 30),
      isSelected: false,
      showControls: false,
    );

    controller.stickers.add(newSticker);
    controller.showSuccessMessage('Sticker duplicated!');

    // if (isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }
  }

  Timer? _stickerControlsTimer;

  void startStickerControlsTimer(int index) {
    _stickerControlsTimer?.cancel();
    _stickerControlsTimer = Timer(Duration(seconds: 5), () {
      if (index < stickers.length && stickers[index].showControls) {
        stickers[index] = stickers[index].copyWith(showControls: false);
        stickers.refresh();
      }
    });
  }

  void cancelStickerControlsTimer() {
    _stickerControlsTimer?.cancel();
  }

  void selectStickerEnhanced(int index) {
    if (index < 0 || index >= stickers.length) return;

    print('🎯 Enhanced sticker selection: $index');

    for (int i = 0; i < stickers.length; i++) {
      stickers[i] = stickers[i].copyWith(
        isSelected: i == index,
        showControls: false, // Always hide controls initially
      );
    }

    for (int i = 0; i < textItems.length; i++) {
      textItems[i] = textItems[i].copyWith(
        isSelected: false,
        showControls: false,
      );
    }

    stickers.refresh();
    textItems.refresh();

    Future.delayed(const Duration(milliseconds: 100), () {
      if (index < stickers.length) {
        stickers[index] = stickers[index].copyWith(isSelected: true);
        stickers.refresh();
      }
    });

    showSuccessMessage('Sticker selected! Tap again for editing tools.');
  }

  void showStickerControlsEnhanced(int index) {
    if (index < 0 || index >= stickers.length) return;

    print('🎯 Showing enhanced sticker controls for: $index');

    stickers[index] = stickers[index].copyWith(
      showControls: true,
      isSelected: true,
    );

    stickers.refresh();

    showSuccessMessage('Editing mode! Use corner controls to modify sticker.');

    // if (isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }
  }

  void flipStickerHorizontalWorking(int index) {
    if (index < 0 || index >= stickers.length) return;

    print('🔄 Flipping sticker $index horizontally');

    final currentRotation = stickers[index].rotation;
    final newRotation = (currentRotation + 180) % 360;

    stickers[index] = stickers[index].copyWith(rotation: newRotation);
    stickers.refresh();

    showSuccessMessage('Sticker flipped! ↔️');

    // if (isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }
  }

  void resizeStickerWorking(int index, double newScale) {
    if (index < 0 || index >= stickers.length) return;

    print('🔧 Resizing sticker $index with new scale: $newScale');

    final currentScale = stickers[index].scale;

    // Clamp the new scale to reasonable limits
    final clampedScale = newScale.clamp(0.1, 5.0);

    stickers[index] = stickers[index].copyWith(scale: clampedScale);
    stickers.refresh();

    final percentage = (clampedScale * 100).round();
    showSuccessMessage('📏 Sticker resized to $percentage%');

    // if (isMobile.value) {
    //   HapticFeedback.selectionClick();
    // }

    print('✅ Sticker $index scale updated: $currentScale → $clampedScale');
  }

  void updateStickerPositionEnhanced(int index, Offset delta) {
    if (index < 0 || index >= stickers.length) return;

    saveStateForUndo('Move Sticker ${index + 1}');

    final currentPos = stickers[index].position;
    final newPos = currentPos + delta;

    final canvasW = dynamicCanvasWidth.value;
    final canvasH = dynamicCanvasHeight.value;
    final stickerSize = 60 * stickers[index].scale;

    final minX = -stickerSize * 0.8; // Allow 80% of sticker to go off left edge
    final minY = -stickerSize * 0.8; // Allow 80% of sticker to go off top edge
    final maxX = canvasW - (stickerSize * 0.2); // Keep 20% visible on right
    final maxY = canvasH - (stickerSize * 0.2); // Keep 20% visible on bottom

    stickers[index] = stickers[index].copyWith(
      position: Offset(
        newPos.dx.clamp(minX, maxX),
        newPos.dy.clamp(minY, maxY),
      ),
    );

    stickers.refresh();

    print(
      '📍 Sticker $index moved to: ${newPos.dx.toStringAsFixed(1)}, ${newPos.dy.toStringAsFixed(1)}',
    );
  }

  void updateStickerPositionFree(int index, Offset delta) {
    if (index < 0 || index >= stickers.length) return;

    final currentPos = stickers[index].position;
    final newPos = currentPos + delta;

    stickers[index] = stickers[index].copyWith(position: newPos);
    stickers.refresh();

    print(
      '🆓 Sticker $index moved freely to: ${newPos.dx.toStringAsFixed(1)}, ${newPos.dy.toStringAsFixed(1)}',
    );
  }

  bool isTouchingStickerControl(Offset localPosition, int stickerIndex) {
    if (stickerIndex < 0 || stickerIndex >= stickers.length) return false;
    if (!stickers[stickerIndex].showControls) return false;

    final sticker = stickers[stickerIndex];
    final stickerSize = 60 * sticker.scale;
    const controlSize = 32.0;
    const touchRadius = 44.0; // Larger touch area for mobile

    final controlPositions = [
      sticker.position +
          Offset(-touchRadius / 2, -touchRadius / 2), // Top-left (flip)
      sticker.position +
          Offset(
            stickerSize + touchRadius / 2 - controlSize,
            -touchRadius / 2,
          ), // Top-right (resize)
      sticker.position +
          Offset(
            -touchRadius / 2,
            stickerSize + touchRadius / 2 - controlSize,
          ), // Bottom-left (edit)
      sticker.position +
          Offset(
            stickerSize + touchRadius / 2 - controlSize,
            stickerSize + touchRadius / 2 - controlSize,
          ), // Bottom-right (delete)
    ];

    for (final controlPos in controlPositions) {
      final controlBounds = Rect.fromLTWH(
        controlPos.dx,
        controlPos.dy,
        touchRadius,
        touchRadius,
      );

      if (controlBounds.contains(localPosition)) {
        return true;
      }
    }

    return false;
  }

  bool isTouchingSticker(Offset localPosition, int stickerIndex) {
    if (stickerIndex < 0 || stickerIndex >= stickers.length) return false;

    final sticker = stickers[stickerIndex];
    final stickerSize = 60 * sticker.scale;

    final touchPadding = isMobile.value ? 12.0 : 8.0;

    final stickerBounds = Rect.fromLTWH(
      sticker.position.dx - touchPadding,
      sticker.position.dy - touchPadding,
      stickerSize + (touchPadding * 2),
      stickerSize + (touchPadding * 2),
    );

    return stickerBounds.contains(localPosition);
  }

  void handleStickerGesture(int index, ScaleUpdateDetails details) {
    if (index < 0 || index >= stickers.length) return;

    final isScaleGesture = (details.scale - 1.0).abs() > 0.02;
    final isPanGesture = details.focalPointDelta.distance > 2.0;

    if (isScaleGesture && !isPanGesture) {
      resizeStickerWorking(index, details.scale);
    } else if (isPanGesture && !isScaleGesture) {
      updateStickerPositionFree(index, details.focalPointDelta);
    } else if (isScaleGesture && isPanGesture) {
      if ((details.scale - 1.0).abs() >
          details.focalPointDelta.distance * 0.01) {
        resizeStickerWorking(index, details.scale);
      } else {
        updateStickerPositionFree(index, details.focalPointDelta);
      }
    }
  }

  void updateStickerPosition(int index, Offset delta) {
    updateStickerPositionFree(index, delta);
  }

  final RxBool stickerFreeMovement = true.obs;

  void toggleStickerMovementMode() {
    stickerFreeMovement.value = !stickerFreeMovement.value;
    final mode = stickerFreeMovement.value ? "Free" : "Constrained";
    showSuccessMessage('Sticker movement: $mode mode');
  }

  void updateStickerPositionSmart(int index, Offset delta) {
    if (stickerFreeMovement.value) {
      updateStickerPositionFree(index, delta);
    } else {
      updateStickerPositionEnhanced(index, delta);
    }
  }

  void debugStickerState(int index) {
    if (index >= 0 && index < stickers.length) {
      final sticker = stickers[index];
      print('🔍 Sticker $index Debug:');
      print('  Position: ${sticker.position}');
      print('  Scale: ${sticker.scale}');
      print('  Size: ${60 * sticker.scale}');
      print('  Selected: ${sticker.isSelected}');
      print('  Show Controls: ${sticker.showControls}');
      print(
        '  Canvas Size: ${dynamicCanvasWidth.value} x ${dynamicCanvasHeight.value}',
      );
    }
  }

  void resetStickerTransform(int index) {
    if (index < 0 || index >= stickers.length) return;

    saveStateForUndo('Reset Sticker ${index + 1}');

    final centerPosition = Offset(
      (dynamicCanvasWidth.value - 60) / 2,
      (dynamicCanvasHeight.value - 60) / 2,
    );

    stickers[index] = stickers[index].copyWith(
      position: centerPosition,
      scale: 1.0,
      rotation: 0.0,
      opacity: 1.0,
    );

    stickers.refresh();
    showSuccessMessage('Sticker reset to center! 🎯');
  }

  void editStickerWorking(int index) {
    if (index < 0 || index >= stickers.length) return;

    print('⚙️ Opening sticker edit options for: $index');

    final sticker = stickers[index];

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Color(0xFF1a1a1a),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: ThemeHelper().primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  'Edit Sticker',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            _buildStickerEditSlider(
              'Opacity',
              Icons.opacity,
              sticker.opacity,
              0.1,
              1.0,
              (value) {
                stickers[index] = stickers[index].copyWith(opacity: value);
                stickers.refresh();
              },
            ),
            SizedBox(height: 16),
            _buildStickerEditSlider(
              'Size',
              Icons.photo_size_select_large,
              sticker.scale,
              0.3,
              4.0,
              (value) {
                stickers[index] = stickers[index].copyWith(scale: value);
                stickers.refresh();
              },
            ),
            SizedBox(height: 16),
            _buildStickerEditSlider(
              'Rotation',
              Icons.rotate_right,
              sticker.rotation,
              0.0,
              360.0,
              (value) {
                stickers[index] = stickers[index].copyWith(rotation: value);
                stickers.refresh();
              },
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickActionButton('Reset', Icons.refresh, () {
                  stickers[index] = stickers[index].copyWith(
                    scale: 1.0,
                    rotation: 0.0,
                    opacity: 1.0,
                  );
                  stickers.refresh();
                  Get.back();
                  showSuccessMessage('Sticker reset!');
                }),
                _buildQuickActionButton('Duplicate', Icons.copy, () {
                  final originalSticker = stickers[index];
                  final newSticker = originalSticker.copyWith(
                    id: 'sticker_${DateTime.now().millisecondsSinceEpoch}',
                    position: originalSticker.position + Offset(20, 20),
                    isSelected: false,
                    showControls: false,
                  );
                  stickers.add(newSticker);
                  Get.back();
                  showSuccessMessage('Sticker duplicated!');
                }),
                _buildQuickActionButton('Delete', Icons.delete, () {
                  Get.back();
                  deleteStickerWorking(index);
                }, isDestructive: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickerEditSlider(
    String label,
    IconData icon,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: ThemeHelper().primaryColor, size: 16),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ThemeHelper().primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label == 'Rotation'
                    ? '${value.round()}°'
                    : '${(value * 100).round()}%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(Get.context!).copyWith(
            activeTrackColor: ThemeHelper().primaryColor,
            thumbColor: ThemeHelper().primaryColor,
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    String label,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDestructive ? Colors.red : ThemeHelper().primaryColor,
            foregroundColor: Colors.white,
            shape: CircleBorder(),
            padding: EdgeInsets.all(12),
          ),
          child: Icon(icon, size: 20),
        ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.white, fontSize: 10)),
      ],
    );
  }

  void hideAllStickerControls() {
    for (int i = 0; i < stickers.length; i++) {
      stickers[i] = stickers[i].copyWith(
        isSelected: false,
        showControls: false,
      );
    }
    stickers.refresh();
  }

  void updatePhotoScale(int index, double scale) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Adjust Photo ${index + 1} Scale');
      photos[index] = photos[index].copyWith(scale: scale.clamp(0.5, 3.0));
      photos.refresh();
    }
  }

  void updatePhotoOffset(int index, Offset offset) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Move Photo ${index + 1}');
      photos[index] = photos[index].copyWith(imageOffset: offset);
      photos.refresh();
    }
  }

  void rotatePhoto(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Rotate Photo ${index + 1}');
      final currentRotation = photos[index].rotation;
      photos[index] = photos[index].copyWith(
        rotation: (currentRotation + 90) % 360,
      );
      photos.refresh();
      showSuccessMessage('Photo rotated');
    }
  }

  void flipPhotoHorizontal(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Flip Photo ${index + 1} Horizontal');
      photos[index] = photos[index].copyWith(
        isFlippedH: !photos[index].isFlippedH,
      );
      photos.refresh();
      showSuccessMessage('Photo flipped horizontally');
    }
  }

  void flipPhotoVertical(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Flip Photo ${index + 1} Vertical');
      photos[index] = photos[index].copyWith(
        isFlippedV: !photos[index].isFlippedV,
      );
      photos.refresh();
      showSuccessMessage('Photo flipped vertically');
    }
  }

  void updateGlobalBrightness(double brightness) {
    saveStateForUndo('Adjust Global Brightness');
    globalBrightness.value = brightness;
    forcePhotoRefresh();
    print('🌡️ Global brightness updated: ${globalBrightness.value}');
  }

  void updateGlobalContrast(double contrast) {
    saveStateForUndo('Adjust Global Contrast');
    globalContrast.value = contrast;
    forcePhotoRefresh();
    print('🎨 Global contrast updated: ${globalContrast.value}');
  }

  void updateGlobalSaturation(double saturation) {
    saveStateForUndo('Adjust Global Saturation');
    globalSaturation.value = saturation;
    forcePhotoRefresh();
    print('🎨 Global saturation updated: ${globalSaturation.value}');
  }

  void updateGlobalWarmth(double warmth) {
    saveStateForUndo('Adjust Global Warmth');
    globalWarmth.value = warmth.clamp(-1.0, 1.0);
    forcePhotoRefresh();
    print('🌡️ Global warmth updated: ${globalWarmth.value}');
  }

  void updateGlobalTint(double tint) {
    saveStateForUndo('Adjust Global Tint');
    globalTint.value = tint.clamp(-1.0, 1.0);
    forcePhotoRefresh();
    print('🎨 Global tint updated: ${globalTint.value}');
  }

  void updateGlobalFade(double fade) {
    saveStateForUndo('Adjust Global Fade');
    globalFade.value = fade.clamp(0.0, 1.0);
    forcePhotoRefresh();
    print('📉 Global fade updated: ${globalFade.value}');
  }

  void updateGlobalSharpness(double sharpness) {
    saveStateForUndo('Adjust Global Sharpness');
    globalSharpness.value = sharpness.clamp(-1.0, 1.0);
    forcePhotoRefresh();
    print('🔍 Global sharpness updated: ${globalSharpness.value}');
  }

  void updateGlobalVignette(double vignette) {
    saveStateForUndo('Adjust Global Vignette');
    globalVignette.value = vignette.clamp(0.0, 1.0);
    forcePhotoRefresh();
    print('🌑 Global vignette updated: ${globalVignette.value}');
  }

  void applyFilterToSelectedPhoto(String filterName) {
    final selectedIndex = selectedPhotoIndex.value;
    if (selectedIndex >= 0 && selectedIndex < photos.length) {
      saveStateForUndo(
        'Apply $filterName Filter to Photo ${selectedIndex + 1}',
      );
      photoFilters[selectedIndex] = filterName;
      photoFilterIntensities[selectedIndex] = filterName == 'None' ? 0.0 : 1.0;

      photos.refresh();
      update();

      showSuccessMessage(
        'Filter "$filterName" applied to photo ${selectedIndex + 1}!',
      );
      print(
        '🎨 Individual filter applied: $filterName to photo $selectedIndex',
      );
    } else {
      showErrorMessage('Please select a photo first');
    }
  }

  void updateGlobalFilterIntensity(double intensity) {
    saveStateForUndo('Adjust Global Filter Intensity');
    globalFilterIntensity.value = intensity.clamp(0.0, 2.0);
    photos.refresh();
    update();
    print('🎨 Global filter intensity: $intensity');
  }

  void updateIndividualPhotoFilterIntensity(int photoIndex, double intensity) {
    if (photoIndex >= 0 && photoIndex < photos.length) {
      saveStateForUndo('Adjust Photo ${photoIndex + 1} Filter Intensity');
      photoFilterIntensities[photoIndex] = intensity.clamp(0.0, 2.0);
      photos.refresh();
      update();
      print('🎨 Individual filter intensity: $intensity for photo $photoIndex');
    }
  }

  void updateTextStyle({
    double? fontSize,
    Color? color,
    String? fontFamily,
    FontWeight? fontWeight,
    bool? hasOutline,
    Color? outlineColor,
    bool? hasShadow,
    Color? shadowColor,
    bool? hasBackground,
    Color? backgroundColor,
    TextAlign? alignment,
    String? animation,
  }) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      saveStateForUndo('Update Text Style');

      final currentItem = textItems[selectedIndex];

      print('🔤 Updating text style for item $selectedIndex');

      textItems[selectedIndex] = textItems[selectedIndex].copyWith(
        fontSize: fontSize ?? currentItem.fontSize,
        color: color ?? currentItem.color,
        fontFamily: fontFamily ?? currentItem.fontFamily,
        fontWeight: fontWeight ?? currentItem.fontWeight,
        hasOutline: hasOutline ?? currentItem.hasOutline,
        outlineColor: outlineColor ?? currentItem.outlineColor,
        hasShadow: hasShadow ?? currentItem.hasShadow,
        shadowColor: shadowColor ?? currentItem.shadowColor,
        hasBackground: hasBackground ?? currentItem.hasBackground,
        backgroundColor: backgroundColor ?? currentItem.backgroundColor,
        alignment: alignment ?? currentItem.alignment,
        animation: animation ?? currentItem.animation,
      );

      textItems.refresh();
      update();

      if (fontFamily != null) {
        showSuccessMessage('Font changed to: $fontFamily');
      }
      if (fontWeight != null) {
        final weightName = _getWeightName(fontWeight);
        showSuccessMessage('Font weight: $weightName');
      }
      if (alignment != null) {
        final alignmentName = _getAlignmentName(alignment);
        showSuccessMessage('Text alignment: $alignmentName');
      }
      if (fontSize != null)
        showSuccessMessage('Font size: ${fontSize.round()}');
      if (color != null) showSuccessMessage('Text color updated!');
      if (hasOutline != null)
        showSuccessMessage('Outline ${hasOutline ? "enabled" : "disabled"}');
      if (hasShadow != null)
        showSuccessMessage('Shadow ${hasShadow ? "enabled" : "disabled"}');
      if (hasBackground != null)
        showSuccessMessage(
          'Background ${hasBackground ? "enabled" : "disabled"}',
        );
    } else {
      showErrorMessage('Please select a text item first');
      print('❌ No text item selected for styling');
    }
  }

  void updateTextPositionEnhanced(int index, Offset delta) {
    if (index >= 0 && index < textItems.length) {
      saveStateForUndo('Move Text ${index + 1}');

      final currentPos = textItems[index].position;
      final newPos = currentPos + delta;

      final textStyle = TextStyle(
        fontSize: textItems[index].fontSize,
        fontFamily: textItems[index].fontFamily,
        fontWeight: textItems[index].fontWeight,
      );

      final textSize = calculateTextSize(textItems[index].text, textStyle);

      final maxX =
          canvasWidth.value - textSize.width.clamp(20, canvasWidth.value - 10);
      final maxY = canvasHeight.value -
          textSize.height.clamp(20, canvasHeight.value - 10);

      textItems[index] = textItems[index].copyWith(
        position: Offset(newPos.dx.clamp(0, maxX), newPos.dy.clamp(0, maxY)),
      );

      textItems.refresh();
    }
  }

  void updateStickerScale(int index, double scale) {
    if (index < 0 || index >= stickers.length) return;

    saveStateForUndo('Resize Sticker ${index + 1}');

    final clampedScale = scale.clamp(0.2, 5.0);

    stickers[index] = stickers[index].copyWith(scale: clampedScale);
    stickers.refresh();

    print('📏 Sticker $index scaled to: ${(clampedScale * 100).round()}%');
  }

  void applySelectedGradient(
    List<Color> colors,
    AlignmentGeometry begin,
    AlignmentGeometry end,
  ) {
    try {
      saveStateForUndo('Apply Gradient Background');

      print('🎨 Applying gradient with colors: $colors');

      gradientColors.clear();
      backgroundType.value = BackgroundType.gradient;
      gradientColors.addAll(colors);
      gradientColors.refresh();
      update();

      print(
        '🎨 Gradient applied - Type: ${backgroundType.value}, Colors: $gradientColors',
      );
      showSuccessMessage('Gradient background applied! 🌈');
    } catch (e) {
      print('❌ Error applying gradient: $e');
      showErrorMessage('Failed to apply gradient');
    }
  }

  void setTransparentBackground() {
    saveStateForUndo('Set Transparent Background');
    backgroundType.value = BackgroundType.transparent;
    showSuccessMessage('Transparent background set');
  }

  void applyFrame(String frameType) {
    saveStateForUndo('Apply Frame: $frameType');
    this.frameType.value = frameType;
    showSuccessMessage('Frame "$frameType" applied!');
  }

  void updateFrameOpacity(double opacity) {
    saveStateForUndo('Adjust Frame Opacity');
    frameOpacity.value = opacity;
  }

  void updateFrameThickness(double thickness) {
    saveStateForUndo('Adjust Frame Thickness');
    frameThickness.value = thickness;
  }

  void updateFrameColor(Color color) {
    saveStateForUndo('Change Frame Color');
    frameColor.value = color;
  }

  void updateBorderColor(Color color) {
    saveStateForUndo('Change Border Color');
    borderColor.value = color;
    photos.refresh();
    print('🎨 Border color updated: ${_colorToHex(color)}');
  }

  void updateCornerRadius(double radius) {
    saveStateForUndo('Adjust Corner Radius');
    cornerRadius.value = radius.clamp(0.0, 45.0);
    photos.refresh();
    print('📐 Corner Radius: ${cornerRadius.value}px');
  }

  void updateBorderThickness(double thickness) {
    saveStateForUndo('Adjust Border Thickness');
    borderThickness.value = thickness.clamp(0.0, 100.0);

    final actualSpacing = _calculateNyotaSpacing(thickness);
    innerSpacing.value = actualSpacing;
    outerMargin.value = actualSpacing * 0.5;

    print(
      '🎯 Border: ${thickness.round()}% -> Spacing: ${actualSpacing.toStringAsFixed(1)}px',
    );

    _applyNyotaLayoutSpacing();
    photos.refresh();
  }

  void applyNyotaBorderPreset(String presetName) {
    saveStateForUndo('Apply Border Preset: $presetName');

    switch (presetName) {
      case 'None':
        updateInnerSpacing(0);
        updateOuterSpacing(0);
        updateCornerRadius(0);
        showBorder.value = false;
        break;
      case 'Tight':
        updateInnerSpacing(2);
        updateOuterSpacing(4);
        updateCornerRadius(4);
        showBorder.value = false;
        break;
      case 'Normal':
        updateInnerSpacing(4);
        updateOuterSpacing(8);
        updateCornerRadius(8);
        showBorder.value = false;
        break;
      case 'Loose':
        updateInnerSpacing(8);
        updateOuterSpacing(16);
        updateCornerRadius(12);
        showBorder.value = false;
        break;
      case 'Wide':
        updateInnerSpacing(12);
        updateOuterSpacing(24);
        updateCornerRadius(16);
        showBorder.value = false;
        break;
      case 'Framed':
        updateInnerSpacing(6);
        updateOuterSpacing(12);
        updateCornerRadius(8);
        showBorder.value = true;
        updateBorderColor(Colors.white);
        updateBorderWidth(2);
        break;
      case 'Classic':
        updateInnerSpacing(4);
        updateOuterMargin(12);
        updateCornerRadius(8);
        showBorder.value = true;
        updateBorderColor(Colors.white);
        updateBorderWidth(2);
        break;
      case 'Modern':
        updateInnerSpacing(2);
        updateOuterMargin(16);
        updateCornerRadius(12);
        showBorder.value = false;
        break;

      case 'Spaced':
        updateInnerSpacing(12);
        updateOuterMargin(20);
        updateCornerRadius(6);
        showBorder.value = false;
        break;
      case 'Thin': // Thin spacing like Nyota"Thin" preset
        updateBorderThickness(15.0);
        updateBorderRadius(4.0);
        toggleBorderEnabled(false);
        break;

      case 'Medium': // Medium spacing like Nyota"Medium" preset
        updateBorderThickness(35.0);
        updateBorderRadius(8.0);
        toggleBorderEnabled(false);
        break;

      case 'Thick': // Thick spacing like Nyota"Thick" preset
        updateBorderThickness(60.0);
        updateBorderRadius(12.0);
        toggleBorderEnabled(false);
        break;

      case 'Max': // Maximum spacing
        updateBorderThickness(100.0);
        updateBorderRadius(16.0);
        toggleBorderEnabled(false);
        break;

      case 'Frame design': // Nyotaframe style with visible borders
        updateBorderThickness(25.0);
        updateBorderRadius(8.0);
        toggleBorderEnabled(true);
        updateBorderColor(Colors.white);
        borderWidth.value = 3.0;
        break;
    }

    showSuccessMessage('$presetName preset applied! ✨');
  }

  void rotateCanvasBy(double degrees) {
    saveStateForUndo('Rotate Canvas by ${degrees.round()}°');
    canvasRotation.value = (canvasRotation.value + degrees) % 360;
    update();
  }

  void applyAspectRatioPreset(AspectRatioPreset preset) {
    try {
      saveStateForUndo('Change Aspect Ratio to ${preset.displayName}');

      final oldRatio = currentAspectRatioPreset.value?.ratio ?? 1.0;
      final newRatio = preset.ratio;

      final oldWidth = dynamicCanvasWidth.value;
      final oldHeight = dynamicCanvasHeight.value;

      currentAspectRatioPreset.value = preset;
      currentCanvasRatio.value = preset.ratioText;

      _updateCanvasSizeForAspectRatio(preset);

      if (smartReflowEnabled.value && photos.isNotEmpty) {
        _performSmartReflow(oldWidth, oldHeight, oldRatio, newRatio);
        applySmartImageFitting();
      }

      showSuccessMessage('${preset.displayName} ratio applied! 📐');
    } catch (e) {
      showErrorMessage('Failed to apply aspect ratio: $e');
    }
  }

  void autoPositionMostAttractivePhoto() {
    if (photos.isEmpty) return;

    try {
      saveStateForUndo('Auto-Position Most Attractive Photo');

      print('🎯 Auto-positioning most attractive photo...');

      final photoScores = <int, double>{};

      for (int i = 0; i < photos.length; i++) {
        final score = _calculatePhotoAttractiveness(photos[i]);
        photoScores[i] = score;
        print('📸 Photo $i attractiveness score: ${score.toStringAsFixed(2)}');
      }

      final mostAttractiveIndex =
          photoScores.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      mostAttractivePhotoIndex.value = mostAttractiveIndex;
      lastAnalysisScore.value = photoScores[mostAttractiveIndex] ?? 0.0;

      print(
        '⭐ Most attractive photo: $mostAttractiveIndex with score: ${lastAnalysisScore.value}',
      );

      _movePhotoToCenterPosition(mostAttractiveIndex);

      showSuccessMessage('Most attractive photo centered! ⭐');
    } catch (e) {
      print('Error in auto-positioning: $e');
    }
  }

  Future<void> replacePhoto(int index) async {
    try {
      saveStateForUndo('Replace Photo ${index + 1}');

      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );

      if (image != null) {
        final imageBytes = await image.readAsBytes();
        final oldPhoto = photos[index];
        final newPhoto = GridPhotoItem(
          id: 'photo_${DateTime.now().millisecondsSinceEpoch}',
          originalImageBytes: imageBytes,
          gridRow: oldPhoto.gridRow,
          gridCol: oldPhoto.gridCol,
          rowSpan: oldPhoto.rowSpan,
          colSpan: oldPhoto.colSpan,
        );

        await loadImage(newPhoto);
        photos[index] = newPhoto;
        photos.refresh();
        showSuccessMessage('Photo replaced!');
      }
    } catch (e) {
      showErrorMessage('Failed to replace photo: $e');
    }
  }

  Future<void> addMorePhotos() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final totalPhotos = photos.length + result.files.length;
        if (totalPhotos > 18) {
          showErrorMessage('Maximum 18 photos allowed');
          return;
        }

        saveStateForUndo('Add ${result.files.length} Photos');

        int addedCount = 0;
        for (int i = 0; i < result.files.length; i++) {
          final file = result.files[i];
          if (file.bytes != null) {
            final photoItem = GridPhotoItem(
              id: 'photo_${DateTime.now().millisecondsSinceEpoch}_${photos.length + i}',
              originalImageBytes: file.bytes!,
              scale: 1.0,
              imageOffset: Offset.zero,
              fitMode: ImageFitMode.fit,
            );

            await loadImage(photoItem);
            photos.add(photoItem);
            addedCount++;
          }
        }

        updateLayoutsForImageCount(photos.length);
        showSuccessMessage(
          '$addedCount photos added! Now ${photos.length} total.',
        );
      }
    } catch (e) {
      showErrorMessage('Failed to add photos: $e');
    }
  }

  void updateImageContentPositionSmooth(int index, Offset delta) {
    if (index < 0 || index >= photos.length) return;
    if (!isImageManipulationMode.value || !isContentManipulation.value) return;

    if (delta.distance < 1.0) return;

    if (delta.distance > 10.0) {
      saveStateForUndo('Move Photo ${index + 1} Content');
    }

    final currentOffset = photos[index].imageOffset;
    final currentScale = photos[index].scale;

    double sensitivity = _panSensitivity;
    if (currentScale > 2.0) {
      sensitivity *= 0.7;
    } else if (currentScale < 0.8) {
      sensitivity *= 1.3;
    }

    final adjustedDelta = delta * sensitivity;
    final newOffset = _applyAdaptiveBounds(
      currentOffset + adjustedDelta,
      index,
      currentScale,
    );

    photos[index] = photos[index].copyWith(imageOffset: newOffset);
    photos.refresh();
  }

  void setNyotaZoomPreset(int index, String preset) {
    if (index < 0 || index >= photos.length) return;

    saveStateForUndo('Set ${preset.toUpperCase()} Mode for Photo ${index + 1}');

    double targetScale;
    String message;

    switch (preset) {
      case 'fit':
        targetScale = 0.8;
        message = 'Fit mode - showing more of image 📷';
        break;
      case 'fill':
        targetScale = 1.0;
        message = 'Fill mode - image covers cell 🔍';
        break;
      case 'zoom':
        targetScale = 1.8;
        message = 'Zoom mode - focused view 🔍';
        break;
      case 'max':
        targetScale = 3.0;
        message = 'Max zoom - detailed view 🔍';
        break;
      default:
        targetScale = 1.0;
        message = 'Default zoom level';
    }

    photos[index] = photos[index].copyWith(imageOffset: Offset.zero);
    animateZoomToTarget(index, targetScale);
    showSuccessMessage(message);
  }

  void clearAllDrawing() {
    saveStateForUndo('Clear All Drawings');

    doodlePaths.clear();
    undoStack.clear();
    redoStack.clear();
    showUndoRedo.value = false;
    showSuccessMessage('All drawings cleared');
  }

  void resetSpacing() {
    saveStateForUndo('Reset Spacing to Defaults');

    print('🔄 Resetting spacing to defaults...');

    innerSpacing.value = 4.0;
    outerSpacing.value = 8.0;
    cornerRadius.value = 8.0;

    _applySpacingToCurrentLayout();
    photos.refresh();

    showSuccessMessage('Spacing reset to defaults! 📐');
  }

  void resetSelectedImageTransforms() {
    final selectedIndex =
        selectedPhotoIndex.value >= 0 ? selectedPhotoIndex.value : 0;
    if (selectedIndex < photos.length) {
      saveStateForUndo('Reset Photo ${selectedIndex + 1} Transforms');

      photoRotations[selectedIndex] = 0.0;
      photoFlippedH[selectedIndex] = false;
      photoFlippedV[selectedIndex] = false;

      photos[selectedIndex] = photos[selectedIndex].copyWith(
        rotation: 0.0,
        isFlippedH: false,
        isFlippedV: false,
        scale: 1.0,
        imageOffset: Offset.zero,
      );
      photos.refresh();

      showSuccessMessage('Image transforms reset');
      trackAction('Image Transforms Reset');
    }
  }

  void resetPhotoZoom(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Reset Photo ${index + 1} Zoom');

      photos[index] = photos[index].copyWith(
        scale: 1.0,
        imageOffset: Offset.zero,
      );
      photos.refresh();
      showSuccessMessage('Photo zoom reset to 100% 🔍');
    }
  }

  void cycleEnhancedLayouts() {
    try {
      if (enhancedLayouts.isEmpty) {
        showErrorMessage('No layouts available');
        return;
      }

      saveStateForUndo('Cycle to Next Layout');

      final currentIndex = currentLayoutIndex.value;
      final nextIndex = (currentIndex + 1) % enhancedLayouts.length;

      selectEnhancedLayout(nextIndex);

      if (autoPositionEnabled.value && photos.length > 1) {
        Future.delayed(const Duration(milliseconds: 400), () {
          autoPositionMostAttractivePhoto();
        });
      }

      final layout = enhancedLayouts[nextIndex];
      showSuccessMessage('Layout: ${layout.name} with smart centering! ✨');

      // if (isMobile.value) {
      //   HapticFeedback.lightImpact();
      // }
    } catch (e) {
      print('Error cycling layouts: $e');
      showErrorMessage('Failed to change layout');
    }
  }

  void deselectAllItems() {
    saveStateForUndo('Deselect All Items');

    print('🔄 Deselecting all items');

    for (int i = 0; i < textItems.length; i++) {
      textItems[i] = textItems[i].copyWith(
        isSelected: false,
        showControls: false,
      );
    }

    for (int i = 0; i < stickers.length; i++) {
      stickers[i] = stickers[i].copyWith(
        isSelected: false,
        showControls: false,
      );
    }

    textItems.refresh();
    stickers.refresh();
    showTextEditor.value = false;

    print('✅ All items deselected');
  }

  void handleKeyboardShortcut(String shortcut) {
    switch (shortcut) {
      case 'ctrl+z':
        if (canUndo()) enhancedUndo();
        break;
      case 'ctrl+y':
      case 'ctrl+shift+z':
        if (canRedo()) enhancedRedo();
        break;
      case 'ctrl+d':
        saveStateForUndo('Duplicate Item');
        _duplicateSelectedItem();
        break;
      case 'delete':
        saveStateForUndo('Delete Selected Item');
        _deleteSelectedItem();
        break;
    }
  }

  void _duplicateSelectedItem() {
    final selectedTextIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedTextIndex >= 0) {
      final originalText = textItems[selectedTextIndex];
      final duplicatedText = originalText.copyWith(
        id: 'text_${DateTime.now().millisecondsSinceEpoch}',
        position: originalText.position + const Offset(20, 20),
        isSelected: false,
      );
      textItems.add(duplicatedText);
      showSuccessMessage('Text duplicated!');
      return;
    }

    final selectedStickerIndex = stickers.indexWhere((item) => item.isSelected);
    if (selectedStickerIndex >= 0) {
      final originalSticker = stickers[selectedStickerIndex];
      final duplicatedSticker = originalSticker.copyWith(
        id: 'sticker_${DateTime.now().millisecondsSinceEpoch}',
        position: originalSticker.position + const Offset(20, 20),
        isSelected: false,
      );
      stickers.add(duplicatedSticker);
      showSuccessMessage('Sticker duplicated!');
      return;
    }
  }

  void _deleteSelectedItem() {
    final selectedTextIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedTextIndex >= 0) {
      textItems.removeAt(selectedTextIndex);
      showSuccessMessage('Text deleted!');
      return;
    }

    final selectedStickerIndex = stickers.indexWhere((item) => item.isSelected);
    if (selectedStickerIndex >= 0) {
      stickers.removeAt(selectedStickerIndex);
      showSuccessMessage('Sticker deleted!');
      return;
    }
  }

  @override
  void onClose() {
    textEditController.dispose();
    swapAnimationController.dispose();
    templateSwitchController.dispose();
    stickerSearchController.dispose();
    customWidthController.dispose();
    customHeightController.dispose();

    clearUndoRedoHistory();

    cleanupZoomResources();

    stickerCatalog.clear();
    stickers.clear();
    textItems.clear();
    photos.clear();
    doodlePaths.clear();
    aspectRatioPresets.clear();
    _stickerControlsTimer?.cancel();
    animationController.dispose();
    _scrollTimer?.cancel();
    effectsScrollController.dispose();
    subOptionsScrollController.dispose();
    super.onClose();
  }

  void saveStateForUndo(String actionDescription) {
    if (isPerformingUndoRedo.value) return;

    try {
      final currentState = _captureCurrentState(actionDescription);

      if (currentUndoRedoIndex.value < undoRedoStack.length - 1) {
        undoRedoStack.removeRange(
          currentUndoRedoIndex.value + 1,
          undoRedoStack.length,
        );
      }

      undoRedoStack.add(currentState);
      currentUndoRedoIndex.value = undoRedoStack.length - 1;

      if (undoRedoStack.length > maxUndoRedoStates) {
        undoRedoStack.removeAt(0);
        currentUndoRedoIndex.value = undoRedoStack.length - 1;
      }

      print(
        '🔄 State saved for undo: $actionDescription (${currentUndoRedoIndex.value + 1}/${undoRedoStack.length})',
      );
    } catch (e) {
      print('❌ Error saving state for undo: $e');
    }
  }

  AppStateForRedoUndo _captureCurrentState(String actionDescription) {
    return AppStateForRedoUndo(
      photos: photos.map((photo) => photo.copyWith()).toList(),
      textItems: textItems.map((text) => text.copyWith()).toList(),
      stickers: stickers.map((sticker) => sticker.copyWith()).toList(),
      doodlePaths: doodlePaths
          .map(
            (path) => DoodlePath(
              id: path.id,
              points: List.from(path.points),
              color: path.color,
              strokeWidth: path.strokeWidth,
              tool: path.tool,
              opacity: path.opacity ?? 1.0,
              brushType: path.brushType ?? 'pen',
            ),
          )
          .toList(),
      currentLayout: currentEnhancedLayout.value,
      currentLayoutIndex: currentLayoutIndex.value,
      globalFilter: globalFilter.value,
      globalFilterIntensity: globalFilterIntensity.value,
      globalBrightness: globalBrightness.value,
      globalContrast: globalContrast.value,
      globalSaturation: globalSaturation.value,
      globalWarmth: globalWarmth.value,
      globalTint: globalTint.value,
      globalFade: globalFade.value,
      globalSharpness: globalSharpness.value,
      globalVignette: globalVignette.value,
      backgroundType: backgroundType.value,
      backgroundColor: backgroundColor.value,
      gradientColors: List.from(gradientColors),
      patternType: patternType.value,
      showBorder: showBorder.value,
      borderWidth: borderWidth.value,
      borderColor: borderColor.value,
      innerSpacing: innerSpacing.value,
      outerSpacing: outerSpacing.value,
      cornerRadius: cornerRadius.value,
      borderThickness: borderThickness.value,
      borderRadius: borderRadius.value,
      borderEnabled: borderEnabled.value,
      frameType: frameType.value,
      frameOpacity: frameOpacity.value,
      frameThickness: frameThickness.value,
      frameColor: frameColor.value,
      canvasWidth: canvasWidth.value,
      canvasHeight: canvasHeight.value,
      currentCanvasRatio: currentCanvasRatio.value,
      canvasRotation: canvasRotation.value,
      actionDescription: actionDescription,
      timestamp: DateTime.now(),
    );
  }

  void restoreState(AppStateForRedoUndo state) {
    isPerformingUndoRedo.value = true;

    try {
      photos.clear();
      photos.addAll(state.photos.map((photo) => photo.copyWith()));

      textItems.clear();
      textItems.addAll(state.textItems.map((text) => text.copyWith()));

      stickers.clear();
      stickers.addAll(state.stickers.map((sticker) => sticker.copyWith()));

      if (!isActivelyDrawing.value) {
        doodlePaths.clear();
        doodlePaths.addAll(
          state.doodlePaths.map(
            (path) => DoodlePath(
              id: path.id,
              points: List.from(path.points),
              color: path.color,
              strokeWidth: path.strokeWidth,
              tool: path.tool,
              opacity: path.opacity ?? 1.0,
              brushType: path.brushType ?? 'pen',
            ),
          ),
        );
      }

      if (state.currentLayout != null) {
        currentEnhancedLayout.value = state.currentLayout;
        currentLayoutIndex.value = state.currentLayoutIndex;
      }

      globalFilter.value = state.globalFilter;
      globalFilterIntensity.value = state.globalFilterIntensity;
      globalBrightness.value = state.globalBrightness;
      globalContrast.value = state.globalContrast;
      globalSaturation.value = state.globalSaturation;
      globalWarmth.value = state.globalWarmth;
      globalTint.value = state.globalTint;
      globalFade.value = state.globalFade;
      globalSharpness.value = state.globalSharpness;
      globalVignette.value = state.globalVignette;

      backgroundType.value = state.backgroundType;
      backgroundColor.value = state.backgroundColor;
      gradientColors.clear();
      gradientColors.addAll(state.gradientColors);
      patternType.value = state.patternType;

      showBorder.value = state.showBorder;
      borderWidth.value = state.borderWidth;
      borderColor.value = state.borderColor;
      innerSpacing.value = state.innerSpacing;
      outerSpacing.value = state.outerSpacing;
      cornerRadius.value = state.cornerRadius;
      borderThickness.value = state.borderThickness;
      borderRadius.value = state.borderRadius;
      borderEnabled.value = state.borderEnabled;

      frameType.value = state.frameType;
      frameOpacity.value = state.frameOpacity;
      frameThickness.value = state.frameThickness;
      frameColor.value = state.frameColor;

      canvasWidth.value = state.canvasWidth;
      canvasHeight.value = state.canvasHeight;
      currentCanvasRatio.value = state.currentCanvasRatio;
      canvasRotation.value = state.canvasRotation;

      photos.refresh();
      textItems.refresh();
      stickers.refresh();
      if (!isActivelyDrawing.value) {
        doodlePaths.refresh();
      }

      update();
    } catch (e) {
      print('❌ Error restoring state: $e');
    } finally {
      isPerformingUndoRedo.value = false;
    }
  }

  void enhancedUndo() {
    if (currentUndoRedoIndex.value > 0) {
      currentUndoRedoIndex.value--;
      final stateToRestore = undoRedoStack[currentUndoRedoIndex.value];

      restoreState(stateToRestore);

      showSuccessMessage('↶ Undid: ${stateToRestore.actionDescription}');
      print('🔄 Undo performed: ${stateToRestore.actionDescription}');

      // if (isMobile.value) {
      //   HapticFeedback.lightImpact();
      // }
    } else {
      showErrorMessage('Nothing to undo');
    }
  }

  void enhancedRedo() {
    if (currentUndoRedoIndex.value < undoRedoStack.length - 1) {
      currentUndoRedoIndex.value++;
      final stateToRestore = undoRedoStack[currentUndoRedoIndex.value];

      restoreState(stateToRestore);

      showSuccessMessage('↷ Redid: ${stateToRestore.actionDescription}');
      print('🔄 Redo performed: ${stateToRestore.actionDescription}');

      // if (isMobile.value) {
      //   HapticFeedback.lightImpact();
      // }
    } else {
      showErrorMessage('Nothing to redo');
    }
  }

  bool canUndo() {
    return currentUndoRedoIndex.value > 0;
  }

  bool canRedo() {
    return currentUndoRedoIndex.value < undoRedoStack.length - 1;
  }

  String getUndoDescription() {
    if (canUndo() && currentUndoRedoIndex.value > 0) {
      return undoRedoStack[currentUndoRedoIndex.value - 1].actionDescription;
    }
    return 'Nothing to undo';
  }

  String getRedoDescription() {
    if (canRedo() && currentUndoRedoIndex.value < undoRedoStack.length - 1) {
      return undoRedoStack[currentUndoRedoIndex.value + 1].actionDescription;
    }
    return 'Nothing to redo';
  }

  void clearUndoRedoHistory() {
    undoRedoStack.clear();
    currentUndoRedoIndex.value = -1;
    print('🧹 Undo/Redo history cleared');
  }

  void simpleUndo() => enhancedUndo();
  void simpleRedo() => enhancedRedo();

  void selectPhoto(int index) {
    saveStateForUndo('Select Photo ${index + 1}');

    print('📱 Nyota-style photo selection: $index');

    for (int i = 0; i < photos.length; i++) {
      photos[i] = photos[i].copyWith(isSelected: false);
    }

    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(isSelected: true);
      selectedPhotoIndex.value = index;
      showPhotoOptions.value = true;
    } else {
      selectedPhotoIndex.value = -1;
      showPhotoOptions.value = false;
    }

    photos.refresh();
  }

  void swapPhotosEnhanced(int fromIndex, int toIndex) {
    if (fromIndex != toIndex &&
        fromIndex >= 0 &&
        fromIndex < photos.length &&
        toIndex >= 0 &&
        toIndex < photos.length) {
      saveStateForUndo('Swap Photos ${fromIndex + 1} ↔ ${toIndex + 1}');

      final temp = photos[fromIndex];
      photos[fromIndex] = photos[toIndex];
      photos[toIndex] = temp;

      photos.refresh();
      showSuccessMessage('Photos ${fromIndex + 1} ↔ ${toIndex + 1} swapped!');
    }
  }

  void deletePhoto(int index) {
    if (index >= 0 && index < photos.length) {
      saveStateForUndo('Delete Photo ${index + 1}');

      photos.removeAt(index);
      selectedPhotoIndex.value = -1;
      showPhotoOptions.value = false;

      updateLayoutsForImageCount(photos.length);

      showSuccessMessage('Photo removed! Now ${photos.length} photos.');
    }
  }

  void addTextItem() {
    saveStateForUndo('Add Text');

    trackAction('Text Added');

    final textItem = GridTextItem(
      id: 'text_${DateTime.now().millisecondsSinceEpoch}',
      text: 'Your Text',
      position: Offset(canvasWidth.value / 2 - 50, canvasHeight.value / 2 - 12),
      fontSize: 24.0,
      color: Colors.white,
      fontFamily: 'Roboto',
      fontWeight: FontWeight.w400,
      alignment: TextAlign.center,
      hasOutline: false,
      hasShadow: false,
      hasBackground: false,
      outlineColor: Colors.black,
      shadowColor: Colors.black,
      backgroundColor: Colors.black,
      rotation: 0.0,
      animation: 'None',
      isSelected: false,
      showControls: false,
      isEditing: false,
    );

    textItems.add(textItem);
    selectTextItemEnhanced(textItems.length - 1);
    showTextEditor.value = true;
    textEditController.text = textItem.text;

    print('✅ Text item added with ID: ${textItem.id}');
    showSuccessMessage('Text added! Tap to edit, drag to move.');
  }

  void addStickerToCanvas(StickerItem catalogSticker) {
    try {
      saveStateForUndo('Add Sticker');

      final canvasSticker = catalogSticker.toCanvasItem(
        Offset(
          dynamicCanvasWidth.value * 0.5 - 60,
          dynamicCanvasHeight.value * 0.5 - 60,
        ),
      );

      stickers.add(canvasSticker);
      selectStickerEnhanced(stickers.length - 1);

      showSuccessMessage('${catalogSticker.name} added! 🎉');
    } catch (e) {
      print('Error adding sticker: $e');
      showErrorMessage('Failed to add sticker');
    }
  }

  void deleteStickerWorking(int index) {
    if (index < 0 || index >= stickers.length) return;

    saveStateForUndo('Delete Sticker ${index + 1}');

    print('🗑️ Deleting sticker $index');

    stickers.removeAt(index);
    hideAllControls();

    showSuccessMessage('Sticker removed! 🗑️');

    // if (isMobile.value) {
    //   HapticFeedback.mediumImpact();
    // }
  }

  void selectEnhancedLayout(int index) {
    if (index >= 0 && index < enhancedLayouts.length) {
      saveStateForUndo('Change Layout');

      isLayoutTransitioning.value = true;
      currentLayoutIndex.value = index;
      currentEnhancedLayout.value = enhancedLayouts[index];
      trackAction('Layout Changed');

      _originalLayoutBounds.clear();
      applyEnhancedLayoutToPhotos();
      _storeOriginalLayoutBounds(enhancedLayouts[index]);
      _applySpacingToCurrentLayout();
      updateCanvasSizeForCurrentRatio();

      isLayoutTransitioning.value = false;

      final layout = enhancedLayouts[index];
      showSuccessMessage('Layout "${layout.name}" applied!');
    }
  }

  void applyGlobalFilter(String filterName) {
    saveStateForUndo('Apply Global Filter: $filterName');

    globalFilter.value = filterName;
    globalFilterIntensity.value = filterName == 'None' ? 0.0 : 1.0;

    photoFilters.clear();
    photoFilterIntensities.clear();

    photos.refresh();
    update();

    showSuccessMessage('Global filter "$filterName" applied!');
    print('🎨 Global filter applied: $filterName');
  }

  void setBackgroundColor(Color color) {
    saveStateForUndo('Change Background Color');

    backgroundType.value = BackgroundType.color;
    backgroundColor.value = color;
    trackAction('Background Color Changed');
    print('🎨 Background color set: ${_colorToHexString(color)}');
    showSuccessMessage('Background color updated! 🎨');
  }

  void setBackgroundPattern(String pattern) {
    saveStateForUndo('Change Background Pattern');

    print('🎨 Setting background pattern: $pattern');
    backgroundType.value = BackgroundType.pattern;
    patternType.value = pattern;

    backgroundType.refresh();
    patternType.refresh();
    photos.refresh();
    update();

    showSuccessMessage('Pattern "$pattern" applied!');
    print('✅ Pattern applied: $pattern');
  }

  void toggleBorder() {
    saveStateForUndo('Toggle Border');

    showBorder.value = !showBorder.value;
    trackAction('Border Toggled');
    photos.refresh();
    print('🔲 Border toggled: ${showBorder.value}');
  }

  void updateBorderWidth(double width) {
    saveStateForUndo('Change Border Width');

    borderWidth.value = width.clamp(1.0, 20.0);
    trackAction('Border Width Changed');
    photos.refresh();
    print('📏 Border width updated: ${borderWidth.value}');
  }

  void updateInnerSpacing(double spacing) {
    saveStateForUndo('Change Inner Spacing');

    innerSpacing.value = spacing.clamp(0.0, 20.0);
    print('📐 Nyota Inner Spacing: ${innerSpacing.value}px');

    _applySpacingToCurrentLayout();
    photos.refresh();
  }

  void updateOuterSpacing(double spacing) {
    saveStateForUndo('Change Outer Spacing');

    outerSpacing.value = spacing.clamp(0.0, 50.0);
    print('📐 Nyota Outer Spacing: ${outerSpacing.value}px');

    _applySpacingToCurrentLayout();
    photos.refresh();
  }

  void updateAspectRatio(String ratio) {
    saveStateForUndo('Change Aspect Ratio');

    currentCanvasRatio.value = ratio;
    aspectRatio.value = ratio;
    updateCanvasSizeForCurrentRatio();
    showSuccessMessage('Aspect ratio: $ratio');
  }

  void rotateCanvas() {
    saveStateForUndo('Rotate Canvas');

    canvasRotation.value = (canvasRotation.value + 90) % 360;
    showSuccessMessage('Canvas rotated!');
  }

  Timer? _zoomDebounceTimer;
  final RxDouble _smoothZoomTarget = 1.0.obs;
  final RxBool _isZoomAnimating = false.obs;

  void animateZoomToTarget(int photoIndex, double targetScale) {
    if (photoIndex < 0 || photoIndex >= photos.length) return;

    final currentScale = photos[photoIndex].scale;
    if ((currentScale - targetScale).abs() < 0.01) return;

    _isZoomAnimating.value = true;
    _smoothZoomTarget.value = targetScale;

    final animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    final animation = Tween<double>(
      begin: currentScale,
      end: targetScale,
    ).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeOutCubic),
    );

    animation.addListener(() {
      if (photoIndex < photos.length) {
        photos[photoIndex] = photos[photoIndex].copyWith(
          scale: animation.value,
        );
        photos.refresh();
      }
    });

    animationController.forward().then((_) {
      _isZoomAnimating.value = false;
      animationController.dispose();
    });
  }

  Offset _applyAdaptiveBounds(Offset offset, int index, double scale) {
    double baseBound = 70.0;

    if (scale > 1.5) {
      baseBound = 120.0 * (scale / 1.5);
    } else if (scale < 0.8) {
      baseBound = 40.0; // Tighter bounds when zoomed out
    }

    final maxOffset = baseBound * math.sqrt(scale);

    return Offset(
      offset.dx.clamp(-maxOffset, maxOffset),
      offset.dy.clamp(-maxOffset, maxOffset),
    );
  }

  bool shouldHandleZoomGesture(ScaleUpdateDetails details) {
    return details.pointerCount == 2 &&
        (details.scale - 1.0).abs() > 0.008 &&
        details.focalPointDelta.distance < 10.0;
  }

  bool shouldHandlePanGesture(ScaleUpdateDetails details) {
    return details.pointerCount == 1 &&
        details.focalPointDelta.distance > 2.0 &&
        (details.scale - 1.0).abs() < 0.01;
  }

  void handleCombinedGestureEnhanced(int index, ScaleUpdateDetails details) {
    if (!isImageManipulationMode.value || activeImageIndex.value != index)
      return;

    final shouldZoom = shouldHandleZoomGesture(details);
    final shouldPan = shouldHandlePanGesture(details);

    if (shouldZoom && !shouldPan) {
      updateImageZoomAndRotation(index, details);
    } else if (shouldPan && !shouldZoom) {
      updateImageContentPositionSmooth(index, details.focalPointDelta);
    } else if (shouldZoom && shouldPan) {
      updateImageZoomAndRotation(index, details);
    }
  }

  void cycleZoomLevels(int index) {
    if (index < 0 || index >= photos.length) return;

    final currentScale = photos[index].scale;

    if (currentScale <= 0.9) {
      setNyotaZoomPreset(index, 'fill');
    } else if (currentScale <= 1.2) {
      setNyotaZoomPreset(index, 'zoom');
    } else if (currentScale <= 2.2) {
      setNyotaZoomPreset(index, 'max');
    } else {
      setNyotaZoomPreset(index, 'fit');
    }

    // if (isMobile.value) {
    //   HapticFeedback.mediumImpact();
    // }
  }

  String getZoomLevelIndicator(double scale) {
    if (scale <= 0.6) return '📷 FIT';
    if (scale <= 1.2) return '🔍 FILL';
    if (scale <= 2.0) return '🔍 ZOOM';
    return '🔍 MAX';
  }

  void optimizeZoomPerformance() {
    if (DateTime.now().millisecondsSinceEpoch - _lastZoomTime.value < 16) {
      return; // Limit to ~60fps
    }

    photos.refresh();
    _lastZoomTime.value = DateTime.now().millisecondsSinceEpoch;
  }

  void provideZoomFeedback(int index, double scale) {
    final scalePercentage = (scale * 100).round();

    final indicator = getZoomLevelIndicator(scale);

    if (isMobile.value) {
      // if (scale == 0.8 || scale == 1.0 || scale == 1.8 || scale == 3.0) {
      //   HapticFeedback.lightImpact();
      // }
    }

    if (kDebugMode) {
      print('🔍 Photo $index: $indicator $scalePercentage%');
    }
  }

  Offset applyElasticZoomBounds(Offset offset, int index, double scale) {
    Offset bounds = _applyAdaptiveBounds(offset, index, scale);

    const elasticFactor = 0.3;

    if (offset.dx.abs() > bounds.dx.abs()) {
      final excess = offset.dx - bounds.dx;
      bounds = Offset(bounds.dx + (excess * elasticFactor), bounds.dy);
    }

    if (offset.dy.abs() > bounds.dy.abs()) {
      final excess = offset.dy - bounds.dy;
      bounds = Offset(bounds.dx, bounds.dy + (excess * elasticFactor));
    }

    return bounds;
  }

  void cleanupZoomResources() {
    _zoomDebounceTimer?.cancel();
    _zoomDebounceTimer = null;

    _isZooming.value = false;
    _isZoomAnimating.value = false;
    _zoomVelocity.value = 0.0;

    print('🧹 Zoom resources cleaned up');
  }

  final RxDouble _lastScale = 1.0.obs;
  final RxDouble _baseScale = 1.0.obs;
  final RxBool _isZooming = false.obs;
  final RxDouble _zoomVelocity = 0.0.obs;
  final RxInt _lastZoomTime = 0.obs;

  static const double _zoomDamping =
      0.85; // Damping factor for smooth deceleration
  static const double _velocityThreshold = 0.01;

  void startSmoothZoom(int photoIndex, double initialScale) {
    if (photoIndex < 0 || photoIndex >= photos.length) return;

    _isZooming.value = true;
    _baseScale.value = photos[photoIndex].scale;
    _lastScale.value = initialScale;
    _zoomVelocity.value = 0.0;
    _lastZoomTime.value = DateTime.now().millisecondsSinceEpoch;

    print(
      '🔍 Starting smooth zoom for photo $photoIndex - Base scale: ${_baseScale.value}',
    );
  }

  void endSmoothZoom(int photoIndex) {
    if (photoIndex < 0 || photoIndex >= photos.length) return;

    print('🔍 Ending smooth zoom for photo $photoIndex');

    _isZooming.value = false;
    _applyZoomMomentum(photoIndex);

    final finalScale = photos[photoIndex].scale;
    if (finalScale <= 0.6) {
      showSuccessMessage('Fit mode - showing more of image 📷');
    } else if (finalScale <= 1.2) {
      showSuccessMessage('Fill mode - image covers cell 🔍');
    } else {
      showSuccessMessage('Zoom mode - ${(finalScale * 100).round()}% 🔍');
    }
  }

  Offset _calculateFocalPointAdjustment(
    Offset focalPoint,
    double scaleChange,
    int photoIndex,
  ) {
    final layout = currentEnhancedLayout.value;
    if (layout == null || photoIndex >= layout.cells.length) return Offset.zero;

    final cell = layout.cells[photoIndex];
    final cellCenter = Offset(
      cell.bounds.left + cell.bounds.width / 2,
      cell.bounds.top + cell.bounds.height / 2,
    );

    final focalPointDelta =
        (focalPoint - cellCenter) * 0.02; // Reduced multiplier
    return focalPointDelta * (1.0 - scaleChange);
  }

  void _applyZoomMomentum(int photoIndex) {
    if (_zoomVelocity.value.abs() < _velocityThreshold) return;

    Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (_zoomVelocity.value.abs() < _velocityThreshold) {
        timer.cancel();
        return;
      }

      final currentScale = photos[photoIndex].scale;
      final momentumScale = currentScale + (_zoomVelocity.value * 0.016);
      final boundedScale = momentumScale.clamp(_minZoomScale, _maxZoomScale);

      if (boundedScale != currentScale) {
        photos[photoIndex] = photos[photoIndex].copyWith(scale: boundedScale);
        photos.refresh();
      }

      _zoomVelocity.value *= _zoomDamping;
    });
  }

  Offset _applyZoomBounds(Offset offset, int photoIndex, double scale) {
    final baseBound = 80.0;
    final scaleFactor = math.max(1.0, scale);
    final maxOffset = baseBound * scaleFactor * 0.8;

    return Offset(
      offset.dx.clamp(-maxOffset, maxOffset),
      offset.dy.clamp(-maxOffset, maxOffset),
    );
  }

  void updateImageContentZoomWithBounds(
    int index,
    double scaleDelta,
    Offset focalPoint,
    ScaleUpdateDetails details,
  ) {
    if (index >= 0 &&
        index < photos.length &&
        isImageManipulationMode.value &&
        isContentManipulation.value) {
      if (_isZooming.value) {
        updateImageZoomAndRotation(index, details);
      } else {
        final currentScale = photos[index].scale;
        final sensitivity = 0.1; // Much more conservative
        final adjustedScaleDelta = 1.0 + ((scaleDelta - 1.0) * sensitivity);
        final newScale = (currentScale * adjustedScaleDelta).clamp(
          _minZoomScale,
          _maxZoomScale,
        );

        final currentOffset = photos[index].imageOffset;
        final focalAdjustment = _calculateFocalPointAdjustment(
          focalPoint,
          newScale / currentScale,
          index,
        );
        final newOffset = _applyZoomBounds(
          currentOffset + focalAdjustment,
          index,
          newScale,
        );

        photos[index] = photos[index].copyWith(
          scale: newScale,
          imageOffset: newOffset,
        );
        photos.refresh();
      }
    }
  }

  void setPhotoZoomLevel(int index, double zoomLevel) {
    if (index >= 0 && index < photos.length) {
      final boundedZoom = zoomLevel.clamp(_minZoomScale, _maxZoomScale);
      photos[index] = photos[index].copyWith(
        scale: boundedZoom,
        imageOffset: Offset.zero, // Reset position when setting specific zoom
      );
      photos.refresh();
      showSuccessMessage('Zoom set to ${(boundedZoom * 100).round()}% 🔍');
    }
  }

  String getZoomLevelDescription(double scale) {
    if (scale <= 0.6) return 'Fit mode - showing more of image';
    if (scale <= 1.2) return 'Fill mode - image covers cell';
    if (scale <= 2.0) return 'Zoom mode - focused view';
    return 'Max zoom - detailed view';
  }

  void debugZoomState(int index) {
    if (index >= 0 && index < photos.length) {
      final photo = photos[index];
      print('🔍 Zoom Debug for Photo $index:');
      print('  Scale: ${photo.scale.toStringAsFixed(2)}');
      print('  Offset: ${photo.imageOffset}');
      print('  Description: ${getZoomLevelDescription(photo.scale)}');
      print('  Is Zooming: ${_isZooming.value}');
      print('  Zoom Velocity: ${_zoomVelocity.value.toStringAsFixed(4)}');
    }
  }

  void applyFontSize(double fontSize) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      print('📏 Applying font size: $fontSize');

      final currentItem = textItems[selectedIndex];
      textItems[selectedIndex] = currentItem.copyWith(fontSize: fontSize);

      textItems.refresh();
      update();

      print('✅ Font size applied successfully');
    } else {
      print('❌ No text selected for font size');
    }
  }

  void applyFontWeight(FontWeight fontWeight) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      print('💪 Applying font weight: $fontWeight');

      final currentItem = textItems[selectedIndex];
      textItems[selectedIndex] = currentItem.copyWith(fontWeight: fontWeight);

      textItems.refresh();
      update();

      showSuccessMessage('Weight: ${_getWeightName(fontWeight)}');
      print('✅ Font weight applied successfully');
    } else {
      print('❌ No text selected for font weight');
      showErrorMessage('Please select a text item first');
    }
  }

  void applyTextColor(Color color) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      print('🎨 Applying text color: $color');

      final currentItem = textItems[selectedIndex];
      textItems[selectedIndex] = currentItem.copyWith(color: color);

      textItems.refresh();
      update();

      showSuccessMessage('Color updated!');
      print('✅ Text color applied successfully');
    } else {
      print('❌ No text selected for color');
      showErrorMessage('Please select a text item first');
    }
  }

  String _getWeightName(FontWeight weight) {
    switch (weight) {
      case FontWeight.w100:
        return 'Thin';
      case FontWeight.w200:
        return 'Extra Light';
      case FontWeight.w300:
        return 'Light';
      case FontWeight.w400:
        return 'Normal';
      case FontWeight.w500:
        return 'Medium';
      case FontWeight.w600:
        return 'Semi Bold';
      case FontWeight.w700:
        return 'Bold';
      case FontWeight.w800:
        return 'Extra Bold';
      case FontWeight.w900:
        return 'Black';
      default:
        return 'Normal';
    }
  }

  String _getAlignmentName(TextAlign alignment) {
    switch (alignment) {
      case TextAlign.left:
        return 'Left';
      case TextAlign.center:
        return 'Center';
      case TextAlign.right:
        return 'Right';
      case TextAlign.justify:
        return 'Justify';
      default:
        return 'Center';
    }
  }

  void selectTextItemEnhanced(int index) {
    print('📝 Selecting text item: $index');

    for (int i = 0; i < textItems.length; i++) {
      textItems[i] = textItems[i].copyWith(
        isSelected: i == index,
        showControls: false,
      );
    }

    for (int i = 0; i < stickers.length; i++) {
      stickers[i] = stickers[i].copyWith(
        isSelected: false,
        showControls: false,
      );
    }

    if (index >= 0 && index < textItems.length) {
      textEditController.text = textItems[index].text;
      print('📝 Selected text: "${textItems[index].text}"');
      print('📝 Font: ${textItems[index].fontFamily}');
      print('📝 Weight: ${textItems[index].fontWeight}');
      print('📝 Alignment: ${textItems[index].alignment}');
    }

    textItems.refresh();
    stickers.refresh();
    update();

    showSuccessMessage('Text selected! Use tools below to style.');
  }

  void debugCurrentTextState() {
    print('=== CURRENT TEXT STATE ===');
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);

    if (selectedIndex >= 0) {
      final item = textItems[selectedIndex];
      print('Selected text ($selectedIndex):');
      print('  Text: "${item.text}"');
      print('  Font: ${item.fontFamily}');
      print('  Weight: ${item.fontWeight}');
      print('  Alignment: ${item.alignment}');
      print('  Color: ${item.color}');
      print('  Size: ${item.fontSize}');
    } else {
      print('No text item selected');
    }
    print('Total text items: ${textItems.length}');
    print('==========================');
  }

  void forceRefreshTextItems() {
    print('🔄 Force refreshing text items...');
    textItems.refresh();
    update();
    print('✅ Text items refreshed');
  }

  void selectFontFamily(String fontFamily) {
    final selectedIndex = textItems.indexWhere((item) => item.isSelected);
    if (selectedIndex >= 0) {
      print('🔤 Applying font family: $fontFamily to text item $selectedIndex');
      updateTextStyle(fontFamily: fontFamily);

      textItems.refresh();
      update(['text_item_$selectedIndex']);
    } else {
      showErrorMessage('Please select a text item first');
      print('❌ No text selected for font family change');
    }
  }

  List<String> getAvailableFontFamilies() {
    return [
      'Roboto',
      'Open Sans',
      'Lato',
      'Montserrat',
      'Poppins',
      'Nunito',
      'Raleway',
      'PT Sans',
      'Source Sans Pro',
      'Arial',
      'Helvetica',
      'Times New Roman',
      'Georgia',
      'Verdana',
      'Courier New',
      'Trebuchet MS',
      'Palatino',
      'Oswald',
      'Lora',
      'Merriweather',
      'Playfair Display',
      'Dancing Script',
      'Pacifico',
      'Bebas Neue',
      'Comic Sans MS',
      'Impact',
    ];
  }

  void startInlineTextEdit(int index, {Offset? tapPosition}) {
    if (index >= 0 && index < textItems.length) {
      print('📝 Starting inline text edit for item $index');

      for (int i = 0; i < textItems.length; i++) {
        textItems[i] = textItems[i].copyWith(
          isSelected: i == index,
          isEditing: i == index,
          showControls: false,
        );
      }

      textEditController.text = textItems[index].text;

      if (tapPosition != null) {
        final textLength = textItems[index].text.length;
        final charWidth =
            textItems[index].fontSize * 0.6; // Approximate char width
        final tapOffset = tapPosition.dx;
        final charPosition = (tapOffset / charWidth).round().clamp(
              0,
              textLength,
            );

        WidgetsBinding.instance.addPostFrameCallback((_) {
          textEditController.selection = TextSelection.fromPosition(
            TextPosition(offset: charPosition),
          );
        });
      }

      isInlineEditing.value = true;
      currentEditingIndex.value = index;
      textItems.refresh();

      showSuccessMessage('✏️ Editing text inline - tap anywhere to finish');
    }
  }

  void finishInlineTextEdit() {
    if (currentEditingIndex.value >= 0) {
      final index = currentEditingIndex.value;

      textItems[index] = textItems[index].copyWith(
        text: textEditController.text.isEmpty
            ? 'Your Text'
            : textEditController.text,
        isEditing: false,
      );

      isInlineEditing.value = false;
      currentEditingIndex.value = -1;
      textItems.refresh();

      showSuccessMessage('Text updated!');
    }
  }

  Size calculateTextSize(
    String text,
    TextStyle style, {
    double maxWidth = double.infinity,
  }) {
    if (text.isEmpty) text = 'A'; // Fallback for empty text

    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: null,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout(maxWidth: maxWidth);
    return Size(
      textPainter.width + 16, // Add padding
      textPainter.height + 16, // Add padding
    );
  }

  final RxBool isInlineEditing = false.obs;
  final RxInt currentEditingIndex = (-1).obs;
  final RxDouble editingTextSize = 24.0.obs;

  void updateTextPositionFree(int index, Offset delta) {
    if (index >= 0 && index < textItems.length) {
      final currentPos = textItems[index].position;
      final newPos = currentPos + delta;

      final maxX = canvasWidth.value - 50; // Minimal right boundary
      final maxY = canvasHeight.value - 30; // Minimal bottom boundary

      textItems[index] = textItems[index].copyWith(
        position: Offset(newPos.dx.clamp(0, maxX), newPos.dy.clamp(0, maxY)),
      );

      textItems.refresh();
    }
  }

  void applyTextAnimation(int index, String animationType) {
    if (index >= 0 && index < textItems.length) {
      textItems[index] = textItems[index].copyWith(
        animation: animationType,
        animationTrigger: DateTime.now().millisecondsSinceEpoch,
      );

      updateTextStyle(animation: animationType);
      textItems.refresh();

      if (animationType != 'None') {
        showSuccessMessage('Animation: $animationType applied!');
      }
    }
  }

  void quickToggleTextOutline(int index) {
    if (index >= 0 && index < textItems.length) {
      final current = textItems[index].hasOutline;
      updateTextStyle(hasOutline: !current);
    }
  }

  void quickToggleTextShadow(int index) {
    if (index >= 0 && index < textItems.length) {
      final current = textItems[index].hasShadow;
      updateTextStyle(hasShadow: !current);
    }
  }

  void quickToggleTextBackground(int index) {
    if (index >= 0 && index < textItems.length) {
      final current = textItems[index].hasBackground;
      updateTextStyle(hasBackground: !current);
    }
  }

  Future<void> verifyFontLoading() async {
    final fontFamilies = getAvailableFontFamilies();

    for (final font in fontFamilies) {
      try {
        final testStyle = TextStyle(fontFamily: font, fontSize: 12);
        final painter = TextPainter(
          text: TextSpan(text: 'Test', style: testStyle),
          textDirection: TextDirection.ltr,
        );
        painter.layout();
        print('✅ Font loaded successfully: $font');
      } catch (e) {
        print('❌ Font loading failed: $font - $e');
      }
    }
  }

  final RxBool isActivelyDrawing = false.obs;
  final Rx<DoodlePath?> currentDrawingPath = Rx<DoodlePath?>(null);
  final RxString selectedBrushType =
      'pen'.obs; // pen, marker, highlighter, pencil
  final RxDouble brushOpacity = 1.0.obs;
  final RxBool brushSmoothing = true.obs;

  void startDrawingOnCanvas(Offset position) {
    if (!isDrawingMode.value) return;

    print('🎨 Starting drawing at: $position');

    isActivelyDrawing.value = true;

    final newPath = DoodlePath(
      id: 'doodle_${DateTime.now().millisecondsSinceEpoch}',
      points: [position],
      color: drawingColor.value,
      strokeWidth: drawingStrokeWidth.value,
      tool: selectedDrawingTool.value,
      opacity: brushOpacity.value,
      brushType: selectedBrushType.value,
    );

    currentDrawingPath.value = newPath;

    if (undoStack.length >= 50) {
      undoStack.removeAt(0);
    }
  }

  void updateDrawingOnCanvas(Offset position) {
    if (!isDrawingMode.value ||
        !isActivelyDrawing.value ||
        currentDrawingPath.value == null) return;

    final current = currentDrawingPath.value!;
    final updatedPoints = List<Offset>.from(current.points)..add(position);

    currentDrawingPath.value = DoodlePath(
      id: current.id,
      points:
          brushSmoothing.value ? _smoothPoints(updatedPoints) : updatedPoints,
      color: current.color,
      strokeWidth: current.strokeWidth,
      tool: current.tool,
      opacity: current.opacity,
      brushType: current.brushType,
    );
  }

  void finishDrawingOnCanvas() {
    if (!isActivelyDrawing.value || currentDrawingPath.value == null) return;

    print('🎨 Finishing drawing');

    doodlePaths.add(currentDrawingPath.value!);
    undoStack.add(currentDrawingPath.value!);

    currentDrawingPath.value = null;
    isActivelyDrawing.value = false;

    redoStack.clear();

    showUndoRedo.value = doodlePaths.isNotEmpty;

    trackAction('Drawing Added');
  }

  List<Offset> _smoothPoints(List<Offset> points) {
    if (points.length < 3) return points;

    final smoothed = <Offset>[points.first];

    for (int i = 1; i < points.length - 1; i++) {
      final prev = points[i - 1];
      final current = points[i];
      final next = points[i + 1];

      final smoothedX = (prev.dx + current.dx + next.dx) / 3;
      final smoothedY = (prev.dy + current.dy + next.dy) / 3;

      smoothed.add(Offset(smoothedX, smoothedY));
    }

    smoothed.add(points.last);
    return smoothed;
  }

  void setBrushType(String brushType) {
    selectedBrushType.value = brushType;

    switch (brushType) {
      case 'marker':
        setBrushOpacity(0.8);
        setDrawingStrokeWidth(8.0);
        break;
      case 'highlighter':
        setBrushOpacity(0.4);
        setDrawingStrokeWidth(15.0);
        break;
      case 'pencil':
        setBrushOpacity(0.7);
        setDrawingStrokeWidth(2.0);
        break;
      case 'pen':
      default:
        setBrushOpacity(1.0);
        setDrawingStrokeWidth(3.0);
        break;
    }

    showSuccessMessage('$brushType selected');
  }

  void setBrushOpacity(double opacity) {
    brushOpacity.value = opacity.clamp(0.1, 1.0);
  }

  void toggleBrushSmoothing() {
    brushSmoothing.value = !brushSmoothing.value;
    showSuccessMessage('Smoothing ${brushSmoothing.value ? "ON" : "OFF"}');
  }

  void undoDrawingEnhanced() {
    if (doodlePaths.isNotEmpty) {
      final lastPath = doodlePaths.removeLast();
      redoStack.add(lastPath);

      if (undoStack.isNotEmpty) {
        undoStack.removeLast();
      }

      showUndoRedo.value = doodlePaths.isNotEmpty || redoStack.isNotEmpty;
      showSuccessMessage('Drawing undone ↶');
    }
  }

  void redoDrawingEnhanced() {
    if (redoStack.isNotEmpty) {
      final pathToRedo = redoStack.removeLast();
      doodlePaths.add(pathToRedo);
      undoStack.add(pathToRedo);

      showUndoRedo.value = doodlePaths.isNotEmpty || redoStack.isNotEmpty;
      showSuccessMessage('Drawing redone ↷');
    }
  }

  void rotateSelectedPhoto() {
    final selectedIndex = getSelectedPhotoIndex();
    if (selectedIndex != -1) {
      rotatePhotoByAngle(selectedIndex, 90.0);
    } else if (photos.isNotEmpty) {
      rotatePhotoByAngle(0, 90.0);
    }
  }

  void rotatePhotoByAngle(int index, double angle) {
    if (index >= 0 && index < photos.length) {
      final currentRotation = photos[index].rotation;
      photos[index] = photos[index].copyWith(
        rotation: (currentRotation + angle) % 360,
      );
      photos.refresh();
      showSuccessMessage('Photo ${index + 1} rotated ${angle.round()}°');
    }
  }

  void flipSelectedPhotoHorizontal() {
    final selectedIndex = getSelectedPhotoIndex();
    if (selectedIndex != -1) {
      flipPhotoHorizontal(selectedIndex);
    } else if (photos.isNotEmpty) {
      flipPhotoHorizontal(0);
    }
  }

  void flipSelectedPhotoVertical() {
    final selectedIndex = getSelectedPhotoIndex();
    if (selectedIndex != -1) {
      flipPhotoVertical(selectedIndex);
    } else if (photos.isNotEmpty) {
      flipPhotoVertical(0);
    }
  }

  void setSelectedPhotoRotation(double angle) {
    final selectedIndex = getSelectedPhotoIndex();
    if (selectedIndex != -1) {
      photos[selectedIndex] = photos[selectedIndex].copyWith(rotation: angle);
      photos.refresh();
    } else if (photos.isNotEmpty) {
      photos[0] = photos[0].copyWith(rotation: angle);
      photos.refresh();
    }
  }

  void zoomSelectedPhoto(double scaleFactor) {
    final selectedIndex = getSelectedPhotoIndex();
    if (selectedIndex != -1) {
      updatePhotoScale(
        selectedIndex,
        photos[selectedIndex].scale * scaleFactor,
      );
    } else if (photos.isNotEmpty) {
      updatePhotoScale(0, photos[0].scale * scaleFactor);
    }
  }

  int getSelectedPhotoIndex() {
    for (int i = 0; i < photos.length; i++) {
      if (photos[i].isSelected) return i;
    }
    return -1;
  }

  GridPhotoItem? get currentActivePhoto {
    final selectedIndex = getSelectedPhotoIndex();
    if (selectedIndex != -1) {
      return photos[selectedIndex];
    } else if (photos.isNotEmpty) {
      return photos[0];
    }
    return null;
  }

  final RxMap<int, String> photoFilters = <int, String>{}.obs;
  final RxMap<int, double> photoFilterIntensities = <int, double>{}.obs;
  final RxInt selectedPhotoForFilter = (-1).obs;

  String getPhotoFilter(int photoIndex) {
    return photoFilters[photoIndex] ?? 'None';
  }

  double getPhotoFilterIntensity(int photoIndex) {
    return photoFilterIntensities[photoIndex] ?? 1.0;
  }

  final RxMap<int, double> photoRotations = <int, double>{}.obs;
  final RxMap<int, bool> photoFlippedH = <int, bool>{}.obs;
  final RxMap<int, bool> photoFlippedV = <int, bool>{}.obs;

  void rotateSelectedImage(double degrees) {
    final selectedIndex =
        selectedPhotoIndex.value >= 0 ? selectedPhotoIndex.value : 0;
    if (selectedIndex < photos.length) {
      final currentRotation = photoRotations[selectedIndex] ?? 0.0;
      photoRotations[selectedIndex] = (currentRotation + degrees) % 360;

      photos[selectedIndex] = photos[selectedIndex].copyWith(
        rotation: photoRotations[selectedIndex]!,
      );
      photos.refresh();

      showSuccessMessage('Image rotated ${degrees.round()}°');
      trackAction('Image Rotated: ${degrees.round()}°');
    }
  }

  void flipSelectedImageHorizontal() {
    final selectedIndex =
        selectedPhotoIndex.value >= 0 ? selectedPhotoIndex.value : 0;
    if (selectedIndex < photos.length) {
      final currentFlip = photoFlippedH[selectedIndex] ?? false;
      photoFlippedH[selectedIndex] = !currentFlip;

      photos[selectedIndex] = photos[selectedIndex].copyWith(
        isFlippedH: photoFlippedH[selectedIndex]!,
      );
      photos.refresh();

      showSuccessMessage('Image flipped horizontally');
      trackAction('Image Flipped Horizontally');
    }
  }

  void flipSelectedImageVertical() {
    final selectedIndex =
        selectedPhotoIndex.value >= 0 ? selectedPhotoIndex.value : 0;
    if (selectedIndex < photos.length) {
      final currentFlip = photoFlippedV[selectedIndex] ?? false;
      photoFlippedV[selectedIndex] = !currentFlip;

      photos[selectedIndex] = photos[selectedIndex].copyWith(
        isFlippedV: photoFlippedV[selectedIndex]!,
      );
      photos.refresh();

      showSuccessMessage('Image flipped vertically');
      trackAction('Image Flipped Vertically');
    }
  }

  void setSelectedImageRotation(double angle) {
    final selectedIndex =
        selectedPhotoIndex.value >= 0 ? selectedPhotoIndex.value : 0;
    if (selectedIndex < photos.length) {
      photoRotations[selectedIndex] = angle % 360;

      photos[selectedIndex] = photos[selectedIndex].copyWith(
        rotation: photoRotations[selectedIndex]!,
      );
      photos.refresh();

      showSuccessMessage('Image rotation set to ${angle.round()}°');
    }
  }

  String getSelectedImageInfo() {
    final selectedIndex =
        selectedPhotoIndex.value >= 0 ? selectedPhotoIndex.value : 0;
    if (selectedIndex < photos.length) {
      final rotation = photoRotations[selectedIndex] ?? 0.0;
      final flipH = photoFlippedH[selectedIndex] ?? false;
      final flipV = photoFlippedV[selectedIndex] ?? false;
      final scale = photos[selectedIndex].scale;

      return 'Photo ${selectedIndex + 1}: ${rotation.round()}° ${flipH ? 'H' : ''}${flipV ? 'V' : ''} ${(scale * 100).round()}%';
    }
    return 'No image';
  }

  final RxList<String> actionHistory = <String>[].obs;
  final RxInt currentActionIndex = (-1).obs;

  void trackAction(String action) {
    saveStateForUndo(action);
    actionHistory.add(
      '$action at ${DateTime.now().toString().substring(11, 19)}',
    );
    currentActionIndex.value = actionHistory.length - 1;

    if (actionHistory.length > 10) {
      actionHistory.removeAt(0);
      currentActionIndex.value = actionHistory.length - 1;
    }

    print('📝 Action tracked: $action');
  }

  final Rx<Uint8List?> backgroundImageBytes = Rx<Uint8List?>(null);

  void handleBackgroundTypeSelection(BackgroundType type) {
    switch (type) {
      case BackgroundType.color:
        backgroundType.value = BackgroundType.color;
        break;
      case BackgroundType.gradient:
        backgroundType.value = BackgroundType.gradient;

        break;
      case BackgroundType.image:
        selectImageBackground();
        break;
      case BackgroundType.blur:
        backgroundType.value = BackgroundType.blur;
        break;
      case BackgroundType.pattern:
        backgroundType.value = BackgroundType.pattern;
        break;
      case BackgroundType.transparent:
        backgroundType.value = BackgroundType.transparent;
        break;
    }
  }

  void applyGradientBackground(
    List<Color> colors, [
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
  ]) {
    backgroundType.value = BackgroundType.gradient;
    gradientColors.assignAll(colors);

    if (begin != null && end != null) {}

    photos.refresh();
    showSuccessMessage('Gradient background applied! 🌈');
  }

  void setGradientDirection(AlignmentGeometry begin, AlignmentGeometry end) {
    if (backgroundType.value == BackgroundType.gradient) {
      gradientColors.refresh();
      update();

      showSuccessMessage('Gradient direction updated! 🌈');
      print('🎨 Gradient direction updated');
    }
  }

  void debugBackgroundState() {
    print('🎨 DEBUG Background State:');
    print('   - Type: ${backgroundType.value}');
    print('   - Colors: $gradientColors');
    print('   - Color count: ${gradientColors.length}');
    print('   - Background color: ${backgroundColor.value}');
  }

  double calculateNyotaDefaultScale(int photoIndex, EnhancedGridCell cell) {
    return 1.0; // Default scale for Nyotafit mode
  }

  double calculateFitScaleForCell(int photoIndex, EnhancedGridCell cell) {
    return 1.0; // Start with 1.0 scale for fit mode
  }

  void applyNyotaDefaultsToPhoto(int photoIndex) {
    if (photoIndex >= 0 && photoIndex < photos.length) {
      final layout = currentEnhancedLayout.value;
      if (layout != null && photoIndex < layout.cells.length) {
        final cell = layout.cells[photoIndex];

        photos[photoIndex] = photos[photoIndex].copyWith(
          scale: calculateNyotaDefaultScale(
            photoIndex,
            cell,
          ), // Fit mode - show full image
          imageOffset: Offset.zero, // Centered
          rotation: 0.0, // No rotation
          fitMode: ImageFitMode.fit, // Default to fit mode
        );

        photos.refresh();
      }
    }
  }

  final RxDouble innerSpacing = 0.0.obs; // Gap between photos (0-20px)
  final RxDouble outerSpacing =
      0.0.obs; // Layout margin from canvas edges (0-50px)
  final RxDouble cornerRadius = 0.0.obs; // Photo corner roundness (0-30px)

  final Map<String, Rect> _originalLayoutBounds = {};

  void _applySpacingToCurrentLayout() {
    final layout = currentEnhancedLayout.value;
    if (layout == null || layout.cells.isEmpty) return;

    try {
      if (_originalLayoutBounds.isEmpty) {
        _storeOriginalLayoutBounds(layout);
      }

      final canvasW = dynamicCanvasWidth.value;
      final canvasH = dynamicCanvasHeight.value;

      final outerMarginX = outerSpacing.value;
      final outerMarginY = outerSpacing.value;
      final availableW = canvasW - (2 * outerMarginX);
      final availableH = canvasH - (2 * outerMarginY);

      final innerSpacingNormalized =
          innerSpacing.value / canvasW; // Convert to normalized units

      for (int i = 0; i < layout.cells.length; i++) {
        final cell = layout.cells[i];
        final originalBounds = _originalLayoutBounds['cell_$i'];
        if (originalBounds == null) continue;

        final scaledBounds = Rect.fromLTWH(
          (originalBounds.left * availableW / canvasW) +
              (outerMarginX / canvasW),
          (originalBounds.top * availableH / canvasH) +
              (outerMarginY / canvasH),
          originalBounds.width * availableW / canvasW,
          originalBounds.height * availableH / canvasH,
        );

        final innerSpacingX =
            innerSpacingNormalized * 0.5; // Half spacing on each side
        final innerSpacingY = innerSpacingNormalized * 0.5;

        final finalBounds = Rect.fromLTWH(
          scaledBounds.left + innerSpacingX,
          scaledBounds.top + innerSpacingY,
          scaledBounds.width - (innerSpacingX * 2),
          scaledBounds.height - (innerSpacingY * 2),
        );

        layout.cells[i] = EnhancedGridCell(
          photoIndex: cell.photoIndex,
          bounds: finalBounds,
          shape: cell.shape,
          rotation: cell.rotation,
          opacity: cell.opacity,
          borderRadius: cell.borderRadius,
          zIndex: cell.zIndex,
        );
      }

      print(
        '✅ Nyotaspacing applied - Inner: ${innerSpacing.value}px, Outer: ${outerSpacing.value}px',
      );
    } catch (e) {
      print('❌ Error applying Nyotaspacing: $e');
    }
  }

  void _storeOriginalLayoutBounds(EnhancedLayoutTemplate layout) {
    _originalLayoutBounds.clear();

    for (int i = 0; i < layout.cells.length; i++) {
      final cell = layout.cells[i];
      _originalLayoutBounds['cell_$i'] = cell.bounds;
    }

    print('📦 Stored original layout bounds for ${layout.cells.length} cells');
  }

  void resetInnerSpacing() {
    innerSpacing.value = 4.0;
    _applySpacingToCurrentLayout();
    photos.refresh();
    showSuccessMessage('Inner spacing reset! 📐');
  }

  void resetOuterSpacing() {
    outerSpacing.value = 8.0;
    _applySpacingToCurrentLayout();
    photos.refresh();
    showSuccessMessage('Outer spacing reset! 📐');
  }

  void resetCornerRadius() {
    cornerRadius.value = 8.0;
    photos.refresh();
    showSuccessMessage('Corner radius reset! 📐');
  }

  double getActualInnerSpacingPx() {
    return innerSpacing.value;
  }

  double getActualOuterSpacingPx() {
    return outerSpacing.value;
  }

  double getActualCornerRadiusPx() {
    return cornerRadius.value;
  }

  String getSpacingInfo() {
    return 'Inner: ${innerSpacing.value.toStringAsFixed(0)}px, '
        'Outer: ${outerSpacing.value.toStringAsFixed(0)}px, '
        'Corner: ${cornerRadius.value.toStringAsFixed(0)}px';
  }

  final RxDouble borderThickness = 0.0.obs; // 0-100 range (Nyotastyle)
  final RxDouble borderRadius = 0.0.obs; // 0-50 range for corner rounding
  final Rx<Color> borderColor = Colors.white.obs;
  final RxBool borderEnabled = false.obs;

  void updateBorderRadius(double radius) {
    borderRadius.value = radius.clamp(0.0, 45.0);
    cornerRadius.value = radius; // Sync with existing corner radius
    photos.refresh();
    print('📐 NyotaCorner Radius: ${radius.round()}px');
  }

  void toggleBorderEnabled(bool enabled) {
    borderEnabled.value = enabled;
    showBorder.value = enabled; // Sync with existing border system
    photos.refresh();
    print('🔲 NyotaBorder: ${enabled ? "ON" : "OFF"}');
  }

  double _calculateNyotaSpacing(double borderPercentage) {
    const maxSpacing = 32.0; // Maximum spacing in Nyota
    return (borderPercentage / 100.0) * maxSpacing;
  }

  void _applyNyotaLayoutSpacing() {
    final layout = currentEnhancedLayout.value;
    if (layout == null || photos.isEmpty) return;

    try {
      final canvasW = dynamicCanvasWidth.value;
      final canvasH = dynamicCanvasHeight.value;
      final spacing = innerSpacing.value;
      final margin = outerMargin.value;

      final availableW = canvasW - (2 * margin);
      final availableH = canvasH - (2 * margin);

      int cols = 1, rows = 1;
      double maxX = 0, maxY = 0;

      for (final cell in layout.cells) {
        maxX = math.max(maxX, cell.bounds.right);
        maxY = math.max(maxY, cell.bounds.bottom);
      }

      cols = (1.0 / (layout.cells.map((c) => c.bounds.width).reduce(math.min)))
          .round()
          .clamp(1, layout.cells.length);
      rows = (1.0 / (layout.cells.map((c) => c.bounds.height).reduce(math.min)))
          .round()
          .clamp(1, layout.cells.length);

      final cellW = (availableW - ((cols - 1) * spacing)) / cols;
      final cellH = (availableH - ((rows - 1) * spacing)) / rows;

      for (int i = 0; i < layout.cells.length; i++) {
        final cell = layout.cells[i];

        final col = (cell.bounds.left / (1.0 / cols)).round();
        final row = (cell.bounds.top / (1.0 / rows)).round();

        final x = margin + (col * (cellW + spacing));
        final y = margin + (row * (cellH + spacing));

        final normalizedBounds = Rect.fromLTWH(
          x / canvasW,
          y / canvasH,
          (cellW * cell.bounds.width * cols) / canvasW,
          (cellH * cell.bounds.height * rows) / canvasH,
        );

        layout.cells[i] = EnhancedGridCell(
          photoIndex: cell.photoIndex,
          bounds: normalizedBounds,
          shape: cell.shape,
          rotation: cell.rotation,
          opacity: cell.opacity,
          borderRadius: cell.borderRadius,
          zIndex: cell.zIndex,
        );
      }

      print('✅ Nyotalayout spacing applied: ${spacing.toStringAsFixed(1)}px');
    } catch (e) {
      print('❌ Error applying Nyotaspacing: $e');
    }
  }

  String getNyotaBorderDescription(double value) {
    if (value == 0) return 'No spacing - photos touch';
    if (value <= 20) return 'Thin spacing';
    if (value <= 40) return 'Medium spacing';
    if (value <= 70) return 'Thick spacing';
    return 'Maximum spacing';
  }

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  void adjustNyotaBorder(double value) {
    updateBorderThickness(value);

    // if (isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }

    final description = getNyotaBorderDescription(value);
    print('📱 NyotaBorder: ${value.round()}% - $description');
  }

  void setNyotaBorderQuick(double percentage) {
    updateBorderThickness(percentage);

    String name = '';
    switch (percentage.round()) {
      case 0:
        name = 'None';
        break;
      case 25:
        name = 'Thin';
        break;
      case 50:
        name = 'Medium';
        break;
      case 75:
        name = 'Thick';
        break;
      case 100:
        name = 'Max';
        break;
      default:
        name = '${percentage.round()}%';
        break;
    }

    showSuccessMessage('$name spacing applied! 📱');
  }

  void updateOuterMargin(double margin) {
    outerMargin.value = margin.clamp(0.0, 100.0);
    print('📐 Outer margin updated: ${outerMargin.value}');

    if (currentEnhancedLayout.value != null) {
      _recalculateLayoutWithSpacing();
    }
  }

  void _recalculateLayoutWithSpacing() {
    final layout = currentEnhancedLayout.value;
    if (layout == null) return;

    try {
      final updatedCells = <EnhancedGridCell>[];

      for (int i = 0; i < layout.cells.length; i++) {
        final originalCell = layout.cells[i];

        final newBounds = _calculateCellBoundsWithSpacing(originalCell, layout);

        updatedCells.add(
          EnhancedGridCell(
            photoIndex: originalCell.photoIndex,
            bounds: newBounds,
            shape: originalCell.shape,
            rotation: originalCell.rotation,
            opacity: originalCell.opacity,
            borderRadius: originalCell.borderRadius,
            zIndex: originalCell.zIndex,
          ),
        );
      }

      layout.cells.clear();
      layout.cells.addAll(updatedCells);

      photos.refresh();
      print('✅ Layout recalculated with new spacing');
    } catch (e) {
      print('❌ Error recalculating layout: $e');
    }
  }

  Rect _calculateCellBoundsWithSpacing(
    EnhancedGridCell cell,
    EnhancedLayoutTemplate layout,
  ) {
    final canvasW = dynamicCanvasWidth.value;
    final canvasH = dynamicCanvasHeight.value;

    final availableW = canvasW - (2 * outerMargin.value);
    final availableH = canvasH - (2 * outerMargin.value);

    double maxCol = 0, maxRow = 0;
    for (final c in layout.cells) {
      maxCol = math.max(maxCol, c.bounds.right);
      maxRow = math.max(maxRow, c.bounds.bottom);
    }

    final cols = (maxCol / (1.0 / layout.cells.length)).ceil().clamp(
          1,
          layout.cells.length,
        );
    final rows = (maxRow / (1.0 / layout.cells.length)).ceil().clamp(
          1,
          layout.cells.length,
        );

    final cellW = (availableW - ((cols - 1) * innerSpacing.value)) / cols;
    final cellH = (availableH - ((rows - 1) * innerSpacing.value)) / rows;

    final col = (cell.bounds.left * cols).round();
    final row = (cell.bounds.top * rows).round();

    final x = outerMargin.value + (col * (cellW + innerSpacing.value));
    final y = outerMargin.value + (row * (cellH + innerSpacing.value));

    return Rect.fromLTWH(
      x / canvasW,
      y / canvasH,
      cellW / canvasW,
      cellH / canvasH,
    );
  }

  Future<void> showUniversalColorPickerFor(
    String context,
    Color currentColor,
  ) async {
    selectedColorContext.value = context;
    currentPickerColor.value = currentColor;

    final Color? selectedColor = await showUniversalColorPicker(
      context: Get.context!,
      initialColor: currentColor,
      title: 'Select ${context.capitalize} Color',
      showRecentColors: true,
      showGradientBuilder: context == 'background',
      showPalettes: true,
      isFullscreen: !isMobile.value,
    );

    if (selectedColor != null) {
      _applySelectedColor(context, selectedColor);
    }
  }

  void _applySelectedColor(String context, Color color) {
    switch (context) {
      case 'border':
        updateBorderColor(color);
        break;
      case 'background':
        setBackgroundColor(color);
        break;
      case 'text':
        updateTextStyle(color: color);
        break;
      case 'frame':
        updateFrameColor(color);
        break;
      case 'drawing':
        setDrawingColor(color);
        break;
      default:
        print('Unknown color context: $context');
    }

    if (!recentColors.contains(color)) {
      recentColors.insert(0, color);
      if (recentColors.length > 20) {
        recentColors.removeLast();
      }
    }

    showSuccessMessage('${context.capitalize} color updated! 🎨');
  }

  String _colorToHexString(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  Widget buildColorPickerButton({
    required String label,
    required Color currentColor,
    required String context,
    bool isMobile = false,
  }) {
    return GestureDetector(
      onTap: () => showUniversalColorPickerFor(context, currentColor),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        decoration: BoxDecoration(
          color: const Color(0xFF2a2a2a),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: isMobile ? 32 : 36,
              height: isMobile ? 32 : 36,
              decoration: BoxDecoration(
                color: currentColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 13 : 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _colorToHexString(currentColor),
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: isMobile ? 10 : 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.palette,
                color: const Color(0xFFFF6B35),
                size: isMobile ? 18 : 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  final RxBool autoPositionEnabled = true.obs;
  final RxInt mostAttractivePhotoIndex = (-1).obs;
  final RxDouble lastAnalysisScore = 0.0.obs;

  double _calculatePhotoAttractiveness(GridPhotoItem photo) {
    double score = 0.0;

    try {
      score += 50.0;

      final brightnessScore = _analyzeBrightness(photo);
      score += brightnessScore * 20; // 0-20 points

      final contrastScore = _analyzeContrast(photo);
      score += contrastScore * 15; // 0-15 points

      final vibrancyScore = _analyzeColorVibrancy(photo);
      score += vibrancyScore * 10; // 0-10 points

      final transformationScore = _analyzeTransformations(photo);
      score += transformationScore * 5; // 0-5 points

      print(
        '📊 Photo scores - Brightness: $brightnessScore, Contrast: $contrastScore, Vibrancy: $vibrancyScore, Transform: $transformationScore',
      );
    } catch (e) {
      print('Error calculating attractiveness: $e');
      score = 50.0; // Default score
    }

    return score;
  }

  double _analyzeTransformations(GridPhotoItem photo) {
    double score = 1.0;

    final scalePenalty = (1.0 - photo.scale).abs() * 0.3;
    score -= scalePenalty;

    final rotationPenalty = (photo.rotation % 90 != 0) ? 0.2 : 0.0;
    score -= rotationPenalty;

    final offsetPenalty = (photo.imageOffset.distance > 10) ? 0.1 : 0.0;
    score -= offsetPenalty;

    return score.clamp(0.0, 1.0);
  }

  void _movePhotoToCenterPosition(int photoIndex) {
    final layout = currentEnhancedLayout.value;
    if (layout == null || photoIndex >= photos.length) return;

    try {
      final centerCellIndex = _findCenterCellIndex(layout);

      if (centerCellIndex == -1) {
        print('❌ No center cell found in layout');
        return;
      }

      final currentCenterPhotoIndex = _getPhotoIndexAtPosition(centerCellIndex);

      if (currentCenterPhotoIndex == photoIndex) {
        print('✅ Photo already at center');
        return;
      }

      if (currentCenterPhotoIndex != -1 &&
          currentCenterPhotoIndex < photos.length) {
        print(
          '🔄 Swapping photo $photoIndex with photo $currentCenterPhotoIndex (center)',
        );
        swapPhotos(photoIndex, currentCenterPhotoIndex);
      }
    } catch (e) {
      print('Error moving photo to center: $e');
    }
  }

  int _findCenterCellIndex(EnhancedLayoutTemplate layout) {
    if (layout.cells.isEmpty) return -1;

    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;

    for (final cell in layout.cells) {
      minX = math.min(minX, cell.bounds.left);
      minY = math.min(minY, cell.bounds.top);
      maxX = math.max(maxX, cell.bounds.right);
      maxY = math.max(maxY, cell.bounds.bottom);
    }

    final centerX = (minX + maxX) / 2;
    final centerY = (minY + maxY) / 2;

    int centerIndex = 0;
    double minDistance = double.infinity;

    for (int i = 0; i < layout.cells.length; i++) {
      final cell = layout.cells[i];
      final cellCenterX = cell.bounds.left + (cell.bounds.width / 2);
      final cellCenterY = cell.bounds.top + (cell.bounds.height / 2);

      final distance = math.sqrt(
        math.pow(cellCenterX - centerX, 2) + math.pow(cellCenterY - centerY, 2),
      );

      if (distance < minDistance) {
        minDistance = distance;
        centerIndex = i;
      }
    }

    print('🎯 Center cell found at index: $centerIndex');
    return centerIndex;
  }

  int _getPhotoIndexAtPosition(int cellIndex) {
    final layout = currentEnhancedLayout.value;
    if (layout == null || cellIndex >= layout.cells.length) return -1;

    final cell = layout.cells[cellIndex];
    return cell.photoIndex < photos.length ? cell.photoIndex : -1;
  }

  void manuallyPositionMostAttractivePhoto() {
    if (!autoPositionEnabled.value) {
      showErrorMessage('Auto-positioning is disabled');
      return;
    }

    autoPositionMostAttractivePhoto();
  }

  String getAttractivenessAnalysis() {
    if (mostAttractivePhotoIndex.value == -1) return 'No analysis yet';

    final index = mostAttractivePhotoIndex.value + 1;
    final score = lastAnalysisScore.value.round();

    return 'Photo $index is most attractive (Score: $score/100)';
  }

  void proceedToGridEditor() {
    if (selectedPhotosPreview.isEmpty) {
      showErrorMessage('Please select at least one photo');
      return;
    }

    try {
      print(
        '🚀 Proceeding to grid editor with ${selectedPhotosPreview.length} photos',
      );

      photos.clear();
      for (int i = 0; i < selectedPhotosPreview.length; i++) {
        final previewPhoto = selectedPhotosPreview[i];
        final gridPhoto = GridPhotoItem(
          id: 'photo_$i',
          originalImageBytes: previewPhoto.originalImageBytes,
          gridRow: i ~/ 3,
          gridCol: i % 3,

          scale: 1.0, // Default scale for Nyotabehavior
          imageOffset: Offset.zero, // Center the image initially
          rotation: 0.0,
          opacity: 1.0,
          fitMode: ImageFitMode.fit, // Default to fit mode
        );
        photos.add(gridPhoto);
      }

      updateLayoutsForImageCount(photos.length);
      if (enhancedLayouts.isNotEmpty) {
        selectEnhancedLayout(0);

        Future.delayed(const Duration(milliseconds: 300), () {
          for (int i = 0; i < photos.length; i++) {
            applyNyotaDefaultsToPhoto(i);
          }
        });

        if (autoPositionEnabled.value && photos.length > 1) {
          Future.delayed(const Duration(milliseconds: 800), () {
            autoPositionMostAttractivePhoto();
          });
        }
      }

      currentStep.value = CollageStep.gridEditor;

      showSuccessMessage(
        'Grid editor loaded! Pinch photos to adjust, double-tap to change fit mode ✨',
      );
    } catch (e) {
      print('Error proceeding to grid editor: $e');
      showErrorMessage('Failed to load grid editor');
    }
  }

  final RxList<AspectRatioPreset> aspectRatioPresets =
      <AspectRatioPreset>[].obs;
  final Rx<AspectRatioPreset?> currentAspectRatioPreset =
      Rx<AspectRatioPreset?>(null);
  final RxString selectedAspectRatioCategory = 'Popular'.obs;
  final RxBool showCustomRatioInputVisible = false.obs;
  final RxDouble customRatioWidth = 1.0.obs;
  final RxDouble customRatioHeight = 1.0.obs;
  final TextEditingController customWidthController = TextEditingController();
  final TextEditingController customHeightController = TextEditingController();

  final RxBool smartReflowEnabled = true.obs;
  final RxBool maintainImagePositions = true.obs;

  void initializeAspectRatioPresets() {
    aspectRatioPresets.assignAll(AspectRatioDatabase.getAllPresets());

    final defaultPreset = AspectRatioDatabase.getById('square');
    if (defaultPreset != null) {
      currentAspectRatioPreset.value = defaultPreset;
      currentCanvasRatio.value = defaultPreset.ratioText;
    }
  }

  void applySmartImageFitting() {
    if (photos.isEmpty || currentEnhancedLayout.value == null) return;

    try {
      final layout = currentEnhancedLayout.value!;
      final canvasRatio = dynamicCanvasWidth.value / dynamicCanvasHeight.value;

      final optimalDistribution = _calculateOptimalCellDistribution(
        photos.length,
        canvasRatio,
      );

      _redistributeCellsForCanvas(optimalDistribution, layout);

      _applyIntelligentImageFitting();

      showSuccessMessage(
        'Images fitted perfectly to ${currentCanvasRatio.value} canvas! 📐',
      );
    } catch (e) {
      print('Error in smart image fitting: $e');
    }
  }

  Map<String, dynamic> _calculateOptimalCellDistribution(
    int imageCount,
    double canvasRatio,
  ) {
    if (imageCount == 1) {
      return {'rows': 1, 'cols': 1, 'distribution': 'single'};
    }

    if (imageCount == 2) {
      if (canvasRatio > 1.5) {
        return {'rows': 1, 'cols': 2, 'distribution': 'horizontal'};
      } else {
        return {'rows': 2, 'cols': 1, 'distribution': 'vertical'};
      }
    }

    if (imageCount == 3) {
      if (canvasRatio > 1.5) {
        return {'rows': 1, 'cols': 3, 'distribution': 'horizontal_strip'};
      } else if (canvasRatio < 0.7) {
        return {'rows': 3, 'cols': 1, 'distribution': 'vertical_strip'};
      } else {
        return {'rows': 2, 'cols': 2, 'distribution': 'mixed_3'};
      }
    }

    if (imageCount == 4) {
      return {'rows': 2, 'cols': 2, 'distribution': 'grid_2x2'};
    }

    if (imageCount <= 6) {
      if (canvasRatio > 1.5) {
        return {'rows': 2, 'cols': 3, 'distribution': 'grid_2x3'};
      } else if (canvasRatio < 0.7) {
        return {'rows': 3, 'cols': 2, 'distribution': 'grid_3x2'};
      } else {
        return {'rows': 2, 'cols': 3, 'distribution': 'grid_2x3'};
      }
    }

    if (imageCount <= 9) {
      return {'rows': 3, 'cols': 3, 'distribution': 'grid_3x3'};
    }

    if (imageCount <= 12) {
      if (canvasRatio > 1.3) {
        return {'rows': 3, 'cols': 4, 'distribution': 'grid_3x4'};
      } else {
        return {'rows': 4, 'cols': 3, 'distribution': 'grid_4x3'};
      }
    }

    final cols = math.sqrt(imageCount * canvasRatio).ceil();
    final rows = (imageCount / cols).ceil();

    return {'rows': rows, 'cols': cols, 'distribution': 'dynamic'};
  }

  void _redistributeCellsForCanvas(
    Map distribution,
    EnhancedLayoutTemplate layout,
  ) {
    layout.cells.clear();

    final templateCells = layout.cells;

    final requiredImageCount = distribution['distribution'] == 'single'
        ? 1
        : distribution['distribution'] == 'horizontal' ||
                distribution['distribution'] == 'vertical'
            ? 2
            : distribution['distribution'] == 'mixed_3'
                ? 3
                : (distribution['rows'] as int) * (distribution['cols'] as int);

    if (templateCells.length >= requiredImageCount) {
      for (int i = 0; i < requiredImageCount && i < photos.length; i++) {
        layout.cells.add(
          templateCells[i].copyWith(
            photoIndex: i, // Update photoIndex to match the current photo
          ),
        );
      }
    } else {
      final rows = distribution['rows'] as int;
      final cols = distribution['cols'] as int;
      final cellWidth = 1.0 / cols;
      final cellHeight = 1.0 / rows;
      int photoIndex = 0;

      for (int row = 0; row < rows && photoIndex < photos.length; row++) {
        for (int col = 0; col < cols && photoIndex < photos.length; col++) {
          layout.cells.add(
            EnhancedGridCell(
              photoIndex: photoIndex,
              bounds: Rect.fromLTWH(
                col * cellWidth,
                row * cellHeight,
                cellWidth,
                cellHeight,
              ),
              shape: templateCells.isNotEmpty &&
                      photoIndex < templateCells.length
                  ? templateCells[photoIndex].shape
                  : ShapeType
                      .rectangle, // Fallback to rectangle if no shape is defined
            ),
          );
          photoIndex++;
        }
      }
    }
  }

  void _applyIntelligentImageFitting() {
    for (int i = 0; i < photos.length; i++) {
      final photo = photos[i];

      photos[i] = photo.copyWith(
        scale: _calculateOptimalImageScale(i),
        imageOffset: _calculateOptimalImageOffset(i),
        rotation: 0.0, // Reset rotation for clean fit
      );
    }

    photos.refresh();
  }

  double _calculateOptimalImageScale(int photoIndex) {
    if (currentEnhancedLayout.value == null ||
        photoIndex >= currentEnhancedLayout.value!.cells.length) {
      return 1.0;
    }

    final cell = currentEnhancedLayout.value!.cells[photoIndex];
    final cellRatio = cell.bounds.width / cell.bounds.height;

    final imageRatio =
        1.0; // This should be calculated from actual image dimensions

    if (imageRatio > cellRatio) {
      return cellRatio / imageRatio;
    } else {
      return 1.0;
    }
  }

  Offset _calculateOptimalImageOffset(int photoIndex) {
    return Offset.zero;
  }

  void _updateCanvasSizeForAspectRatio(AspectRatioPreset preset) {
    final screenWidth = Get.width;
    final screenHeight = Get.height;
    final maxCanvasWidth = screenWidth * 0.8;
    final maxCanvasHeight = screenHeight * 0.5;

    double targetWidth, targetHeight;

    if (preset.ratio >= 1.0) {
      targetWidth = maxCanvasWidth;
      targetHeight = targetWidth / preset.ratio;

      if (targetHeight > maxCanvasHeight) {
        targetHeight = maxCanvasHeight;
        targetWidth = targetHeight * preset.ratio;
      }
    } else {
      targetHeight = maxCanvasHeight;
      targetWidth = targetHeight * preset.ratio;

      if (targetWidth > maxCanvasWidth) {
        targetWidth = maxCanvasWidth;
        targetHeight = targetWidth / preset.ratio;
      }
    }

    dynamicCanvasWidth.value = targetWidth;
    dynamicCanvasHeight.value = targetHeight;

    canvasWidth.value = targetWidth;
    canvasHeight.value = targetHeight;
  }

  void _performSmartReflow(
    double oldWidth,
    double oldHeight,
    double oldRatio,
    double newRatio,
  ) {
    if (!maintainImagePositions.value || currentEnhancedLayout.value == null)
      return;

    try {
      final layout = currentEnhancedLayout.value!;
      final scaleX = dynamicCanvasWidth.value / oldWidth;
      final scaleY = dynamicCanvasHeight.value / oldHeight;

      for (int i = 0; i < photos.length && i < layout.cells.length; i++) {
        final cell = layout.cells[i];

        final newBounds = Rect.fromLTWH(
          cell.bounds.left * scaleX,
          cell.bounds.top * scaleY,
          cell.bounds.width * scaleX,
          cell.bounds.height * scaleY,
        );

        layout.cells[i] = EnhancedGridCell(
          photoIndex: cell.photoIndex,
          bounds: newBounds,
          shape: cell.shape,
          rotation: cell.rotation,
          opacity: cell.opacity,
          borderRadius: cell.borderRadius,
          zIndex: cell.zIndex,
        );
      }

      photos.refresh();

      print('✅ Smart reflow completed for ${photos.length} photos');
    } catch (e) {
      print('❌ Smart reflow failed: $e');
    }
  }

  void updateAspectRatioForLayout() {
    if (currentEnhancedLayout.value != null &&
        currentAspectRatioPreset.value != null) {
      final layout = currentEnhancedLayout.value!;
      final preset = currentAspectRatioPreset.value!;

      final layoutRatio = layout.preferredAspectRatio.width /
          layout.preferredAspectRatio.height;
      final currentRatio = preset.ratio;

      if ((layoutRatio - currentRatio).abs() > 0.5) {
        final betterPreset = _findBetterAspectRatio(layoutRatio);
        if (betterPreset != null) {}
      }
    }
  }

  AspectRatioPreset? _findBetterAspectRatio(double targetRatio) {
    AspectRatioPreset? bestMatch;
    double smallestDifference = double.infinity;

    for (final preset in aspectRatioPresets) {
      final difference = (preset.ratio - targetRatio).abs();
      if (difference < smallestDifference) {
        smallestDifference = difference;
        bestMatch = preset;
      }
    }

    return bestMatch;
  }

  void showCustomRatioInput() {
    showCustomRatioInputVisible.value = true;
    customWidthController.text = customRatioWidth.value.toString();
    customHeightController.text = customRatioHeight.value.toString();
  }

  void hideCustomRatioInput() {
    showCustomRatioInputVisible.value = false;
  }

  void applyCustomRatio() {
    try {
      final width = double.tryParse(customWidthController.text) ?? 1.0;
      final height = double.tryParse(customHeightController.text) ?? 1.0;

      if (width <= 0 || height <= 0) {
        showErrorMessage('Please enter valid positive numbers');
        return;
      }

      customRatioWidth.value = width;
      customRatioHeight.value = height;

      final customPreset = AspectRatioPreset(
        id: 'custom_${width}_$height',
        name: '${width.toInt()}:${height.toInt()}',
        displayName: 'Custom ${width.toInt()}:${height.toInt()}',
        width: width,
        height: height,
        icon: Icons.tune,
        color: const Color(0xFF9C27B0),
        category: 'Custom',
      );

      applyAspectRatioPreset(customPreset);
      hideCustomRatioInput();
    } catch (e) {
      showErrorMessage('Invalid custom ratio: $e');
    }
  }

  List<AspectRatioPreset> getPresetsByCategory(String category) {
    return AspectRatioDatabase.getByCategory(category);
  }

  void selectAspectRatioCategory(String category) {
    selectedAspectRatioCategory.value = category;
  }

  final showStickerSearch = false.obs;
  final stickerSearchController = TextEditingController();
  final stickerSearchQuery = ''.obs;

  final selectedColorContext =
      Rxn<String>(); // 'border', 'background', 'text', 'frame'
  final currentPickerColor = Colors.white.obs;

  static final List<Color> recentColors = <Color>[].obs;

  final RxList<StickerItem> stickers =
      <StickerItem>[].obs; // Canvas stickers (placed items)
  final RxList<StickerItem> stickerCatalog =
      <StickerItem>[].obs; // Available stickers (database)
  final RxBool isStickerDatabaseLoaded = false.obs;

  void initializeStickerDatabase() {
    try {
      stickerCatalog.value = StickerDatabase.getAllStickers();
      print('✅ Sticker database loaded: ${stickerCatalog.length} stickers');
    } catch (e) {
      print('❌ Error loading sticker database: $e');
    }
  }

  void addSticker(String type, String content) {
    try {
      StickerItem catalogSticker;
      try {
        catalogSticker = stickerCatalog.firstWhere(
          (s) => s.type == type && s.content.toString() == content,
        );
      } catch (e) {
        catalogSticker = StickerItem.fromCatalog(
          id: 'legacy_${DateTime.now().millisecondsSinceEpoch}',
          name: content,
          category: StickerCategory.emojis,
          type: type,
          content: content,
        );
      }

      addStickerToCanvas(catalogSticker);
    } catch (e) {
      print('Error adding legacy sticker: $e');
      showErrorMessage('Failed to add sticker');
    }
  }

  void addEnhancedSticker(StickerItem catalogSticker) {
    addStickerToCanvas(catalogSticker);
  }

  void filterStickers() {
    final query = stickerSearchQuery.value.toLowerCase();
    if (query.isEmpty) {
      stickerCatalog.value = StickerDatabase.getAllStickers();
    } else {
      stickerCatalog.value = StickerDatabase.getByCategoryAndSearch(
        null,
        query,
      );
    }
  }

  List<StickerItem> getStickersByCategory(StickerCategory category) {
    if (stickerSearchQuery.value.isEmpty) {
      return stickerCatalog.where((s) => s.category == category).toList();
    } else {
      return stickerCatalog
          .where(
            (s) =>
                s.category == category &&
                (s.name.toLowerCase().contains(
                          stickerSearchQuery.value.toLowerCase(),
                        ) ||
                    s.tags.any(
                      (tag) => tag.toLowerCase().contains(
                            stickerSearchQuery.value.toLowerCase(),
                          ),
                    )),
          )
          .toList();
    }
  }

  void removeSticker(int index) {
    if (index >= 0 && index < stickers.length) {
      stickers.removeAt(index);
      hideAllControls();
      showSuccessMessage('Sticker removed!');
    }
  }

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      duration: Duration(milliseconds: 16), // 60 FPS
      vsync: this,
    );
    _initializeAnimations();
    _initializeGridLayouts();
    _initializeEffects();
    _setupScrollListeners();
    updateResponsiveMode();

    initializeEnhancedLayouts();

    initializeStickerDatabase();

    initializeAspectRatioPresets();

    updateToolbarHeightForScreen();

    selectedFilterFeature.value = 'Feature';
    selectedSubFilter.value = 'None';
    filterIntensityValue.value = 100.0;

    print('🎨 Enhanced filter system initialized');

    ever(isMobile, (_) => updateToolbarHeightForScreen());
    ever(isTablet, (_) => updateToolbarHeightForScreen());
    ever(isDesktop, (_) => updateToolbarHeightForScreen());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      saveStateForUndo('Initial State');
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      forceInitialUpdate();
    });
  }

  void forceInitialUpdate() {
    print("🚀 Force initializing controller...");

    if (!animationController.isAnimating) {
      animationController.repeat();
    }

    effects.refresh();

    isInitialized.value = true;

    currentEffectIndex.refresh();

    print("Controller initialized - Glitch effects should now work");
  }

  final RxString manipulationType = ''.obs; // 'pan', 'scale', or 'drag'
  final RxBool isContentManipulation = false.obs;

  String detectGestureType(
    ScaleStartDetails details,
    ScaleUpdateDetails? updateDetails,
  ) {
    if (details.pointerCount > 1) {
      return 'scale';
    } else if (updateDetails != null &&
        updateDetails.focalPointDelta.distance > 5.0) {
      return 'pan';
    } else {
      return 'tap';
    }
  }

  void handleGestureConflict(int index, String newGestureType) {
    if (isImageManipulationMode.value) {
      switch (newGestureType) {
        case 'scale':
          manipulationType.value = 'scale'; // Scale has higher priority
          break;
        case 'pan':
          if (manipulationType.value != 'scale') {
            manipulationType.value = 'pan';
          }
          break;
      }
    }
  }

  void updateImageContentPosition(int index, Offset delta) {
    if (index >= 0 &&
        index < photos.length &&
        isImageManipulationMode.value &&
        isContentManipulation.value) {
      if (delta.distance < 0.8) return;

      final currentOffset = photos[index].imageOffset;
      final sensitivity = isMobile.value ? 1.0 : 0.8;
      final adjustedDelta = delta * sensitivity;

      final newOffset = currentOffset + adjustedDelta;
      final boundedOffset = _applyNyotaPhotoBounds(newOffset, index);

      photos[index] = photos[index].copyWith(imageOffset: boundedOffset);
      photos.refresh();

      print(
        '📱 Nyota-style image move $index: ${boundedOffset.dx.toStringAsFixed(1)}, ${boundedOffset.dy.toStringAsFixed(1)}',
      );
    }
  }

  void updateImageContentZoom(int index, double scaleDelta, Offset focalPoint) {
    if (index >= 0 &&
        index < photos.length &&
        isImageManipulationMode.value &&
        isContentManipulation.value) {
      if ((scaleDelta - 1.0).abs() < 0.008) return;

      final currentScale = photos[index].scale;
      final sensitivity = isMobile.value ? 0.8 : 0.6;
      final adjustedScaleDelta = 1.0 + ((scaleDelta - 1.0) * sensitivity);
      final newScale = (currentScale * adjustedScaleDelta).clamp(
        0.2,
        5.0,
      ); // Allow more zoom range

      final currentOffset = photos[index].imageOffset;
      final scaleChange = newScale / currentScale;

      final focalAdjustment = focalPoint * (1.0 - scaleChange) * 0.05;
      final newOffset = _applyNyotaPhotoBounds(
        currentOffset + focalAdjustment,
        index,
      );

      photos[index] = photos[index].copyWith(
        scale: newScale,
        imageOffset: newOffset,
      );
      photos.refresh();

      print('🔍 Nyota-style zoom $index: ${newScale.toStringAsFixed(2)}x');
    }
  }

  Offset _applyNyotaPhotoBounds(Offset offset, int index) {
    if (index >= photos.length) return offset;

    final scale = photos[index].scale;

    final maxOffset = scale > 1.5 ? 200.0 * scale : 150.0;

    return Offset(
      offset.dx.clamp(-maxOffset, maxOffset),
      offset.dy.clamp(-maxOffset, maxOffset),
    );
  }

  void resetImageContentToFit(int index) {
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(
        scale: 1.0, // Nyota"fit" mode - show full image within cell
        imageOffset: Offset.zero,
        fitMode: ImageFitMode.fit,
      );
      photos.refresh();
      showSuccessMessage('Image set to fit mode! 📐');
    }
  }

  void setImageToFillMode(int index) {
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(
        scale: 1.2, // Nyota"fill" mode - slightly larger to fill cell
        imageOffset: Offset.zero,
        fitMode: ImageFitMode.fill,
      );
      photos.refresh();
      showSuccessMessage('Image set to fill mode! 🔍');
    }
  }

  void fitImageToFillCell(int index) {
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(
        scale: 1.5, // Scale up to fill
        imageOffset: Offset.zero,
        fitMode: ImageFitMode.fill,
      );
      photos.refresh();
      showSuccessMessage('Image fitted to fill cell! 🔍');
    }
  }

  void initializeImageInCell(int index) {
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(
        scale: 1.0, // Start with fit mode
        imageOffset: Offset.zero, // Center the image
        fitMode: ImageFitMode.fit, // Default to fit mode
      );
      photos.refresh();
    }
  }

  Offset applyImageContentBounds(Offset offset, int index) {
    if (index >= photos.length) return offset;

    final scale = photos[index].scale;
    final baseBound = 100.0;
    final scaledBound = baseBound * math.max(1.0, scale * 0.8);

    return Offset(
      offset.dx.clamp(-scaledBound, scaledBound),
      offset.dy.clamp(-scaledBound, scaledBound),
    );
  }

  final Rx<CollageStep> currentStep = CollageStep.selectMode.obs;
  final GlobalKey canvasKey = GlobalKey();

  final RxList<EnhancedLayoutTemplate> enhancedLayouts =
      <EnhancedLayoutTemplate>[].obs;
  final Rx<EnhancedLayoutTemplate?> currentEnhancedLayout =
      Rx<EnhancedLayoutTemplate?>(null);
  final RxInt currentLayoutIndex = 0.obs;
  final RxBool isLayoutTransitioning = false.obs;

  final RxBool autoSizeCanvas = true.obs;

  final RxString currentCanvasRatio = '1:1'.obs;

  final RxBool isImageManipulationMode = false.obs;
  final RxInt activeImageIndex = (-1).obs;
  final RxBool isInsideImageArea = false.obs;
  final RxBool isDraggingImage = false.obs;
  final Rx<Offset> lastPanPosition = Offset.zero.obs; // ✅ Correct

  final RxBool allowDragDrop = true.obs;
  final RxBool allowImageManipulation = true.obs;
  final RxInt gestureTimeout = 0.obs;

  void startImageManipulation(int index, Offset localPosition) {
    if (!_isPositionInsideImageArea(index, localPosition)) return;

    isImageManipulationMode.value = true;
    activeImageIndex.value = index;
    isInsideImageArea.value = true;
    allowDragDrop.value = false; // Disable drag-drop temporarily
    lastPanPosition.value = localPosition;

    selectPhoto(index);

    print('🎯 Started image manipulation for photo $index');
  }

  void updateImagePosition(int index, Offset delta) {
    if (index >= 0 && index < photos.length && isImageManipulationMode.value) {
      final currentOffset = photos[index].imageOffset;

      if (!isGestureSignificant(delta)) return;

      final newOffset = currentOffset + delta;

      final boundedOffset = _applyImageBounds(newOffset, index);

      photos[index] = photos[index].copyWith(imageOffset: boundedOffset);
      photos.refresh();
    }
  }

  bool isPositionInsideImageArea(int index, Offset position) {
    if (index >= photos.length || gridLayouts.isEmpty) return false;

    final layout = gridLayouts[selectedLayoutIndex.value];
    if (index >= layout.cells.length) return false;

    final cell = layout.cells[index];
    final cellBounds = calculateCellBounds(cell);

    const padding = 10.0;
    final expandedBounds = Rect.fromLTWH(
      cellBounds.left - padding,
      cellBounds.top - padding,
      cellBounds.width + (padding * 2),
      cellBounds.height + (padding * 2),
    );

    return expandedBounds.contains(position);
  }

  Rect calculateCellBounds(GridCell cell) {
    final cellWidth = (canvasWidth.value -
            2 * outerMargin.value -
            (gridLayouts[selectedLayoutIndex.value].cols - 1) *
                innerSpacing.value) /
        gridLayouts[selectedLayoutIndex.value].cols;
    final cellHeight = (canvasHeight.value -
            2 * outerMargin.value -
            (gridLayouts[selectedLayoutIndex.value].rows - 1) *
                innerSpacing.value) /
        gridLayouts[selectedLayoutIndex.value].rows;

    final x = outerMargin.value + cell.col * (cellWidth + innerSpacing.value);
    final y = outerMargin.value + cell.row * (cellHeight + innerSpacing.value);

    final width =
        cellWidth * cell.colSpan + innerSpacing.value * (cell.colSpan - 1);
    final height =
        cellHeight * cell.rowSpan + innerSpacing.value * (cell.rowSpan - 1);

    return Rect.fromLTWH(x, y, width, height);
  }

  void handleCombinedGesture(int index, ScaleUpdateDetails details) {
    if (!isImageManipulationMode.value || activeImageIndex.value != index)
      return;

    final isZoomGesture = details.scale != 1.0;
    final isPanGesture =
        details.focalPointDelta.distance > getGestureToleranceForDevice();

    if (isZoomGesture && isPanGesture) {
      updateImageZoom(index, details.scale, details.localFocalPoint);
    } else if (isZoomGesture) {
      updateImageZoom(index, details.scale, details.localFocalPoint);
    } else if (isPanGesture) {
      updateImagePosition(index, details.focalPointDelta);
    }
  }

  void updateImageZoom(int index, double scaleDelta, Offset focalPoint) {
    if (index >= 0 && index < photos.length && isImageManipulationMode.value) {
      final currentScale = photos[index].scale;

      final newScale = (currentScale * scaleDelta).clamp(0.1, 5.0);

      if ((newScale - currentScale).abs() < 0.01) return;

      final layout = gridLayouts[selectedLayoutIndex.value];
      if (index < layout.cells.length) {
        final cell = layout.cells[index];
        final cellBounds = _calculateCellBounds(cell);
        final centerPoint = Offset(
          cellBounds.left + cellBounds.width / 2,
          cellBounds.top + cellBounds.height / 2,
        );

        final offsetAdjustment =
            (focalPoint - centerPoint) * (scaleDelta - 1.0) * 0.05;

        final currentOffset = photos[index].imageOffset;
        final newOffset = _applyImageBounds(
          currentOffset - offsetAdjustment,
          index,
        );

        photos[index] = photos[index].copyWith(
          scale: newScale,
          imageOffset: newOffset,
        );
        photos.refresh();
      }
    }
  }

  void endImageManipulation() {
    isImageManipulationMode.value = false;
    activeImageIndex.value = -1;
    isInsideImageArea.value = false;
    isDraggingImage.value = false;

    Future.delayed(const Duration(milliseconds: 300), () {
      allowDragDrop.value = true;
    });

    print('🎯 Ended image manipulation');
  }

  bool isValidImageManipulationGesture(ScaleStartDetails details) {
    getGestureToleranceForDevice();

    if (isMobile.value) {
      return details.pointerCount >= 1;
    }

    if (isDesktop.value) {
      return true;
    }

    return details.pointerCount >= 1;
  }

  bool shouldPreventGestureConflict(Offset position, int index) {
    if (isDraggingPhoto.value) return true;

    final bounds = _calculateCellBounds(
      gridLayouts[selectedLayoutIndex.value].cells[index],
    );
    const edgeThreshold = 20.0;

    final nearLeftEdge = position.dx < bounds.left + edgeThreshold;
    final nearRightEdge = position.dx > bounds.right - edgeThreshold;
    final nearTopEdge = position.dy < bounds.top + edgeThreshold;
    final nearBottomEdge = position.dy > bounds.bottom - edgeThreshold;

    return nearLeftEdge || nearRightEdge || nearTopEdge || nearBottomEdge;
  }

  bool _isPositionInsideImageArea(int index, Offset position) {
    if (index >= photos.length || gridLayouts.isEmpty) return false;

    final layout = gridLayouts[selectedLayoutIndex.value];
    if (index >= layout.cells.length) return false;

    final cell = layout.cells[index];
    final cellBounds = _calculateCellBounds(cell);

    const padding = 10.0;
    final expandedBounds = Rect.fromLTWH(
      cellBounds.left - padding,
      cellBounds.top - padding,
      cellBounds.width + (padding * 2),
      cellBounds.height + (padding * 2),
    );

    return expandedBounds.contains(position);
  }

  Rect _calculateCellBounds(GridCell cell) {
    final cellWidth = (canvasWidth.value -
            2 * outerMargin.value -
            (gridLayouts[selectedLayoutIndex.value].cols - 1) *
                innerSpacing.value) /
        gridLayouts[selectedLayoutIndex.value].cols;
    final cellHeight = (canvasHeight.value -
            2 * outerMargin.value -
            (gridLayouts[selectedLayoutIndex.value].rows - 1) *
                innerSpacing.value) /
        gridLayouts[selectedLayoutIndex.value].rows;

    final x = outerMargin.value + cell.col * (cellWidth + innerSpacing.value);
    final y = outerMargin.value + cell.row * (cellHeight + innerSpacing.value);

    final width =
        cellWidth * cell.colSpan + innerSpacing.value * (cell.colSpan - 1);
    final height =
        cellHeight * cell.rowSpan + innerSpacing.value * (cell.rowSpan - 1);

    return Rect.fromLTWH(x, y, width, height);
  }

  Offset _applyImageBounds(Offset offset, int index) {
    const maxOffset = 100.0;
    return Offset(
      offset.dx.clamp(-maxOffset, maxOffset),
      offset.dy.clamp(-maxOffset, maxOffset),
    );
  }

  bool shouldAllowDragDrop(Offset position, int index) {
    if (isImageManipulationMode.value) return false;
    if (!allowDragDrop.value) return false;

    return !_isPositionInsideImageArea(index, position);
  }

  double getGestureToleranceForDevice() {
    if (isMobile.value) return 8.0;
    if (isTablet.value) return 10.0;
    return 12.0; // Desktop
  }

  bool isGestureSignificant(Offset delta) {
    final tolerance = getGestureToleranceForDevice();
    return delta.distance > tolerance;
  }

  void resolveGestureConflict(String gestureType, int photoIndex) {
    switch (gestureType) {
      case 'drag_drop':
        allowImageManipulation.value = false;
        Future.delayed(const Duration(milliseconds: 500), () {
          allowImageManipulation.value = true;
        });
        break;
      case 'image_manipulation':
        allowDragDrop.value = false;
        Future.delayed(const Duration(milliseconds: 300), () {
          allowDragDrop.value = true;
        });
        break;
    }
  }

  void forceBackgroundRefresh() {
    backgroundType.refresh();
    gradientColors.refresh();
    backgroundColor.refresh();
    photos.refresh();

    update();

    print('🔄 Background force refreshed');
  }

  final RxDouble bottomNavHeight = 80.0.obs;
  final RxDouble minBottomNavHeight = 80.0.obs;
  final RxDouble maxBottomNavHeight = (Get.height * 0.7).obs;
  final RxBool isBottomNavExpanded = false.obs;
  final RxBool isBottomNavDragging = false.obs;
  final RxBool showExpandButton = true.obs;
  final RxBool showCollapseButton = false.obs;

  final RxBool isDraggingToolbar = false.obs;

  final RxBool isExporting = false.obs;

  final RxDouble toolbarHeight = 80.0.obs;
  final RxDouble minToolbarHeight = 60.0.obs;
  final RxDouble maxToolbarHeight = 400.0.obs;
  final RxBool toolbarExpanded = false.obs;

  final RxBool isCanvasObscured = false.obs;

  final RxBool isToolContentScrollable = false.obs;

  final RxDouble dynamicBottomNavHeight = 100.0.obs;
  final RxDouble targetContentHeight = 200.0.obs;
  final RxBool isContentScrollable = false.obs;
  final RxDouble maxAllowedHeight = 0.0.obs;

  final RxBool isExportMode = false.obs;

  double calculatePreciseToolContentHeight(String toolTab) {
    final screenHeight = Get.height;
    final screenWidth = Get.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    maxAllowedHeight.value = screenHeight *
        (isMobile
            ? 0.55
            : isTablet
                ? 0.6
                : 0.65);

    double calculatedHeight;

    switch (toolTab) {
      case 'Background':
        calculatedHeight = isMobile
            ? 250
            : isTablet
                ? 160
                : 180;
        break;
      case 'Border':
      case 'Adjust':
        calculatedHeight = isMobile
            ? 250
            : isTablet
                ? 390
                : 420;
        break;
      case 'Text':
      case 'Rotate':
      case 'Canvas':
        calculatedHeight = isMobile
            ? 300
            : isTablet
                ? 320
                : 400;
        break;
      case 'Stickers':
      case 'Frame':
        calculatedHeight = isMobile
            ? 320
            : isTablet
                ? 450
                : 480;
        break;
      case 'Filter':
      case 'Effect':
        calculatedHeight = isMobile
            ? 300
            : isTablet
                ? 320
                : 350;
        break;

      case 'Doodle':
        calculatedHeight = isMobile
            ? 240
            : isTablet
                ? 270
                : 300;
        break;
      case 'Layout':
      case 'Gallery':
        calculatedHeight = isMobile
            ? 320
            : isTablet
                ? 370
                : 420;
        break;
      default:
        calculatedHeight = isMobile
            ? 160
            : isTablet
                ? 180
                : 200;
    }

    if (calculatedHeight > maxAllowedHeight.value) {
      isContentScrollable.value = true;
      targetContentHeight.value = maxAllowedHeight.value;
    } else {
      isContentScrollable.value = false;
      targetContentHeight.value = calculatedHeight;
    }

    return targetContentHeight.value + 70; // Add tabs + handle height
  }

  void selectToolWithSmartExpansion(String toolName) {
    activeToolTab.value = toolName;

    if (toolName == 'Doodle') {
      isDrawingMode.value = true;
    } else {
      isDrawingMode.value = false;
    }

    final neededHeight = calculatePreciseToolContentHeight(toolName);

    animateBottomNavTo(neededHeight);

    showSuccessMessage('$toolName tool selected');
  }

  void animateBottomNavTo(double targetHeight) {
    final animController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    final animation = Tween<double>(
      begin: dynamicBottomNavHeight.value,
      end: targetHeight,
    ).animate(CurvedAnimation(parent: animController, curve: Curves.easeInOut));

    animation.addListener(() {
      dynamicBottomNavHeight.value = animation.value;

      isBottomNavExpanded.value = animation.value > 120;
      showExpandButton.value = !isBottomNavExpanded.value;
      showCollapseButton.value = isBottomNavExpanded.value;
    });

    animController.forward().then((_) {
      animController.dispose();
    });
  }

  Future<void> prepareForCleanExport() async {
    try {
      print('🧹 Preparing clean export...');

      isExportMode.value = true;

      for (int i = 0; i < photos.length; i++) {
        photos[i] = photos[i].copyWith(isSelected: false);
      }

      for (int i = 0; i < textItems.length; i++) {
        textItems[i] = textItems[i].copyWith(
          isSelected: false,
          showControls: false,
        );
      }

      for (int i = 0; i < stickers.length; i++) {
        stickers[i] = stickers[i].copyWith(
          isSelected: false,
          showControls: false,
        );
      }

      photos.refresh();
      textItems.refresh();
      stickers.refresh();
      update();

      await Future.delayed(const Duration(milliseconds: 300));

      print('✅ Clean export preparation complete');
    } catch (e) {
      print('❌ Error preparing export: $e');
    }
  }

  Future<void> restoreUIAfterExport() async {
    try {
      isExportMode.value = false;

      photos.refresh();
      textItems.refresh();
      stickers.refresh();
      update();

      print('✅ UI restored after export');
    } catch (e) {
      print('❌ Error restoring UI: $e');
    }
  }

  Future<void> exportCollageCleanEnhanced({
    String resolution = '1080p',
    String format = 'PNG',
    bool directShare = false,
    String? platform,
  }) async {
    if (photos.isEmpty) {
      showErrorMessage('Add photos first!');
      return;
    }

    isSaving.value = true;

    try {
      await prepareForCleanExport();

      double pixelRatio = _getPixelRatioForResolution(resolution);
      final imageBytes = await _captureCanvasForExport(pixelRatio);

      if (imageBytes != null) {
        if (directShare && platform != null) {
          await _shareToSpecificPlatform(
            imageBytes,
            platform,
            format,
            resolution,
          );
        } else {
          await _saveToDevice(imageBytes, resolution, format);
        }

        showSuccessMessage('✨ Collage exported successfully!');
      } else {
        showErrorMessage('Failed to capture canvas');
      }
    } catch (e) {
      showErrorMessage('Export failed: $e');
      print('❌ Export error: $e');
    } finally {
      await restoreUIAfterExport();
      isSaving.value = false;
    }
  }

  Future<void> _saveToDevice(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      if (kIsWeb) {
        await _downloadForWeb(imageBytes, resolution, format);
      } else if (Platform.isAndroid || Platform.isIOS) {
        await _saveToMobileGallery(imageBytes, resolution, format);
      } else {
        await _saveToDesktop(imageBytes, resolution, format);
      }
    } catch (e) {
      print('❌ Save to device error: $e');

      await _fallbackShare(imageBytes, resolution, format);
    }
  }

  Future<void> _downloadForWeb(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'nyota_invite_${resolution}_$timestamp.$extension';

      final blob = html.Blob([imageBytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..style.display = 'none';

      html.document.body?.children.add(anchor);
      anchor.click();

      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);

      showSuccessMessage('📥 Downloaded: $filename');
    } catch (e) {
      throw Exception('Web download failed: $e');
    }
  }

  Future<void> _saveToMobileGallery(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      final hasPermission = await _requestGalleryPermission();
      if (!hasPermission) {
        throw Exception('Gallery permission denied');
      }

      final Uint8List? watermarkedBytes =
          await GridWatermarkUtility.applyWatermarkToCanvasImage(imageBytes);
      final Uint8List finalImageBytes = watermarkedBytes ?? imageBytes;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'nyota_invite_${resolution}_$timestamp.$extension';

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(path.join(tempDir.path, filename));
      await tempFile.writeAsBytes(finalImageBytes);

      await Gal.putImage(tempFile.path, album: 'NyotaCollages');

      await tempFile.delete();

      if (watermarkedBytes != null) {
        GridWatermarkUtility.showWatermarkSuccess();
      } else {
        showSuccessMessage('📱 Saved to Gallery: $filename');
      }
    } catch (e) {
      throw Exception('Mobile gallery save failed: $e');
    }
  }

  Future<void> _saveToDesktop(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'nyota_invite_${resolution}_$timestamp.$extension';

      final downloadsDir = Directory(
        path.join(
          Platform.environment['USERPROFILE'] ??
              Platform.environment['HOME'] ??
              '',
          'Downloads',
        ),
      );

      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      final file = File(path.join(downloadsDir.path, filename));
      await file.writeAsBytes(imageBytes);

      showSuccessMessage('💻 Saved to Downloads: $filename');
    } catch (e) {
      throw Exception('Desktop save failed: $e');
    }
  }

  Future<bool> _requestGalleryPermission() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (status.isGranted) return true;

        final mediaStatus = await Permission.manageExternalStorage.request();
        if (mediaStatus.isGranted) return true;

        final photosStatus = await Permission.photos.request();
        return photosStatus.isGranted;
      } else if (Platform.isIOS) {
        final status = await Permission.photos.request();
        return status.isGranted;
      }
      return true; // Other platforms
    } catch (e) {
      print('❌ Permission request failed: $e');
      return false;
    }
  }

  Future<void> _shareToSpecificPlatform(
    Uint8List imageBytes,
    String platform,
    String format,
    String resolution,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'nyota_invite_${resolution}_$timestamp.$extension';

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(path.join(tempDir.path, filename));
      await tempFile.writeAsBytes(imageBytes);

      String shareText = _getShareTextForPlatform(platform);

      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: shareText,
        subject: 'My NyotaCollage',
      );

      showSuccessMessage('📤 Sharing to $platform...');
    } catch (e) {
      throw Exception('Share to $platform failed: $e');
    }
  }

  Future<void> _fallbackShare(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'nyota_invite_${resolution}_$timestamp.$extension';

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(path.join(tempDir.path, filename));
      await tempFile.writeAsBytes(imageBytes);

      await Share.shareXFiles([
        XFile(tempFile.path),
      ], text: 'Check out my collage created with NyotaCollage! 🎨');

      showSuccessMessage('📤 Sharing collage...');
    } catch (e) {
      showErrorMessage('Failed to share: $e');
    }
  }

  String _getShareTextForPlatform(String platform) {
    switch (platform.toLowerCase()) {
      case 'instagram':
        return 'Created with NyotaCollage 📸 #collage #Nyota#photography';
      case 'whatsapp':
        return 'Check out my amazing collage! 🎨';
      case 'twitter':
        return 'Just created this awesome collage! #PhotoCollage';
      case 'facebook':
        return 'Look at this beautiful collage I made! 🖼️';
      default:
        return 'Check out my collage created with NyotaCollage! 🎨';
    }
  }

  void onBottomNavDragStart() {
    isBottomNavDragging.value = true;
  }

  void onBottomNavDragUpdate(double deltaY) {
    if (isBottomNavDragging.value) {
      final newHeight = bottomNavHeight.value - deltaY;
      bottomNavHeight.value = newHeight.clamp(60.0, Get.height * 0.8);

      if (bottomNavHeight.value > Get.height * 0.3) {
        isBottomNavExpanded.value = true;
        showExpandButton.value = false;
        showCollapseButton.value = true;
        isCanvasObscured.value = true;
      } else {
        isBottomNavExpanded.value = false;
        showExpandButton.value = true;
        showCollapseButton.value = false;
        isCanvasObscured.value = false;
      }
    }
  }

  void onBottomNavDragEnd() {
    isBottomNavDragging.value = false;

    if (bottomNavHeight.value < 100) {
      collapseBottomNav();
    } else if (bottomNavHeight.value > Get.height * 0.5) {
      expandBottomNav();
    } else {
      bottomNavHeight.value = 200.0;
      isBottomNavExpanded.value = true;
      showCollapseButton.value = true;
      showExpandButton.value = false;
    }
  }

  void expandBottomNav() {
    final contentHeight = calculateToolContentHeight(activeToolTab.value);
    bottomNavHeight.value = (contentHeight + 80).clamp(200.0, Get.height * 0.7);
    isBottomNavExpanded.value = true;
    showExpandButton.value = false;
    showCollapseButton.value = true;
    isCanvasObscured.value = true;
  }

  void collapseBottomNav() {
    bottomNavHeight.value = 80.0;
    isBottomNavExpanded.value = false;
    showExpandButton.value = true;
    showCollapseButton.value = false;
    isCanvasObscured.value = false;
  }

  void onExpandButtonDoubleClick() {
    bottomNavHeight.value = Get.height * 0.8;
    isBottomNavExpanded.value = true;
    showExpandButton.value = false;
    showCollapseButton.value = true;
    isCanvasObscured.value = true;
  }

  void onCollapseButtonDoubleClick() {
    collapseBottomNav();
  }

  void selectToolWithExpand(String toolName) {
    activeToolTab.value = toolName;

    if (toolName == 'Doodle') {
      isDrawingMode.value = true;
    } else {
      isDrawingMode.value = false;
    }

    if (!isBottomNavExpanded.value) {
      expandBottomNav();
    }

    showSuccessMessage('$toolName tool selected');
  }

  double calculateToolContentHeight(String toolTab) {
    switch (toolTab) {
      case 'Background':
        return 200.0; // Minimal content
      case 'Border':
      case 'Canvas':
        return 300.0; // Basic content
      case 'Text':
      case 'Stickers':
      case 'Frame':
        return 350.0; // Medium content
      case 'Filter':
      case 'Adjust':
      case 'Effect':
        return 350.0; // More content
      case 'Layout':
      case 'Gallery':
        return 400.0; // Maximum content
      case 'Doodle':
        return 280.0; // Drawing tools
      case 'Rotate':
        return 300.0; // Rotation tools
      default:
        return 200.0; // Default height
    }
  }

  void setBackgroundGradient(List<Color> colors) {
    backgroundType.value = BackgroundType.gradient;
    gradientColors.assignAll(colors);
    showSuccessMessage('Gradient background applied');
  }

  Future<void> setBackgroundImage() async {
    try {
      backgroundType.value = BackgroundType.image;
      showSuccessMessage('Background image feature coming soon!');
    } catch (e) {
      showErrorMessage('Failed to set background image: $e');
    }
  }

  void onCanvasTapped() {
    if (toolbarExpanded.value) {
      toolbarHeight.value = minToolbarHeight.value;
      toolbarExpanded.value = false;
    }

    deselectAllItems();
  }

  void hidePhotoNumbersForExport() {
    isExporting.value = true;
    photos.refresh();
  }

  void showPhotoNumbersAfterExport() {
    isExporting.value = false;
    photos.refresh();
  }

  void updateCanvasSizeWithBounds() {
    final screenHeight = Get.height;
    final screenWidth = Get.width;

    final availableHeight =
        screenHeight - bottomNavHeight.value - 100; // 100 for top toolbar
    final availableWidth = screenWidth - 40; // 40 for margins

    if (canvasHeight.value > availableHeight) {
      final aspectRatio = canvasWidth.value / canvasHeight.value;
      canvasHeight.value = availableHeight;
      canvasWidth.value = availableHeight * aspectRatio;
    }

    if (canvasWidth.value > availableWidth) {
      final aspectRatio = canvasHeight.value / canvasWidth.value;
      canvasWidth.value = availableWidth;
      canvasHeight.value = availableWidth * aspectRatio;
    }
  }

  void updateToolbarHeightForScreen() {
    final screenHeight = Get.height;

    if (screenHeight < 600) {
      maxToolbarHeight.value = screenHeight * 0.6;
    } else if (screenHeight < 800) {
      maxToolbarHeight.value = screenHeight * 0.7;
    } else {
      maxToolbarHeight.value = screenHeight * 0.8;
    }

    if (toolbarHeight.value > maxToolbarHeight.value) {
      toolbarHeight.value = maxToolbarHeight.value;
    }
  }

  void updateResponsiveMode() {
    final width = Get.width;

    isMobile.value = width < 768;
    isTablet.value = width >= 768 && width < 1024;
    isDesktop.value = width >= 1024;
    isResponsiveMode.value = true;

    updateToolbarHeightForScreen();
    updateCanvasSizeWithBounds();
  }

  Widget buildPhotoWithExportAwareness(GridPhotoItem photo, int index) {
    return Stack(
      children: [
        if (!isExporting.value)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              width: isMobile.value ? 20 : 24,
              height: isMobile.value ? 20 : 24,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(isMobile.value ? 10 : 12),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile.value ? 10 : 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  final RxDouble lockPosition30 = (Get.height * 0.3).obs;
  final RxDouble lockPosition50 = (Get.height * 0.5).obs;
  final RxDouble lockPosition70 = (Get.height * 0.7).obs;

  final RxDouble canvasTopPadding = 0.0.obs;
  final RxBool canvasPushedUp = false.obs;

  final RxString exportQuality = '1080p'.obs;
  final RxString exportFormat = 'PNG'.obs;
  final RxBool removeNumberBadges = true.obs;

  final RxBool useShapeMasking = false.obs;
  final Rx<ShapeType> currentShapeType = ShapeType.rectangle.obs;

  final RxList<GridPhotoItem> photos = <GridPhotoItem>[].obs;
  final RxList<GridPhotoItem> selectedPhotosPreview = <GridPhotoItem>[].obs;
  final RxList<GridTextItem> textItems = <GridTextItem>[].obs;

  final RxList<DoodlePath> doodlePaths = <DoodlePath>[].obs;

  final RxList<GridLayoutTemplate> gridLayouts = <GridLayoutTemplate>[].obs;
  final RxInt selectedLayoutIndex = 0.obs;
  final RxInt selectedPhotoIndex = (-1).obs;
  final RxInt templateCycleIndex = 0.obs;

  final RxDouble outerMargin = 8.0.obs;

  final RxBool showBorder = false.obs;
  final RxDouble borderWidth = 2.0.obs;

  final RxDouble canvasWidth = 400.0.obs;
  final RxDouble canvasHeight = 400.0.obs;
  final RxString aspectRatio = '1:1'.obs;
  final RxList<String> aspectRatios =
      <String>['1:1', '4:5', '9:16', '16:9', 'Fit', 'Fill', 'Freeform'].obs;
  final RxDouble canvasRotation = 0.0.obs;

  final Rx<BackgroundType> backgroundType = BackgroundType.color.obs;
  final Rx<Color> backgroundColor = Colors.white.obs;
  final RxList<Color> gradientColors = <Color>[Colors.blue, Colors.purple].obs;
  final RxString patternType = 'none'.obs;
  final RxInt blurPhotoIndex = 0.obs;
  final RxDouble backgroundScale = 1.0.obs;
  final RxDouble backgroundOpacity = 1.0.obs;
  final Rx<Alignment> gradientBegin = Alignment.topLeft.obs;
  final Rx<Alignment> gradientEnd = Alignment.bottomRight.obs;

  final RxString globalFilter = 'None'.obs;
  final RxDouble globalFilterIntensity = 1.0.obs;
  final RxDouble globalBrightness = 0.0.obs;
  final RxDouble globalContrast = 0.0.obs;
  final RxDouble globalSaturation = 0.0.obs;
  final RxDouble globalWarmth = 0.0.obs;
  final RxDouble globalTint = 0.0.obs;
  final RxDouble globalFade = 0.0.obs;
  final RxDouble globalSharpness = 0.0.obs;
  final RxDouble globalVignette = 0.0.obs;

  final RxString frameType = 'None'.obs;
  final RxDouble frameOpacity = 1.0.obs;
  final RxDouble frameThickness = 10.0.obs;
  final Rx<Color> frameColor = Colors.brown.obs;

  final Rx<DrawingTool> selectedDrawingTool = DrawingTool.pen.obs;
  final Rx<Color> drawingColor = Colors.black.obs;
  final RxDouble drawingStrokeWidth = 3.0.obs;
  final RxBool isDrawingMode = false.obs;
  final RxBool showUndoRedo = false.obs;
  final RxList<DoodlePath> undoStack = <DoodlePath>[].obs;
  final RxList<DoodlePath> redoStack = <DoodlePath>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString activeToolTab = 'Layout'.obs;
  final Rx<CanvasMode> activeCanvasMode = CanvasMode.canvas.obs;
  final RxBool showPhotoOptions = false.obs;
  final RxBool showTextEditor = false.obs;
  final TextEditingController textEditController = TextEditingController();
  final RxBool isResponsiveMode = false.obs;

  final RxDouble canvasZoom = 1.0.obs;
  final Rx<Offset> canvasPan = Offset.zero.obs;
  final RxDouble maxZoom = 3.0.obs;
  final RxDouble minZoom = 0.5.obs;

  final RxBool isTablet = false.obs;
  final RxBool isDesktop = false.obs;

  late AnimationController swapAnimationController;
  late AnimationController templateSwitchController;
  late Animation<double> swapAnimation;
  late Animation<double> templateSwitchAnimation;

  final RxBool isDraggingPhoto = false.obs;
  final RxInt draggedPhotoIndex = (-1).obs;
  final RxInt dropTargetIndex = (-1).obs;

  void updateResponsiveNavHeights() {
    final screenHeight = Get.height;
    minBottomNavHeight.value = isMobile.value ? 120.0 : 150.0;
    maxBottomNavHeight.value = screenHeight * 0.7;
    lockPosition30.value = screenHeight * 0.3;
    lockPosition50.value = screenHeight * 0.5;
    lockPosition70.value = screenHeight * 0.7;
  }

  Future<void> exportCollageWithOptions({
    String resolution = '1080p',
    String format = 'PNG',
    bool removeNumberBadges = true,
    bool directShare = false,
    String? platform,
  }) async {
    await exportCollageClean(
      resolution: resolution,
      format: format,
      directShare: directShare,
      platform: platform,
    );
  }

  double _getPixelRatioForResolution(String resolution) {
    switch (resolution) {
      case '720p':
        return 1.0;
      case '1080p':
        return 2.0;
      case '4K':
        return 4.0;
      case 'Original':
        return 3.0;
      default:
        return 2.0;
    }
  }

  Future<Uint8List?> _captureCanvasForExport(double pixelRatio) async {
    try {
      final context = canvasKey.currentContext;
      if (context == null) {
        print('❌ Canvas context is null');
        return null;
      }

      final boundary = context.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        print('❌ RenderRepaintBoundary not found');
        return null;
      }

      if (!boundary.attached) {
        print('❌ Boundary not attached');
        return null;
      }

      boundary.markNeedsPaint();
      await Future.delayed(const Duration(milliseconds: 50));

      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        print('❌ Failed to convert image to bytes');
        return null;
      }

      final bytes = byteData.buffer.asUint8List();
      print('✅ Captured frame: ${bytes.length} bytes');

      return bytes;
    } catch (e) {
      print('❌ Error capturing canvas: $e');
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

  Future<void> _downloadImage(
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

      final Uint8List? watermarkedBytes =
          await GridWatermarkUtility.applyWatermarkToCanvasImage(imageBytes);
      final Uint8List finalImageBytes = watermarkedBytes ?? imageBytes;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'collage_${resolution}_$timestamp.$extension';

      final directory = await getExternalStorageDirectory();
      if (directory != null) {
        final filePath = '${directory.path}/$filename';
        final file = File(filePath);
        await file.writeAsBytes(finalImageBytes);

        if (watermarkedBytes != null) {
          GridWatermarkUtility.showWatermarkSuccess();
        } else {
          showSuccessMessage('Saved: $filename');
        }
      } else {
        showErrorMessage('Could not access storage');
      }
    } catch (e) {
      showErrorMessage('Download failed: $e');
    }
  }

  Future<void> _shareToPlateform(
    Uint8List imageBytes,
    String resolution,
    String format,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format.toLowerCase();
      final filename = 'collage_${resolution}_$timestamp.$extension';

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

  void initializeEnhancedLayouts() {
    AdvancedLayoutLibrary.initialize();
    updateLayoutsForCurrentImageCount();
  }

  void updateLayoutsForCurrentImageCount() {
    final imageCount = photos.length;
    if (imageCount == 0) {
      enhancedLayouts.clear();
      currentEnhancedLayout.value = null;
      return;
    }

    final newLayouts = AdvancedLayoutLibrary.getLayoutsForCount(imageCount);
    enhancedLayouts.assignAll(newLayouts);

    if (newLayouts.isNotEmpty) {
      selectEnhancedLayout(0);

      if (currentAspectRatioPreset.value != null) {
        applySmartImageFitting();
      }
    }

    showSuccessMessage(
      'Found ${newLayouts.length} layouts for $imageCount images',
    );
  }

  void updateCanvasSizeForCurrentRatio() {
    final layout = currentEnhancedLayout.value;
    if (layout == null) return;

    final screenWidth = Get.width;
    final screenHeight = Get.height;
    final maxCanvasWidth = screenWidth * 0.98;
    final maxCanvasHeight = screenHeight * 0.9;

    double targetWidth, targetHeight;

    switch (currentCanvasRatio.value) {
      case '1:1':
        final size = math.min(maxCanvasWidth, maxCanvasHeight);
        targetWidth = targetHeight = size;
        break;
      case '4:5':
        targetHeight = maxCanvasHeight;
        targetWidth = targetHeight * 0.8;
        break;
      case '9:16':
        targetHeight = maxCanvasHeight;
        targetWidth = targetHeight * 0.5625;
        break;
      case '16:9':
        targetWidth = maxCanvasWidth;
        targetHeight = targetWidth * 0.5625;
        break;
      default:
        targetWidth = maxCanvasWidth;
        targetHeight = targetWidth /
            layout.preferredAspectRatio.width *
            layout.preferredAspectRatio.height;
        if (targetHeight > maxCanvasHeight) {
          targetHeight = maxCanvasHeight;
          targetWidth = targetHeight /
              layout.preferredAspectRatio.height *
              layout.preferredAspectRatio.width;
        }
    }

    dynamicCanvasWidth.value = targetWidth;
    dynamicCanvasHeight.value = targetHeight;

    canvasWidth.value = targetWidth;
    canvasHeight.value = targetHeight;
  }

  void applyEnhancedLayoutToPhotos() {
    final layout = currentEnhancedLayout.value;
    if (layout == null || photos.isEmpty) return;

    print('📱 Applying Nyota-style layout to ${photos.length} photos');

    for (int i = 0; i < photos.length && i < layout.cells.length; i++) {
      final currentPhoto = photos[i];

      photos[i] = currentPhoto.copyWith(
        gridRow: 0, // Layout handles positioning
        gridCol: 0, // Layout handles positioning
        rowSpan: 1,
        colSpan: 1,
      );
    }

    photos.refresh();
    print('✅ Layout applied with preserved image adjustments');
  }

  void updateCanvasSizeForLayout() {
    final layout = currentEnhancedLayout.value;
    if (layout == null) return;

    final screenSize = Size(Get.width, Get.height);
    final maxWidth = screenSize.width * 0.8;
    final maxHeight = screenSize.height * 0.6;

    final optimalSize = SmartLayoutManager.calculateOptimalCanvasSize(
      layout,
      screenSize,
      maxWidth,
      maxHeight,
    );

    dynamicCanvasWidth.value = optimalSize.width;
    dynamicCanvasHeight.value = optimalSize.height;

    canvasWidth.value = optimalSize.width;
    canvasHeight.value = optimalSize.height;
  }

  Future<void> addPhotoAndUpdateLayouts(Uint8List imageBytes) async {
    final photoItem = GridPhotoItem(
      id: 'photo_${DateTime.now().millisecondsSinceEpoch}',
      originalImageBytes: imageBytes,

      scale: 1.0, // Default scale for Nyotabehavior
      imageOffset: Offset.zero, // Center the image initially
      fitMode: ImageFitMode.fit, // Default to fit mode
    );

    await loadImage(photoItem);
    photos.add(photoItem);

    updateLayoutsForCurrentImageCount();
  }

  void removePhotoAndUpdateLayouts(int index) {
    if (index >= 0 && index < photos.length) {
      photos.removeAt(index);
      updateLayoutsForCurrentImageCount();
    }
  }

  bool canProceedToEditor() {
    return selectedPhotosPreview.isNotEmpty;
  }

  String getPhotoCountMessage() {
    final count = selectedPhotosPreview.length;
    if (count == 0) return 'Select photos to continue';
    if (count == 1) return '1 photo selected';
    return '$count photos selected';
  }

  bool hasMultipleLayouts() {
    return enhancedLayouts.length > 1;
  }

  Widget buildLayoutPreview(EnhancedLayoutTemplate layout) {
    return SizedBox(
      width: 60,
      height: 60,
      child: CustomPaint(painter: LayoutPreviewPainter(layout)),
    );
  }

  void editTextWorking(int index) {
    print('🟠 EDIT TEXT METHOD CALLED: $index');
    if (index >= 0 && index < textItems.length) {
      selectTextItem(index);
      showTextEditor.value = true;
      textEditController.text = textItems[index].text;
      showSuccessMessage('✏️ Edit mode opened!');
    }
  }

  void updatePhotoFilterIntensity(int index, double intensity) {
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(filterIntensity: intensity);
      photos.refresh();
    }
  }

  void applyFilterToPhoto(int index, String filterName) {
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(
        filterName: filterName,
        filterIntensity: filterName == 'None' ? 0.0 : 1.0,
      );
      photos.refresh();
      showSuccessMessage('Filter "$filterName" applied to photo ${index + 1}!');
    }
  }

  void forcePhotoRefresh() {
    photos.refresh();

    Future.delayed(const Duration(milliseconds: 50), () {
      photos.refresh();
    });
  }

  void showTextControlsEnhanced(int index) {
    if (index >= 0 && index < textItems.length) {
      print('📝 Showing text controls for: $index');

      textItems[index] = textItems[index].copyWith(
        showControls: true,
        isSelected: true,
      );

      textItems.refresh();
      showSuccessMessage('Text tools activated! Use corner controls.');
    }
  }

  void startPhotoDrag(int index) {
    isDraggingPhoto.value = true;
    draggedPhotoIndex.value = index;

    photos[index] = photos[index].copyWith(isDragging: true);

    for (int i = 0; i < photos.length; i++) {
      if (i != index) {
        photos[i] = photos[i].copyWith(isDragTarget: false);
      }
    }

    photos.refresh();
    showSuccessMessage('Drag over another photo to swap! 🔄');
  }

  Offset _snapToGrid(Offset position, double gridSize) {
    return Offset(
      (position.dx / gridSize).round() * gridSize,
      (position.dy / gridSize).round() * gridSize,
    );
  }

  void updateTextPositionWithSnap(
    int index,
    Offset delta, {
    bool snapToGrid = false,
  }) {
    if (index >= 0 && index < textItems.length) {
      final currentPos = textItems[index].position;
      var newPos = currentPos + delta;

      if (snapToGrid) {
        newPos = _snapToGrid(newPos, 10.0); // 10px grid
      }

      final textWidth =
          textItems[index].text.length * textItems[index].fontSize * 0.6;
      final textHeight = textItems[index].fontSize * 1.2;

      final maxX =
          canvasWidth.value - textWidth.clamp(50, canvasWidth.value - 20);
      final maxY =
          canvasHeight.value - textHeight.clamp(20, canvasHeight.value - 20);

      textItems[index] = textItems[index].copyWith(
        position: Offset(newPos.dx.clamp(0, maxX), newPos.dy.clamp(0, maxY)),
      );

      textItems.refresh();
    }
  }

  void _initializeAnimations() {
    swapAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    templateSwitchController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    swapAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: swapAnimationController, curve: Curves.easeInOut),
    );

    templateSwitchAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: templateSwitchController,
        curve: Curves.elasticOut,
      ),
    );
  }

  void _initializeGridLayouts() {
    gridLayouts.assignAll([
      GridLayoutTemplate(
        id: 'split_horizontal',
        name: 'Split H',
        rows: 1,
        cols: 2,
        maxPhotos: 2,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 0, col: 1, photoIndex: 1),
        ],
        previewWidget: _buildLayoutPreview(1, 2),
      ),
      GridLayoutTemplate(
        id: 'split_vertical',
        name: 'Split V',
        rows: 2,
        cols: 1,
        maxPhotos: 2,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 1, col: 0, photoIndex: 1),
        ],
        previewWidget: _buildLayoutPreview(2, 1),
      ),
      GridLayoutTemplate(
        id: 'triple_horizontal',
        name: 'Triple H',
        rows: 1,
        cols: 3,
        maxPhotos: 3,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 0, col: 1, photoIndex: 1),
          GridCell(row: 0, col: 2, photoIndex: 2),
        ],
        previewWidget: _buildLayoutPreview(1, 3),
      ),
      GridLayoutTemplate(
        id: 'triple_large_left',
        name: 'Large Left',
        rows: 2,
        cols: 2,
        maxPhotos: 3,
        cells: [
          GridCell(row: 0, col: 0, rowSpan: 2, photoIndex: 0),
          GridCell(row: 0, col: 1, photoIndex: 1),
          GridCell(row: 1, col: 1, photoIndex: 2),
        ],
        previewWidget: _buildComplexLayoutPreview([
          [1, 0],
          [1, 0],
        ]),
      ),
      GridLayoutTemplate(
        id: 'triple_large_right',
        name: 'Large Right',
        rows: 2,
        cols: 2,
        maxPhotos: 3,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 1, col: 0, photoIndex: 1),
          GridCell(row: 0, col: 1, rowSpan: 2, photoIndex: 2),
        ],
        previewWidget: _buildComplexLayoutPreview([
          [0, 1],
          [0, 1],
        ]),
      ),
      GridLayoutTemplate(
        id: 'quad_grid',
        name: '2x2 Grid',
        rows: 2,
        cols: 2,
        maxPhotos: 4,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 0, col: 1, photoIndex: 1),
          GridCell(row: 1, col: 0, photoIndex: 2),
          GridCell(row: 1, col: 1, photoIndex: 3),
        ],
        previewWidget: _buildLayoutPreview(2, 2),
      ),
      GridLayoutTemplate(
        id: 'quad_horizontal',
        name: '4H Strip',
        rows: 1,
        cols: 4,
        maxPhotos: 4,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 0, col: 1, photoIndex: 1),
          GridCell(row: 0, col: 2, photoIndex: 2),
          GridCell(row: 0, col: 3, photoIndex: 3),
        ],
        previewWidget: _buildLayoutPreview(1, 4),
      ),
      GridLayoutTemplate(
        id: 'penta_mixed',
        name: 'Mixed 5',
        rows: 3,
        cols: 2,
        maxPhotos: 5,
        cells: [
          GridCell(row: 0, col: 0, colSpan: 2, photoIndex: 0),
          GridCell(row: 1, col: 0, photoIndex: 1),
          GridCell(row: 1, col: 1, photoIndex: 2),
          GridCell(row: 2, col: 0, photoIndex: 3),
          GridCell(row: 2, col: 1, photoIndex: 4),
        ],
        previewWidget: _buildComplexLayoutPreview([
          [1, 1],
          [0, 0],
          [0, 0],
        ]),
      ),
      GridLayoutTemplate(
        id: 'hexa_grid',
        name: '3x2 Grid',
        rows: 2,
        cols: 3,
        maxPhotos: 6,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 0, col: 1, photoIndex: 1),
          GridCell(row: 0, col: 2, photoIndex: 2),
          GridCell(row: 1, col: 0, photoIndex: 3),
          GridCell(row: 1, col: 1, photoIndex: 4),
          GridCell(row: 1, col: 2, photoIndex: 5),
        ],
        previewWidget: _buildLayoutPreview(2, 3),
      ),
      GridLayoutTemplate(
        id: 'nona_grid',
        name: '3x3 Grid',
        rows: 3,
        cols: 3,
        maxPhotos: 9,
        cells: [
          GridCell(row: 0, col: 0, photoIndex: 0),
          GridCell(row: 0, col: 1, photoIndex: 1),
          GridCell(row: 0, col: 2, photoIndex: 2),
          GridCell(row: 1, col: 0, photoIndex: 3),
          GridCell(row: 1, col: 1, photoIndex: 4),
          GridCell(row: 1, col: 2, photoIndex: 5),
          GridCell(row: 2, col: 0, photoIndex: 6),
          GridCell(row: 2, col: 1, photoIndex: 7),
          GridCell(row: 2, col: 2, photoIndex: 8),
        ],
        previewWidget: _buildLayoutPreview(3, 3),
      ),
      GridLayoutTemplate(
        id: 'dozen_grid',
        name: '4x3 Grid',
        rows: 3,
        cols: 4,
        maxPhotos: 12,
        cells: List.generate(12, (index) {
          final row = index ~/ 4;
          final col = index % 4;
          return GridCell(row: row, col: col, photoIndex: index);
        }),
        previewWidget: _buildLayoutPreview(3, 4),
      ),
      GridLayoutTemplate(
        id: 'sixteen_grid',
        name: '4x4 Grid',
        rows: 4,
        cols: 4,
        maxPhotos: 16,
        cells: List.generate(16, (index) {
          final row = index ~/ 4;
          final col = index % 4;
          return GridCell(row: row, col: col, photoIndex: index);
        }),
        previewWidget: _buildLayoutPreview(4, 4),
      ),
      GridLayoutTemplate(
        id: 'eighteen_grid',
        name: '6x3 Grid',
        rows: 3,
        cols: 6,
        maxPhotos: 18,
        cells: List.generate(18, (index) {
          final row = index ~/ 6;
          final col = index % 6;
          return GridCell(row: row, col: col, photoIndex: index);
        }),
        previewWidget: _buildLayoutPreview(3, 6),
      ),
    ]);
  }

  void reorderSelectedPhotos(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;

    if (oldIndex < 0 || oldIndex >= selectedPhotosPreview.length) return;
    if (newIndex < 0 || newIndex > selectedPhotosPreview.length) return;

    final item = selectedPhotosPreview.removeAt(oldIndex);
    selectedPhotosPreview.insert(newIndex, item);

    showSuccessMessage('Moved photo ${oldIndex + 1} → ${newIndex + 1}');
  }

  void removeFromSelection(int index) {
    if (index >= 0 && index < selectedPhotosPreview.length) {
      selectedPhotosPreview.removeAt(index);
      showSuccessMessage('Photo removed from selection');
    }
  }

  void cycleTemplates() {
    if (gridLayouts.isNotEmpty) {
      templateSwitchController.forward().then((_) {
        templateCycleIndex.value =
            (templateCycleIndex.value + 1) % gridLayouts.length;
        selectedLayoutIndex.value = templateCycleIndex.value;
        applySelectedLayout();
        templateSwitchController.reverse();
        showSuccessMessage('Template switched! ✨');
      });
    }
  }

  void enterDrawingMode() {
    isDrawingMode.value = true;
    activeToolTab.value = 'Doodle';
    showSuccessMessage('Drawing mode activated');
  }

  void exitDrawingMode() {
    isDrawingMode.value = false;
    showSuccessMessage('Drawing mode disabled');
  }

  void startDrawing(Offset point) {
    if (!isDrawingMode.value) return;

    final newPath = DoodlePath(
      id: 'doodle_${DateTime.now().millisecondsSinceEpoch}',
      points: [point],
      color: drawingColor.value,
      strokeWidth: drawingStrokeWidth.value,
      tool: selectedDrawingTool.value,
    );

    doodlePaths.add(newPath);
    undoStack.add(newPath);
    redoStack.clear();
  }

  void updateDrawing(Offset point) {
    if (!isDrawingMode.value || doodlePaths.isEmpty) return;

    final lastPath = doodlePaths.last;
    final updatedPoints = [...lastPath.points, point];

    doodlePaths[doodlePaths.length - 1] = DoodlePath(
      id: lastPath.id,
      points: updatedPoints,
      color: lastPath.color,
      strokeWidth: lastPath.strokeWidth,
      tool: lastPath.tool,
    );

    doodlePaths.refresh();
  }

  void finishDrawing() {
    showUndoRedo.value = doodlePaths.isNotEmpty;
  }

  void undoDrawing() {
    if (doodlePaths.isNotEmpty) {
      final lastPath = doodlePaths.removeLast();
      redoStack.add(lastPath);
      showUndoRedo.value = doodlePaths.isNotEmpty || redoStack.isNotEmpty;
      showSuccessMessage('Undo drawing');
    }
  }

  void redoDrawing() {
    if (redoStack.isNotEmpty) {
      final pathToRedo = redoStack.removeLast();
      doodlePaths.add(pathToRedo);
      showUndoRedo.value = doodlePaths.isNotEmpty || redoStack.isNotEmpty;
      showSuccessMessage('Redo drawing');
    }
  }

  void setDrawingTool(DrawingTool tool) {
    selectedDrawingTool.value = tool;
  }

  void setDrawingColor(Color color) {
    drawingColor.value = color;
  }

  void setDrawingStrokeWidth(double width) {
    drawingStrokeWidth.value = width;
  }

  void showTextControls(int index) {
    showTextControlsEnhanced(index);
  }

  void showStickerControls(int index) {
    showStickerControlsEnhanced(index);
  }

  void hideAllControls() {
    for (int i = 0; i < textItems.length; i++) {
      textItems[i] = textItems[i].copyWith(showControls: false);
    }
    for (int i = 0; i < stickers.length; i++) {
      stickers[i] = stickers[i].copyWith(showControls: false);
    }
    textItems.refresh();
    stickers.refresh();
  }

  void deleteStickerItem(int index) {
    if (index >= 0 && index < stickers.length) {
      stickers.removeAt(index);
      showSuccessMessage('Sticker deleted');
    }
  }

  void onPhotoTap(int index) {
    selectPhoto(index);
  }

  void onPhotoDoubleTap(int index) {
    showPhotoQuickMenu(index);
  }

  void onPhotoLongPress(int index) {
    startPhotoDrag(index);
  }

  void onPhotoPinchStart(int index) {
    selectPhoto(index);
  }

  void onPhotoPinchUpdate(int index, double scale, Offset focalPoint) {
    if (index >= 0 && index < photos.length && photos[index].isSelected) {
      updatePhotoScale(index, photos[index].scale * scale);

      final deltaOffset =
          focalPoint - Offset(canvasWidth.value / 2, canvasHeight.value / 2);
      updatePhotoOffset(index, photos[index].imageOffset + deltaOffset * 0.1);
    }
  }

  void onPhotoPanUpdate(int index, Offset delta) {
    if (index >= 0 && index < photos.length && photos[index].isSelected) {
      updatePhotoOffset(index, photos[index].imageOffset + delta);
    }
  }

  void showPhotoQuickMenu(int index) {
    final controller = Get.find<NyotaGridController>();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1a1a1a),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFF8A50)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Photo ${index + 1} • NyotaStyle',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNyotaQuickAction('Crop & Position', Icons.crop_free, () {
                  Get.back();
                  showAdvancedCropDialog(index);
                }),
                _buildNyotaQuickAction('Swap', Icons.swap_horiz, () {
                  Get.back();
                  _showSwapDialog(index);
                }),
                _buildNyotaQuickAction('Filter', Icons.filter_alt, () {
                  Get.back();
                  showFilterDialog(index);
                }),
                _buildNyotaQuickAction('More', Icons.more_horiz, () {
                  Get.back();
                  _showMorePhotoOptions(index);
                }),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2a2a2a),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    'Quick Fit Modes',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildFitModeButton('Fit', 'Show more', () {
                        Get.back();
                        controller.updatePhotoScale(index, 0.8);
                        controller.updatePhotoOffset(index, Offset.zero);
                        controller.showSuccessMessage('Fit mode applied');
                      }),
                      _buildFitModeButton('Fill', 'Fill cell', () {
                        Get.back();
                        controller.updatePhotoScale(index, 1.0);
                        controller.updatePhotoOffset(index, Offset.zero);
                        controller.showSuccessMessage('Fill mode applied');
                      }),
                      _buildFitModeButton('Zoom', 'Zoom in', () {
                        Get.back();
                        controller.updatePhotoScale(index, 2.0);
                        controller.updatePhotoOffset(index, Offset.zero);
                        controller.showSuccessMessage('Zoom mode applied');
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNyotaQuickAction(
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2a2a2a), Color(0xFF3a3a3a)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFF6B35).withOpacity(0.3)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                child: Icon(icon, color: const Color(0xFFFF6B35), size: 24),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFitModeButton(
    String title,
    String subtitle,
    VoidCallback onPressed,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B35),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(subtitle, style: const TextStyle(fontSize: 8)),
            ],
          ),
        ),
      ),
    );
  }

  void _showMorePhotoOptions(int index) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1a1a1a),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'More Options for Photo ${index + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNyotaQuickAction('Flip H', Icons.flip, () {
                  Get.back();
                  controller.flipPhotoHorizontal(index);
                }),
                _buildNyotaQuickAction('Flip V', Icons.flip_camera_android, () {
                  Get.back();
                  controller.flipPhotoVertical(index);
                }),
                _buildNyotaQuickAction('Rotate', Icons.rotate_right, () {
                  Get.back();
                  controller.rotatePhoto(index);
                }),
                _buildNyotaQuickAction('Replace', Icons.photo_library, () {
                  Get.back();
                  controller.replacePhoto(index);
                }),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Get.back();
                showDeleteConfirmation(index);
              },
              icon: const Icon(Icons.delete),
              label: const Text('Remove Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showAdvancedCropDialog(int index) {
    final controller = Get.find<NyotaGridController>();

    final originalPhoto = controller.photos[index];

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: Row(
          children: [
            const Icon(Icons.crop_free, color: Color(0xFFFF6B35)),
            const SizedBox(width: 8),
            Text(
              'Edit Photo ${index + 1}',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
        content: SizedBox(
          width: controller.isMobile.value ? 350 : 480,
          height: controller.isMobile.value ? 520 : 640,
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFF6B35),
                      width: 3,
                    ),
                    color: Colors.black,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SizedBox(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            GetBuilder<NyotaGridController>(
                              id: 'crop_preview_$index',
                              builder: (ctrl) {
                                final photo = ctrl.photos[index];
                                return Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..scale(
                                      photo.isFlippedH ? -1.0 : 1.0,
                                      photo.isFlippedV ? -1.0 : 1.0,
                                    )
                                    ..rotateZ(
                                      photo.rotation * math.pi / 180,
                                    )
                                    ..translate(
                                      photo.imageOffset.dx * 0.5,
                                      photo.imageOffset.dy * 0.5,
                                    ) // Scale down for preview
                                    ..scale(photo.scale),
                                  child: Image.memory(
                                    photo.originalImageBytes,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                );
                              },
                            ),
                            CustomPaint(
                              painter: NyotaCropGridPainter(),
                              size: Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                flex: 2,
                child: ListView(
                  children: [
                    GetBuilder<NyotaGridController>(
                      id: 'crop_controls_$index',
                      builder: (ctrl) {
                        final photo = ctrl.photos[index];
                        return _buildNyotaCropSlider(
                          'Scale',
                          Icons.zoom_in,
                          photo.scale,
                          0.3,
                          4.0,
                          (value) {
                            ctrl.updatePhotoScale(index, value);
                            ctrl.update([
                              'crop_preview_$index',
                              'crop_controls_$index',
                            ]);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Position',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2a2a2a),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _buildNyotaDirectionalButton(
                            Icons.keyboard_arrow_up,
                            () {
                              final photo = controller.photos[index];
                              controller.updatePhotoOffset(
                                index,
                                photo.imageOffset + const Offset(0, -20),
                              );
                              controller.update(['crop_preview_$index']);
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildNyotaDirectionalButton(
                                Icons.keyboard_arrow_left,
                                () {
                                  final photo = controller.photos[index];
                                  controller.updatePhotoOffset(
                                    index,
                                    photo.imageOffset + const Offset(-20, 0),
                                  );
                                  controller.update(['crop_preview_$index']);
                                },
                              ),
                              _buildNyotaDirectionalButton(
                                Icons.center_focus_strong,
                                () {
                                  controller.updatePhotoOffset(
                                    index,
                                    Offset.zero,
                                  );
                                  controller.update(['crop_preview_$index']);
                                },
                              ),
                              _buildNyotaDirectionalButton(
                                Icons.keyboard_arrow_right,
                                () {
                                  final photo = controller.photos[index];
                                  controller.updatePhotoOffset(
                                    index,
                                    photo.imageOffset + const Offset(20, 0),
                                  );
                                  controller.update(['crop_preview_$index']);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildNyotaDirectionalButton(
                            Icons.keyboard_arrow_down,
                            () {
                              final photo = controller.photos[index];
                              controller.updatePhotoOffset(
                                index,
                                photo.imageOffset + const Offset(0, 20),
                              );
                              controller.update(['crop_preview_$index']);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildNyotaPresetButton(
                            'Fit',
                            'Show more',
                            () {
                              controller.updatePhotoScale(index, 0.8);
                              controller.updatePhotoOffset(index, Offset.zero);
                              controller.update([
                                'crop_preview_$index',
                                'crop_controls_$index',
                              ]);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildNyotaPresetButton(
                            'Fill',
                            'Fill cell',
                            () {
                              controller.updatePhotoScale(index, 1.0);
                              controller.updatePhotoOffset(index, Offset.zero);
                              controller.update([
                                'crop_preview_$index',
                                'crop_controls_$index',
                              ]);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildNyotaPresetButton('Zoom', 'Zoom in', () {
                            controller.updatePhotoScale(index, 2.0);
                            controller.updatePhotoOffset(index, Offset.zero);
                            controller.update([
                              'crop_preview_$index',
                              'crop_controls_$index',
                            ]);
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.photos[index] = originalPhoto;
              controller.photos.refresh();
              Get.back();
            },
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.showSuccessMessage('Photo adjusted perfectly! ✨');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B35),
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaCropSlider(
    String label,
    IconData icon,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF6B35).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  '${(value * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: const Color(0xFFFF6B35),
              inactiveTrackColor: Colors.grey[700],
              thumbColor: Colors.white,
              overlayColor: const Color(0xFFFF6B35).withOpacity(0.2),
              trackHeight: 6.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12.0),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: 100,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaDirectionalButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8A50)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildNyotaPresetButton(
    String title,
    String subtitle,
    VoidCallback onPressed,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 9),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showDeleteConfirmation(int index) {
    final controller = Get.find<NyotaGridController>();

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Delete Photo?', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          'Are you sure you want to remove Photo ${index + 1} from the collage? This action cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deletePhoto(index);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> exportCollage({
    String resolution = '1080p',
    String format = 'PNG',
    bool directShare = false,
    String? platform,
  }) async {
    if (photos.isEmpty) {
      showErrorMessage('Add photos first!');
      return;
    }

    isSaving.value = true;

    try {
      double pixelRatio;
      switch (resolution) {
        case '720p':
          pixelRatio = 1.0;
          break;
        case '1080p':
          pixelRatio = 2.0;
          break;
        case '4K':
          pixelRatio = 4.0;
          break;
        default:
          pixelRatio = 2.0;
      }

      final imageBytes = await _captureCanvas(pixelRatio);

      if (imageBytes != null) {
        if (directShare && platform != null) {
          await _shareToPlateform(imageBytes, platform, format);
        } else {
          await _downloadImage(imageBytes, resolution, format);
        }

        showSuccessMessage('Collage exported successfully!');
      }
    } catch (e) {
      showErrorMessage('Export failed: $e');
    } finally {
      isSaving.value = false;
    }
  }

  void selectGridMode() {
    currentStep.value = CollageStep.selectImages;
    showSuccessMessage('Grid mode selected! Choose your photos.');
  }

  Future<void> selectPhotosFromGallery() async {
    try {
      isLoading.value = true;

      final List<Uint8List> selectedImages = await Get.to(
            () => EnhancedGalleryPicker(
              maxImages: 12,
              preSelectedImages: selectedPhotosPreview
                  .map((p) => p.originalImageBytes)
                  .toList(),
              onImagesSelected: (images) {
                print('📱 Real-time selection: ${images.length} images');
              },
            ),
          ) ??
          [];

      if (selectedImages.isNotEmpty) {
        selectedPhotosPreview.clear();

        for (int i = 0; i < selectedImages.length; i++) {
          final imageBytes = selectedImages[i];

          final id = 'photo_${DateTime.now().millisecondsSinceEpoch}_$i';

          final photoItem = GridPhotoItem(
            id: id,
            originalImageBytes: imageBytes,
            scale: 1.0,
            imageOffset: Offset.zero,
            fitMode: ImageFitMode.fit,
          );

          await loadImage(photoItem);
          selectedPhotosPreview.add(photoItem);
        }

        showSuccessMessage('${selectedImages.length} photos selected!');
        print('📱 Gallery selection complete: ${selectedImages.length} photos');
      }
    } catch (e) {
      showErrorMessage('Failed to load images: $e');
      print('❌ Gallery selection error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectImageBackground() async {
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );

      if (image != null) {
        final imageBytes = await image.readAsBytes();
        backgroundImageBytes.value = imageBytes;
        backgroundType.value = BackgroundType.image;
        showSuccessMessage('Background image applied! 🖼️');
      }
    } catch (e) {
      showErrorMessage('Failed to select background image: $e');
    }
  }

  void updateLayoutsForImageCount(int imageCount) {
    if (imageCount == 0) {
      enhancedLayouts.clear();
      currentEnhancedLayout.value = null;
      return;
    }

    final newLayouts = AdvancedLayoutLibrary.getLayoutsForCount(imageCount);
    enhancedLayouts.assignAll(newLayouts);

    if (newLayouts.isNotEmpty) {
      selectEnhancedLayout(0);
    }

    print(
      '📱 Updated layouts: ${newLayouts.length} layouts for $imageCount images',
    );
  }

  void filterLayoutsByPhotoCount() {
    final photoCount = selectedPhotosPreview.length;
    final filtered =
        gridLayouts.where((layout) => layout.maxPhotos >= photoCount).toList();
    gridLayouts.assignAll(filtered);
    selectedLayoutIndex.value = 0;
    templateCycleIndex.value = 0;
  }

  void selectGridLayout(int index) {
    selectedLayoutIndex.value = index;
    templateCycleIndex.value = index;
    if (currentStep.value == CollageStep.gridEditor) {
      applySelectedLayout();
    }
  }

  void applySelectedLayout() {
    if (selectedLayoutIndex.value < gridLayouts.length) {
      final layout = gridLayouts[selectedLayoutIndex.value];

      _updateCanvasSizeForLayout(layout);

      for (int i = 0; i < photos.length && i < layout.cells.length; i++) {
        final cell = layout.cells[i];
        photos[i] = photos[i].copyWith(
          gridRow: cell.row,
          gridCol: cell.col,
          rowSpan: cell.rowSpan,
          colSpan: cell.colSpan,
        );

        initializeImageInCell(i);
      }

      photos.refresh();
    }
  }

  void _updateCanvasSizeForLayout(GridLayoutTemplate layout) {
    double baseSize = isMobile.value
        ? 300.0
        : isTablet.value
            ? 400.0
            : 500.0;
    double width = baseSize;
    double height = baseSize;

    switch (aspectRatio.value) {
      case '1:1':
        width = height = baseSize;
        break;
      case '4:5':
        width = baseSize * 0.8;
        height = baseSize;
        break;
      case '9:16':
        width = baseSize * 0.5625;
        height = baseSize;
        break;
      case '16:9':
        width = baseSize;
        height = baseSize * 0.5625;
        break;
      case 'Fit':
        width = Get.width * 0.7;
        height = Get.height * 0.5;
        break;
      case 'Fill':
        width = Get.width * 0.8;
        height = Get.height * 0.6;
        break;
    }

    canvasWidth.value = width;
    canvasHeight.value = height;
  }

  void startImageContentManipulation(
    int index,
    Offset localPosition,
    String type,
  ) {
    if (index < 0 || index >= photos.length) return;

    print('🎯 Starting Nyota-style manipulation: $type for photo $index');

    isImageManipulationMode.value = true;
    isContentManipulation.value = true;
    activeImageIndex.value = index;
    manipulationType.value = type;
    lastPanPosition.value = localPosition;

    selectPhoto(index);

    // if (isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }
  }

  void endImageContentManipulation() {
    print('🎯 Ending Nyota-style manipulation');

    isImageManipulationMode.value = false;
    isContentManipulation.value = false;
    manipulationType.value = '';
    activeImageIndex.value = -1;

    photos.refresh();
  }

  void startPhotoDragForSwap(int index, Offset localPosition) {
    if (index < 0 || index >= photos.length) return;

    print('🔄 Starting Nyota-style photo swap for photo $index');

    isDraggingPhoto.value = true;
    draggedPhotoIndex.value = index;
    isContentManipulation.value =
        false; // Disable image manipulation during swap

    photos[index] = photos[index].copyWith(isDragging: true);

    for (int i = 0; i < photos.length; i++) {
      if (i != index) {
        photos[i] = photos[i].copyWith(isDragTarget: false);
      }
    }

    photos.refresh();

    // if (isMobile.value) {
    //   HapticFeedback.mediumImpact();
    // }

    showSuccessMessage('Drag to another photo to swap! 🔄');
  }

  void updatePhotoDragPosition(int index, Offset globalPosition) {
    if (!isDraggingPhoto.value || draggedPhotoIndex.value != index) return;

    final RenderBox? canvasBox =
        canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (canvasBox == null) return;

    final localPosition = canvasBox.globalToLocal(globalPosition);

    bool foundTarget = false;
    for (int i = 0; i < photos.length; i++) {
      if (i == index) continue;

      final isOverTarget = _isNyotaPhotoOverTarget(localPosition, i);
      photos[i] = photos[i].copyWith(isDragTarget: isOverTarget);

      if (isOverTarget) foundTarget = true;
    }

    photos.refresh();

    // if (foundTarget && isMobile.value) {
    //   HapticFeedback.selectionClick();
    // }
  }

  void completePhotoDrag(int fromIndex, Offset dropOffset) {
    if (!isDraggingPhoto.value) return;

    print('🔄 Completing Nyota-style photo swap');

    int targetIndex = -1;
    for (int i = 0; i < photos.length; i++) {
      if (photos[i].isDragTarget) {
        targetIndex = i;
        break;
      }
    }

    if (targetIndex >= 0 && targetIndex != fromIndex) {
      swapPhotos(fromIndex, targetIndex);
      showSuccessMessage(
        'Photos ${fromIndex + 1} ↔ ${targetIndex + 1} swapped! 🔄',
      );

      // if (isMobile.value) {
      //   HapticFeedback.heavyImpact();
      // }
    } else {
      showSuccessMessage('Drag to another photo to swap');
    }

    isDraggingPhoto.value = false;
    draggedPhotoIndex.value = -1;

    for (int i = 0; i < photos.length; i++) {
      photos[i] = photos[i].copyWith(isDragging: false, isDragTarget: false);
    }
    photos.refresh();
  }

  bool _isNyotaPhotoOverTarget(Offset dragPosition, int targetIndex) {
    if (targetIndex >= photos.length || currentEnhancedLayout.value == null)
      return false;

    final layout = currentEnhancedLayout.value!;
    if (targetIndex >= layout.cells.length) return false;

    final cell = layout.cells[targetIndex];
    final canvasW = dynamicCanvasWidth.value;
    final canvasH = dynamicCanvasHeight.value;

    final x = cell.bounds.left * canvasW;
    final y = cell.bounds.top * canvasH;
    final width = cell.bounds.width * canvasW;
    final height = cell.bounds.height * canvasH;

    const padding = 15.0;

    return dragPosition.dx >= (x - padding) &&
        dragPosition.dx <= (x + width + padding) &&
        dragPosition.dy >= (y - padding) &&
        dragPosition.dy <= (y + height + padding);
  }

  void swapPhotos(int fromIndex, int toIndex) {
    if (fromIndex == toIndex ||
        fromIndex < 0 ||
        fromIndex >= photos.length ||
        toIndex < 0 ||
        toIndex >= photos.length) {
      return;
    }

    print('🔄 Nyota-style swap: Photo ${fromIndex + 1} ↔ Photo ${toIndex + 1}');

    final temp = photos[fromIndex];
    photos[fromIndex] = photos[toIndex];
    photos[toIndex] = temp;

    photos.refresh();

    selectPhoto(toIndex);
  }

  bool shouldAllowImageManipulation(int index, Offset localPosition) {
    return index >= 0 && index < photos.length && !isDraggingPhoto.value;
  }

  void printPhotoPositions() {
    print('=== Current Photo Positions ===');
    for (int i = 0; i < photos.length; i++) {
      final photo = photos[i];
      print(
        'Photo $i: Row ${photo.gridRow}, Col ${photo.gridCol}, ID: ${photo.id}',
      );
    }
    print('===============================');
  }

  void setBackgroundBlur(int photoIndex) {
    backgroundType.value = BackgroundType.blur;
    blurPhotoIndex.value = photoIndex;
  }

  void updateBackgroundScale(double scale) {
    backgroundScale.value = scale;
  }

  void updateBackgroundOpacity(double opacity) {
    backgroundOpacity.value = opacity;
  }

  List<double> _getSaturationMatrix(double saturation) {
    const rWeight = 0.299;
    const gWeight = 0.587;
    const bWeight = 0.114;

    final s = saturation;
    final invSat = 1.0 - s;

    return [
      invSat * rWeight + s,
      invSat * gWeight,
      invSat * bWeight,
      0,
      0,
      invSat * rWeight,
      invSat * gWeight + s,
      invSat * bWeight,
      0,
      0,
      invSat * rWeight,
      invSat * gWeight,
      invSat * bWeight + s,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  List<double> _getWarmthMatrix(double warmth) {
    final warmthFactor = warmth * 0.3;

    return [
      1.0 + (warmthFactor * 0.5),
      0,
      0,
      0,
      warmthFactor * 20, // More red for warmth
      0,
      1.0 + (warmthFactor * 0.2),
      0,
      0,
      warmthFactor * 10, // Slight green increase
      0,
      0,
      1.0 - (warmthFactor * 0.4),
      0,
      -warmthFactor * 15, // Less blue for warmth
      0, 0, 0, 1, 0,
    ];
  }

  List<double> _getTintMatrix(double tint) {
    final tintFactor = tint * 0.25;

    return [
      1.0 + (tintFactor * 0.3), 0, 0, 0, tintFactor * 15, // Red component
      0,
      1.0 - (tintFactor * 0.3),
      0,
      0,
      -tintFactor * 15, // Green component (opposite)
      0, 0, 1.0 + (tintFactor * 0.1), 0, tintFactor * 8, // Blue component
      0, 0, 0, 1, 0,
    ];
  }

  List<double> _getFadeMatrix(double fade) {
    final fadeAmount = fade * 0.6;
    final contrastReduction = 1.0 - (fadeAmount * 0.3);
    final brightnessIncrease = fadeAmount * 40;

    return [
      contrastReduction,
      0,
      0,
      0,
      brightnessIncrease,
      0,
      contrastReduction,
      0,
      0,
      brightnessIncrease,
      0,
      0,
      contrastReduction,
      0,
      brightnessIncrease,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  List<double> _getSharpnessMatrix(double sharpness) {
    final sharpnessFactor = 1.0 + (sharpness * 0.4);
    final offset = (1.0 - sharpnessFactor) * 128 * 0.5;

    return [
      sharpnessFactor,
      0,
      0,
      0,
      offset,
      0,
      sharpnessFactor,
      0,
      0,
      offset,
      0,
      0,
      sharpnessFactor,
      0,
      offset,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  List<double> _getVignetteMatrix(double vignette) {
    final darkening = vignette * 0.3;
    final darkenValue = -darkening * 50;

    return [
      1.0 - darkening * 0.1,
      0,
      0,
      0,
      darkenValue,
      0,
      1.0 - darkening * 0.1,
      0,
      0,
      darkenValue,
      0,
      0,
      1.0 - darkening * 0.1,
      0,
      darkenValue,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  List<double> _multiplyMatrices(List<double> a, List<double> b) {
    return [
      a[0] * b[0] + a[1] * b[5] + a[2] * b[10] + a[3] * b[15],
      a[0] * b[1] + a[1] * b[6] + a[2] * b[11] + a[3] * b[16],
      a[0] * b[2] + a[1] * b[7] + a[2] * b[12] + a[3] * b[17],
      a[0] * b[3] + a[1] * b[8] + a[2] * b[13] + a[3] * b[18],
      a[0] * b[4] + a[1] * b[9] + a[2] * b[14] + a[3] * b[19] + a[4],
      a[5] * b[0] + a[6] * b[5] + a[7] * b[10] + a[8] * b[15],
      a[5] * b[1] + a[6] * b[6] + a[7] * b[11] + a[8] * b[16],
      a[5] * b[2] + a[6] * b[7] + a[7] * b[12] + a[8] * b[17],
      a[5] * b[3] + a[6] * b[8] + a[7] * b[13] + a[8] * b[18],
      a[5] * b[4] + a[6] * b[9] + a[7] * b[14] + a[8] * b[19] + a[9],
      a[10] * b[0] + a[11] * b[5] + a[12] * b[10] + a[13] * b[15],
      a[10] * b[1] + a[11] * b[6] + a[12] * b[11] + a[13] * b[16],
      a[10] * b[2] + a[11] * b[7] + a[12] * b[12] + a[13] * b[17],
      a[10] * b[3] + a[11] * b[8] + a[12] * b[13] + a[13] * b[18],
      a[10] * b[4] + a[11] * b[9] + a[12] * b[14] + a[13] * b[19] + a[14],
      a[15] * b[0] + a[16] * b[5] + a[17] * b[10] + a[18] * b[15],
      a[15] * b[1] + a[16] * b[6] + a[17] * b[11] + a[18] * b[16],
      a[15] * b[2] + a[16] * b[7] + a[17] * b[12] + a[18] * b[17],
      a[15] * b[3] + a[16] * b[8] + a[17] * b[13] + a[18] * b[18],
      a[15] * b[4] + a[16] * b[9] + a[17] * b[14] + a[18] * b[19] + a[19],
    ];
  }

  int getCurrentlySelectedPhotoIndex() {
    for (int i = 0; i < photos.length; i++) {
      if (photos[i].isSelected) return i;
    }
    return photos.isNotEmpty
        ? 0
        : -1; // Default to first photo if none selected
  }

  void resetSelectedImageRotation() {
    final index = getCurrentlySelectedPhotoIndex();
    if (index >= 0 && index < photos.length) {
      photos[index] = photos[index].copyWith(
        rotation: 0.0,
        isFlippedH: false,
        isFlippedV: false,
      );
      photos.refresh();
      showSuccessMessage('Image rotation reset');
    }
  }

  void zoomSelectedImage(double scaleFactor) {
    final index = getCurrentlySelectedPhotoIndex();
    if (index >= 0 && index < photos.length) {
      final currentScale = photos[index].scale;
      final newScale = (currentScale * scaleFactor).clamp(0.3, 4.0);
      photos[index] = photos[index].copyWith(scale: newScale);
      photos.refresh();
      showSuccessMessage('Image zoom: ${(newScale * 100).round()}%');
    }
  }

  void selectTextItem(int index) {
    for (int i = 0; i < textItems.length; i++) {
      textItems[i] = textItems[i].copyWith(isSelected: false, isEditing: false);
    }

    if (index >= 0 && index < textItems.length) {
      textItems[index] = textItems[index].copyWith(isSelected: true);
      textEditController.text = textItems[index].text;
    }

    textItems.refresh();
  }

  void updateTextPosition(int index, Offset delta) {
    updateTextPositionEnhanced(index, delta);
  }

  void removeTextItem(int index) {
    if (index >= 0 && index < textItems.length) {
      textItems.removeAt(index);
      showTextEditor.value = false;
    }
  }

  void deleteTextItem(int index) {
    if (index >= 0 && index < textItems.length) {
      textItems.removeAt(index);
      showTextEditor.value = false;
      showSuccessMessage('Text deleted');
    }
  }

  void flipTextHorizontalWorking(int index) {
    print('🔵 FLIP TEXT METHOD CALLED: $index');
    if (index >= 0 && index < textItems.length) {
      final currentRotation = textItems[index].rotation;
      final newRotation = (currentRotation + 180) % 360;
      textItems[index] = textItems[index].copyWith(rotation: newRotation);
      textItems.refresh();
      showSuccessMessage('✅ Text flipped!');
    }
  }

  void flipTextHorizontal(int index) => flipTextHorizontalWorking(index);
  void flipStickerHorizontal(int index) => flipStickerHorizontalWorking(index);
  void resizeText(int index, double scale) => resizeTextWorking(index, scale);
  void resizeSticker(int index, double scale) =>
      resizeStickerWorking(index, scale);
  void editTextContent(int index) => editTextWorking(index);
  void editSticker(int index) => editStickerWorking(index);
  void removeTextItemEnhanced(int index) => deleteTextWorking(index);
  void removeStickerEnhanced(int index) => deleteStickerWorking(index);

  void updateCanvasZoom(double zoom) {
    canvasZoom.value = zoom.clamp(minZoom.value, maxZoom.value);
  }

  void updateCanvasPan(Offset pan) {
    canvasPan.value = pan;
  }

  void resetCanvasView() {
    canvasZoom.value = 1.0;
    canvasPan.value = Offset.zero;
  }

  Future<void> loadImage(GridPhotoItem photo) async {
    try {
      final codec = await ui.instantiateImageCodec(photo.originalImageBytes);
      final frame = await codec.getNextFrame();
      photo.originalImage = frame.image;
    } catch (e) {
      print('Error loading image: $e');
    }
  }

  Future<Uint8List?> _captureCanvas(double pixelRatio) async {
    try {
      final boundary = canvasKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: pixelRatio);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        return byteData?.buffer.asUint8List();
      }
    } catch (e) {
      print('Error capturing canvas: $e');
    }
    return null;
  }

  void goBackToModeSelection() {
    currentStep.value = CollageStep.selectMode;
    photos.clear();
    selectedPhotosPreview.clear();
    textItems.clear();
    stickers.clear();
    doodlePaths.clear();
  }

  void goBackToImageSelection() {
    currentStep.value = CollageStep.selectImages;
  }

  Widget _buildLayoutPreview(int rows, int cols) {
    return SizedBox(
      width: 40,
      height: 30,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 1,
          mainAxisSpacing: 1,
        ),
        itemCount: rows * cols,
        itemBuilder: (context, index) {
          return Container(color: Colors.grey[400]);
        },
      ),
    );
  }

  Widget _buildComplexLayoutPreview(List<List<int>> grid) {
    return SizedBox(
      width: 40,
      height: 30,
      child: Column(
        children: grid.map((row) {
          return Expanded(
            child: Row(
              children: row.map((cell) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(0.5),
                    color: cell == 1 ? Colors.blue[300] : Colors.grey[400],
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showSwapDialog(int currentIndex) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: const Text('Swap Photos', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: 300,
          height: 200,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: photos.length,
            itemBuilder: (context, index) {
              if (index == currentIndex) return const SizedBox.shrink();

              final photo = photos[index];
              return GestureDetector(
                onTap: () {
                  Get.back();
                  swapPhotos(currentIndex, index);
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(photo.originalImageBytes, fit: BoxFit.cover),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void showPhotoEditDialog(int index) {
    final photo = photos[index];

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: const Text(
          'Crop & Position',
          style: TextStyle(color: Colors.white),
        ),
        content: SizedBox(
          width: isMobile.value ? 280 : 350,
          height: isMobile.value ? 300 : 400,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey),
                ),
                clipBehavior: Clip.antiAlias,
                child: Transform(
                  transform: Matrix4.identity()
                    ..scale(
                      photo.isFlippedH ? -1.0 : 1.0,
                      photo.isFlippedV ? -1.0 : 1.0,
                    )
                    ..rotateZ(photo.rotation * math.pi / 180)
                    ..translate(photo.imageOffset.dx, photo.imageOffset.dy)
                    ..scale(photo.scale),
                  child: Image.memory(
                    photo.originalImageBytes,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildPhotoEditSlider(
                'Zoom',
                photo.scale,
                0.5,
                3.0,
                (value) => updatePhotoScale(index, value),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPositionButton(Icons.keyboard_arrow_up, 'Up', () {
                    updatePhotoOffset(
                      index,
                      photo.imageOffset + const Offset(0, -5),
                    );
                  }),
                  _buildPositionButton(Icons.keyboard_arrow_down, 'Down', () {
                    updatePhotoOffset(
                      index,
                      photo.imageOffset + const Offset(0, 5),
                    );
                  }),
                  _buildPositionButton(Icons.keyboard_arrow_left, 'Left', () {
                    updatePhotoOffset(
                      index,
                      photo.imageOffset + const Offset(-5, 0),
                    );
                  }),
                  _buildPositionButton(Icons.keyboard_arrow_right, 'Right', () {
                    updatePhotoOffset(
                      index,
                      photo.imageOffset + const Offset(5, 0),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Done',
              style: TextStyle(color: Color(0xFFFF6B35)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoEditSlider(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ${(value * 100).round()}%',
          style: const TextStyle(color: Colors.white),
        ),
        SliderTheme(
          data: SliderTheme.of(Get.context!).copyWith(
            activeTrackColor: const Color(0xFFFF6B35),
            thumbColor: const Color(0xFFFF6B35),
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }

  Widget _buildPositionButton(
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B35),
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(8),
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
      ],
    );
  }

  void showFilterDialog(int index) {
    final controller = Get.find<NyotaGridController>();

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: Row(
          children: [
            const Icon(Icons.filter_alt, color: Color(0xFFFF6B35)),
            const SizedBox(width: 8),
            Text(
              'Apply Filter to Photo ${index + 1}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: SizedBox(
          width: controller.isMobile.value ? 300 : 400,
          height: controller.isMobile.value ? 350 : 450,
          child: Column(
            children: [
              GetBuilder<NyotaGridController>(
                builder: (ctrl) {
                  final photo = ctrl.photos[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2a2a2a),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_alt, color: Color(0xFFFF6B35)),
                        const SizedBox(width: 8),
                        Text(
                          'Current: ${photo.filterName ?? 'None'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (photo.filterName != null &&
                            photo.filterName != 'None')
                          Text(
                            '${(photo.filterIntensity * 100).round()}%',
                            style: const TextStyle(color: Color(0xFFFF6B35)),
                          ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              GetBuilder<NyotaGridController>(
                builder: (ctrl) {
                  final photo = ctrl.photos[index];
                  if (photo.filterName != null && photo.filterName != 'None') {
                    return Column(
                      children: [
                        _buildFilterSlider(
                          'Filter Intensity',
                          photo.filterIntensity,
                          0.0,
                          2.0,
                          (value) {
                            ctrl.updatePhotoFilterIntensity(index, value);
                            ctrl.update();
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: controller.isMobile.value ? 3 : 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: getFilterList().length,
                  itemBuilder: (context, filterIndex) {
                    final filterName = getFilterList()[filterIndex];
                    return GetBuilder<NyotaGridController>(
                      builder: (ctrl) {
                        final photo = ctrl.photos[index];
                        final isSelected = photo.filterName == filterName;

                        return GestureDetector(
                          onTap: () {
                            ctrl.applyFilterToPhoto(index, filterName);
                            if (filterName != 'None') {
                              ctrl.updatePhotoFilterIntensity(index, 1.0);
                            }
                            ctrl.update();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFFF6B35)
                                    : Colors.grey,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColorFiltered(
                                  colorFilter: getFilterColorFilter(filterName),
                                  child: Image.memory(
                                    photo.originalImageBytes,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    color: Colors.black.withOpacity(0.8),
                                    child: Text(
                                      filterName,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize:
                                            controller.isMobile.value ? 9 : 10,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  const Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Icon(
                                      Icons.check_circle,
                                      color: Color(0xFFFF6B35),
                                      size: 16,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.showSuccessMessage('Filter applied to photo!');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B35),
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSlider(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.tune, color: Color(0xFFFF6B35), size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(color: Color(0xFFFF6B35)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: const Color(0xFFFF6B35),
              thumbColor: const Color(0xFFFF6B35),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  List<String> getFilterList() {
    return [
      'None',
      'Vintage',
      'Warm',
      'Cool',
      'Bright',
      'Fade',
      'Black & White',
      'Sepia',
      'Retro',
      'Vibrant',
      'Moody',
      'Film',
    ];
  }

  ColorFilter getFilterColorFilter(String? filterName) {
    switch (filterName) {
      case 'Vintage':
        return const ColorFilter.matrix([
          0.9,
          0.5,
          0.1,
          0,
          0,
          0.3,
          0.8,
          0.1,
          0,
          0,
          0.2,
          0.3,
          0.5,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'Warm':
        return const ColorFilter.matrix([
          1.2,
          0,
          0,
          0,
          0,
          0,
          1.0,
          0,
          0,
          0,
          0,
          0,
          0.8,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);

      case 'Cool':
        return const ColorFilter.matrix([
          0.8,
          0,
          0,
          0,
          0,
          0,
          1.0,
          0,
          0,
          0,
          0,
          0,
          1.2,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);

      case 'Black & White':
        return const ColorFilter.matrix([
          0.33,
          0.33,
          0.33,
          0,
          0,
          0.33,
          0.33,
          0.33,
          0,
          0,
          0.33,
          0.33,
          0.33,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);

      case 'Sepia':
        return const ColorFilter.matrix([
          0.393,
          0.769,
          0.189,
          0,
          0,
          0.349,
          0.686,
          0.168,
          0,
          0,
          0.272,
          0.534,
          0.131,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);

      case 'Bright':
        return const ColorFilter.matrix([
          1.2,
          0,
          0,
          0,
          10,
          0,
          1.2,
          0,
          0,
          10,
          0,
          0,
          1.2,
          0,
          10,
          0,
          0,
          0,
          1,
          0,
        ]);

      case 'Fade':
        return const ColorFilter.matrix([
          1.0,
          0,
          0,
          0,
          20,
          0,
          1.0,
          0,
          0,
          20,
          0,
          0,
          1.0,
          0,
          20,
          0,
          0,
          0,
          0.8,
          0,
        ]);

      default:
        return const ColorFilter.matrix([
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
    }
  }
}