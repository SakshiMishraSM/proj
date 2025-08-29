import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controller.dart';
import 'model/model.dart';
import 'dart:math' as math;

class CropData {
  final Rect cropRect;
  final double aspectRatio;
  final String aspectRatioName;
  final Offset imageOffset;
  final double imageScale;

  CropData({
    required this.cropRect,
    required this.aspectRatio,
    required this.aspectRatioName,
    this.imageOffset = Offset.zero,
    this.imageScale = 1.0,
  });

  CropData copyWith({
    Rect? cropRect,
    double? aspectRatio,
    String? aspectRatioName,
    Offset? imageOffset,
    double? imageScale,
  }) {
    return CropData(
      cropRect: cropRect ?? this.cropRect,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      aspectRatioName: aspectRatioName ?? this.aspectRatioName,
      imageOffset: imageOffset ?? this.imageOffset,
      imageScale: imageScale ?? this.imageScale,
    );
  }
}

class PhotoActionToolbar extends StatelessWidget {
  final int selectedPhotoIndex;

  const PhotoActionToolbar({Key? key, required this.selectedPhotoIndex})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NyotaGridController>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    return Container(
      height:
          isMobile
              ? 80
              : isTablet
              ? 90
              : 100,
      margin: EdgeInsets.symmetric(
        horizontal:
            isMobile
                ? 16
                : isTablet
                ? 24
                : 32,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a).withOpacity(0.95),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.swap_horiz,
            label: 'Swap',
            onTap: controller.handleSwapAction,
            screenWidth: screenWidth,
          ),
          _buildActionButton(
            icon: Icons.flip,
            label: 'Flip',
            onTap: controller.handleFlipAction,
            screenWidth: screenWidth,
          ),
          _buildActionButton(
            icon: Icons.rotate_right,
            label: 'Rotate',
            onTap: controller.handleRotateAction,
            screenWidth: screenWidth,
          ),
          _buildActionButton(
            icon: Icons.crop,
            label: 'Crop',
            onTap: controller.handleCropAction,
            screenWidth: screenWidth,
            isPrimary: true,
          ),
          _buildActionButton(
            icon: Icons.photo_library,
            label: 'Replace',
            onTap: controller.handleReplaceAction,
            screenWidth: screenWidth,
          ),
          _buildActionButton(
            icon: Icons.delete,
            label: 'Delete',
            onTap: controller.handleDeleteAction,
            screenWidth: screenWidth,
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required double screenWidth,
    bool isPrimary = false,
    bool isDestructive = false,
  }) {
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    Color iconColor = Colors.white;
    Color backgroundColor = Colors.transparent;

    if (isPrimary) {
      iconColor = Colors.blue;
      backgroundColor = Colors.blue.withOpacity(0.1);
    } else if (isDestructive) {
      iconColor = Colors.red;
      backgroundColor = Colors.red.withOpacity(0.1);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width:
            isMobile
                ? 50
                : isTablet
                ? 60
                : 70,
        height:
            isMobile
                ? 60
                : isTablet
                ? 70
                : 80,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: iconColor,
              size:
                  isMobile
                      ? 20
                      : isTablet
                      ? 24
                      : 28,
            ),
            SizedBox(height: isMobile ? 4 : 6),
            Text(
              label,
              style: TextStyle(
                color: iconColor,
                fontSize:
                    isMobile
                        ? 9
                        : isTablet
                        ? 10
                        : 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CropScreenDialog extends StatefulWidget {
  final int photoIndex;

  const CropScreenDialog({Key? key, required this.photoIndex})
    : super(key: key);

  @override
  State<CropScreenDialog> createState() => _CropScreenDialogState();
}

class _CropScreenDialogState extends State<CropScreenDialog> {
  final controller = Get.find<NyotaGridController>();

  Size? _imageSize;
  Rect _imageBounds = Rect.zero;

  Rect _cropRect = const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0);
  String _selectedRatio = 'Free';
  double? _aspectRatio;

  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeImageData();
  }

  void _initializeImageData() async {
    final photo = controller.photos[widget.photoIndex];
    final image = await _getImageFromBytes(photo.originalImageBytes);

    setState(() {
      _imageSize = Size(image.width.toDouble(), image.height.toDouble());
      _cropRect = const Rect.fromLTWH(
        0.0,
        0.0,
        1.0,
        1.0,
      ); // Full image initially
    });
  }

  Future<ui.Image> _getImageFromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(child: _buildNyotaCropArea()),
            _buildAspectRatioBar(),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              controller.exitCropMode();
              Get.back();
            },
            icon: const Icon(Icons.close, color: Colors.white, size: 28),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              '${widget.photoIndex + 1}/${controller.photos.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _resetCrop,
            icon: const Icon(Icons.refresh, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaCropArea() {
    if (_imageSize == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      margin: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _imageBounds = _calculateImageBounds(constraints);

          final photo = controller.photos[widget.photoIndex];

          return Container(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            color: Colors.black,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.3,
                    child: Image.memory(
                      photo.originalImageBytes,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                _buildCroppedImagePreview(photo),

                _buildCropOverlay(),

                _buildCropHandles(),

                if (_selectedRatio != 'Free') _buildAspectRatioIndicator(),
              ],
            ),
          );
        },
      ),
    );
  }

  Rect _calculateImageBounds(BoxConstraints constraints) {
    if (_imageSize == null) return Rect.zero;

    final containerRatio = constraints.maxWidth / constraints.maxHeight;
    final imageRatio = _imageSize!.width / _imageSize!.height;

    double displayWidth, displayHeight;

    if (imageRatio > containerRatio) {
      displayWidth = constraints.maxWidth;
      displayHeight = displayWidth / imageRatio;
    } else {
      displayHeight = constraints.maxHeight;
      displayWidth = displayHeight * imageRatio;
    }

    final left = (constraints.maxWidth - displayWidth) / 2;
    final top = (constraints.maxHeight - displayHeight) / 2;

    return Rect.fromLTWH(left, top, displayWidth, displayHeight);
  }

  Widget _buildCroppedImagePreview(GridPhotoItem photo) {
    final cropLeft = _imageBounds.left + (_cropRect.left * _imageBounds.width);
    final cropTop = _imageBounds.top + (_cropRect.top * _imageBounds.height);
    final cropWidth = _cropRect.width * _imageBounds.width;
    final cropHeight = _cropRect.height * _imageBounds.height;

    return Positioned(
      left: cropLeft,
      top: cropTop,
      width: cropWidth,
      height: cropHeight,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: _imageBounds.width,
          minHeight: _imageBounds.height,
          maxWidth: _imageBounds.width,
          maxHeight: _imageBounds.height,
          child: Transform.translate(
            offset: Offset(
              -_cropRect.left * _imageBounds.width,
              -_cropRect.top * _imageBounds.height,
            ),
            child: Image.memory(
              photo.originalImageBytes,
              fit: BoxFit.contain,
              width: _imageBounds.width,
              height: _imageBounds.height,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCropOverlay() {
    return CustomPaint(
      painter: NyotaCropOverlayPainter(
        imageBounds: _imageBounds,
        cropRect: _cropRect,
      ),
      size: Size.infinite,
    );
  }

  Widget _buildCropHandles() {
    final cropLeft = _imageBounds.left + (_cropRect.left * _imageBounds.width);
    final cropTop = _imageBounds.top + (_cropRect.top * _imageBounds.height);
    final cropRight =
        _imageBounds.left + (_cropRect.right * _imageBounds.width);
    final cropBottom =
        _imageBounds.top + (_cropRect.bottom * _imageBounds.height);

    return Stack(
      children: [
        _buildCornerHandle(Offset(cropLeft, cropTop), 'topLeft'),
        _buildCornerHandle(Offset(cropRight, cropTop), 'topRight'),
        _buildCornerHandle(Offset(cropLeft, cropBottom), 'bottomLeft'),
        _buildCornerHandle(Offset(cropRight, cropBottom), 'bottomRight'),

        if (_selectedRatio == 'Free') ...[
          _buildEdgeHandle(Offset((cropLeft + cropRight) / 2, cropTop), 'top'),
          _buildEdgeHandle(
            Offset((cropLeft + cropRight) / 2, cropBottom),
            'bottom',
          ),
          _buildEdgeHandle(
            Offset(cropLeft, (cropTop + cropBottom) / 2),
            'left',
          ),
          _buildEdgeHandle(
            Offset(cropRight, (cropTop + cropBottom) / 2),
            'right',
          ),
        ],

        _buildDragArea(),
      ],
    );
  }

  Widget _buildCornerHandle(Offset position, String corner) {
    final isMobile = Get.width < 768;
    final handleSize = isMobile ? 24.0 : 30.0;
    final iconSize = isMobile ? 12.0 : 16.0;

    return Positioned(
      left: position.dx - (handleSize / 2),
      top: position.dy - (handleSize / 2),
      child: GestureDetector(
        onPanUpdate: (details) => _updateCropFromCorner(corner, details.delta),
        child: Container(
          width: handleSize,
          height: handleSize,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.blue, width: 2),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(Icons.crop_free, color: Colors.blue, size: iconSize),
        ),
      ),
    );
  }

  Widget _buildEdgeHandle(Offset position, String edge) {
    final isMobile = Get.width < 768;
    final handleSize = isMobile ? 20.0 : 24.0;

    return Positioned(
      left: position.dx - (handleSize / 2),
      top: position.dy - (handleSize / 2),
      child: GestureDetector(
        onPanUpdate: (details) => _updateCropFromEdge(edge, details.delta),
        child: Container(
          width: handleSize,
          height: handleSize,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            border: Border.all(color: Colors.blue, width: 2),
            borderRadius: BorderRadius.circular(handleSize / 2),
          ),
        ),
      ),
    );
  }

  Widget _buildDragArea() {
    final cropLeft = _imageBounds.left + (_cropRect.left * _imageBounds.width);
    final cropTop = _imageBounds.top + (_cropRect.top * _imageBounds.height);
    final cropWidth = _cropRect.width * _imageBounds.width;
    final cropHeight = _cropRect.height * _imageBounds.height;

    return Positioned(
      left: cropLeft + 30,
      top: cropTop + 30,
      width: math.max(0, cropWidth - 60),
      height: math.max(0, cropHeight - 60),
      child: GestureDetector(
        onPanUpdate: (details) => _moveCropFrame(details.delta),
        child: Container(
          color: Colors.transparent,
          child: const Center(
            child: Icon(Icons.open_with, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildAspectRatioIndicator() {
    return Positioned(
      left: _imageBounds.left + (_imageBounds.width / 2) - 60,
      top: _imageBounds.top + (_imageBounds.height / 2) - 15,
      child: GestureDetector(
        onTap: _showCustomRatioDialog,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _selectedRatio == 'Custom'
                    ? '${_widthController.text}x${_heightController.text}'
                    : _selectedRatio,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.edit, color: Colors.white, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  void _updateCropFromCorner(String corner, Offset delta) {
    setState(() {
      final deltaX = delta.dx / _imageBounds.width;
      final deltaY = delta.dy / _imageBounds.height;

      double newLeft = _cropRect.left;
      double newTop = _cropRect.top;
      double newRight = _cropRect.right;
      double newBottom = _cropRect.bottom;

      switch (corner) {
        case 'topLeft':
          newLeft = math.max(
            0.0,
            math.min(_cropRect.right - 0.1, _cropRect.left + deltaX),
          );
          newTop = math.max(
            0.0,
            math.min(_cropRect.bottom - 0.1, _cropRect.top + deltaY),
          );
          break;
        case 'topRight':
          newRight = math.max(
            _cropRect.left + 0.1,
            math.min(1.0, _cropRect.right + deltaX),
          );
          newTop = math.max(
            0.0,
            math.min(_cropRect.bottom - 0.1, _cropRect.top + deltaY),
          );
          break;
        case 'bottomLeft':
          newLeft = math.max(
            0.0,
            math.min(_cropRect.right - 0.1, _cropRect.left + deltaX),
          );
          newBottom = math.max(
            _cropRect.top + 0.1,
            math.min(1.0, _cropRect.bottom + deltaY),
          );
          break;
        case 'bottomRight':
          newRight = math.max(
            _cropRect.left + 0.1,
            math.min(1.0, _cropRect.right + deltaX),
          );
          newBottom = math.max(
            _cropRect.top + 0.1,
            math.min(1.0, _cropRect.bottom + deltaY),
          );
          break;
      }

      _cropRect = Rect.fromLTRB(newLeft, newTop, newRight, newBottom);

      if (_aspectRatio != null && _aspectRatio! > 0) {
        _maintainAspectRatio(corner);
      }
    });
  }

  void _updateCropFromEdge(String edge, Offset delta) {
    setState(() {
      final deltaX = delta.dx / _imageBounds.width;
      final deltaY = delta.dy / _imageBounds.height;

      double newLeft = _cropRect.left;
      double newTop = _cropRect.top;
      double newRight = _cropRect.right;
      double newBottom = _cropRect.bottom;

      switch (edge) {
        case 'top':
          newTop = math.max(
            0.0,
            math.min(_cropRect.bottom - 0.1, _cropRect.top + deltaY),
          );
          break;
        case 'bottom':
          newBottom = math.max(
            _cropRect.top + 0.1,
            math.min(1.0, _cropRect.bottom + deltaY),
          );
          break;
        case 'left':
          newLeft = math.max(
            0.0,
            math.min(_cropRect.right - 0.1, _cropRect.left + deltaX),
          );
          break;
        case 'right':
          newRight = math.max(
            _cropRect.left + 0.1,
            math.min(1.0, _cropRect.right + deltaX),
          );
          break;
      }

      _cropRect = Rect.fromLTRB(newLeft, newTop, newRight, newBottom);
    });
  }

  void _moveCropFrame(Offset delta) {
    setState(() {
      final deltaX = delta.dx / _imageBounds.width;
      final deltaY = delta.dy / _imageBounds.height;

      final newLeft = (_cropRect.left + deltaX).clamp(
        0.0,
        1.0 - _cropRect.width,
      );
      final newTop = (_cropRect.top + deltaY).clamp(
        0.0,
        1.0 - _cropRect.height,
      );

      _cropRect = Rect.fromLTWH(
        newLeft,
        newTop,
        _cropRect.width,
        _cropRect.height,
      );
    });
  }

  void _maintainAspectRatio(String corner) {
    if (_aspectRatio == null || _aspectRatio! <= 0) return;

    final centerX = _cropRect.left + _cropRect.width / 2;
    final centerY = _cropRect.top + _cropRect.height / 2;

    double newWidth, newHeight;

    if (_aspectRatio! > 1.0) {
      newHeight = _cropRect.height;
      newWidth = newHeight * _aspectRatio!;
    } else {
      newWidth = _cropRect.width;
      newHeight = newWidth / _aspectRatio!;
    }

    if (newWidth > 1.0) {
      newWidth = 1.0;
      newHeight = newWidth / _aspectRatio!;
    }
    if (newHeight > 1.0) {
      newHeight = 1.0;
      newWidth = newHeight * _aspectRatio!;
    }

    final newLeft = (centerX - newWidth / 2).clamp(0.0, 1.0 - newWidth);
    final newTop = (centerY - newHeight / 2).clamp(0.0, 1.0 - newHeight);

    _cropRect = Rect.fromLTWH(newLeft, newTop, newWidth, newHeight);
  }

  Widget _buildAspectRatioBar() {
    final ratios = [
      {'name': 'Free', 'ratio': null, 'icon': Icons.crop_free},
      {'name': 'Original', 'ratio': 0.0, 'icon': Icons.crop_original},
      {'name': '1:1', 'ratio': 1.0, 'icon': Icons.crop_square},
      {'name': '4:5', 'ratio': 4 / 5, 'icon': Icons.crop_portrait},
      {'name': '9:16', 'ratio': 9 / 16, 'icon': Icons.crop_portrait},
      {'name': '16:9', 'ratio': 16 / 9, 'icon': Icons.crop_landscape},
      {'name': '3:4', 'ratio': 3 / 4, 'icon': Icons.crop_portrait},
      {'name': '4:3', 'ratio': 4 / 3, 'icon': Icons.crop_landscape},
      {'name': '2:3', 'ratio': 2 / 3, 'icon': Icons.crop_portrait},
      {'name': '3:2', 'ratio': 3 / 2, 'icon': Icons.crop_landscape},
      {'name': '2:1', 'ratio': 2 / 1, 'icon': Icons.crop_landscape},
      {'name': '1:2', 'ratio': 1 / 2, 'icon': Icons.crop_portrait},
    ];

    return Container(
      height: 80,
      color: Colors.black,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: ratios.length,
        itemBuilder: (context, index) {
          final ratio = ratios[index];
          final isSelected = _selectedRatio == ratio['name'];

          return GestureDetector(
            onTap:
                () => _selectAspectRatio(
                  ratio['name'] as String,
                  ratio['ratio'] as double?,
                ),
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
                border:
                    isSelected
                        ? Border.all(color: Colors.blue, width: 2)
                        : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    ratio['icon'] as IconData,
                    color: isSelected ? Colors.black : Colors.white,
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ratio['name'] as String,
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 9,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _resetCrop,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Reset',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _applyCrop,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectAspectRatio(String name, double? ratio) {
    setState(() {
      _selectedRatio = name;

      if (name == 'Free') {
        _aspectRatio = null;
      } else if (name == 'Original' && _imageSize != null) {
        _aspectRatio = _imageSize!.width / _imageSize!.height;
        _setCropToAspectRatio(_aspectRatio!);
      } else if (ratio != null && ratio > 0) {
        _aspectRatio = ratio;
        _setCropToAspectRatio(ratio);
      }
    });
  }

  void _setCropToAspectRatio(double ratio) {
    double newWidth, newHeight;

    if (ratio > 1.0) {
      newWidth = 0.8;
      newHeight = newWidth / ratio;
    } else {
      newHeight = 0.8;
      newWidth = newHeight * ratio;
    }

    final left = (1.0 - newWidth) / 2;
    final top = (1.0 - newHeight) / 2;

    setState(() {
      _cropRect = Rect.fromLTWH(left, top, newWidth, newHeight);
    });
  }

  void _showCustomRatioDialog() {
    _widthController.text = '1120';
    _heightController.text = '1600';

    Get.dialog(
      Dialog(
        backgroundColor: Colors.grey[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Customize (unit:px)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text('W:', style: TextStyle(color: Colors.white)),
                        TextField(
                          controller: _widthController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[700],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        Text(
                          '147-1120px',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    '×',
                    style: TextStyle(color: Colors.blue, fontSize: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        const Text('H:', style: TextStyle(color: Colors.white)),
                        TextField(
                          controller: _heightController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[700],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        Text(
                          '147-1600px',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      child: const Text(
                        'CANCEL',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _applyCustomRatio,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: const Text('OK'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _applyCustomRatio() {
    final width = double.tryParse(_widthController.text) ?? 1120;
    final height = double.tryParse(_heightController.text) ?? 1600;

    Get.back();

    setState(() {
      _selectedRatio = 'Custom';
      _aspectRatio = width / height;
      _setCropToAspectRatio(_aspectRatio!);
    });
  }

  void _resetCrop() {
    setState(() {
      _cropRect = const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0);
      _selectedRatio = 'Free';
      _aspectRatio = null;
    });
    controller.showSuccessMessage('Crop reset! 🔄');
  }

  void _applyCrop() {
    final photo = controller.photos[widget.photoIndex];

    controller.photos[widget.photoIndex] = photo.copyWith(
      cropRect: _cropRect,
      isCropped: true,
    );

    controller.saveStateForUndo('Apply Crop to Photo ${widget.photoIndex + 1}');
    controller.photos.refresh();
    controller.refreshPhotoSelection(); // ADD this line
    controller.exitCropMode();
    Get.back();

    controller.showSuccessMessage('Crop applied successfully! ✂️');
  }
}

class NyotaCropOverlayPainter extends CustomPainter {
  final Rect imageBounds;
  final Rect cropRect;

  NyotaCropOverlayPainter({required this.imageBounds, required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    final cropLeft = imageBounds.left + (cropRect.left * imageBounds.width);
    final cropTop = imageBounds.top + (cropRect.top * imageBounds.height);
    final cropWidth = cropRect.width * imageBounds.width;
    final cropHeight = cropRect.height * imageBounds.height;

    final darkPaint =
        Paint()
          ..color = Colors.black.withOpacity(0.6)
          ..style = PaintingStyle.fill;

    final cropArea = Rect.fromLTWH(cropLeft, cropTop, cropWidth, cropHeight);

    final imagePath = Path()..addRect(imageBounds);
    final cropPath = Path()..addRect(cropArea);
    final overlayPath = Path.combine(
      PathOperation.difference,
      imagePath,
      cropPath,
    );

    canvas.drawPath(overlayPath, darkPaint);

    final borderPaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;

    canvas.drawRect(cropArea, borderPaint);

    final gridPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;

    for (int i = 1; i < 3; i++) {
      final x = cropLeft + (cropWidth * i / 3);
      canvas.drawLine(
        Offset(x, cropTop),
        Offset(x, cropTop + cropHeight),
        gridPaint,
      );
    }

    for (int i = 1; i < 3; i++) {
      final y = cropTop + (cropHeight * i / 3);
      canvas.drawLine(
        Offset(cropLeft, y),
        Offset(cropLeft + cropWidth, y),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}