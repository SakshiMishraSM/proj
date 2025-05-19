import 'package:get/get.dart';

class AddColleagueState {
  var prefix = 'Mr.'.obs;
  var title = ''.obs; // Added title field
  var companyName = ''.obs;
  var dateOfJoining = ''.obs;
  final RxBool isMale = true.obs;
  final RxBool isAlive = true.obs;
  final RxString nickName = ''.obs;
  final RxString note = ''.obs;
  final RxList<String> photos = <String>[].obs;
  final RxString birthDay = ''.obs;
  final RxString birthMonth = ''.obs;
  final RxString birthYear = ''.obs;
  final RxString marriageDay = ''.obs;
  final RxString marriageMonth = ''.obs;
  final RxString marriageYear = ''.obs;
  final RxString profileImagePath = ''.obs;
  final RxBool hasProfileImage = false.obs;

  bool get hasPhoto => photos.isNotEmpty;

  String? get currentProfileImage => profileImagePath.value;
  final RxBool canChangeGender = true.obs;
  final RxBool showDeathAnniversary = false.obs;
  final RxString deathDay = ''.obs;
  final RxString deathMonth = ''.obs;
  final RxString deathYear = ''.obs;
}