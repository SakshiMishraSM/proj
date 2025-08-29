class UserData {
  String nickName;
  String prefix;
  bool isMale;
  String profileImagePath;
  List<String> photos;
  String note;
  String birthDate;
  String marriageDate;
  bool hasProfileImage;
  bool showDeathAnniversary;
  String title;
  String companyName;
  String joiningDate;
  String deathDate;

  UserData({
    this.nickName = '',
    this.prefix = 'Mr.',
    this.isMale = true,
    this.profileImagePath = '',
    this.photos = const [],
    this.note = '',
    this.birthDate = '',
    this.marriageDate = '',
    this.hasProfileImage = false,
    this.showDeathAnniversary = false,
    this.title = '',
    this.companyName = '',
    this.joiningDate = '',
    this.deathDate = '',
  });

  UserData copyWith({
    String? nickName,
    String? prefix,
    bool? isMale,
    String? profileImagePath,
    List<String>? photos,
    String? note,
    String? birthDate,
    String? marriageDate,
    bool? hasProfileImage,
    bool? showDeathAnniversary,
    String? title,
    String? companyName,
    String? joiningDate,
    String? deathDate,
  }) {
    return UserData(
      nickName: nickName ?? this.nickName,
      prefix: prefix ?? this.prefix,
      isMale: isMale ?? this.isMale,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      photos: photos ?? this.photos,
      note: note ?? this.note,
      birthDate: birthDate ?? this.birthDate,
      marriageDate: marriageDate ?? this.marriageDate,
      hasProfileImage: hasProfileImage ?? this.hasProfileImage,
      showDeathAnniversary: showDeathAnniversary ?? this.showDeathAnniversary,
      title: title ?? this.title,
      companyName: companyName ?? this.companyName,
      joiningDate: joiningDate ?? this.joiningDate,
      deathDate: deathDate ?? this.deathDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'nickName': nickName,
        'prefix': prefix,
        'isMale': isMale,
        'profileImagePath': profileImagePath,
        'photos': photos,
        'note': note,
        'birthDate': birthDate,
        'marriageDate': marriageDate,
        'hasProfileImage': hasProfileImage,
        'showDeathAnniversary': showDeathAnniversary,
        'title': title,
        'companyName': companyName,
        'joiningDate': joiningDate,
        'deathDate': deathDate,
      };

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
        nickName: json['nickName'] ?? '',
        prefix: json['prefix'] ?? 'Mr.',
        isMale: json['isMale'] ?? true,
        profileImagePath: json['profileImagePath'] ?? '',
        photos: List<String>.from(json['photos'] ?? []),
        note: json['note'] ?? '',
        birthDate: json['birthDate'] ?? '',
        marriageDate: json['marriageDate'] ?? '',
        hasProfileImage: json['hasProfileImage'] ?? false,
        showDeathAnniversary: json['showDeathAnniversary'] ?? false,
        title: json['title'] ?? '',
        companyName: json['companyName'] ?? '',
        joiningDate: json['joiningDate'] ?? '',
        deathDate: json['deathDate'] ?? '',
      );
}
