import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/models/feature_showcase_model.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';

class FeatureShowcaseCarousel extends StatefulWidget {
  final VoidCallback onSkip;
  final Function(int)? onPageChanged;
  final bool autoPlay;
  final int autoPlayInterval;
  final bool showSkipButton;

  const FeatureShowcaseCarousel({
    super.key,
    required this.onSkip,
    this.onPageChanged,
    this.autoPlay = true,
    this.autoPlayInterval = 3000, // 3 seconds
    this.showSkipButton = true,
  });

  @override
  State<FeatureShowcaseCarousel> createState() => _FeatureShowcaseCarouselState();
}

class _FeatureShowcaseCarouselState extends State<FeatureShowcaseCarousel>
    with TickerProviderStateMixin {
  late CarouselSliderController _carouselController;
  late Timer? _autoPlayTimer;
  int _currentIndex = 0;
  bool _isUserInteracting = false;
  final ThemeHelper _themeHelper = ThemeHelper();

  @override
  void initState() {
    super.initState();
    _carouselController = CarouselSliderController();
    _startAutoPlay();
  }

  @override
  void dispose() {
    _stopAutoPlay();
    super.dispose();
  }

  void _startAutoPlay() {
    if (!widget.autoPlay) return;
    
    _autoPlayTimer = Timer.periodic(
      Duration(milliseconds: widget.autoPlayInterval),
      (timer) {
        if (!_isUserInteracting && mounted) {
          _nextPage();
        }
      },
    );
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
  }

  void _restartAutoPlay() {
    _stopAutoPlay();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && !_isUserInteracting) {
        _startAutoPlay();
      }
    });
  }

  void _nextPage() {
    if (_currentIndex < FeatureShowcase.featuresCount - 1) {
      _carouselController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    } else {
      // Loop back to first page
      _carouselController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    widget.onPageChanged?.call(index);
  }

  void _onUserInteractionStart() {
    setState(() {
      _isUserInteracting = true;
    });
    _stopAutoPlay();
    HapticFeedback.lightImpact();
  }

  void _onUserInteractionEnd() {
    setState(() {
      _isUserInteracting = false;
    });
    _restartAutoPlay();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      child: Stack(
        children: [
          // Skip button (only show if showSkipButton is true)
          if (widget.showSkipButton)
            Positioned(
              top: MediaQuery.of(context).padding.top + 16.v,
              right: 20.h,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onSkip();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.v),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20.h),
                    border: Border.all(
                      color: _themeHelper.primaryColor.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: _themeHelper.primaryColor,
                      fontSize: _themeHelper.bodyTextSize,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Quicksand',
                    ),
                  ),
                ),
              ),
            ),

          // Main content
          Positioned.fill(
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top + 60.v),
                
                // Carousel
                Expanded(
                  child: GestureDetector(
                    onPanStart: (_) => _onUserInteractionStart(),
                    onPanEnd: (_) => _onUserInteractionEnd(),
                    onTapDown: (_) => _onUserInteractionStart(),
                    onTapUp: (_) => _onUserInteractionEnd(),
                    onTapCancel: () => _onUserInteractionEnd(),
                    child: CarouselSlider.builder(
                      carouselController: _carouselController,
                      itemCount: FeatureShowcase.featuresCount,
                      itemBuilder: (context, index, realIndex) {
                        final feature = FeatureShowcase.getFeatureAt(index);
                        return _buildFeaturePage(feature);
                      },
                      options: CarouselOptions(
                        height: double.infinity,
                        viewportFraction: 1.0,
                        enableInfiniteScroll: true,
                        autoPlay: false, // We handle auto-play manually
                        enlargeCenterPage: false,
                        scrollDirection: Axis.horizontal,
                        onPageChanged: (index, reason) {
                          _onPageChanged(index);
                        },
                      ),
                    ),
                  ),
                ),

                // Page indicators
                Container(
                  margin: EdgeInsets.only(bottom: 40.v),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      FeatureShowcase.featuresCount,
                      (index) => _buildPageIndicator(index),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildFeaturePage(FeatureShowcase feature) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 32.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon placeholder (since we don't have actual assets yet)
          // Title
          Text(
            feature.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              fontSize: _themeHelper.headlineSize,
              fontWeight: FontWeight.bold,
              color: _themeHelper.primaryColor,
              fontFamily: GoogleFonts.playfairDisplay().fontFamily,
            ),
          ),

          SizedBox(height: 24.v),


          SizedBox(
            width: 120.h,
            height: 120.h,
            // decoration: BoxDecoration(
            //   color: _themeHelper.primaryColor.withValues(alpha: 0.1),
            //   shape: BoxShape.circle,
            //   border: Border.all(
            //     color: _themeHelper.primaryColor.withValues(alpha: 0.3),
            //     width: 2,
            //   ),
            // ),
            child: Image.asset(
              feature.iconAsset,
              // size: 60.adaptSize,
              // color: _themeHelper.primaryColor,
            ),
          ),

          SizedBox(height: 40.v),

          // Description
          Text(
            feature.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              fontSize: _themeHelper.bodyTextSize,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
              fontFamily: GoogleFonts.playfairDisplay().fontFamily,
              height: 1.5,
            ),
          ),

          // Bullet points if available
          if (feature.bulletPoints != null && feature.bulletPoints!.isNotEmpty) ...[
            SizedBox(height: 24.v),
            Column(
              children: feature.bulletPoints!.map((point) {
                return Container(
                  margin: EdgeInsets.only(bottom: 12.v),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 6.v, right: 12.h),
                        width: 16.h,
                        height: 16.h,
                        // decoration: BoxDecoration(
                        //   color: _themeHelper.primaryColor,
                        //   shape: BoxShape.circle,
                        // ),
                      child: Image.asset(
                        'assets/images/flower_FeaturedPic_Points.png',
                        width: 16.h,
                        height: 16.h,),
                      ),
                      Expanded(
                        child: Text(
                          point,
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: _themeHelper.smallTextSize,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6B7280),
                            fontFamily: GoogleFonts.playfairDisplay().fontFamily,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPageIndicator(int index) {
    final bool isActive = index == _currentIndex;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 4.h),
      width: isActive ? 24.h : 8.h,
      height: 8.v,
      decoration: BoxDecoration(
        color: isActive 
          ? _themeHelper.primaryColor 
          : _themeHelper.primaryColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4.h),
      ),
    );
  }

  // IconData _getIconForFeature(String title) {
  //   switch (title.toLowerCase()) {
  //     case 'collage creator':
  //       return Icons.collections;
  //     case 'gif maker':
  //       return Icons.gif_box;
  //     case 'make your own invitation':
  //       return Icons.card_giftcard;
  //     case 'family tree':
  //       return Icons.account_tree;
  //     case 'nyota diary':
  //       return Icons.book;
  //     default:
  //       return Icons.star;
  //   }
  // }
}

