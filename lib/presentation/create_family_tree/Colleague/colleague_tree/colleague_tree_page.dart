import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/colleague_tree/Colleague_tree.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/colleague_tree/colleague_member.dart';

class CompanyTreePage extends StatelessWidget {
  final String name;
  final String imagePath;
  final String description;

  const CompanyTreePage({
    Key? key,
    required this.name,
    required this.imagePath,
    required this.description,
  }) : super(key: key);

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
            'Company Tree',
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
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                color: const Color.fromRGBO(223, 211, 254, 1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color.fromRGBO(223, 211, 254, 1),
                  width: 1,
                ),
              ),
              child: InkWell(
                onTap: () {
                  // Create root member
                  final rootMember = CompanyMember(
                    id: 'root',
                    name: 'Saksham',
                    title: 'Flutter',
                    relation: 'root',
                    description: 'Developer',
                  );

                  Get.to(() => CompanyTree(rootMember: rootMember));
                },
                splashFactory: InkRipple.splashFactory,
                splashColor: const Color.fromRGBO(134, 90, 238, 0.2),
                highlightColor: const Color.fromRGBO(134, 90, 238, 0.1),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 145,
                  height: 56,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(223, 211, 254, 1),
                          borderRadius: BorderRadius.circular(4),
                          image: imagePath.isNotEmpty
                              ? DecorationImage(
                                  image: FileImage(File(imagePath)),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: imagePath.isEmpty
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
                                name,
                                style: GoogleFonts.quicksand(
                                  color: const Color(0xFF865AEE),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              'My Self',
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}