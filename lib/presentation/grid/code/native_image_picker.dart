import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/theme_helper.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';

class EnhancedGalleryPicker extends StatefulWidget {
  final Function(List<Uint8List>) onImagesSelected;
  final int maxImages;
  final List<Uint8List> preSelectedImages;

  const EnhancedGalleryPicker({
    Key? key,
    required this.onImagesSelected,
    this.maxImages = 12,
    this.preSelectedImages = const [],
  }) : super(key: key);

  @override
  State<EnhancedGalleryPicker> createState() => _EnhancedGalleryPickerState();
}

class _EnhancedGalleryPickerState extends State<EnhancedGalleryPicker> {
  List<AssetEntity> assets = [];
  List<AssetEntity> selectedAssets = [];
  List<Uint8List> selectedImages = [];
  bool isLoading = true;
  bool hasPermission = false;
  String? albumName;
  int currentPage = 0;
  bool hasMore = true;
  final int pageSize = 50;
 final themeHelper = ThemeHelper();
  @override
  void initState() {
    super.initState();
    selectedImages = List.from(widget.preSelectedImages);
    _requestPermissionAndLoadAssets();
  }

  Future<void> _requestPermissionAndLoadAssets() async {
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    if (ps.isAuth) {
      setState(() {
        hasPermission = true;
      });
      await _loadAssets();
    } else {
      setState(() {
        hasPermission = false;
        isLoading = false;
      });
    }
  }

