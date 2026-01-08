class AdminStatistics {
  final int totalUsers;
  final int totalPosts;
  final int totalComments;
  final int totalCategories;

  AdminStatistics({
    required this.totalUsers,
    required this.totalPosts,
    required this.totalComments,
    required this.totalCategories,
  });

  factory AdminStatistics.fromJson(Map<String, dynamic> json) {
    return AdminStatistics(
      totalUsers: json['totalUsers'] ?? 0,
      totalPosts: json['totalPosts'] ?? 0,
      totalComments: json['totalComments'] ?? 0,
      totalCategories: json['totalCategories'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUsers': totalUsers,
      'totalPosts': totalPosts,
      'totalComments': totalComments,
      'totalCategories': totalCategories,
    };
  }
}
