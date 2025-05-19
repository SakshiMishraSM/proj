// lib/presentation/view_all/view_all_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import '../home_screen/subCategory/HomeScreenSectionsModel.dart';
import 'view_all_logic.dart';

class View_allPage extends StatefulWidget {
  const View_allPage({super.key});

  @override
  State<View_allPage> createState() => _View_allPageState();
}

class _View_allPageState extends State<View_allPage> {
  final View_allLogic logic = Get.put(View_allLogic());
  final state = Get.find<View_allLogic>().state;
  final themeHelper = ThemeHelper();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (state.isLoading.value) {
          return _buildLoadingIndicator();
        }

        if (state.hasError.value) {
          return _buildErrorView();
        }

        if (state.templates.isEmpty) {
          return _buildEmptyView();
        }

        return _buildTemplateGrid();
      }),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: themeHelper.getLighterShade(themeHelper.primaryColor),
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: themeHelper.primaryColor),
        onPressed: () => Get.back(),
      ),
      title: Obx(() => Text(
        state.sectionName.value,
        style: TextStyle(
          color: themeHelper.primaryColor,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          fontFamily: 'Quicksand',
        ),
      )),
      actions: [
        IconButton(
          icon: Icon(Icons.filter_list, color: themeHelper.primaryColor),
          onPressed: () {
            _showFilterBottomSheet();
          },
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: themeHelper.primaryColor,
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            state.errorMessage.value,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontFamily: 'Quicksand',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: logic.fetchTemplates,
            style: ElevatedButton.styleFrom(
              backgroundColor: themeHelper.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Try Again',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Quicksand',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            color: themeHelper.primaryColor,
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            state.errorMessage.value.isNotEmpty
                ? state.errorMessage.value
                : 'No templates available',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontFamily: 'Quicksand',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateGrid() {
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            controller: logic.scrollController,
            padding: EdgeInsets.all(16.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16.h,
              mainAxisSpacing: 16.v,
            ),
            itemCount: state.templates.length + (state.hasMoreTemplates.value ? 1 : 0),
            itemBuilder: (context, index) {
              // If we've reached the end and there are more templates, show loading
              if (index == state.templates.length) {
                return _buildLoadMoreIndicator();
              }

              final template = state.templates[index];
              return _buildTemplateCard(template);
            },
          ),
        ),
        // Optional: Show loading indicator for more templates
        if (state.isLoadingMore.value)
          Padding(
            padding: EdgeInsets.all(8.h),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
            ),
          ),
      ],
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.h),
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
        ),
      ),
    );
  }

  Widget _buildTemplateCard(TemplateItem template) {
    return GestureDetector(
      onTap: () => logic.onTemplateSelected(template),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.h),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Template image
              CachedNetworkImage(
                imageUrl: template.previewImage,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error),
                ),
              ),

              // Favorite button
              // Positioned(
              //   top: 8.v,
              //   right: 8.h,
              //   child: Obx(() => InkWell(
              //     onTap: () => logic.toggleFavorite(template.id),
              //     child: Container(
              //       width: 36.adaptSize,
              //       height: 36.adaptSize,
              //       decoration: BoxDecoration(
              //         color: Colors.white.withOpacity(0.7),
              //         shape: BoxShape.circle,
              //       ),
              //       child: Icon(
              //         logic.isFavorite(template.id)
              //             ? Icons.favorite
              //             : Icons.favorite_border,
              //         color: logic.isFavorite(template.id)
              //             ? Colors.red
              //             : Colors.grey,
              //         size: 20.adaptSize,
              //       ),
              //     ),
              //   )),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.h),
            topRight: Radius.circular(20.h),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Templates',
              style: TextStyle(
                fontSize: 18.fSize,
                fontWeight: FontWeight.w700,
                fontFamily: 'Quicksand',
                color: const Color(0xFF391B82),
              ),
            ),
            SizedBox(height: 20.v),
            ListTile(
              leading: Icon(Icons.sort, color: themeHelper.primaryColor),
              title: const Text('Sort by Popularity'),
              onTap: () {
                // Implement sorting logic
                Get.back();
              },
            ),
            ListTile(
              leading: Icon(Icons.favorite, color: themeHelper.primaryColor),
              title: const Text('Show Favorites Only'),
              onTap: () {
                // Implement favorites filter
                Get.back();
              },
            ),
            SizedBox(height: 10.v),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeHelper.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12.v),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Quicksand',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    Get.delete<View_allLogic>();
    super.dispose();
  }
}