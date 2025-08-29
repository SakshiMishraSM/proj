import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import '../../../core/utils/size_utils.dart';
import '../../../common_widgets/shimmer/shimmer_image.dart';
import 'servicesModel.dart';


class ServiceCard extends StatelessWidget {
  final Service service;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();
    final cardWidth = 105.h;
    final imageSize = 110.h;

    // ✅ PERFORMANCE: RepaintBoundary isolates each service card for better performance
    return RepaintBoundary(
      child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        margin: EdgeInsets.symmetric(horizontal: 4.h),
        child: Stack(
          children: [
            // Background Container
            Positioned(
              bottom: 0,
              left: 10.h,
              right: 10.h,
              child: Container(
                height: 90.v,
                decoration: BoxDecoration(
                  color: themeHelper.getLighterShade(themeHelper.primaryColor),
                  borderRadius: BorderRadius.circular(20.h),
                  border: Border.all(
                    color: themeHelper.primaryColor,
                    width: 1.h,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: 60.v, left: 8.h, right: 8.h),
                  child: Text(
                    service.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: themeHelper.primaryColor,
                      fontSize: 12.fSize,
                      fontFamily: 'Quicksand',
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),

            // Image Container
            Positioned(
              top: 15.h,
              left: (cardWidth - imageSize) / 2,
              child: Container(
                width: imageSize,
                height: 150.v,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.h),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15.h),
                  child: CachedNetworkImage(
                    imageUrl: service.thumbnail,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => ShimmerImage(
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 12,
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.error_outline),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}