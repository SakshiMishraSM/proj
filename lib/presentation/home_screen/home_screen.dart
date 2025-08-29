// lib/presentation/home_screen/home_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/common_widgets/caraousel_view.dart';
import 'package:nyota_user/common_widgets/common_container.dart';
import 'package:nyota_user/common_widgets/custom_bottom_nav.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/presentation/favorites/favorites_logic.dart';
import 'package:nyota_user/presentation/home_screen/home_screen_controller.dart';
import '../../common_widgets/Simple_refresh_indicator.dart';
import '../../common_widgets/under_development_screen.dart';
import '../../core/image_constant.dart';
import '../../core/utils/size_utils.dart';
import '../favorites/favorites_view.dart';
import 'Listing/ListingWidget.dart';
import 'category/categoryWidget.dart';
import 'services/serviceWidget.dart';
import 'package:nyota_user/presentation/drafts/drafts_screen.dart';
import 'package:nyota_user/presentation/drafts/drafts_controller.dart';
import 'package:nyota_user/presentation/services_screen/services_screen.dart';
import 'package:nyota_user/presentation/services_screen/services_controller.dart';
import 'package:nyota_user/common_widgets/shimmer/shimmer_grid_loading.dart';
import 'package:nyota_user/common_widgets/shimmer/shimmer_image.dart';
import 'package:nyota_user/common_widgets/shimmer/shimmer_list_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeScreenController controller = Get.put(HomeScreenController());

  final themeHelper = ThemeHelper();

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load categories
    controller.loadCategories();
    // Load services
    controller.loadServices();
    // Load home sections
    controller.loadHomeSections();
    
    // Show feature showcase overlay after a delay to allow home screen to load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && controller.shouldShowFeatureShowcase.value) {
          controller.showFeatureShowcaseOverlay(context);
        }
      });
    });
  }

  void _onItemTapped(int index) {
    // Don't update the state if the center create button is tapped
    // That will be handled by the bottom sheet in the CustomBottomNavigationBar
    if (index != 2) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  // Method to handle refresh action
  Future<void> _handleRefresh() async {
    return controller.refreshAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Use a conditional to determine which screen to show based on currentIndex
      body: _currentIndex == 0
          ? _buildHomeContent()
          : _buildUnderDevelopmentScreen(),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  // Extract the home content into a separate method
  Widget _buildHomeContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // App header with purple background
        Container(
          color: themeHelper.getLighterShade(themeHelper.primaryColor),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.h),
                  child: _buildTopHeader(),
                ),
                // _buildSearchAndCategories(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomTitleContainer(
                      text: 'Categories',
                      isLeftSided: true,
                      startColor: Color(0x90AFF5FA), // Adding 50% opacity
                      endColor: Color(0x90FCF1FA),
                    ),
                    InkWell(
                      onTap: () {
                        controller.onSearchTap();
                      },
                      child: CustomTitleContainer(
                        text: 'Search ',
                        isLeftSided: false,
                        isSearchContainer: true,
                        startColor: Color(0x90AFF5FA), // Adding 50% opacity
                        endColor: Color(0x90FCF1FA),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.v),
              ],
            ),
          ),
        ),
        // Main scrollable content with simple refresh indicator
        Expanded(
          child: SimpleRefreshIndicator(
            onRefresh: _handleRefresh,
            lastRefreshedText: controller.lastRefreshText.value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Optional refreshing indicator
                Obx(() => controller.isRefreshing.value
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 10.v),
                          child: Text(
                            'Refreshing...',
                            style: TextStyle(
                              color: themeHelper.primaryColor,
                              fontSize: 12.fSize,
                              fontFamily: 'Quicksand',
                            ),
                          ),
                        ),
                      )
                    : SizedBox.shrink()),
                SizedBox(
                  height: 2,
                ),
                CategoryCarousel(),
                SizedBox(height: 1.v),
                _buildLastEdits(),
                SizedBox(height: 1.v),
                _buildCreativeStudio(),
                SizedBox(height: 1.v),
                _buildServices(),
                SizedBox(height: 10.v),
                // Dynamic sections from API
                _buildDynamicHomeSections(),
                // Add additional padding at the bottom for better scrolling experience
                SizedBox(height: 20.v),
                // Refresh history footer
                _buildRefreshHistoryFooter(),
                SizedBox(height: 20.v),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Method to return the appropriate under development screen based on index
  Widget _buildUnderDevelopmentScreen() {
    // For Services tab, show the dedicated services screen
    if (_currentIndex == 1) {
      // Make sure the ServicesController is initialized
      if (!Get.isRegistered<ServicesController>()) {
        Get.put(ServicesController());
      }
      return const ServicesScreen();
    }

    // For Drafts tab, show the dedicated drafts screen
    if (_currentIndex == 4) {
      // Make sure the DraftsController is initialized
      if (!Get.isRegistered<DraftsController>()) {
        Get.put(DraftsController());
      }
      return const DraftsScreen();
    }

    if (_currentIndex == 3) {
      // Make sure the FavoritesLogic is initialized
      if (!Get.isRegistered<FavoritesLogic>()) {
        Get.put(FavoritesLogic());
      }
      return FavoritesView();
    }

    // For other tabs, show the under development screen
    String title;

    switch (_currentIndex) {
      case 1:
        title = 'Services';
        break;
      case 2:
        title = 'Create';
        break;
      case 3:
        title = 'Favorite';
        break;
      default:
        title = 'Coming Soon';
    }

    return ContactSupportScreen(
      title: title,
      fromBottomNav: true, // Indicate this is from bottom nav
    );
  }

  // ────────────────────────────────────────────────
  // ─────────────── REFRESH HISTORY FOOTER ──────────
  // ────────────────────────────────────────────────

  Widget _buildRefreshHistoryFooter() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.h),
      child: GestureDetector(
        onTap: () => _showRefreshHistoryDetails(),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.v, horizontal: 12.h),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8.h),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                size: 16.adaptSize,
                color: Colors.grey[600],
              ),
              SizedBox(width: 8.h),
              Obx(() => Text(
                    controller.lastRefreshText.value.isEmpty
                        ? 'Tap to see content update history'
                        : controller.lastRefreshText.value,
                    style: TextStyle(
                      fontSize: 12.fSize,
                      fontFamily: 'Quicksand',
                      color: Colors.grey[600],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _showRefreshHistoryDetails() {
    final refreshInfo = controller.getDetailedRefreshInfo();

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Content Update History',
                  style: TextStyle(
                    fontSize: 18.fSize,
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.bold,
                    color: themeHelper.primaryColor,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            SizedBox(height: 16.v),
            ...refreshInfo.entries.map((entry) => Padding(
                  padding: EdgeInsets.only(bottom: 16.v),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 14.fSize,
                          fontFamily: 'Quicksand',
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 4.v),
                      Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: 12.fSize,
                          fontFamily: 'Quicksand',
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                )),
            SizedBox(height: 16.v),
            Center(
              child: TextButton(
                onPressed: _handleRefresh,
                style: TextButton.styleFrom(
                  backgroundColor: themeHelper.primaryColor,
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.h, vertical: 10.v),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.h),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh,
                        color: Colors.white, size: 18.adaptSize),
                    SizedBox(width: 8.h),
                    Text(
                      'Refresh Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.fSize,
                        fontFamily: 'Quicksand',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
    );
  }

  // ────────────────────────────────────────────────
  // ─────────────── DYNAMIC SECTIONS ────────────────
  // ────────────────────────────────────────────────
  Widget _buildDynamicHomeSections() {
    return Obx(() {
      if (controller.isHomeSectionsLoading.value &&
          !controller.isRefreshing.value) {
        return const ShimmerHorizontalList(
          itemWidth: 130,
          itemHeight: 190,
          itemCount: 3,
          showBottomSection: false,
        );
      }

      if (controller.hasHomeSectionsError.value) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Text(
                  controller.homeSectionsErrorMessage.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red[700]),
                ),
                SizedBox(height: 10.v),
                ElevatedButton(
                  onPressed: controller.loadHomeSections,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor,
                  ),
                  child:
                      Text('Try Again', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        );
      }

      if (controller.homeSections.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'No templates available',
              style: TextStyle(
                fontSize: 14.fSize,
                fontFamily: 'Quicksand',
                color: Colors.grey[700],
              ),
            ),
          ),
        );
      }

      // Build a section for each key in homeSections
      // Remove the nested Obx and let the parent Obx handle all reactive updates
      return Column(
        children: controller.homeSections.entries.map((entry) {
          final sectionName = entry.key;
          final section = entry.value;

          // Convert TemplateItems to ListingItems for the HorizontalListing widget
          final listingItems =
              section.data.map((template) => template.toListingItem()).toList();

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: HorizontalListing(
              title: sectionName,
              items: listingItems,
              likedItemIds: controller.likedTemplateIds, // Pass liked IDs
              isLoading: false,
              onViewAll: () => controller.onViewAllSection(sectionName),
              onItemTap: (item) {
                // Find the corresponding template item and its index
                final index = section.data
                    .indexWhere((template) => template.id == item.id);
                if (index >= 0) {
                  CarouselViewDialog.show(
                    items: section.data,
                    initialIndex: index,
                    onEditTap: (template) =>
                        controller.onSectionItemTap(sectionName, template),
                  );
                }
              },
              onItemLike: (item) {
                debugPrint(sectionName);
                controller.onSectionItemLike(sectionName, item);
              },
              itemWidth: 130,
              itemHeight: 190,
              gradientStartColor: Color(0x90AFF5FA),
              gradientEndColor: const Color(0x90FCF1FA),
            ),
          );
        }).toList(),
      );
    });
  }

  // ────────────────────────────────────────────────
  // ─────────────── UTILITY METHODS ────────────────
  // ────────────────────────────────────────────────

  Widget _buildTopHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Logo (replace with your actual logo)
        Image.asset(
          ImageConstant.applogo,
          height: 60.v,
          width: 76.h,
        ),
        Row(
          children: [
            // Notifications Bell Icon
            IconButton(
              icon: Icon(
                Icons.notifications_outlined,
                size: 24.adaptSize,
                color: themeHelper.primaryColor,
              ),
              onPressed: controller.onNotificationsTap,
            ),
            SizedBox(width: 8.h),
            // Profile Image with CachedNetworkImage
            GestureDetector(
              onTap: controller.onProfileTap,
              child: Obx(() {
                final profilePicUrl = controller.profileImage.value;
                if (profilePicUrl.isNotEmpty) {
                  return CachedNetworkImage(
                    imageUrl: profilePicUrl,
                    imageBuilder: (context, imageProvider) => CircleAvatar(
                      radius: 20.adaptSize,
                      backgroundImage: imageProvider,
                      backgroundColor: Colors.transparent,
                    ),
                    placeholder: (context, url) => ShimmerCircularImage(
                      radius: 20.adaptSize,
                    ),
                    errorWidget: (context, url, error) => CircleAvatar(
                      radius: 20.adaptSize,
                      backgroundColor: Colors.grey[200],
                      child: Icon(
                        Icons.person,
                        size: 24,
                        color: themeHelper.primaryColor,
                      ),
                    ),
                  );
                } else {
                  return CircleAvatar(
                    radius: 20.adaptSize,
                    backgroundColor: Colors.grey[200],
                    child: Icon(
                      Icons.person,
                      size: 24,
                      color: themeHelper.primaryColor,
                    ),
                  );
                }
              }),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServices() {
    final RxInt currentServiceIndex = 0.obs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const CustomTitleContainer(
              text: 'Explore Our Services',
              isLeftSided: true,
              startColor: Color(0x90AFF5FA),
              endColor: Color(0x90FCF1FA),
            ),
            TextButton(
              onPressed: () => controller.onViewAllServices(),
              child: Text(
                'View All',
                style: TextStyle(
                  fontSize: 12.fSize,
                  color: const Color(0xFF391B82),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.v),
        Obx(() {
          if (controller.isServicesLoading.value &&
              !controller.isRefreshing.value) {
            return const ShimmerHorizontalList(
              itemWidth: 105,
              itemHeight: 200,
              itemCount: 3,
              showBottomSection: false,
            );
          }

          if (controller.hasServiceError.value) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  children: [
                    Text(
                      controller.serviceErrorMessage.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red[700]),
                    ),
                    SizedBox(height: 10.v),
                    ElevatedButton(
                      onPressed: controller.loadServices,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeHelper.primaryColor,
                      ),
                      child: const Text('Try Again',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            );
          }

          if (controller.services.isEmpty) {
            return Center(
              child: Text(
                'No services available',
                style: TextStyle(
                  fontSize: 14.fSize,
                  fontFamily: 'Quicksand',
                  color: Colors.grey[700],
                ),
              ),
            );
          }

          return Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final screenWidth = constraints.maxWidth;
                  final viewportFraction =
                      _calculateViewportFraction(screenWidth);

                  return CarouselSlider.builder(
                    itemCount: controller.services.length,
                    options: CarouselOptions(
                      height: 200.v,
                      viewportFraction: viewportFraction,
                      enableInfiniteScroll: true,
                      autoPlay: false,
                      autoPlayInterval: const Duration(seconds: 3),
                      autoPlayAnimationDuration:
                          const Duration(milliseconds: 800),
                      autoPlayCurve: Curves.fastOutSlowIn,
                      enlargeCenterPage: false,
                      enlargeFactor: 0.2,
                      padEnds: true,
                      scrollDirection: Axis.horizontal,
                      onPageChanged: (index, reason) {
                        currentServiceIndex.value = index;
                      },
                    ),
                    itemBuilder: (context, index, realIndex) {
                      return ServiceCard(
                        service: controller.services[index],
                        onTap: () =>
                            controller.onServiceTap(controller.services[index]),
                      );
                    },
                  );
                },
              ),
            ],
          );
        }),
      ],
    );
  }

  // Helper function to calculate responsive viewport fraction
  double _calculateViewportFraction(double screenWidth) {
    // Card dimensions in logical pixels
    const double baseCardWidth = 105;
    const double baseMargin = 8;

    // Calculate responsive dimensions
    final double cardWidth = baseCardWidth * (screenWidth / 360);
    final double margin = baseMargin * (screenWidth / 360);

    // Return ratio of (card + margin) to screen width with limits
    return ((cardWidth + margin) / screenWidth).clamp(0.25, 0.35);
  }

  Widget _buildLastEdits() {
    return Obx(() {
      // If we shouldn't show last edit (user has no edits), return empty container
      if (!controller.showLastEdit.value) {
        return SizedBox.shrink();
      }

      // Show loading state
      if (controller.isLastEditLoading.value &&
          !controller.isRefreshing.value) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: ShimmerListItem(
            height: 55.v,
            showLeadingIcon: true,
            textLineCount: 2,
            borderRadius: 12,
            margin: EdgeInsets.zero,
          ),
        );
      }

      // Show error state
      if (controller.hasLastEditError.value) {
        return SizedBox.shrink(); // Don't show anything on error
      }

      // Format the date string
      String formattedDate = 'Recently';
      if (controller.lastEdit.value != null) {
        final dateStr = controller.lastEdit.value!.updatedAt;

        if (dateStr.isNotEmpty) {
          try {
            DateTime updatedAt = DateTime.parse(dateStr);
            formattedDate =
                '${updatedAt.day}/${updatedAt.month}/${updatedAt.year}';
          } catch (e) {
            // Use default date format if parsing fails
          }
        }
      }

      return GestureDetector(
        onTap: controller.onLastEditTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.v),
              Container(
                height: 60.v,
                decoration: BoxDecoration(
                  color: themeHelper.getLighterShade(themeHelper.primaryColor),
                  borderRadius: BorderRadius.circular(12.h),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12.h),
                        bottomLeft: Radius.circular(12.h),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: controller
                                    .lastEdit.value?.previewImage.isNotEmpty ==
                                true
                            ? Image.network(
                                controller.lastEdit.value!.previewImage,
                                height: 60.v,
                                width: 60.h,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    ImageConstant.cake,
                                    height: 60.v,
                                    fit: BoxFit.cover,
                                  );
                                },
                              )
                            : Image.asset(
                                ImageConstant.cake,
                                height: 60.v,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Your Last Edits',
                            style: TextStyle(
                              fontSize: themeHelper.bodyTextSize,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Quicksand',
                              color: themeHelper.primaryColor,
                            ),
                          ),
                          SizedBox(height: 1.v),
                          Text(
                            'Last Edit on - $formattedDate',
                            style: TextStyle(
                              fontSize: themeHelper.smallTextSize,
                              color: Color(0xFF605D5D),
                              fontFamily: 'Quicksand',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        height: 60.v,
                        decoration: BoxDecoration(
                          color: themeHelper.primaryColor,
                          borderRadius: BorderRadius.only(
                              topRight: Radius.circular(12.h),
                              bottomRight: Radius.circular(12.h)),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/icons/home/edit.png',
                            width: 32.adaptSize,
                            height: 32.adaptSize,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCreativeStudio() {
    return GestureDetector(
      onTap: controller.onCreativeStudioTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.v),
            Container(
              height: 60.v,
              decoration: BoxDecoration(
                color: themeHelper.getLighterShade(themeHelper.primaryColor),
                borderRadius: BorderRadius.circular(12.h),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Collage-themed left section instead of image
                  Container(
                    width: 60.h,
                    height: 60.v,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12.h),
                        bottomLeft: Radius.circular(12.h),
                      ),
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF6B73FF).withValues(alpha: 0.8),
                          Color(0xFF9B59B6).withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Icon(
                            Icons.grid_view,
                            color: Colors.white.withValues(alpha: 0.8),
                            size: 38.adaptSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 12.0,
                    color: Colors.transparent,
                  ),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Collage',
                          style: TextStyle(
                            fontSize: themeHelper.bodyTextSize,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Quicksand',
                            color: themeHelper.primaryColor,
                          ),
                        ),
                        SizedBox(height: 1.v),
                        Text(
                          'Create stunning photo collages',
                          style: TextStyle(
                            fontSize: themeHelper.smallTextSize,
                            color: Color(0xFF605D5D),
                            fontFamily: 'Quicksand',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 60.v,
                      decoration: BoxDecoration(
                        color: themeHelper.primaryColor,
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(12.h),
                            bottomRight: Radius.circular(12.h)),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/home/edit.png',
                          width: 32.adaptSize,
                          height: 32.adaptSize,
                        ),
                      ),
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

  // Manually trigger refresh - can be used from external buttons if needed
  void triggerRefresh() {
    _handleRefresh();
  }

  @override
  void dispose() {
    Get.delete<HomeScreenController>();
    super.dispose();
  }
}