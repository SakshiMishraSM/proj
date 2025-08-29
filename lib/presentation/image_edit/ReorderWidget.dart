import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

class ReorderLayerSheet extends StatefulWidget {
  const ReorderLayerSheet({
    super.key,
    required this.layers,
    required this.onReorder,
    this.onLayerTap,
  });

  final List<Layer> layers;
  final ReorderCallback onReorder;
  final Function(Layer layer)? onLayerTap;

  @override
  State<ReorderLayerSheet> createState() => _ReorderLayerSheetState();
}

class _ReorderLayerSheetState extends State<ReorderLayerSheet>
    with SingleTickerProviderStateMixin  {
  late AnimationController _controller;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    // Animation controller for subtle animations
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    // Show tooltip on first load to help users understand how to reorder
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _showDragHintTooltip();
    // });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDragHintTooltip() {
    if (widget.layers.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 12),
              Text('Long press and drag to reorder layers'),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Got it',
            onPressed: () {},
          ),
        ),
      );
    }
  }

  // Build a custom item representation based on layer type
  Widget _buildLayerPreview(Layer layer) {
    if (layer is TextLayer) {
      return Text(
        layer.text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else if (layer is EmojiLayer) {
      return Text(
        layer.emoji,
        style: const TextStyle(fontSize: 22),
      );
    } else if (layer is PaintLayer) {
      var paintLayer = layer;
      bool isCensorLayer = paintLayer.item.mode == PaintMode.pixelate ||
          paintLayer.item.mode == PaintMode.blur;
      return SizedBox(
        height: 28,
        child: FittedBox(
          alignment: Alignment.centerLeft,
          child: isCensorLayer
              ? const Icon(Icons.blur_circular)
              : CustomPaint(
            size: paintLayer.size,
            willChange: true,
            isComplex: layer.item.mode == PaintMode.freeStyle,
            painter: DrawPaintItem(
              item: layer.item,
              scale: layer.scale,
              enabledHitDetection: false,
              // freeStyleHighPerformance: false,
            ),
          ),
        ),
      );
    } else if (layer is WidgetLayer) {
      return SizedBox(
        height: 28,
        child: FittedBox(
          alignment: Alignment.centerLeft,
          child: layer.widget,
        ),
      );
    } else {
      return Text(
        'Layer ${layer.id}',
        style: const TextStyle(fontSize: 16),
      );
    }
  }

  // Get layer type name for the subtitle
  String _getLayerTypeName(Layer layer) {
    if (layer is TextLayer) return 'Text';
    if (layer is EmojiLayer) return 'Emoji';
    if (layer is PaintLayer) return 'Paint';
    if (layer is WidgetLayer) return 'Widget';
    return 'Unknown';
  }

  // Build the badge showing layer index
  Widget _buildIndexBadge(int index, bool isHovered) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: isHovered
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '${widget.layers.length - index}',
          style: TextStyle(
            color: isHovered
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Layer state validation to prevent crashes and improve stability
    if (widget.layers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.layers_clear, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No layers to reorder',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add some text, stickers, or drawings to enable layer reordering',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        // Header with animated reorder hint
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.layers),
                  const SizedBox(width: 8),
                  Text(
                    'Reorder Layers',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Long press and drag items to reorder them',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        // Reorderable list of layers
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            proxyDecorator: (child, index, animation) {
              // Custom drag feedback
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final elevation = lerpDouble(0, 6, animation.value)!;
                  return Material(
                    elevation: elevation,
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: child,
                  );
                },
                child: child,
              );
            },
            dragStartBehavior: DragStartBehavior.down,
            itemBuilder: (context, index) {
              // Rebuild safety: validate index bounds to prevent crashes
              if (index < 0 || index >= widget.layers.length) {
                return const SizedBox.shrink();
              }
              
              Layer layer = widget.layers[index];
              bool isHovered = _hoveredIndex == index;

              return MouseRegion(
                key: ValueKey('layer_${layer.id}_$index'),
                onEnter: (_) => setState(() => _hoveredIndex = index),
                onExit: (_) => setState(() => _hoveredIndex = null),
                child: Card(color: Colors.white,
                  margin:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  elevation: isHovered ? 2 : 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isHovered
                          ? colorScheme.primary.withValues(alpha: 0.5)
                          : colorScheme.outline.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: _buildIndexBadge(index, isHovered),
                    title: _buildLayerPreview(layer),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Opacity(
                          opacity: isHovered ? 1.0 : 0.7,
                          child: const Icon(Icons.drag_handle),
                        ),
                      ],
                    ),
                    onTap: widget.onLayerTap != null
                        ? () => widget.onLayerTap!(layer)
                        : null,
                  ),
                ),
              );
            },
            itemCount: widget.layers.length,
            onReorder: widget.onReorder,
          ),
        ),
      ],
    );
  }
}




