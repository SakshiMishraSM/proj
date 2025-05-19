import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/edit_person_details/edit_person_details_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';

class EditPersonDetailsBinding extends Bindings {
  final Person person;
  final Function onUpdateComplete;

  EditPersonDetailsBinding({
    required this.person,
    required this.onUpdateComplete,
  });

  @override
  void dependencies() {
    Get.put<EditPersonDetailsLogic>(
      EditPersonDetailsLogic(
        person: person,
        onUpdateComplete: onUpdateComplete,
      ),
    );
  }
}
