import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';

class UnderDevelopmentScreen extends StatelessWidget {
  final String title;
  final bool fromBottomNav;

  const UnderDevelopmentScreen({
    super.key,
    this.title = 'Coming Soon',
    this.fromBottomNav = false,
  });

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: !fromBottomNav,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // App header with purple background
          // Container(
          //   color: themeHelper.getLighterShade(themeHelper.primaryColor),
          //   child: SafeArea(
          //     bottom: false,
          //     child: Column(
          //       children: [
          //         Padding(
          //           padding:
          //               EdgeInsets.symmetric(horizontal: 20.h, vertical: 16.v),
          //           child: Row(
          //             mainAxisAlignment: MainAxisAlignment.center,
          //             children: [
          //               Text(
          //                 title,
          //                 style: TextStyle(
          //                   fontSize: 20.fSize,
          //                   fontWeight: FontWeight.bold,
          //                   fontFamily: 'Quicksand',
          //                   color: themeHelper.primaryColor,
          //                 ),
          //               ),
          //             ],
          //           ),
          //         ),
          //         SizedBox(height: 20.v),
          //       ],
          //     ),
          //   ),
          // ),

          // Main content
          Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Construction icon with gradient
                    ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return LinearGradient(
                          colors: [
                            themeHelper
                                .getLighterShade(themeHelper.primaryColor),
                            themeHelper.primaryColor,
                          ],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ).createShader(bounds);
                      },
                      child: Icon(
                        Icons.construction,
                        size: 80.adaptSize,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(height: 32.v),

                    // Under development title
                    Text(
                      'Under Development',
                      style: TextStyle(
                        fontSize: 24.fSize,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Quicksand',
                        color: themeHelper.primaryColor,
                      ),
                    ),

                    SizedBox(height: 16.v),

                    // Message
                    Text(
                      'We are working hard to bring you this feature soon. Please check back later!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.fSize,
                        fontFamily: 'Quicksand',
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: 48.v),

                    // Decorative element
                    Container(
                      width: 60.h,
                      height: 6.v,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            themeHelper
                                .getLighterShade(themeHelper.primaryColor),
                            themeHelper.primaryColor,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
