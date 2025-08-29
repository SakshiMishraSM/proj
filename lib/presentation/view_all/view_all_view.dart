// lib/presentation/view_all/view_all_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import '../../common_widgets/caraousel_view.dart';
import '../../core/utils/size_utils.dart';
import '../home_screen/subCategory/HomeScreenSectionsModel.dart';
import '../home_screen/Listing/ListingWidget.dart';
import 'view_all_logic.dart';
import '../../common_widgets/shimmer/shimmer_grid_loading.dart';
import '../../common_widgets/shimmer/shimmer_image.dart';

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
      centerTitle: true,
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
              fontSize: themeHelper.fontSize,
              fontWeight: FontWeight.w600,
              fontFamily: 'Quicksand',
            ),
          )),
      actions: [
        IconButton(
          icon: Icon(Icons.view_array, color: themeHelper.primaryColor),
          onPressed: () {
            _showCaraouselView(state.templates);
          },
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return const ResponsiveShimmerGrid(
      childAspectRatio: 0.75,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shimmerItemCount: 6,
      showBottomSection: true,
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
            itemCount:
                state.templates.length + (state.hasMoreTemplates.value ? 1 : 0),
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
              valueColor:
                  AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
            ),
          ),
      ],
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: EdgeInsets.all(8.h),
      child: ShimmerCardImage(
        borderRadius: 20,
        aspectRatio: 0.75,
      ),
    );
  }

  Widget _buildTemplateCard(TemplateItem template) {
    return GestureDetector(
      onTap: () {
        final index = state.templates.indexWhere((t) => t.id == template.id);
        if (index >= 0) {
          CarouselViewDialog.show(
            items: state.templates,
            initialIndex: index,
            onEditTap: (t) => logic.onTemplateSelected(t),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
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
                placeholder: (context, url) => ShimmerImage(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 20,
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error),
                ),
              ),

              // Favorite button
              Positioned(
                top: 8.v,
                right: 8.h,
                child: GestureDetector(
                  onTap: () => logic.toggleFavorite(template.id),
                  child: Obx(() => logic.isFavorite(template.id)
                      ? Icon(
                          Icons.favorite,
                          color: Colors.red,
                          size: 20.h,
                        )
                      : CustomHeartIcon(size: 20.h)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// Replace the _showCaraouselView method with:
  void _showCaraouselView(List<TemplateItem> items) {
    CarouselViewDialog.show(
      items: items,
      onEditTap: (template) => logic.onTemplateSelected(template),
    );
  }

  @override
  void dispose() {
    Get.delete<View_allLogic>();
    super.dispose();
  }
}
