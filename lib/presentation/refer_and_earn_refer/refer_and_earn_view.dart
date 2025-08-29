import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../core/image_constant.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import 'refer_and_earn_logic.dart';

/// Refer and Earn Screen - Redesigned UI Component
class ReferEarnScreen extends StatelessWidget {
  ReferEarnScreen({super.key});

  // Get instance of controller
  final ReferEarnController controller = Get.put(ReferEarnController());

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();

    return Scaffold(
      backgroundColor: themeHelper.primaryColor,
      body: Stack(
        children: [
          // Background circular decoration
          Positioned(
            right: -100.h,
            top: -100.v,
            child: Container(
              width: 250.h,
              height: 250.v,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeHelper.primaryColor.withValues(alpha: 0.2),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(themeHelper),
                Expanded(
                  child: _buildBody(context, themeHelper),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds validity point with bullet
  Widget _buildValidityPoint(String text, ThemeHelper themeHelper) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: 5.v),
          width: 6.h,
          height: 6.h,
          decoration: BoxDecoration(
            color: themeHelper.primaryColor,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 10.h),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  /// Builds terms and conditions section
  Widget _buildTermsConditions(ThemeHelper themeHelper) {
    return Container(
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        border: Border.all(
          color: themeHelper.primaryColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Terms & Conditions',
            style: TextStyle(
              fontSize: 16.fSize,
              fontWeight: FontWeight.bold,
              fontFamily: 'Quicksand',
              color: themeHelper.primaryColor,
            ),
          ),
          SizedBox(height: 12.v),
          _buildTermPoint(
            'Referral must result in a fresh install and successful sign-up.',
            themeHelper,
          ),
          _buildTermPoint(
            'Only valid for users who have never used Nyota before.',
            themeHelper,
          ),
          _buildTermPoint(
            'Each referral is verified; spam or fake accounts will not be counted.',
            themeHelper,
          ),
          _buildTermPoint(
            'Nyota reserves the right to modify or cancel the program at any time.',
            themeHelper,
          ),
        ],
      ),
    );
  }

  /// Builds term point with bullet
  Widget _buildTermPoint(String text, ThemeHelper themeHelper) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.v),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 5.v),
            width: 6.h,
            height: 6.h,
            decoration: BoxDecoration(
              color: themeHelper.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10.h),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.fSize,
                fontFamily: 'Quicksand',
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds bonus campaigns section
  Widget _buildBonusCampaigns(ThemeHelper themeHelper) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeHelper.primaryColor.withValues(alpha: 0.8),
            themeHelper.gradientStartColor.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16.h),
        boxShadow: [
          BoxShadow(
            color: themeHelper.primaryColor.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.star_border_rounded,
                color: Colors.white,
                size: 24.adaptSize,
              ),
              SizedBox(width: 10.h),
              Text(
                'Bonus Campaigns',
                style: TextStyle(
                  fontSize: 18.fSize,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Quicksand',
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.v),
          _buildBonusCampaignItem(
            'Festival Booster',
            'Double points during major festivals.',
            Icons.celebration_outlined,
            themeHelper,
          ),
          SizedBox(height: 12.v),
          _buildBonusCampaignItem(
            'Milestone Bonus',
            'Earn an extra 100 points when you cross 5 referrals.',
            Icons.flag_outlined,
            themeHelper,
          ),
          SizedBox(height: 12.v),
          _buildBonusCampaignItem(
            'Social Sharing Bonus',
            'Share your event on social media for 50 extra points.',
            Icons.share_outlined,
            themeHelper,
          ),
        ],
      ),
    );
  }

  /// Builds bonus campaign item
  Widget _buildBonusCampaignItem(String title, String description,
      IconData icon, ThemeHelper themeHelper) {
    return Container(
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.h),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 18.adaptSize,
            ),
          ),
          SizedBox(width: 12.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.fSize,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Quicksand',
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2.v),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13.fSize,
                    fontFamily: 'Quicksand',
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


