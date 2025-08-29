import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'notifications_controller.dart';
import 'notifications_state.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationsController>();
    final themeHelper = ThemeHelper();

    return Scaffold(
      body: Column(
        children: [
          // Purple gradient header
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  themeHelper.primaryColor,
                  themeHelper.getLighterShade(themeHelper.primaryColor,lightnessFactor: 0.6),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 12.v),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: controller.onBackPressed,
                      icon: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24.adaptSize,
                      ),
                    ),
                    SizedBox(width: 8.h),
                    Text(
                      'Notifications',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20.fSize,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // White background content
          Expanded(
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  // Notifications list
                  Expanded(
                    child: Obx(() {
                      // Show loading state
                      if (controller.state.isLoading.value && controller.state.notifications.isEmpty) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      // Show error state
                      if (controller.hasError && controller.state.notifications.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 64.adaptSize,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16.v),
                              Text(
                                controller.getErrorMessage(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16.fSize,
                                  color: Colors.grey[600],
                                  fontFamily: 'Quicksand',
                                ),
                              ),
                              SizedBox(height: 16.v),
                              ElevatedButton(
                                onPressed: controller.loadNotifications,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }

                      final notifications = controller.state.notifications;
                      
                      if (notifications.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: controller.refreshNotifications,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.notifications_none,
                                      size: 64.adaptSize,
                                      color: Colors.grey[400],
                                    ),
                                    SizedBox(height: 16.v),
                                    Text(
                                      'No notifications found',
                                      style: TextStyle(
                                        fontSize: 16.fSize,
                                        color: Colors.grey[600],
                                        fontFamily: 'Quicksand',
                                      ),
                                    ),
                                    SizedBox(height: 8.v),
                                    Text(
                                      'Pull to refresh',
                                      style: TextStyle(
                                        fontSize: 14.fSize,
                                        color: Colors.grey[500],
                                        fontFamily: 'Quicksand',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      return RefreshIndicator(
                        onRefresh: controller.refreshNotifications,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 16.h),
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return _buildNotificationCard(notification, controller, themeHelper);
                          },
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
    NotificationItem notification, 
    NotificationsController controller, 
    ThemeHelper themeHelper
  ) {
    return GestureDetector(
      onTap: () => controller.onNotificationTap(notification),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.v),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.h),
          border: Border.all(
            color: notification.type == NotificationType.profile 
                ? Colors.orange.withValues(alpha: 0.5)
                : themeHelper.primaryColor.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
      child: Obx(() {
        final isExpanded = controller.state.notifications
            .firstWhere((n) => n.id == notification.id)
            .isExpanded;
        
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image or circle indicator
                  if (notification.imageUrl != null && notification.imageUrl!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.h),
                      child: CachedNetworkImage(
                        imageUrl: notification.imageUrl!,
                        width: 50.adaptSize,
                        height: 50.adaptSize,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 50.adaptSize,
                          height: 50.adaptSize,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8.h),
                          ),
                          child: const Icon(
                            Icons.image,
                            color: Colors.grey,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 50.adaptSize,
                          height: 50.adaptSize,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8.h),
                          ),
                          child: const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    )
                  else
                    // Circle indicator (color based on notification type)
                    Container(
                      width: 12.adaptSize,
                      height: 12.adaptSize,
                      decoration: BoxDecoration(
                        color: notification.type == NotificationType.profile 
                            ? Colors.orange
                            : themeHelper.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  SizedBox(width: 12.h),
                  
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row with time and expand icon
                        Row(
                          children: [
                            Text(
                              notification.type == NotificationType.profile 
                                  ? 'Profile'
                                  : 'Notification',
                              style: TextStyle(
                                color: notification.type == NotificationType.profile 
                                    ? Colors.orange
                                    : themeHelper.primaryColor,
                                fontSize: 14.fSize,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Quicksand',
                              ),
                            ),
                            SizedBox(width: 8.h),
                            Text(
                              notification.time,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14.fSize,
                                fontFamily: 'Quicksand',
                              ),
                            ),
                            Spacer(),
                            GestureDetector(
                              onTap: () {
                                controller.toggleNotificationExpansion(notification.id);
                                controller.markAsRead(notification.id);
                              },
                              child: Icon(
                                isExpanded 
                                    ? Icons.keyboard_arrow_up 
                                    : Icons.keyboard_arrow_down,
                                color: Colors.grey[400],
                                size: 24.adaptSize,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.v),
                        
                        // Title
                        Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 16.fSize,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Quicksand',
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4.v),
                        
                        // Message (truncated or full based on expansion)
                        Text(
                          notification.message,
                          style: TextStyle(
                            fontSize: 14.fSize,
                            fontFamily: 'Quicksand',
                            color: Colors.grey[700],
                            height: 1.4,
                          ),
                          maxLines: isExpanded ? null : 3,
                          overflow: isExpanded ? null : TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
      ),
    );
  }
}