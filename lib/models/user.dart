class User {
  final String id;
  final String userName;
  final String email;
  final String fullName;
  final DateTime? createdAt;
  final int postCount;
  final int commentCount;
  final String? role;

  User({
    required this.id,
    required this.userName,
    required this.email,
    required this.fullName,
    this.createdAt,
    this.postCount = 0,
    this.commentCount = 0,
    this.role,
  });

  bool get isAdmin => role?.toLowerCase() == 'admin';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      userName: json['userName'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      postCount: json['postCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'email': email,
      'fullName': fullName,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      'postCount': postCount,
      'commentCount': commentCount,
      if (role != null) 'role': role,
    };
  }
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class RegisterRequest {
  final String userName;
  final String email;
  final String fullName;
  final String password;

  RegisterRequest({
    required this.userName,
    required this.email,
    required this.fullName,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'email': email,
      'fullName': fullName,
      'password': password,
    };
  }
}

class AuthResponse {
  final bool success;
  final String message;
  final String? token;
  final User? user;

  AuthResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      token: json['token'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}
