import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';

class FamilyTreeExpandPage extends StatefulWidget {
  final String name;
  final String imagePath;
  final String description;
  final String
      additionType; // Type of family member being added (e.g., 'parents', 'siblings')

  const FamilyTreeExpandPage({
    Key? key,
    required this.name,
    required this.imagePath,
    required this.description,
    required this.additionType,
  }) : super(key: key);

  @override
  State<FamilyTreeExpandPage> createState() => _FamilyTreeExpandPageState();
}

class _FamilyTreeExpandPageState extends State<FamilyTreeExpandPage> {
  List<Map<String, String>> familyMembers = [];

  @override
  void initState() {
    super.initState();
    // Initialize based on additionType
    if (widget.additionType == 'Parents') {
      familyMembers = [
        {'name': 'Father', 'imagePath': '', 'relation': 'Father'},
        {'name': 'Mother', 'imagePath': '', 'relation': 'Mother'},
      ];
    }
  }

  Widget _buildFamilyMemberTile(Map<String, String> member) {
    return Container(
      width: 145,
      height: 56,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(223, 211, 254, 1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: const Color.fromRGBO(223, 211, 254, 1),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(223, 211, 254, 1),
              image: member['imagePath']!.isNotEmpty
                  ? DecorationImage(
                      image: FileImage(File(member['imagePath']!)),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: member['imagePath']!.isEmpty
                ? Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.grey.shade700,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    member['name']!,
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFF865AEE),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  member['relation']!,
                  style: GoogleFonts.quicksand(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyTree() {
    return Stack(
      children: [
        // My Self Tile (Center)
        Positioned(
          top: 219,
          left: 130,
          child: _buildFamilyMemberTile({
            'name': widget.name,
            'imagePath': widget.imagePath,
            'relation': 'My Self',
          }),
        ),

        // Parent Tiles and Connections
        if (widget.additionType == 'Parents') ...[
          // Father Tile
          Positioned(
            top: 119,
            left: 60,
            child: _buildFamilyMemberTile(familyMembers[0]),
          ),
          // Mother Tile
          Positioned(
            top: 119,
            right: 60,
            child: _buildFamilyMemberTile(familyMembers[1]),
          ),
          // Custom Paint for connections
          CustomPaint(
            size: const Size(double.infinity, double.infinity),
            painter: FamilyTreePainter(),
          ),
        ],
      ],
    );
  }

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
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: _buildFamilyTree(),
      ),
    );
  }
}

class FamilyTreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF865AEE)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw connecting lines for parents
    final startPoint = Offset(size.width / 2, 219); // My Self tile top center
    final leftParentPoint =
        Offset((size.width / 2) - 70, 175); // Father tile bottom
    final rightParentPoint =
        Offset((size.width / 2) + 70, 175); // Mother tile bottom
    final middlePoint = Offset(size.width / 2, 175);

    // Draw vertical line from self to middle point
    canvas.drawLine(startPoint, middlePoint, paint);

    // Draw horizontal line connecting parents
    canvas.drawLine(leftParentPoint, rightParentPoint, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
