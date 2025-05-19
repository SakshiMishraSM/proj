// import 'package:get/get.dart';
//
// class EditPersonDetailsState {
//   final RxString prefix = 'Mr.'.obs;
//   final RxBool isMale = true.obs;
//   final RxBool canChangeGender = false.obs;
//   final RxBool isDisposed = false.obs;
//   final RxBool showDeathAnniversary = false.obs;
//   final RxString nickName = ''.obs;
//   final RxString note = ''.obs;
//   final RxList<String> photos = <String>[].obs;
//   RxInt personId = 0.obs;
//   final RxString birthDay = ''.obs;
//   final RxString birthMonth = ''.obs;
//   final RxString birthYear = ''.obs;
//   final RxString marriageDay = ''.obs;
//   final RxString marriageMonth = ''.obs;
//   final RxString marriageYear = ''.obs;
//   final RxString profileImagePath = ''.obs;
//   final RxBool hasProfileImage = false.obs;
//   final RxBool isNetworkImage = false.obs;
//
//   bool get hasPhoto => photos.isNotEmpty;
//   String? get currentProfileImage => profileImagePath.value;
// }

import 'package:get/get.dart';

class EditPersonDetailsState {
  final RxString prefix = 'Mr.'.obs;
  final RxBool isMale = true.obs;
  final RxBool canChangeGender = false.obs;
  final RxBool isDisposed = false.obs;
  final RxBool showDeathAnniversary = false.obs;
  final RxString nickName = ''.obs;
  final RxString note = ''.obs;

  // Local photos to be added
  final RxList<String> photos = <String>[].obs;

  // Existing photos from the server (URLs)
  final RxList<String> existingPhotos = <String>[].obs;

  // Photos marked for deletion (URLs)
  final RxList<String> photosToDelete = <String>[].obs;

  RxInt personId = 0.obs;
  final RxString birthDay = ''.obs;
  final RxString birthMonth = ''.obs;
  final RxString birthYear = ''.obs;
  final RxString marriageDay = ''.obs;
  final RxString marriageMonth = ''.obs;
  final RxString marriageYear = ''.obs;
  final RxString profileImagePath = ''.obs;
  final RxBool hasProfileImage = false.obs;
  final RxBool isNetworkImage = false.obs;

  bool get hasPhoto => photos.isNotEmpty;
  String? get currentProfileImage => profileImagePath.value;
}