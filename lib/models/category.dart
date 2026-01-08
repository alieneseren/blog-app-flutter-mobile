class Category {
  final int id;
  final String name;
  final String description;
  final int postCount;

  Category({
    required this.id,
    required this.name,
    required this.description,
    this.postCount = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      postCount: json['postCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'postCount': postCount,
    };
  }
}
