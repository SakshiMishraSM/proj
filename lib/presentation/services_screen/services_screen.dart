import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/presentation/home_screen/services/serviceWidget.dart';
import 'services_controller.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ServicesController controller = Get.find<ServicesController>();
    final themeHelper = ThemeHelper();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: themeHelper.getLighterShade(themeHelper.primaryColor),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: themeHelper.primaryColor,
            size: 24.adaptSize,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Services',
          style: TextStyle(
            color: themeHelper.primaryColor,
            fontSize: 20.fSize,
            fontWeight: FontWeight.bold,
            fontFamily: 'Quicksand',
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshServices,
        color: themeHelper.primaryColor,
        child: Obx(() {
          // Loading State
          if (controller.isLoading.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: themeHelper.primaryColor,
                  ),
                  SizedBox(height: 16.v),
                  Text(
                    'Loading services...',
                    style: TextStyle(
                      fontSize: 16.fSize,
                      fontFamily: 'Quicksand',
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          // Error State
          if (controller.hasError.value) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(20.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64.adaptSize,
                      color: Colors.red[400],
                    ),
                    SizedBox(height: 16.v),
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.fSize,
                        fontFamily: 'Quicksand',
                        color: Colors.red[700],
                      ),
                    ),
                    SizedBox(height: 20.v),
                    ElevatedButton(
                      onPressed: controller.loadServices,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeHelper.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.h,
                          vertical: 12.v,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.h),
                        ),
                      ),
                      child: Text(
                        'Try Again',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.fSize,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Quicksand',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Empty State
          if (controller.services.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(20.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 64.adaptSize,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16.v),
                    Text(
                      'No services available',
                      style: TextStyle(
                        fontSize: 18.fSize,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Quicksand',
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8.v),
                    Text(
                      'Pull down to refresh',
                      style: TextStyle(
                        fontSize: 14.fSize,
                        fontFamily: 'Quicksand',
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Services Grid
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.all(16.h),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 16.h,
                    mainAxisSpacing: 16.v,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final service = controller.services[index];
                      return ServiceCard(
                        service: service,
                        onTap: () => controller.onServiceTap(service),
                      );
                    },
                    childCount: controller.services.length,
                  ),
                ),
              ),
              // Add some bottom padding for better scrolling experience
              SliverToBoxAdapter(
                child: SizedBox(height: 20.v),
              ),
            ],
          );
        }),
      ),
    );
  }
}