import 'user.dart';

class Post {
  final int id;
  final String title;
  final String content;
  final String? imagePath;
  final DateTime createdAt;
  final String userId;
  final String userName;
  final String userFullName;
  final int? categoryId;
  final String? categoryName;
  final int commentCount;

  Post({
    required this.id,
    required this.title,
    required this.content,
    this.imagePath,
    required this.createdAt,
    required this.userId,
    required this.userName,
    required this.userFullName,
    this.categoryId,
    this.categoryName,
    this.commentCount = 0,
  });

  // Convenience getters
  String? get imageUrl => imagePath;
  String get excerpt => content.length > 150 ? '${content.substring(0, 150)}...' : content;
  User get author => User(
    id: userId,
    userName: userName,
    fullName: userFullName,
    email: '',
  );

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      imagePath: json['imagePath'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userFullName: json['userFullName'] ?? '',
      categoryId: json['categoryId'],
      categoryName: json['categoryName'] ?? '',
      commentCount: json['commentCount'] ?? 0,
    );
  }

  String getImageUrl(String baseUrl) {
    if (imagePath == null || imagePath!.isEmpty) return '';
    if (imagePath!.startsWith('http')) return imagePath!;
    
    // Remove /api from baseUrl and ensure proper path joining
    String serverUrl = baseUrl.replaceAll('/api', '');
    String path = imagePath!;
    
    // Ensure single slash between server and path
    String finalUrl;
    if (!serverUrl.endsWith('/') && !path.startsWith('/')) {
      finalUrl = '$serverUrl/$path';
    } else if (serverUrl.endsWith('/') && path.startsWith('/')) {
      finalUrl = serverUrl + path.substring(1);
    } else {
      finalUrl = serverUrl + path;
    }
    
    // Debug: Print image URL
    print('🖼️ Image URL: $finalUrl (from: $imagePath)');
    return finalUrl;
  }

  String getExcerpt({int maxLength = 150}) {
    if (content.length <= maxLength) return content;
    return '${content.substring(0, maxLength)}...';
  }
}

class PostDetail {
  final int id;
  final String title;
  final String content;
  final String? imagePath;
  final DateTime createdAt;
  final String userId;
  final String userName;
  final String userFullName;
  final int? categoryId;
  final String categoryName;
  final int commentCount;
  final List<Comment> comments;

  PostDetail({
    required this.id,
    required this.title,
    required this.content,
    this.imagePath,
    required this.createdAt,
    required this.userId,
    required this.userName,
    required this.userFullName,
    this.categoryId,
    required this.categoryName,
    required this.commentCount,
    required this.comments,
  });

  // Convenience getters
  String? get imageUrl => imagePath;
  User get author => User(
    id: userId,
    userName: userName,
    fullName: userFullName,
    email: '',
  );

  String getImageUrl(String baseUrl) {
    if (imagePath == null || imagePath!.isEmpty) return '';
    if (imagePath!.startsWith('http')) return imagePath!;
    
    // Remove /api from baseUrl and ensure proper path joining
    String serverUrl = baseUrl.replaceAll('/api', '');
    String path = imagePath!;
    
    // Ensure single slash between server and path
    if (!serverUrl.endsWith('/') && !path.startsWith('/')) {
      return '$serverUrl/$path';
    } else if (serverUrl.endsWith('/') && path.startsWith('/')) {
      return serverUrl + path.substring(1);
    }
    return serverUrl + path;
  }

  factory PostDetail.fromJson(Map<String, dynamic> json) {
    return PostDetail(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      imagePath: json['imagePath'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userFullName: json['userFullName'] ?? '',
      categoryId: json['categoryId'],
      categoryName: json['categoryName'] ?? '',
      commentCount: json['commentCount'] ?? 0,
      comments: (json['comments'] as List<dynamic>?)
              ?.map((c) => Comment.fromJson(c))
              .toList() ??
          [],
    );
  }
}

class CreatePostRequest {
  final String title;
  final String content;
  final String? imageBase64;
  final int? categoryId;

  CreatePostRequest({
    required this.title,
    required this.content,
    this.imageBase64,
    this.categoryId,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      if (imageBase64 != null) 'imageBase64': imageBase64,
      if (categoryId != null) 'categoryId': categoryId,
    };
  }
}

class UpdatePostRequest {
  final String title;
  final String content;
  final String? imageBase64;
  final int? categoryId;

  UpdatePostRequest({
    required this.title,
    required this.content,
    this.imageBase64,
    this.categoryId,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      if (imageBase64 != null) 'imageBase64': imageBase64,
      if (categoryId != null) 'categoryId': categoryId,
    };
  }
}

class Comment {
  final int id;
  final String content;
  final DateTime createdAt;
  final int postId;
  final String postTitle;
  final String userId;
  final String userName;
  final String userFullName;

  Comment({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.postId,
    required this.postTitle,
    required this.userId,
    required this.userName,
    required this.userFullName,
  });

  // Convenience getter
  User get author => User(
    id: userId,
    userName: userName,
    fullName: userFullName,
    email: '',
  );

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      postId: json['postId'] ?? 0,
      postTitle: json['postTitle'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userFullName: json['userFullName'] ?? '',
    );
  }
}

class CreateCommentRequest {
  final String content;
  final int postId;

  CreateCommentRequest({
    required this.content,
    required this.postId,
  });

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'postId': postId,
    };
  }
}

class PaginatedPosts {
  final List<Post> data;
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  PaginatedPosts({
    required this.data,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  factory PaginatedPosts.fromJson(Map<String, dynamic> json) {
    return PaginatedPosts(
      data: (json['data'] as List<dynamic>?)
              ?.map((p) => Post.fromJson(p))
              .toList() ??
          [],
      totalCount: json['totalCount'] ?? 0,
      pageNumber: json['pageNumber'] ?? 1,
      pageSize: json['pageSize'] ?? 10,
      totalPages: json['totalPages'] ?? 0,
      hasPreviousPage: json['hasPreviousPage'] ?? false,
      hasNextPage: json['hasNextPage'] ?? false,
    );
  }
}
