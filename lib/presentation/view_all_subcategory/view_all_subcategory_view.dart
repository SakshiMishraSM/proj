// Updated ViewAllSubCategoryView with carousel functionality
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/presentation/home_screen/Listing/ListingWidget.dart';
import '../../common_widgets/caraousel_view.dart';
import 'view_all_subcategory_controller.dart';
import '../../common_widgets/shimmer/shimmer_grid_loading.dart';
import '../../common_widgets/shimmer/shimmer_image.dart';

class ViewAllSubCategoryView extends StatefulWidget {
  const ViewAllSubCategoryView({super.key});

  @override
  State<ViewAllSubCategoryView> createState() => _ViewAllSubCategoryViewState();
}

class _ViewAllSubCategoryViewState extends State<ViewAllSubCategoryView> {
  final ViewAllSubCategoryController controller =
      Get.find<ViewAllSubCategoryController>();
  final themeHelper = ThemeHelper();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!controller.isLoadingMore.value && controller.hasMorePages.value) {
        controller.loadMoreTemplates();
      }
    }
  }

  Future<void> _onRefresh() async {
    return await controller.refreshTemplates();
  }

// Replace the _showCarouselView method with:
  void _showCarouselView(List<dynamic> items) {
    CarouselViewDialog.show(
      items: items,
      onEditTap: (template) => controller.onTemplateTap(template),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: themeHelper.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Obx(() => Text(
              controller.subCategoryName.value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.fSize,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            )),
        actions: [
          IconButton(
            icon: const Icon(Icons.view_array, color: Colors.white),
            onPressed: () {
              _showCarouselView(controller.templates);
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const ResponsiveShimmerGrid(
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shimmerItemCount: 6,
            showBottomSection: true,
          );
        }

        if (controller.hasError.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Error loading templates',
                  style: TextStyle(
                    fontSize: 16.fSize,
                    fontFamily: 'Quicksand',
                    color: Colors.red,
                  ),
                ),
                SizedBox(height: 10.v),
                ElevatedButton(
                  onPressed: controller.loadTemplates,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor,
                  ),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        if (controller.templates.isEmpty) {
          return Center(
            child: Text(
              'No templates found',
              style: TextStyle(
                fontSize: 16.fSize,
                fontFamily: 'Quicksand',
              ),
            ),
          );
        }

        // Calculate number of items per row based on screen width
        final screenWidth = MediaQuery.of(context).size.width;
        final itemsPerRow =
            (screenWidth / 180).floor(); // Approx 180px per item
        final crossAxisCount =
            itemsPerRow > 2 ? itemsPerRow : 2; // Minimum 2 items per row

        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: Column(
            children: [
              Expanded(
                child: GridView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16.v,
                    crossAxisSpacing: 16.h,
                    childAspectRatio: 0.8, // Width to height ratio
                  ),
                  itemCount: controller.templates.length,
                  itemBuilder: (context, index) {
                    final template = controller.templates[index];
                    return _TemplateCard(
                      template: template,
                      onTap: () {
                        CarouselViewDialog.show(
                          items: controller.templates,
                          initialIndex: index,
                          onEditTap: (t) => controller.onTemplateTap(t),
                        );
                      },
                    );
                  },
                ),
              ),
              // Loading indicator at the bottom
              Obx(() => controller.isLoadingMore.value
                  ? Container(
                      padding: EdgeInsets.symmetric(vertical: 16.v),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : const SizedBox.shrink()),
            ],
          ),
        );
      }),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final dynamic template;
  final VoidCallback onTap;

  const _TemplateCard({
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ViewAllSubCategoryController>();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.h),
          child: Stack(
            children: [
              CachedNetworkImage(
                imageUrl: template.previewImage,
                fit: BoxFit.cover,
                height: double.infinity,
                width: double.infinity,
                placeholder: (context, url) => ShimmerImage(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 16,
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error),
                ),
              ),

              // Like Button Overlay
              Positioned(
                top: 8.h,
                right: 8.h,
                child: GestureDetector(
                  onTap: () => controller.onTemplateLike(template),
                  child: Obx(
                      () => controller.likedTemplateIds.contains(template.id)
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
}
