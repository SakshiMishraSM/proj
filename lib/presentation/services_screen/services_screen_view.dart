import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'services_screen_logic.dart';
import 'services_screen_state.dart';

class Services_screenPage extends StatefulWidget {
  const Services_screenPage({super.key});

  @override
  State<Services_screenPage> createState() => _Services_screenPageState();
}

class _Services_screenPageState extends State<Services_screenPage> {
  final Services_screenLogic logic = Get.put(Services_screenLogic());
  final Services_screenState state = Get.find<Services_screenLogic>().state;

  @override
  Widget build(BuildContext context) {
    return Container();
  }

  @override
  void dispose() {
    Get.delete<Services_screenLogic>();
    super.dispose();
  }
}