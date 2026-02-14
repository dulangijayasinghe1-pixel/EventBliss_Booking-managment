class UserModel {
  final String token;
  final String username;
  final String fullName; // Added
  final String email;    // Added
  final String role;
  final String message;

  UserModel({
    required this.token,
    required this.username,
    required this.fullName,
    required this.email,
    required this.role,
    required this.message,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      token: json['token'] ?? '',
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? 'Guest User',
      email: json['email'] ?? 'test@example.com',
      role: json['role'] ?? 'user',
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'token': token,
    'username': username,
    'fullName': fullName,
    'email': email,
    'role': role,
    'message': message,
  };
}