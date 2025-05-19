
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/presentation/create_family_tree/tree_circle/tree_circle_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/tree_circle/tree_circle_state.dart';

class TreeCircleView extends GetView<TreeCircleLogic> {
  const TreeCircleView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA98BF3),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          elevation: 0,
          backgroundColor: const Color(0xFFA98BF3),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Family Tree',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              height: 1.0,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Center Circle with Nickname
              Container(
                width: 147,
                height: 147,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(245, 241, 255, 1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Color.fromRGBO(223, 211, 254, 1),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Obx(() => Text(
                        controller.state.nickname.value,
                        style: GoogleFonts.quicksand(
                          color: const Color(0xFF865AEE),
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      )),
                ),
              ),
              // Menu Items
              ...controller.state.menuItems.map((item) => _buildMenuItem(item)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(MenuOption item) {
    final double radius = 110;
    final double dx = controller.calculateXPosition(item.angle, radius);
    final double dy = controller.calculateYPosition(item.angle, radius);

    Offset getTextOffset() {
      switch (item.direction) {
        case 'ne':
          return const Offset(80, -80);
        case 'e':
          return const Offset(140, 0);
        case 'se':
          return const Offset(80, 100);
        case 'sw':
          return const Offset(0, 140);
        case 'w':
          return const Offset(-180, 100);
        case 'nw':
          return const Offset(-80, -80);
        default:
          return const Offset(0, 100);
      }
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(dx * value, dy * value),
          child: child,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: () {
              // Navigate to TemporaryPage regardless of which icon is tapped
              //Get.to(() => TemporaryView());
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 90,
                  height: 90,
                  child: SvgPicture.asset(
                    item.frameAsset,
                    fit: BoxFit.contain,
                    color: const Color.fromRGBO(245, 241, 255, 1),
                  ),
                ),
                SvgPicture.asset(
                  item.iconAsset,
                  width: 32,
                  height: 32,
                  color: const Color(0xFF865AEE),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: getTextOffset(),
            child: SizedBox(
              width: 100,
              child: Text(
                item.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
