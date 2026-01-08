class AdminUser {
  final String id;
  final String email;
  final String? fullName;
  final String? profileImageUrl;
  final DateTime createdDate;
  final List<String> roles;

  AdminUser({
    required this.id,
    required this.email,
    this.fullName,
    this.profileImageUrl,
    required this.createdDate,
    required this.roles,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'],
      profileImageUrl: json['profileImageUrl'],
      createdDate: DateTime.parse(json['createdDate'] ?? DateTime.now().toIso8601String()),
      roles: (json['roles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'profileImageUrl': profileImageUrl,
      'createdDate': createdDate.toIso8601String(),
      'roles': roles,
    };
  }

  bool get isAdmin => roles.contains('Admin');
}
