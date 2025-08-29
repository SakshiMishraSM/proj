// First, let's create a response model
class AuthResponse {
  final String refresh;
  final String access;
  final UserData user;

  AuthResponse({
    required this.refresh,
    required this.access,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      refresh: json['refresh'] ?? '',
      access: json['access'] ?? '',
      user: UserData.fromJson(json['user'] ?? {}),
    );
  }
}

class UserData {
  final int id;
  final String? phone;
  final String? email;
  final String? name;

  UserData({
    required this.id,
    this.phone,
    this.email,
    this.name,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? 0,
      phone: json['phone'],
      email: json['email'],
      name: json['name'],
    );
  }
}
