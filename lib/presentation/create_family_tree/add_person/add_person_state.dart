import 'package:get/get.dart';

class AddPersonState {
  final RxString prefix = 'Mr.'.obs;
  final RxBool isMale = true.obs;
  final RxBool canChangeGender = false.obs;
  final RxBool isDisposed = false.obs;

  final RxBool showDeathAnniversary = false.obs;

  //var prefix = 'Mr.'.obs;
  //final RxBool isMale = true.obs;
  //final RxBool isAlive = true.obs;
  final RxString nickName = ''.obs; // This will be our only name field
  final RxString note = ''.obs;
  final RxList<String> photos = <String>[].obs;
  RxString personId = ''.obs;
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
}