// /// A widget that provides a sheet for reordering layers.
// class ReorderLayerSheet extends StatefulWidget {
//   const ReorderLayerSheet({
//     super.key,
//     required this.layers,
//     required this.onReorder,
//     this.onLayerTap,
//   });
//
//   final List<Layer> layers;
//   final ReorderCallback onReorder;
//   final Function(Layer layer)? onLayerTap;
//
//   @override
//   State<ReorderLayerSheet> createState() => _ReorderLayerSheetState();
// }
//
// class _ReorderLayerSheetState extends State<ReorderLayerSheet>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   int? _hoveredIndex;
//
//   @override
//   void initState() {
//     super.initState();
//     // Animation controller for subtle animations
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 200),
//     );
//
//     // Show tooltip on first load to help users understand how to reorder
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _showDragHintTooltip();
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   void _showDragHintTooltip() {
//     if (widget.layers.isNotEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Row(
//             children: [
//               Icon(Icons.info_outline, color: Colors.white),
//               SizedBox(width: 12),
//               Text('Long press and drag to reorder layers'),
//             ],
//           ),
//           behavior: SnackBarBehavior.floating,
//           margin: const EdgeInsets.all(16),
//           duration: const Duration(seconds: 3),
//           action: SnackBarAction(
//             label: 'Got it',
//             onPressed: () {},
//           ),
//         ),
//       );
//     }
//   }
//
//   // Build a custom item representation based on layer type
//   Widget _buildLayerPreview(Layer layer) {
//     if (layer is TextLayer) {
//       return Text(
//         layer.text,
//         style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//         maxLines: 1,
//         overflow: TextOverflow.ellipsis,
//       );
//     } else if (layer is EmojiLayer) {
//       return Text(
//         layer.emoji,
//         style: const TextStyle(fontSize: 22),
//       );
//     } else if (layer is PaintLayer) {
//       var paintLayer = layer;
//       bool isCensorLayer = paintLayer.item.mode == PaintMode.pixelate ||
//           paintLayer.item.mode == PaintMode.blur;
//       return SizedBox(
//         height: 28,
//         child: FittedBox(
//           alignment: Alignment.centerLeft,
//           child: isCensorLayer
//               ? const Icon(Icons.blur_circular)
//               : CustomPaint(
//             size: paintLayer.size,
//             willChange: true,
//             isComplex: layer.item.mode == PaintMode.freeStyle,
//             painter: DrawPaintItem(
//               item: layer.item,
//               scale: layer.scale,
//               enabledHitDetection: false,
//               freeStyleHighPerformance: false,
//             ),
//           ),
//         ),
//       );
//     } else if (layer is WidgetLayer) {
//       return SizedBox(
//         height: 28,
//         child: FittedBox(
//           alignment: Alignment.centerLeft,
//           child: layer.widget,
//         ),
//       );
//     } else {
//       return Text(
//         'Layer ${layer.id}',
//         style: const TextStyle(fontSize: 16),
//       );
//     }
//   }
//
//   // Get layer type name for the subtitle
//   String _getLayerTypeName(Layer layer) {
//     if (layer is TextLayer) return 'Text';
//     if (layer is EmojiLayer) return 'Emoji';
//     if (layer is PaintLayer) return 'Paint';
//     if (layer is WidgetLayer) return 'Widget';
//     return 'Unknown';
//   }
//
//   // Build the badge showing layer index
//   Widget _buildIndexBadge(int index, bool isHovered) {
//     return Container(
//       width: 28,
//       height: 28,
//       decoration: BoxDecoration(
//         color: isHovered
//             ? Theme.of(context).colorScheme.primary
//             : Theme.of(context).colorScheme.primaryContainer,
//         shape: BoxShape.circle,
//       ),
//       child: Center(
//         child: Text(
//           '${widget.layers.length - index}',
//           style: TextStyle(
//             color: isHovered
//                 ? Theme.of(context).colorScheme.onPrimary
//                 : Theme.of(context).colorScheme.onPrimaryContainer,
//             fontWeight: FontWeight.bold,
//             fontSize: 12,
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return Column(
//       children: [
//         // Header with animated reorder hint
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: colorScheme.surface,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: 0.05),
//                 blurRadius: 4,
//                 offset: const Offset(0, 1),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.layers),
//                   const SizedBox(width: 8),
//                   Text(
//                     'Reorder Layers',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: colorScheme.onSurface,
//                     ),
//                   ),
//                   const Spacer(),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Long press and drag items to reorder them',
//                 style: TextStyle(
//                   color: colorScheme.onSurfaceVariant,
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//
//         // Reorderable list of layers
//         Expanded(
//           child: ReorderableListView.builder(
//             padding: const EdgeInsets.only(top: 8, bottom: 32),
//             proxyDecorator: (child, index, animation) {
//               // Custom drag feedback
//               return AnimatedBuilder(
//                 animation: animation,
//                 builder: (context, child) {
//                   final elevation = lerpDouble(0, 6, animation.value)!;
//                   return Material(
//                     elevation: elevation,
//                     color: colorScheme.primaryContainer.withValues(alpha: 0.9),
//                     borderRadius: BorderRadius.circular(12),
//                     child: child,
//                   );
//                 },
//                 child: child,
//               );
//             },
//             dragStartBehavior: DragStartBehavior.down,
//             itemBuilder: (context, index) {
//               Layer layer = widget.layers[index];
//               bool isHovered = _hoveredIndex == index;
//
//               return MouseRegion(
//                 key: ValueKey(layer),
//                 onEnter: (_) => setState(() => _hoveredIndex = index),
//                 onExit: (_) => setState(() => _hoveredIndex = null),
//                 child: Card(
//                   margin:
//                   const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                   elevation: isHovered ? 2 : 0,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     side: BorderSide(
//                       color: isHovered
//                           ? colorScheme.primary.withValues(alpha: 0.5)
//                           : colorScheme.outline.withValues(alpha: 0.1),
//                       width: 1,
//                     ),
//                   ),
//                   child: ListTile(
//                     contentPadding:
//                     const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//                     leading: _buildIndexBadge(index, isHovered),
//                     title: _buildLayerPreview(layer),
//                     trailing: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Opacity(
//                           opacity: isHovered ? 1.0 : 0.7,
//                           child: const Icon(Icons.drag_handle),
//                         ),
//                       ],
//                     ),
//                     onTap: widget.onLayerTap != null
//                         ? () => widget.onLayerTap!(layer)
//                         : null,
//                   ),
//                 ),
//               );
//             },
//             itemCount: widget.layers.length,
//             onReorder: widget.onReorder,
//           ),
//         ),
//       ],
//     );
//   }
// }