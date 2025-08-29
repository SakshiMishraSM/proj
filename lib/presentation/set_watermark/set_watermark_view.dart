import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'set_watermark_logic.dart';

class SetWatermarkPage extends StatelessWidget {
  final File? imageFile;
  
  const SetWatermarkPage({super.key, this.imageFile});

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<SetWatermarkLogic>();
    final state = logic.state;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Add Watermark'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          // WhatsApp share button
          Obx(() => IconButton(
            onPressed: state.isLoading.value ? null : logic.shareToWhatsApp,
            icon: state.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.call, color: Colors.green),
          )),
          
          // Facebook share button
          Obx(() => IconButton(
            onPressed: state.isLoading.value ? null : logic.shareToFacebook,
            icon: state.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.facebook, color: Color(0xFF1877F2)),
          )),
          
          // General share button
          Obx(() => IconButton(
            onPressed: state.isLoading.value ? null : logic.shareImage,
            icon: state.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.share),
          )),
          
          // Save button
          Obx(() => IconButton(
            onPressed: state.isLoading.value ? null : logic.saveWatermarkedImage,
            icon: state.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.save),
          )),
        ],
      ),
      body: Obx(() {
        if (state.imageFile.value == null) {
          return const Center(
            child: Text(
              'No image provided',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        return Column(
          children: [
            // Image display area with overlays
            Expanded(
              child: GestureDetector(
                onTap: logic.deselectAll,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  child: RepaintBoundary(
                    key: logic.repaintBoundaryKey,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Store display dimensions for positioning calculations
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          state.displayImageWidth.value = constraints.maxWidth;
                          state.displayImageHeight.value = constraints.maxHeight;
                        });

                        return Stack(
                          children: [
                            // Main image
                            Center(
                              child: Image.file(
                                state.imageFile.value!,
                                fit: BoxFit.contain,
                              ),
                            ),
                            
                            // Text overlay with proper Obx wrapping
                            Obx(() {
                              if (state.watermarkText.value.isEmpty) return const SizedBox.shrink();
                              
                              return Positioned(
                                left: state.textPositionX.value * constraints.maxWidth,
                                top: state.textPositionY.value * constraints.maxHeight,
                                child: GestureDetector(
                                  onTap: () {
                                    logic.selectText();
                                  },
                                  onPanStart: (details) {
                                    logic.selectText();
                                    logic.startDrag();
                                  },
                                  onPanUpdate: (details) {
                                    final RenderBox renderBox = context.findRenderObject() as RenderBox;
                                    final localPosition = renderBox.globalToLocal(details.globalPosition);
                                    final newX = localPosition.dx / constraints.maxWidth;
                                    final newY = localPosition.dy / constraints.maxHeight;
                                    logic.updateTextPosition(
                                      newX, 
                                      newY,
                                      containerWidth: constraints.maxWidth,
                                      containerHeight: constraints.maxHeight,
                                    );
                                  },
                                  onPanEnd: (details) {
                                    logic.endDrag();
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: state.isDragging.value 
                                          ? Colors.blue.withValues(alpha: 0.3)
                                          : Colors.black.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(4),
                                      border: state.isTextSelected.value
                                          ? Border.all(color: Colors.blue, width: 2)
                                          : null,
                                    ),
                                    child: Text(
                                      state.watermarkText.value,
                                      style: TextStyle(
                                        color: state.textColor.value,
                                        fontSize: state.fontSize.value,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            blurRadius: 2,
                                            color: Colors.black.withValues(alpha: 0.5),
                                            offset: const Offset(1, 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            
                            // Image watermark overlay with proper Obx wrapping
                            Obx(() {
                              if (state.watermarkImageFile.value == null) return const SizedBox.shrink();
                              
                              return Positioned(
                                left: state.imagePositionX.value * constraints.maxWidth,
                                top: state.imagePositionY.value * constraints.maxHeight,
                                child: GestureDetector(
                                  onTap: () {
                                    logic.selectImage();
                                  },
                                  onPanStart: (details) {
                                    logic.selectImage();
                                    logic.startDrag();
                                  },
                                  onPanUpdate: (details) {
                                    final RenderBox renderBox = context.findRenderObject() as RenderBox;
                                    final localPosition = renderBox.globalToLocal(details.globalPosition);
                                    final newX = localPosition.dx / constraints.maxWidth;
                                    final newY = localPosition.dy / constraints.maxHeight;
                                    logic.updateImagePosition(
                                      newX, 
                                      newY,
                                      containerWidth: constraints.maxWidth,
                                      containerHeight: constraints.maxHeight,
                                    );
                                  },
                                  onPanEnd: (details) {
                                    logic.endDrag();
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: state.isImageSelected.value
                                            ? Colors.blue
                                            : state.isDragging.value
                                                ? Colors.green
                                                : Colors.transparent,
                                        width: state.isImageSelected.value || state.isDragging.value ? 3 : 2,
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: state.isImageSelected.value || state.isDragging.value
                                          ? [
                                              BoxShadow(
                                                color: Colors.blue.withValues(alpha: 0.3),
                                                blurRadius: 8,
                                                spreadRadius: 2,
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: ClipOval(
                                      child: Image.file(
                                        state.watermarkImageFile.value!,
                                        width: constraints.maxWidth * state.imageScale.value,
                                        height: constraints.maxWidth * state.imageScale.value, // Use width for both to make it circular
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            
                            // Selection indicators
                            Obx(() {
                              if (!state.isTextSelected.value && !state.isImageSelected.value) {
                                return const SizedBox.shrink();
                              }
                              return Positioned(
                                top: 10,
                                left: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    state.isTextSelected.value ? 'Text Selected' : 'Image Selected',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            
            // Control panel
            Container(
              color: Colors.grey[900],
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tab selector
                  Obx(() => Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => logic.switchToTab(0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: state.selectedTab.value == 0 ? Colors.blue : Colors.grey[700],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Text',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => logic.switchToTab(1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: state.selectedTab.value == 1 ? Colors.blue : Colors.grey[700],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Image',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )),
                  
                  const SizedBox(height: 16),
                  
                  // Text watermark controls
                  Obx(() {
                    if (state.selectedTab.value != 0) return const SizedBox.shrink();
                    
                    return Column(
                      children: [
                        if (state.watermarkText.value.isEmpty)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: logic.showAddTextDialog,
                              icon: const Icon(Icons.text_fields),
                              label: const Text('Add Text'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        
                        if (state.watermarkText.value.isNotEmpty) ...[
                          // Text preview and edit button
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    state.watermarkText.value,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: logic.showAddTextDialog,
                                icon: const Icon(Icons.edit, color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Font size slider
                          Row(
                            children: [
                              const Icon(Icons.text_decrease, color: Colors.white),
                              Expanded(
                                child: Obx(() => Slider(
                                  value: state.fontSize.value,
                                  min: 12,
                                  max: 72,
                                  divisions: 30,
                                  activeColor: Colors.blue,
                                  inactiveColor: Colors.grey,
                                  onChanged: logic.updateFontSize,
                                )),
                              ),
                              const Icon(Icons.text_increase, color: Colors.white),
                            ],
                          ),
                          
                          // Color selector
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Text(
                                'Color: ',
                                style: TextStyle(color: Colors.white, fontSize: 16),
                              ),
                              Expanded(
                                child: SizedBox(
                                  height: 40,
                                  child:  ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: state.availableColors.length,
                                    itemBuilder: (context, index) {
                                      final color = state.availableColors[index];
                                      return GestureDetector(
                                        onTap: () => logic.updateTextColor(color),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          width: 40,
                                          height: 40,
                                          margin: const EdgeInsets.symmetric(horizontal: 4),
                                          decoration: BoxDecoration(
                                            color: color,
                                            border: Border.all(
                                              color: state.textColor.value == color
                                                  ? Colors.white
                                                  : Colors.transparent,
                                              width: 3,
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                            boxShadow: state.textColor.value == color
                                                ? [
                                                    BoxShadow(
                                                      color: Colors.white.withValues(alpha: 0.5),
                                                      blurRadius: 4,
                                                      spreadRadius: 1,
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 16),
                          
                          const Text(
                            'Tap to select • Drag to reposition text on the image',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    );
                  }),
                  
                  // Image watermark controls
                  Obx(() {
                    if (state.selectedTab.value != 1) return const SizedBox.shrink();
                    
                    return Column(
                      children: [
                        if (state.watermarkImageFile.value == null) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: logic.pickWatermarkImage,
                              icon: const Icon(Icons.image),
                              label: const Text('Add Image from Gallery'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => logic.handleBackgroundRemoval(ImageSource.camera),
                                  icon: const Icon(Icons.camera_alt),
                                  label: const Text('Camera BG Remove'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => logic.handleBackgroundRemoval(ImageSource.gallery),
                                  icon: const Icon(Icons.photo_library),
                                  label: const Text('Gallery BG Remove'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        
                        if (state.watermarkImageFile.value != null) ...[
                          // Image preview and remove button
                          Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(7),
                                  child: Image.file(
                                    state.watermarkImageFile.value!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Watermark Image',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: logic.pickWatermarkImage,
                                icon: const Icon(Icons.edit, color: Colors.white),
                              ),
                              IconButton(
                                onPressed: logic.removeWatermarkImage,
                                icon: const Icon(Icons.delete, color: Colors.red),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Image scale slider
                          Row(
                            children: [
                              const Icon(Icons.photo_size_select_small, color: Colors.white),
                              Expanded(
                                child: Obx(() => Slider(
                                  value: state.imageScale.value,
                                  min: 0.1,
                                  max: 1.0,
                                  divisions: 45,
                                  activeColor: Colors.green,
                                  inactiveColor: Colors.grey,
                                  onChanged: logic.updateImageScale,
                                )),
                              ),
                              const Icon(Icons.photo_size_select_large, color: Colors.white),
                            ],
                          ),
                          
                          const SizedBox(height: 16),
                          
                          const Text(
                            'Tap to select • Drag to reposition image on the main image',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}