  Future<void> _loadAssets() async {
    setState(() {
      isLoading = true;
    });

    try {
      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: false,
      );

      if (albums.isNotEmpty) {
        final AssetPathEntity album = albums.first;
        albumName = album.name;
        
        final List<AssetEntity> result = await album.getAssetListPaged(
          page: currentPage,
          size: pageSize,
        );

        setState(() {
          if (currentPage == 0) {
            assets = result;
          } else {
            assets.addAll(result);
          }
          hasMore = result.length == pageSize;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading assets: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadMoreAssets() async {
    if (!hasMore || isLoading) return;
    
    currentPage++;
    await _loadAssets();
  }

  Future<void> _toggleImageSelection(AssetEntity asset, int index) async {
    try {
      final assetIndex = selectedAssets.indexWhere((a) => a.id == asset.id);
      
      if (assetIndex != -1) {

        setState(() {
          selectedAssets.removeAt(assetIndex);
          selectedImages.removeAt(assetIndex);
        });
      } else {

        if (selectedAssets.length >= widget.maxImages) {
          _showMaxSelectionDialog();
          return;
        }

        final Uint8List? imageData = await asset.originBytes;
        if (imageData != null) {
          setState(() {
            selectedAssets.add(asset);
            selectedImages.add(imageData);
          });
        }
      }

      widget.onImagesSelected(selectedImages);
    } catch (e) {
      print('Error toggling selection: $e');
    }
  }

  bool _isAssetSelected(AssetEntity asset) {
    return selectedAssets.any((a) => a.id == asset.id);
  }

  int _getSelectedIndex(AssetEntity asset) {
    final index = selectedAssets.indexWhere((a) => a.id == asset.id);
    return index;
  }

  void _showMaxSelectionDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 8),
            Text(
              'Selection Limit',
              style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color),
            ),
          ],
        ),
        content: Text(
          'You can select up to ${widget.maxImages} images maximum.',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'OK',
              style: TextStyle(color: ThemeHelper().primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  void _removeSelectedImage(int index) {
    if (index >= 0 && index < selectedAssets.length) {
      setState(() {
        selectedAssets.removeAt(index);
        selectedImages.removeAt(index);
      });
      widget.onImagesSelected(selectedImages);
    }
  }

  void _reorderSelectedImages(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    
    setState(() {
      final AssetEntity asset = selectedAssets.removeAt(oldIndex);
      final Uint8List image = selectedImages.removeAt(oldIndex);
      
      selectedAssets.insert(newIndex, asset);
      selectedImages.insert(newIndex, image);
    });
    
    widget.onImagesSelected(selectedImages);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    final isTablet = MediaQuery.of(context).size.width >= 768 && MediaQuery.of(context).size.width < 1024;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSelectedImagesSection(isMobile, isTablet),
          Expanded(
            child: _buildGalleryGrid(isMobile, isTablet),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: ThemeHelper().primaryColor,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Photos',
            style: ThemeHelper().appBarTitleStyle,
          ),
          if (albumName != null)
            Text(
              albumName!,
              style: TextStyle(
                color: ThemeHelper().getContrastColor(ThemeHelper().primaryColor).withOpacity(0.7),
                fontSize: ThemeHelper().smallTextSize,
              ),
            ),
        ],
      ),
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: ThemeHelper().getContrastColor(ThemeHelper().primaryColor),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selectedImages.isNotEmpty 
                ? ThemeHelper().primaryColor 
                : Theme.of(context).disabledColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${selectedImages.length}/${widget.maxImages}',
            style: TextStyle(
              color: ThemeHelper().getContrastColor(
                selectedImages.isNotEmpty ? ThemeHelper().primaryColor : Theme.of(context).disabledColor
              ),
              fontSize: ThemeHelper().smallTextSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (selectedImages.isNotEmpty)
          Container(
            margin: const EdgeInsets.all( 8),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, selectedImages);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: themeHelper.primaryColor,
                          foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Next',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSelectedImagesSection(bool isMobile, bool isTablet) {
    if (selectedImages.isEmpty) {
      return Container(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          decoration: BoxDecoration(
            color: ThemeHelper().primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeHelper().primaryColor, width: 1),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: ThemeHelper().primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select 1-${widget.maxImages} photos',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.bold,
                        fontSize: isMobile ? ThemeHelper().smallTextSize : ThemeHelper().bodyTextSize,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap photos to select • Long press and drag to reorder',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                        fontSize: isMobile ? ThemeHelper().smallTextSize * 0.85 : ThemeHelper().smallTextSize,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final itemSize = isMobile ? 80.0 : 90.0;

    return Container(
      height: itemSize + 40,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Selected Photos (${selectedImages.length})',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: isMobile ? ThemeHelper().smallTextSize : ThemeHelper().bodyTextSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: selectedImages.length,
              onReorder: _reorderSelectedImages,
              proxyDecorator: (child, index, animation) {
                return Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(8),
                  child: child,
                );
              },
              itemBuilder: (context, index) {
                return Container(
                  key: ValueKey('selected_$index'),
                  width: itemSize,
                  height: itemSize,
                  margin: const EdgeInsets.only(right: 8),
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: ThemeHelper().primaryColor, width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(
                            selectedImages[index],
                            fit: BoxFit.cover,
                            width: itemSize,
                            height: itemSize,
                          ),
                        ),
                      ),
                      Positioned(
                        top: -5,
                        right: -5,
                        child: GestureDetector(
                          onTap: () => _removeSelectedImage(index),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(color: ThemeHelper().getContrastColor(Colors.red), width: 2),
                            ),
                            child: Icon(Icons.close,
                                color: ThemeHelper().getContrastColor(Colors.red),                              size: 14,                       ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: ThemeHelper().primaryColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: ThemeHelper().getContrastColor(ThemeHelper().primaryColor), width: 1),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: ThemeHelper().getContrastColor(ThemeHelper().primaryColor),
                                fontSize: ThemeHelper().smallTextSize * 0.8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        left: 4,
                        child: ReorderableDragStartListener(
                          index: index,
                          child: Container(
                            width: 20,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.drag_handle,
                              color: ThemeHelper().getContrastColor(Colors.black.withOpacity(0.7)),
                              size: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryGrid(bool isMobile, bool isTablet) {
    if (!hasPermission) {
      return _buildPermissionDeniedWidget();
    }

    if (isLoading && assets.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: ThemeHelper().primaryColor),
      );
    }

    final crossAxisCount = isMobile ? 3 : isTablet ? 4 : 6;

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          _loadMoreAssets();
        }
        return false;
      },
      child: GridView.builder(
        padding: EdgeInsets.all(isMobile ? 8 : 12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
          childAspectRatio: 1.0,
        ),
        itemCount: assets.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == assets.length) {
            return  Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(color: ThemeHelper().primaryColor),
              ),
            );
          }

          final asset = assets[index];
          final isSelected = _isAssetSelected(asset);
          final selectedIndex = isSelected ? _getSelectedIndex(asset) : -1;

          return GestureDetector(
            onTap: () => _toggleImageSelection(asset, index),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? ThemeHelper().primaryColor : Colors.transparent,
                  width: 3,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FutureBuilder<Uint8List?>(
                    future: asset.thumbnailDataWithSize(
                      const ThumbnailSize.square(200),
                      quality: 80,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        if (snapshot.hasData && snapshot.data != null) {
                          return Image.memory(
                            snapshot.data!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Theme.of(context).colorScheme.surface,
                                child: const Center(
                                  child: Icon(Icons.error, color: Colors.red, size: 24),
                                ),
                              );
                            },
                          );
                        } else {
                          return Container(
                            color: Theme.of(context).colorScheme.surface,
                            child: Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Theme.of(context).disabledColor,
                                size: 24,
                              ),
                            ),
                          );
                        }
                      }
                      return Container(
                        color: Theme.of(context).colorScheme.surface,
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: ThemeHelper().primaryColor,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                    if (isSelected) ...[
                      Container(
                        color: ThemeHelper().primaryColor.withOpacity(0.3),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: ThemeHelper().primaryColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ThemeHelper().getContrastColor(ThemeHelper().primaryColor), width: 2),
                          ),
                          child: Center(
                            child: Text(
                              '${selectedIndex + 1}',
                              style: TextStyle(
                                color: ThemeHelper().getContrastColor(ThemeHelper().primaryColor),
                                fontSize: ThemeHelper().smallTextSize * 0.8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Icon(
                          Icons.check_circle,
                          color: ThemeHelper().getContrastColor(ThemeHelper().primaryColor),
                          size: 20,
                        ),
                      ),
                    ] else
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ThemeHelper().getContrastColor(Colors.black.withOpacity(0.5)), width: 2),
                          ),
                        ),
                      ),
                  if (asset.duration > 0)
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.videocam,
                              color: ThemeHelper().getContrastColor(Colors.black.withOpacity(0.7)),
                              size: 12,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              _formatDuration(asset.duration),
                              style: TextStyle(
                                color: ThemeHelper().getContrastColor(Colors.black.withOpacity(0.7)),
                                fontSize: ThemeHelper().smallTextSize * 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPermissionDeniedWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.photo_library_outlined,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 20),
            Text(
              'Photo Access Required',
              style: TextStyle(
                color: Theme.of(context).textTheme.headlineSmall?.color,
                fontSize: ThemeHelper().appBarTitleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Please allow access to your photos to create amazing collages.',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontSize: ThemeHelper().bodyTextSize,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                final result = await openAppSettings();
                if (result) {

                  _requestPermissionAndLoadAssets();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeHelper().primaryColor,
                foregroundColor: ThemeHelper().getContrastColor(ThemeHelper().primaryColor),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}