class Statistics {
  final int totalUsers;
  final int totalPosts;
  final int totalComments;
  final int totalCategories;
  final int activeUsers;
  final int publishedPosts;
  final int pendingComments;

  Statistics({
    required this.totalUsers,
    required this.totalPosts,
    required this.totalComments,
    required this.totalCategories,
    this.activeUsers = 0,
    this.publishedPosts = 0,
    this.pendingComments = 0,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      totalUsers: json['totalUsers'] ?? 0,
      totalPosts: json['totalPosts'] ?? 0,
      totalComments: json['totalComments'] ?? 0,
      totalCategories: json['totalCategories'] ?? 0,
      activeUsers: json['activeUsers'] ?? 0,
      publishedPosts: json['publishedPosts'] ?? 0,
      pendingComments: json['pendingComments'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUsers': totalUsers,
      'totalPosts': totalPosts,
      'totalComments': totalComments,
      'totalCategories': totalCategories,
      'activeUsers': activeUsers,
      'publishedPosts': publishedPosts,
      'pendingComments': pendingComments,
    };
  }
}

class UserManagement {
  final String id;
  final String userName;
  final String email;
  final String fullName;
  final DateTime createdAt;
  final int postCount;
  final int commentCount;
  final bool isActive;

  UserManagement({
    required this.id,
    required this.userName,
    required this.email,
    required this.fullName,
    required this.createdAt,
    this.postCount = 0,
    this.commentCount = 0,
    this.isActive = true,
  });

  factory UserManagement.fromJson(Map<String, dynamic> json) {
    return UserManagement(
      id: json['id'] ?? '',
      userName: json['userName'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      postCount: json['postCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }
}
