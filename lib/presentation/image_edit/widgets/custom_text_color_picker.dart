import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'color_palette_widget.dart';

/// Enhanced text color picker with comprehensive color palette
class CustomTextColorPicker extends StatefulWidget {
  final Color currentColor;
  final Function(Color) onColorChanged;
  final TextEditorState editorState;
  final Stream<void> rebuildStream;

  const CustomTextColorPicker({
    super.key,
    required this.currentColor,
    required this.onColorChanged,
    required this.editorState,
    required this.rebuildStream,
  });

  @override
  State<CustomTextColorPicker> createState() => _CustomTextColorPickerState();
}

class _CustomTextColorPickerState extends State<CustomTextColorPicker> {
  late StreamSubscription _rebuildSubscription;

  @override
  void initState() {
    super.initState();
    _rebuildSubscription = widget.rebuildStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _rebuildSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate available height and adjust layout accordingly
        double availableHeight = constraints.maxHeight;
        double colorPickerHeight = min(280, availableHeight - 120); // Reserve space for other elements
        
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: availableHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Color palette button
                _buildColorPaletteButton(),
                const SizedBox(height: 8),
                
                // Main color picker (gradient bar)
                _buildGradientColorPicker(colorPickerHeight),
                
                const SizedBox(height: 8),
                
                // Font size slider (compact version)
                _buildCompactFontSizeSlider(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildColorPaletteButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: GestureDetector(
        onTap: _showColorPalette,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.palette,
                size: 16,
                color: Colors.white70,
              ),
              const SizedBox(width: 6),
              Text(
                'More Colors',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildGradientColorPicker(double height) {
    return Align(
      alignment: Alignment.topRight,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: BarColorPicker(
          configs: widget.editorState.configs,
          length: height,
          // initialColor: widget.currentColor,
          horizontal: false,
          thumbColor: Colors.white,
          cornerRadius: 10,
          pickMode: PickMode.color,
          colorListener: (int value) => widget.onColorChanged(Color(value)),
        ),
      ),
    );
  }

  Widget _buildCompactFontSizeSlider() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Size: ${(widget.editorState.fontScale * 100).round()}%',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
          SizedBox(
            height: 30,
            child: Slider(
              value: widget.editorState.fontScale,
              min: widget.editorState.textEditorConfigs.minFontScale,
              max: widget.editorState.textEditorConfigs.maxFontScale,
              divisions: (widget.editorState.textEditorConfigs.maxFontScale -
                      widget.editorState.textEditorConfigs.minFontScale) ~/
                  0.1,
              onChanged: (value) {
                widget.editorState.fontScale = value;
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showColorPalette() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ColorPaletteWidget(
        currentColor: widget.currentColor,
        onColorSelected: (color) {
          widget.onColorChanged(color);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}