import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/web_view/familytreelauncher.dart';
import 'package:nyota_user/presentation/create_family_tree/create_tree_screen/create_tree_screen_state.dart';
import 'package:nyota_user/presentation/create_family_tree/widgets/interactive_tree_button.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_view.dart';
import 'create_tree_screen_logic.dart';

class CreateTreeView extends GetView<CreateTreeLogic> {
  const CreateTreeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();

    return Scaffold(
      backgroundColor: themeHelper.primaryColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: Container(
          decoration: themeHelper.appBarGradient,
          child: SafeArea(
            child: AppBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => controller.handleBackNavigation(),
              ),
              title: Text(
                'Create Tree',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: ListView.separated(
                itemCount: controller.state.treeOptions.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 24),
                itemBuilder: (context, index) {
                  final option = controller.state.treeOptions[index];
                  switch (index) {
                    case 0:
                      return _buildExpandableTile(
                        option: option,
                        isExpanded: controller.state.isFamilyTreeExpanded,
                        onToggle: controller.toggleFamilyTreeExpansion,
                        expandedContent: _buildFamilyTreeContent(),
                      );
                    case 1:
                      return _buildExpandableTile(
                        option: option,
                        isExpanded: controller.state.isOfficeColleaguesExpanded,
                        onToggle: controller.toggleOfficeColleaguesExpansion,
                        expandedContent: _buildOfficeColleaguesContent(option),
                      );
                    case 2:
                      return _buildExpandableTile(
                        option: option,
                        isExpanded: controller.state.isFriendsExpanded,
                        onToggle: controller.toggleFriendsExpansion,
                        expandedContent: _buildFriendsContent(),
                      );
                    default:
                      return const SizedBox.shrink();
                  }
                },
              ),
            ),
          ),

          // Already Made Tree Button (positioned at bottom right)
          Positioned(
            right: 20,
            bottom: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Already made the tree?",
                  style: GoogleFonts.quicksand(
                    color: themeHelper.primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                ElevatedButton.icon(
                  onPressed: () => Get.to(() => const FamilyTreeLauncher()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 3,
                    shadowColor: themeHelper.primaryColor.withOpacity(0.3),
                  ),
                  icon: const Icon(Icons.family_restroom,
                      color: Colors.white, size: 18),
                  label: Text(
                    'Go to Family Tree',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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

  Widget _buildExpandableTile({
    required TreeOption option,
    required RxBool isExpanded,
    required VoidCallback onToggle,
    required Widget expandedContent,
  }) {
    final themeHelper = ThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    return Column(
      children: [
        InkWell(
          onTap: onToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                SvgPicture.asset(
                  option.icon,
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    primaryColor,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    option.title,
                    style: GoogleFonts.quicksand(
                      color: primaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                    ),
                  ),
                ),
                Obx(() => Transform.rotate(
                      angle: isExpanded.value ? 3.14159 : 0,
                      child: SvgPicture.asset(
                        'assets/icons/drop_down.svg',
                        width: 12,
                        height: 16,
                        colorFilter: ColorFilter.mode(
                          primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ),
        Obx(() => AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: expandedContent,
              crossFadeState: isExpanded.value
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            )),
      ],
    );
  }

  Widget _buildFamilyTreeContent() {
    return Column(
      children: [
        const SizedBox(height: 24),
        InteractiveTreeButton(
          onTap: () => controller.navigateToAddPerson(),
          svgPath: 'assets/icons/add_person_white.svg',
          text: 'Add You In the Family Tree',
        ),
      ],
    );
  }

  Widget _buildOfficeColleaguesContent(TreeOption option) {
    return Column(
      children: [
        const SizedBox(height: 24),
        InteractiveTreeButton(
          onTap: () => controller.onOptionTapped(option.route),
          svgPath: 'assets/icons/add_person_icon.svg',
          text: 'Add You in Office Colleague Tree',
        ),
        const SizedBox(height: 24),
        Container(
          height: 1,
          color: Colors.grey.withOpacity(0.2),
        ),
      ],
    );
  }

  Widget _buildFriendsContent() {
    return Column(
      children: [
        const SizedBox(height: 24),
        InteractiveTreeButton(
          onTap: () => Get.toNamed('/add-friend'),
          svgPath: 'assets/icons/add_person_icon.svg',
          text: 'Add You in Friends Tree',
        ),
        const SizedBox(height: 24),
        Container(
          height: 1,
          color: Colors.grey.withOpacity(0.2),
        ),
      ],
    );
  }
}
