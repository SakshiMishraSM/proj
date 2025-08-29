import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_controller.dart';
import '../../common_widgets/under_development_screen.dart';
import '../../routes/app_routes.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileSettingsController>();

    return Scaffold(
      backgroundColor: ThemeHelper().primaryColor,
      body: Column(
        children: [
          // Gradient app bar
          Container(
            decoration: ThemeHelper().appBarGradient,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: AppBar(
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Get.offNamed(AppRoutes.homescreen),
                  ),
                  title: Text(
                    'Settings',
                    style: ThemeHelper().appBarTitleStyle,
                  ),
                ),
              ),
            ),
          ),

          // Main content with rounded corners
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: RefreshIndicator(
                onRefresh: controller.refreshUserProfile,
                color: ThemeHelper().primaryColor,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Profile Section
                    _buildProfileTile(controller),
                    const SizedBox(height: 16),

                    // Notification Toggle
                    _buildNotificationTile(controller),
                    _buildSettingsTile(
                      controller: controller,
                      title: 'Connections Tree',
                      routeName: AppRoutes.createTree,
                    ),

                    _buildSettingsTile(
                      controller: controller,
                      title: 'Display Setting',
                      routeName: '/display-settings',
                    ),

                    // _buildSettingsTile(
                    //   controller: controller,
                    //   title: 'Change Password',
                    //   routeName: '/change-password',
                    // ),

                    _buildSettingsTile(
                      controller: controller,
                      title: 'Privacy & Policy',
                      routeName: '/privacy-policy',
                    ),
                    _buildSettingsTile(
                      controller: controller,
                      title: 'Terms & Conditions',
                      routeName: '/terms-conditions',
                    ),

                    // Instead of navigating to the service detail page, show the under development screen
                    // Get.to(() => ContactSupportScreen(
                    //       title: 'Service',
                    //       fromBottomNav: false, // Not from bottom nav
                    //     ));
                    _buildSettingsTile(
                        controller: controller,
                        title: 'Contact Support',
                        routeName: '/contact-support'),

                    // _buildSettingsTile(
                    //   controller: controller,
                    //   title: 'Contact Supoort',
                    //   routeName: '/terms-conditions',
                    // ),
                    // Settings List
                    // _buildSettingsTile(
                    //   controller: controller,
                    //   title: 'Create Profile Barcode',
                    //   routeName: '/profile-barcode',
                    // ),

                    // _buildSettingsTile(
                    //   controller: controller,
                    //   title: 'Create Groups',
                    //   routeName: '/create-groups',
                    // ),
                    // _buildSettingsTile(
                    //   controller: controller,
                    //   title: 'Order history',
                    //   routeName: '/order-history',
                    // ),
                    // _buildSettingsTile(
                    //   controller: controller,
                    //   title: 'My Enquires',
                    //   routeName: '/enquiries',
                    // ),

                    _buildSettingsTile(
                      controller: controller,
                      title: 'Refer and Earn',
                      routeName: AppRoutes.referEarn,
                    ),

//update is mandatory so this button is commented
                    // _buildUpdateButton(controller),

                    // _buildSettingsTile(
                    //   controller: controller,
                    //   title: 'Check For Updates',
                    //   routeName: '/rate-us',
                    //   ontap: controller.launchUrl1,
                    // ),
                    // Logout Button
                    _buildLogoutButton(controller),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTile(ProfileSettingsController controller) {
    return Obx(() {
      // Show loading indicator when refreshing
      if (controller.isRefreshing.value) {
        return ListTile(
          leading: SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              color: ThemeHelper().primaryColor,
              strokeWidth: 2,
            ),
          ),
          title: Text(
            'Loading profile...',
            style: TextStyle(
              fontFamily: 'Quicksand',
              fontSize: ThemeHelper().fontSize,
              fontWeight: FontWeight.w700,
              color: Colors.grey[600],
            ),
          ),
        );
      }

      // Check if user is logged in
      if (!controller.isUserLoggedIn.value) {
        // Show Sign In button when user is not logged in
        return ListTile(
          leading:
              Icon(Icons.login, size: 24, color: ThemeHelper().primaryColor),
          title: Text(
            'Sign In',
            style: TextStyle(
              fontFamily: 'Quicksand',
              fontSize: ThemeHelper().fontSize,
              fontWeight: FontWeight.w700,
              color: ThemeHelper().primaryColor,
            ),
          ),
          subtitle: Text(
            'Login to access your profile',
            style: TextStyle(
              fontFamily: 'Quicksand',
              fontSize: ThemeHelper().smallTextSize,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            size: 35,
            color: ThemeHelper().primaryColor,
          ),
          onTap: () => Get.toNamed(AppRoutes.signupScreen),
        );
      }

      // Show user profile when logged in
      return ListTile(
        leading: Obx(() {
          final profilePicUrl = controller.profileUrl
              .value; // Assuming you've added this to your controller
          if (profilePicUrl.isNotEmpty) {
            return CachedNetworkImage(
              imageUrl: profilePicUrl,
              imageBuilder: (context, imageProvider) => CircleAvatar(
                radius: 25,
                backgroundImage: imageProvider,
                backgroundColor: Colors.transparent,
              ),
              placeholder: (context, url) => CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey[200],
                child: CircularProgressIndicator(
                  color: ThemeHelper().primaryColor,
                  strokeWidth: 2,
                ),
              ),
              errorWidget: (context, url, error) => Icon(
                Icons.person,
                size: 24,
                color: ThemeHelper().primaryColor,
              ),
            );
          } else {
            return Icon(
              Icons.person,
              size: 24,
              color: ThemeHelper().primaryColor,
            );
          }
        }),
        title: Text(
          controller.userName.value,
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontSize: ThemeHelper().fontSize,
            fontWeight: FontWeight.w700,
            color: controller.lastVisitedRoute.value == '/profile-details'
                ? ThemeHelper().primaryColor
                : const Color.fromRGBO(96, 93, 93, 1),
          ),
        ),
        subtitle: Text(
          controller.isEmailContact.value
              ? controller.contactInfo.value
              : (controller.contactInfo.value.startsWith('+')
                  ? controller.contactInfo.value
                  : "+91 ${controller.contactInfo.value}"),
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontSize: ThemeHelper().smallTextSize,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          size: 35,
          color: controller.lastVisitedRoute.value == '/profile-details'
              ? ThemeHelper().primaryColor
              : Colors.grey,
        ),
        onTap: controller.onProfileTap,
      );
    });
  }

  Widget _buildNotificationTile(ProfileSettingsController controller) {
    return ListTile(
      title: Text(
        'Notification',
        style: TextStyle(
          fontFamily: 'Quicksand',
          fontSize: ThemeHelper().fontSize, // Use theme font size
          fontWeight: FontWeight.w600,
          color: const Color.fromRGBO(96, 93, 93, 1),
        ),
      ),
      trailing: Transform.scale(
        scale: 0.8,
        child: SizedBox(
          height: 30,
          child: Obx(() => Switch(
                value: controller.notificationsEnabled.value,
                onChanged: (value) => controller.toggleNotifications(value),
                activeColor: ThemeHelper().primaryColor,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.grey[300],
              )),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required ProfileSettingsController controller,
    required String title,
    required String routeName,
    VoidCallback? ontap,
  }) {
    return ListTile(
      // leading:
      //     Icon(Icons.settings, size: 24, color: ThemeHelper().primaryColor),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'Quicksand',
          fontSize: ThemeHelper().fontSize,
          fontWeight: FontWeight.w700,
          color: const Color.fromRGBO(96, 93, 93, 1),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: 35,
        color: ThemeHelper().primaryColor,
      ),
      onTap: ontap ??
          () {
            if (routeName == AppRoutes.createTree) {
              Get.toNamed(routeName, arguments: {'fromProfileSettings': true});
            }
            if(routeName =='/contact-support'){
              Get.to(() => ContactSupportScreen(
                title: 'Contact Support Screen', // service.name can't be null
                fromBottomNav: false, // Not from bottom nav
              ));
            }

            else {
              Get.toNamed(routeName);
            }
          },
    );
  }

  Widget _buildLogoutButton(ProfileSettingsController controller) {
    return ListTile(
      onTap: controller.logout,
      title: Row(
        children: [
          Text(
            'Log out',
            style: TextStyle(
              fontFamily: 'Quicksand',
              color: ThemeHelper().primaryColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.logout,
            color: ThemeHelper().primaryColor.withValues(alpha: 0.8),
            size: 25,
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateButton(ProfileSettingsController controller) {
    return ListTile(
      onTap: controller.launchUrl1,
      title: Row(
        children: [
          Text(
            'Update',
            style: TextStyle(
              fontFamily: 'Quicksand',
              color: ThemeHelper().primaryColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.update,
            color: ThemeHelper().primaryColor.withValues(alpha: 0.8),
            size: 25,
          ),
        ],
      ),
    );
  }
}
