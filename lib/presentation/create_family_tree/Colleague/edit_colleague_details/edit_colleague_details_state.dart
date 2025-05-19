// edit_details_state.dart
import 'package:get/get.dart';

class EditColleagueDetailsState {
  final nickname = ''.obs;
  final profileImagePath = ''.obs;
  final hasProfileImage = false.obs;
  final photos = <String>[].obs;
  final prefix = 'Mr.'.obs;
  final isMale = true.obs;
  final note = ''.obs;
  final canChangeGender = true.obs;
  final showDeathAnniversary = false.obs;

  // Add missing fields
  final companyName = ''.obs;
  final title = ''.obs;
  final dateOfJoining = ''.obs;
  final deathDay = ''.obs;
  final deathMonth = ''.obs;
  final deathYear = ''.obs;
}