/// Builds the app bar with back button
Widget _buildAppBar(ThemeHelper themeHelper) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: 16.h,
      vertical: 12.v,
    ),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            padding: EdgeInsets.all(8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back,
              size: 20.adaptSize,
              color: themeHelper.primaryColor,
            ),
          ),
        ),
        SizedBox(width: 16.h),
        Expanded(
          child: Text(
            'Refer & Earn',
            style: TextStyle(
              fontSize: 20.fSize,
              fontWeight: FontWeight.bold,
              fontFamily: 'Quicksand',
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Builds the main body content
Widget _buildBody(BuildContext context, ThemeHelper themeHelper) {
  return RefreshIndicator(
    color: themeHelper.primaryColor,
    onRefresh: () async {
      controller.getReferralCode();
    },
    child: SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.h),
            child: _buildHeroSection(themeHelper),
          ),
          SizedBox(height: 20.v),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.h),
            child: _buildReferralCodeSection(themeHelper),
          ),
          SizedBox(height: 20.v),
          _buildReferredUsersSection(themeHelper),
          SizedBox(height: 20.v),
          _buildRewardInfoSection(themeHelper),

          // Add this to your widget tree
        ],
      ),
    ),
  );
}
  /// Builds referred users section
  Widget _buildReferredUsersSection(ThemeHelper themeHelper) {
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildReferredUsersShimmer(themeHelper);
      }

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Your Referrals',
                  style: TextStyle(
                    fontSize: 18.fSize,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Quicksand',
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.h,
                    vertical: 4.v,
                  ),
                  decoration: BoxDecoration(
                    color: themeHelper.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.h),
                  ),
                  child: Text(
                    '${controller.referredCount.value} Users',
                    style: TextStyle(
                      fontSize: 14.fSize,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Quicksand',
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.v),
            if (controller.referredUsers.isEmpty)
              _buildEmptyReferrals(themeHelper)
            else
              ...controller.referredUsers.map(
                    (user) => _buildReferredUserCard(user, themeHelper),
              ),
          ],
        ),
      );
    });
  }

  /// Builds shimmer effect for referred users loading state
  Widget _buildReferredUsersShimmer(ThemeHelper themeHelper) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 24.v,
            width: 120.h,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8.h),
            ),
          ),
          SizedBox(height: 16.v),
          ...List.generate(3, (index) => Padding(
            padding: EdgeInsets.only(bottom: 12.v),
            child: Container(
              padding: EdgeInsets.all(16.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.h),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40.h,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 16.h),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 16.v,
                          width: 120.h,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8.h),
                          ),
                        ),
                        SizedBox(height: 8.v),
                        Container(
                          height: 12.v,
                          width: 80.h,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(6.h),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 30.v,
                    width: 80.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8.h),
                    ),
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  /// Builds empty referrals state
  Widget _buildEmptyReferrals(ThemeHelper themeHelper) {
    return Container(
      padding: EdgeInsets.all(24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // SvgPicture.asset(
          //   ImageConstant.emptyReferrals, // Add this asset
          //   height: 100.v,
          // ),
          SizedBox(height: 16.v),
          Text(
            'No Referrals Yet',
            style: TextStyle(
              fontSize: 18.fSize,
              fontWeight: FontWeight.bold,
              fontFamily: 'Quicksand',
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8.v),
          Text(
            'Share your referral code with friends to start earning rewards!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
              color: Colors.black54,
            ),
          ),
          SizedBox(height: 16.v),
          ElevatedButton(
            onPressed: controller.shareReferralCode,
            style: ElevatedButton.styleFrom(
              backgroundColor: themeHelper.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.h),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 24.h,
                vertical: 12.v,
              ),
            ),
            child: Text(
              'Share Referral Code',
              style: TextStyle(
                fontSize: 16.fSize,
                fontWeight: FontWeight.w600,
                fontFamily: 'Quicksand',
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds individual referred user card
  Widget _buildReferredUserCard(ReferredUser user, ThemeHelper themeHelper) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.v),
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40.h,
            height: 40.h,
            decoration: BoxDecoration(
              color: themeHelper.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.displayName.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  fontSize: 18.fSize,
                  fontWeight: FontWeight.bold,
                  color: themeHelper.primaryColor,
                ),
              ),
            ),
          ),
          SizedBox(width: 16.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: TextStyle(
                    fontSize: 16.fSize,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Quicksand',
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4.v),
                Text(
                  user.phone,
                  style: TextStyle(
                    fontSize: 14.fSize,
                    fontFamily: 'Quicksand',
                    color: Colors.black54,
                  ),
                ),
                if (user.email != null) ...[
                  SizedBox(height: 4.v),
                  Text(
                    user.email!,
                    style: TextStyle(
                      fontSize: 14.fSize,
                      fontFamily: 'Quicksand',
                      color: Colors.black54,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Container(
          //   padding: EdgeInsets.symmetric(
          //     horizontal: 10.h,
          //     vertical: 4.v,
          //   ),
          //   decoration: BoxDecoration(
          //     color: themeHelper.primaryColor.withValues(alpha: 0.08),
          //     borderRadius: BorderRadius.circular(12.h),
          //   ),
          //   child: Text(
          //     'Active',
          //     style: TextStyle(
          //       fontSize: 12.fSize,
          //       fontWeight: FontWeight.w600,
          //       fontFamily: 'Quicksand',
          //       color: themeHelper.primaryColor,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

/// Builds the hero section with illustration and main message
Widget _buildHeroSection(ThemeHelper themeHelper) {
  return Obx(() {
    // Clamp animation value to ensure it stays within [0.0, 1.0]
    final animVal = controller.animationValue.value.clamp(0.0, 1.0);

    return Container(
      padding: EdgeInsets.all(20.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeHelper.primaryColor,
            themeHelper.gradientStartColor,
          ],
        ),
        borderRadius: BorderRadius.circular(24.h),
        boxShadow: [
          BoxShadow(
            color: themeHelper.gradientStartColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Transform.translate(
                  offset: Offset(0, 20.v * (1 - animVal)),
                  child: Opacity(
                    opacity: animVal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Refer. Earn. Celebrate Together.',
                          style: TextStyle(
                            fontSize: 22.fSize,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Quicksand',
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8.v),
                        Text(
                          'Invite friends & earn up to',
                          style: TextStyle(
                            fontSize: 14.fSize,
                            fontFamily: 'Quicksand',
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        SizedBox(height: 4.v),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.h,
                                vertical: 6.v,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16.h),
                              ),
                              child: Text(
                                '₹250',
                                style: TextStyle(
                                  fontSize: 20.fSize,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Quicksand',
                                  color: themeHelper.primaryColor,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.h),
                            Text(
                              'in rewards',
                              style: TextStyle(
                                fontSize: 14.fSize,
                                fontFamily: 'Quicksand',
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Transform.translate(
                  offset: Offset(30.h * (1 - animVal), 0),
                  child: Opacity(
                    opacity: animVal,
                    child: Transform.scale(
                      scale: 0.8 + (0.2 * animVal),
                      child: SvgPicture.asset(
                        ImageConstant.referEarn,
                        height: 150.v,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.v),
          Opacity(
            opacity: animVal,
            child: Text(
              'Your friend also gets reward points when they sign up using your code',
              style: TextStyle(
                fontSize: 13.fSize,
                fontFamily: 'Quicksand',
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ],
      ),
    );
  });
}

/// Builds referral code display section with copy and share functions
Widget _buildReferralCodeSection(ThemeHelper themeHelper) {
  return Obx(() {
    // Show shimmer loading if data is loading
    if (controller.isLoading.value) {
      return _buildShimmerReferralCode(themeHelper);
    }

    // Clamp animation value to ensure it stays within [0.0, 1.0]
    final animVal = controller.animationValue.value.clamp(0.0, 1.0);

    return Transform.translate(
      offset: Offset(0, 30.v * (1 - animVal)),
      child: Opacity(
        opacity: animVal,
        child: Container(
          padding: EdgeInsets.all(20.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.h),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Referral Code',
                style: TextStyle(
                  fontSize: 16.fSize,
                  fontFamily: 'Quicksand',
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 12.v),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.h,
                  vertical: 16.v,
                ),
                decoration: BoxDecoration(
                  color: themeHelper.gradientStartColor,
                  borderRadius: BorderRadius.circular(16.h),
                  border: Border.all(
                    color: themeHelper.primaryColor.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Share this code with friends',
                          style: TextStyle(
                            fontSize: 12.fSize,
                            fontFamily: 'Quicksand',
                            color: Colors.black54,
                          ),
                        ),
                        SizedBox(height: 4.v),
                        Text(
                          controller.referralCode.value,
                          style: TextStyle(
                            fontSize: 24.fSize,
                            fontFamily: 'Quicksand',
                            fontWeight: FontWeight.bold,
                            color: themeHelper.primaryColor,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        GestureDetector(
                          onTap: controller.copyReferralCode,
                          child: Container(
                            padding: EdgeInsets.all(10.h),
                            decoration: BoxDecoration(
                              color: themeHelper.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12.h),
                            ),
                            child: Icon(
                              Icons.copy,
                              color: themeHelper.primaryColor,
                              size: 20.adaptSize,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        GestureDetector(
                          onTap: controller.shareReferralCode,
                          child: Container(
                            padding: EdgeInsets.all(10.h),
                            decoration: BoxDecoration(
                              color: themeHelper.primaryColor,
                              borderRadius: BorderRadius.circular(12.h),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.share,
                                  color: Colors.white,
                                  size: 16.adaptSize,
                                ),
                                SizedBox(width: 4.h),
                                Text(
                                  'Refer Now',
                                  style: TextStyle(
                                    fontSize: 12.fSize,
                                    fontFamily: 'Quicksand',
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  });
}

/// Shimmer loading effect for referral code section
Widget _buildShimmerReferralCode(ThemeHelper themeHelper) {
  return Container(
    padding: EdgeInsets.all(20.h),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24.h),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 16.v,
          width: 120.h,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8.h),
          ),
        ),
        SizedBox(height: 12.v),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16.h,
            vertical: 16.v,
          ),
          decoration: BoxDecoration(
            color: themeHelper.gradientStartColor,
            borderRadius: BorderRadius.circular(16.h),
            border: Border.all(
              color: themeHelper.primaryColor.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 10.v,
                    width: 100.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(5.h),
                    ),
                  ),
                  SizedBox(height: 8.v),
                  Container(
                    height: 20.v,
                    width: 120.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10.h),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    height: 40.v,
                    width: 40.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12.h),
                    ),
                  ),
                  SizedBox(width: 8.h),
                  Container(
                    height: 40.v,
                    width: 90.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12.h),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Builds reward information section with how it works, earning points, and rewards table
Widget _buildRewardInfoSection(ThemeHelper themeHelper) {
  return Obx(() {
    final animVal = controller.animationValue.value.clamp(0.0, 1.0);

    return Opacity(
      opacity: animVal,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30.h),
            topRight: Radius.circular(30.h),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(top: 30.v, bottom: 20.v),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.h),
                child: _buildSectionTitle('How It Works', themeHelper),
              ),
              SizedBox(height: 16.v),
              _buildHowItWorksSteps(themeHelper),
              SizedBox(height: 30.v),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.h),
                child: _buildSectionTitle('Earning Reward Points', themeHelper),
              ),
              SizedBox(height: 16.v),
              _buildEarningPointsTable(themeHelper),
              SizedBox(height: 30.v),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.h),
                child: _buildSectionTitle('Redeem Your Rewards', themeHelper),
              ),
              SizedBox(height: 16.v),
              _buildRewardsTable(themeHelper),
              SizedBox(height: 30.v),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.h),
                child: _buildRewardValidity(themeHelper),
              ),
              SizedBox(height: 30.v),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.h),
                child: _buildTermsConditions(themeHelper),
              ),
              SizedBox(height: 30.v),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.h),
                child: _buildBonusCampaigns(themeHelper),
              ),
            ],
          ),
        ),
      ),
    );
  });
}

/// Builds section title
Widget _buildSectionTitle(String title, ThemeHelper themeHelper) {
  return Text(
    title,
    style: TextStyle(
      fontSize: 18.fSize,
      fontWeight: FontWeight.bold,
      fontFamily: 'Quicksand',
      color: themeHelper.primaryColor,
    ),
  );
}

/// Builds how it works steps
Widget _buildHowItWorksSteps(ThemeHelper themeHelper) {
  final steps = [
    {
      'title': 'Invite Friends',
      'description':
          'Share your unique referral link or code from the Nyota app with friends and family.',
      'icon': Icons.people_outline
    },
    {
      'title': 'Friend Installs Nyota',
      'description':
          'When someone installs the app using your referral link or enters your referral code during sign-up, you earn reward points.',
      'icon': Icons.file_download_outlined
    },
    {
      'title': 'Unlock Rewards',
      'description':
          'Once you collect enough points, redeem them for exclusive gifts, discounts, and more.',
      'icon': Icons.card_giftcard_outlined
    },
  ];

  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: 10.h),
    child: Row(
      children: List.generate(
        steps.length,
        (index) => Container(
          width: 260.h,
          margin: EdgeInsets.symmetric(horizontal: 10.h),
          padding: EdgeInsets.all(20.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.h),
            border: Border.all(
              color: themeHelper.primaryColor.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40.h,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: themeHelper.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        steps[index]['icon'] as IconData,
                        color: themeHelper.primaryColor,
                        size: 22.adaptSize,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.h),
                  Expanded(
                    child: Text(
                      'Step ${index + 1}: ${steps[index]['title']}',
                      style: TextStyle(
                        fontSize: 16.fSize,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Quicksand',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.v),
              Text(
                steps[index]['description'] as String,
                style: TextStyle(
                  fontSize: 14.fSize,
                  fontFamily: 'Quicksand',
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Builds earning points table
Widget _buildEarningPointsTable(ThemeHelper themeHelper) {
  final items = [
    {
      'action': 'Friend installs Nyota using your referral',
      'points': '50 points'
    },
    {'action': '5 Friends install Nyota', 'points': 'Bonus 100 points'},
    {'action': '10 Friends install Nyota', 'points': 'Bonus 200 points'},
    {
      'action': 'Referred user uses the app for 7+ days',
      'points': '50 bonus points'
    },
    {'action': 'You reach 500 total points', 'points': 'Unlock 1st reward'},
  ];

  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: 10.h),
    child: Container(
      margin: EdgeInsets.symmetric(horizontal: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        border: Border.all(
          color: themeHelper.primaryColor.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.h),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            themeHelper.primaryColor.withValues(alpha: 0.1),
          ),
          dataRowHeight: 60.v,
          columnSpacing: 40.h,
          horizontalMargin: 20.h,
          columns: [
            DataColumn(
              label: Text(
                'Action',
                style: TextStyle(
                  fontSize: 15.fSize,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Quicksand',
                  color: themeHelper.primaryColor,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Reward Points',
                style: TextStyle(
                  fontSize: 15.fSize,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Quicksand',
                  color: themeHelper.primaryColor,
                ),
              ),
            ),
          ],
          rows: items.map((item) {
            return DataRow(
              cells: [
                DataCell(
                  SizedBox(
                    width: 200.h,
                    child: Text(
                      item['action']!,
                      style: TextStyle(
                        fontSize: 14.fSize,
                        fontFamily: 'Quicksand',
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    item['points']!,
                    style: TextStyle(
                      fontSize: 14.fSize,
                      fontFamily: 'Quicksand',
                      fontWeight: FontWeight.w600,
                      color: themeHelper.primaryColor,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    ),
  );
}

/// Builds rewards table
Widget _buildRewardsTable(ThemeHelper themeHelper) {
  final rewards = [
    {'points': '500', 'reward': 'Premium Digital Invite Template Pack'},
    {'points': '750', 'reward': '₹250 E-Gift Voucher (Amazon, Flipkart)'},
    {'points': '1000', 'reward': 'Nyota Merchandise (jacket, bag or Mug)'},
    {'points': '1500', 'reward': 'Entry into Exclusive Lucky Draw'},
    {'points': '2000', 'reward': '₹500 Off on First Event Coordination'},
  ];

  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: 10.h),
    child: Container(
      margin: EdgeInsets.symmetric(horizontal: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        border: Border.all(
          color: themeHelper.primaryColor.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.h),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            themeHelper.primaryColor.withValues(alpha: 0.1),
          ),
          dataRowHeight: 60.v,
          columnSpacing: 40.h,
          horizontalMargin: 20.h,
          columns: [
            DataColumn(
              label: Text(
                'Points Required',
                style: TextStyle(
                  fontSize: 15.fSize,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Quicksand',
                  color: themeHelper.primaryColor,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Reward',
                style: TextStyle(
                  fontSize: 15.fSize,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Quicksand',
                  color: themeHelper.primaryColor,
                ),
              ),
            ),
          ],
          rows: rewards.map((item) {
            return DataRow(
              cells: [
                DataCell(
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.h,
                      vertical: 4.v,
                    ),
                    decoration: BoxDecoration(
                      color: themeHelper.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.h),
                    ),
                    child: Text(
                      item['points']!,
                      style: TextStyle(
                        fontSize: 14.fSize,
                        fontFamily: 'Quicksand',
                        fontWeight: FontWeight.bold,
                        color: themeHelper.primaryColor,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  SizedBox(
                    width: 200.h,
                    child: Text(
                      item['reward']!,
                      style: TextStyle(
                        fontSize: 14.fSize,
                        fontFamily: 'Quicksand',
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    ),
  );
}

/// Builds reward validity info
Widget _buildRewardValidity(ThemeHelper themeHelper) {
  return Container(
    padding: EdgeInsets.all(16.h),
    decoration: BoxDecoration(
      color: themeHelper.primaryColor.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(16.h),
      border: Border.all(
        color: themeHelper.primaryColor.withValues(alpha: 0.1),
        width: 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reward Points Validity',
          style: TextStyle(
            fontSize: 16.fSize,
            fontWeight: FontWeight.bold,
            fontFamily: 'Quicksand',
            color: themeHelper.primaryColor,
          ),
        ),
        SizedBox(height: 12.v),
        _buildValidityPoint(
          'Points are valid for 6 months from the date they are credited.',
          themeHelper,
        ),
        SizedBox(height: 8.v),
        _buildValidityPoint(
          'Points are non-transferable and cannot be exchanged for cash.',
          themeHelper,
        ),
        SizedBox(height: 8.v),
        _buildValidityPoint(
          'Users will receive alerts 7 days before their points expire.',
          themeHelper,
        ),
      ],
    ),
  );
}
}