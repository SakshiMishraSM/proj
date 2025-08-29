import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SetWatermarkState {
  // Image file passed from image edit screen
  late Rx<File?> imageFile = Rx<File?>(null);
  
  // Text watermark properties
  RxString watermarkText = ''.obs;
  RxDouble fontSize = 24.0.obs;
  Rx<Color> textColor = Colors.white.obs;
  
  // Text position on image
  RxDouble textPositionX = 0.5.obs; // Normalized position (0-1)
  RxDouble textPositionY = 0.5.obs; // Normalized position (0-1)
  
  // Image watermark properties
  Rx<File?> watermarkImageFile = Rx<File?>(null);
  RxDouble imagePositionX = 0.3.obs; // Normalized position (0-1)
  RxDouble imagePositionY = 0.3.obs; // Normalized position (0-1)
  RxDouble imageScale = 0.3.obs; // Scale factor for watermark image
  
  // UI state
  RxBool isLoading = false.obs;
  RxBool isTextFieldVisible = false.obs;
  RxInt selectedTab = 0.obs; // 0 for text, 1 for image
  
  // Selection and drag states
  RxBool isTextSelected = false.obs;
  RxBool isImageSelected = false.obs;
  RxBool isDragging = false.obs;
  
  // Image dimensions for positioning calculations
  RxDouble imageWidth = 0.0.obs;
  RxDouble imageHeight = 0.0.obs;
  RxDouble displayImageWidth = 0.0.obs;
  RxDouble displayImageHeight = 0.0.obs;
  
  // Text editing controller
  final TextEditingController textController = TextEditingController();
  
  // Available colors for text
  final List<Color> availableColors = [
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
    Colors.pink,
    Colors.teal,
  ];
  
  // Font size limits
  static const double minFontSize = 12.0;
  static const double maxFontSize = 72.0;
  
  // Image scale limits
  static const double minImageScale = 0.1;
  static const double maxImageScale = 1.0;
}