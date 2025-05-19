import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'view_all_subcategory_controller.dart';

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
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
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
                      onTap: () => controller.onTemplateTap(template),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.h),
          child: CachedNetworkImage(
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
        ),
      ),
    );
  }
}
