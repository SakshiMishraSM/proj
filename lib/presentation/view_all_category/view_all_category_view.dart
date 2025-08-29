// Updated View_all_categoryPage with carousel functionality
// lib/presentation/view_all_category/view_all_category_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'package:nyota_user/presentation/home_screen/Listing/ListingWidget.dart';
import '../../common_widgets/caraousel_view.dart';
import 'view_all_category_logic.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import '../../common_widgets/shimmer/shimmer_grid_loading.dart';
import '../../common_widgets/shimmer/shimmer_image.dart';

class View_all_categoryPage extends StatefulWidget {
  const View_all_categoryPage({super.key});

  @override
  State<View_all_categoryPage> createState() => _View_all_categoryPageState();
}

class _View_all_categoryPageState extends State<View_all_categoryPage> {
  final View_all_categoryLogic logic = Get.find<View_all_categoryLogic>();
  final themeHelper = ThemeHelper();

  // List of descriptions that should trigger the tree creation screen
  final List<String> treeDescriptions = [
    'Friends Tree template',
    'Office Colleagues Templates',
    'Family Tree template'
  ];

  // Replace the _showCarouselView method with:
  void _showCarouselView(List<dynamic> items, String categoryTitle) {
    CarouselViewDialog.show(
      items: items,
      categoryTitle: categoryTitle,
      onEditTap: (template) => _handleTemplateNavigation(template),
    );
  }

  void _handleTemplateNavigation(dynamic template) {
    // Track template view
    logic.trackTemplateView(template);
    
    // Check if this template should navigate to tree creation
    if (_shouldNavigateToTreeCreation(template.description)) {
      // Navigate to tree creation screen
      Get.toNamed('/create-tree');
    } else {
      // Navigate to image edit screen with template data (original behavior)
      Get.toNamed('/image-edit', arguments: {
        'templateId': template.id,
        'imageUrl': template.background_image,
        'templateName': template.name,
        'subCategoryId': template.subCategory.id,
        'subCategoryName': template.subCategory.name,
        'categoryId': template.category.id,
        'categoryName': template.category.name,
        'source': AnalyticsConstants.sourceCategory,
      });
    }
  }

