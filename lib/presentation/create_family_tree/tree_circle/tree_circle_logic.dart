
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/presentation/create_family_tree/tree_circle/tree_circle_state.dart';

class TreeCircleLogic extends GetxController {
  final TreeCircleState state = TreeCircleState();

  void handleItemTap(String label) {
    // switch (label) {
    //   case 'Add Parents':
    //     Get.to(() => TemporaryPage(source: 'Parents'));
    //     break;
    //   case 'Add Grandparents':
    //     Get.to(() => TemporaryPage(source: 'Grandparents'));
    //     break;
    //   case 'Add Child':
    //     Get.to(() => TemporaryPage(source: 'Child'));
    //     break;
    //   case 'Add Siblings':
    //     Get.to(() => TemporaryPage(source: 'Siblings'));
    //     break;
    //   case 'Add Spouse':
    //     Get.to(() => TemporaryPage(source: 'Spouse'));
    //     break;
    //   case 'Delete':
    //     // For delete, you might want to show a confirmation dialog first
    //     _showDeleteConfirmation();
    //     break;
    //   default:
    //     Get.to(() => TemporaryPage(source: label));
    // }
  }

  void _showDeleteConfirmation() {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Confirm Delete',
          style: GoogleFonts.quicksand(
            color: const Color(0xFF865AEE),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this family member?',
          style: GoogleFonts.quicksand(
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.quicksand(
                color: Colors.grey,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              //Get.to(() => TemporaryPage(source: 'Delete Confirmed'));
            },
            child: Text(
              'Delete',
              style: GoogleFonts.quicksand(
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double calculateXPosition(double angle, double radius) {
    return radius * math.cos(angle * (math.pi / 180));
  }

  double calculateYPosition(double angle, double radius) {
    return radius * math.sin(angle * (math.pi / 180));
  }
}