/// Overlay widget for displaying the feature showcase as a modal
class FeatureShowcaseOverlay extends StatelessWidget {
  final VoidCallback onSkip;
  final Function(int)? onPageChanged;
  final bool autoPlay;
  final int autoPlayInterval;

  const FeatureShowcaseOverlay({
    super.key,
    required this.onSkip,
    this.onPageChanged,
    this.autoPlay = true,
    this.autoPlayInterval = 3000,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.h, vertical: 80.v),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.h),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.h),
              child: Stack(
                children: [
                  // Skip button positioned at top right of modal
                  Positioned(
                    top: 16.v,
                    right: 16.h,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                        onSkip();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.v),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20.h),
                          border: Border.all(
                            color: ThemeHelper().primaryColor.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: ThemeHelper().primaryColor,
                            fontSize: ThemeHelper().bodyTextSize,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Quicksand',
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Feature showcase content - remove the skip button from carousel
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.only(top: 60.v), // Give space for overlay skip button
                      child: FeatureShowcaseCarousel(
                        onSkip: () {
                          // This should not be called as we're handling skip in the overlay
                          Navigator.of(context).pop();
                          onSkip();
                        },
                        onPageChanged: onPageChanged,
                        autoPlay: autoPlay,
                        autoPlayInterval: autoPlayInterval,
                        showSkipButton: false, // Hide the carousel's skip button
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}