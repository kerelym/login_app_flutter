class UserModel {
  final String id;
  final String username;
  final String email;
  final String password;
  final String? avatarInitials;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    this.avatarInitials,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'avatarInitials': avatarInitials ?? username.substring(0, 1).toUpperCase(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      avatarInitials: map['avatarInitials'],
    );
  }

  String get initials {
    final parts = username.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return username.substring(0, username.length >= 2 ? 2 : 1).toUpperCase();
  }
}