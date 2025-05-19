import 'package:get/get.dart';

class AddFriendsState {
  final RxBool isMale = true.obs;
  final RxBool isAlive = true.obs;

  //final Rxn<String> profileImagePath = Rxn<String>();
  final RxString nickName = ''.obs;
  final RxString fullName = ''.obs;
  final RxString note = ''.obs;
  final RxList<String> photos = <String>[].obs;
  final RxString birthDay = ''.obs;
  final RxString birthMonth = ''.obs;
  final RxString birthYear = ''.obs;
  final RxString marriageDay = ''.obs;
  final RxString marriageMonth = ''.obs;
  final RxString marriageYear = ''.obs;

  //bool get hasProfileImage => profileImagePath.value?.isNotEmpty ?? false;
  bool get hasPhoto => photos.isNotEmpty;

  String? get currentProfileImage => profileImagePath.value;

  var hasProfileImage = false.obs;
  var profileImagePath = ''.obs;
}