  // Add the missing method to fix compile error
  bool _shouldNavigateToTreeCreation(String description) {
    return treeDescriptions.any((treeDesc) =>
        description.toLowerCase().contains(treeDesc.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (logic.state.isLoading.value) {
          return _buildLoadingIndicator();
        }

        if (logic.state.hasError.value) {
          return _buildErrorView();
        }

        if (logic.state.templateResponse.value == null ||
            logic.state.templateResponse.value!.templates.isEmpty) {
          return _buildEmptyView();
        }

        return _buildTemplateContent();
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
            logic.state.selectedCategoryName.value,
            style: TextStyle(
              color: themeHelper.primaryColor,
              fontSize: themeHelper.fontSize,
              fontWeight: FontWeight.w600,
              fontFamily: 'Quicksand',
            ),
          )),
      // actions: [
      //   IconButton(
      //     icon: Icon(Icons.view_array, color: themeHelper.primaryColor),
      //     onPressed: () {
      //       // Combine all templates from all categories for carousel view
      //       List<dynamic> allTemplates = [];
      //       String categoryTitle = logic.state.selectedCategoryName.value;
      //
      //       logic.state.templateResponse.value!.templates.entries.forEach((entry) {
      //         allTemplates.addAll(entry.value.data);
      //       });
      //
      //       if (allTemplates.isNotEmpty) {
      //         _showCarouselView(allTemplates, categoryTitle);
      //       }
      //     },
      //   ),
      // ],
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
          const SizedBox(height: 4),
          Text(
            logic.state.errorMessage.value,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontFamily: 'Quicksand',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: logic.retryFetch,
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
            'No templates found for this category',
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

  Widget _buildTemplateContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...logic.state.templateResponse.value!.templates.entries
              .map((entry) => _buildTemplateCategory(entry.key, entry.value)),
        ],
      ),
    );
  }

  /// Build a template category section
  Widget _buildTemplateCategory(String title, dynamic subCategory) {
    return Padding(
      padding: EdgeInsets.all(6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category title and buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: themeHelper.primaryColor,
                  fontSize: themeHelper.fontSize,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Quicksand',
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      _showCarouselView(subCategory.data, title);
                    },
                    icon: Icon(
                      Icons.view_array,
                      color: themeHelper.primaryColor,
                      size: 20,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Track subcategory navigation
                      logic.trackSubcategoryNavigation(subCategory.subCategoryId, title);
                      
                      // Navigate to the view all subcategory screen
                      Get.toNamed(AppRoutes.viewAllSubCategory, arguments: {
                        'subCategoryId': subCategory.subCategoryId,
                        'subCategoryName': title,
                      });
                    },
                    child: Text(
                      'View All',
                      style: TextStyle(
                        color: themeHelper.primaryColor,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Quicksand',
                        fontSize: 12.fSize,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 6.v),

          // Template grid
          SizedBox(
            height: 220.v,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: subCategory.data.length,
              itemBuilder: (context, index) {
                final template = subCategory.data[index];
                return _buildTemplateCardWithCarousel(
                    template, subCategory.data, index, title);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateCardWithCarousel(
      template, List<dynamic> allTemplates, int index, String categoryTitle) {
    return GestureDetector(
      onTap: () {
        CarouselViewDialog.show(
          items: allTemplates,
          initialIndex: index,
          categoryTitle: categoryTitle,
          onEditTap: (t) => _handleTemplateNavigation(t),
        );
      },
      child: Container(
        width: 160.h,
        margin: EdgeInsets.only(right: 16.h),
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
                  child: const Icon(
                    Icons.broken_image,
                    color: Colors.grey,
                  ),
                ),
              ),

              // Favorite button
              Positioned(
                top: 8.v,
                right: 8.h,
                child: GestureDetector(
                  onTap: () => logic.toggleFavorite(template.id),
                  child: Obx(
                      () => logic.state.likedTemplateIds.contains(template.id)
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

  // void _showFilterBottomSheet() {
  //   Get.bottomSheet(
  //     Container(
  //       padding: EdgeInsets.all(10.h),
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.only(
  //           topLeft: Radius.circular(20.h),
  //           topRight: Radius.circular(20.h),
  //         ),
  //       ),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             'Filter Templates',
  //             style: TextStyle(
  //               fontSize: 18,
  //               fontWeight: FontWeight.w700,
  //               fontFamily: 'Quicksand',
  //               color: themeHelper.primaryColor,
  //             ),
  //           ),
  //           SizedBox(height: 20.v),
  //           ListTile(
  //             leading: Icon(Icons.sort, color: themeHelper.primaryColor),
  //             title: const Text('Sort by Popularity'),
  //             onTap: () {
  //               // Implement sorting logic
  //               Get.back();
  //             },
  //           ),
  //           ListTile(
  //             leading: Icon(Icons.favorite, color: themeHelper.primaryColor),
  //             title: const Text('Show Favorites Only'),
  //             onTap: () {
  //               // Implement favorites filter
  //               Get.back();
  //             },
  //           ),
  //           SizedBox(height: 10.v),
  //           SizedBox(
  //             width: double.infinity,
  //             child: ElevatedButton(
  //               onPressed: () => Get.back(),
  //               style: ElevatedButton.styleFrom(
  //                 backgroundColor: themeHelper.primaryColor,
  //                 shape: RoundedRectangleBorder(
  //                   borderRadius: BorderRadius.circular(12),
  //                 ),
  //                 padding: EdgeInsets.symmetric(vertical: 12.v),
  //               ),
  //               child: const Text(
  //                 'Apply Filters',
  //                 style: TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.w600,
  //                   fontFamily: 'Quicksand',
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  @override
  void dispose() {
    super.dispose();
  }
}
