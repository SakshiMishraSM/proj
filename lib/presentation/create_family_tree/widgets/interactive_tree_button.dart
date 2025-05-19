import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';


class InteractiveTreeButton extends StatefulWidget {
  final VoidCallback onTap;
  final String svgPath;
  final double width;
  final double height;
  final String text;
  final bool useAdaptiveSize;

  const InteractiveTreeButton({
    Key? key,
    required this.onTap,
    required this.svgPath,
    this.width = 120,
    this.height = 120,
    this.text = 'Add You In the Family Tree',
    this.useAdaptiveSize = true,
  }) : super(key: key);

  @override
  State<InteractiveTreeButton> createState() => _InteractiveTreeButtonState();
}

class _InteractiveTreeButtonState extends State<InteractiveTreeButton> with SingleTickerProviderStateMixin {
  bool isPressed = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _animationController.forward();
    setState(() => isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    _animationController.reverse();
    setState(() => isPressed = false);
    widget.onTap();
  }

  void _handleTapCancel() {
    _animationController.reverse();
    setState(() => isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  width: 89,
                  height: 89,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: themeHelper.getLighterShade(themeHelper.primaryColor),
                  ),

                  child: Container(
                    width: 60,
                    height: 60,
                    padding: const EdgeInsets.fromLTRB(7, 10, 7, 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor,
                    ),
                    // Add person SVG (white)
                    child: SvgPicture.asset(
                      'assets/icons/add_person_icon.svg',
                      width: 39,
                      height: 39,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  widget.text,
                  style: GoogleFonts.quicksand(
                    color: isPressed
                        ? Colors.black.withOpacity(0.7)
                        : Colors.black54,
                    fontSize: themeHelper.bodyTextSize,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}