import 'package:flutter/foundation.dart';

class ApiConstants {
  // API Base URL - Bilgisayarınızın IP adresini buraya yazın
  // Terminal'de "ifconfig" komutuyla IP'nizi öğrenebilirsiniz
  static const String baseUrl = 'http://localhost:5154/api';
  
  // Alternatif: Gerçek IP adresi kullanın (örnek)
  // static const String baseUrl = 'http://192.168.1.105:5001/api';
  
  // Endpoints
  static const String authLogin = '/AuthApi/login';
  static const String authRegister = '/AuthApi/register';
  static const String authMe = '/AuthApi/me';
  static const String authLogout = '/AuthApi/logout';
  
  static const String posts = '/PostsApi';
  static const String postsUser = '/PostsApi/user';
  
  static const String comments = '/CommentsApi';
  static const String commentsPost = '/CommentsApi/post';
  static const String commentsUser = '/CommentsApi/user';
  
  static const String categories = '/CategoriesApi';
  
  // Admin Endpoints
  static const String adminStatistics = '/AdminApi/statistics';
  static const String adminUsers = '/AdminApi/users';
  static const String adminPosts = '/AdminApi/posts';
  static const String adminComments = '/AdminApi/comments';
}

// Returns an API base URL adjusted for the current platform.
// On Android emulators 'localhost' should be accessed via 10.0.2.2.
String getHostAwareBaseUrl() {
  // If baseUrl doesn't contain localhost, return as-is.
  if (!ApiConstants.baseUrl.contains('localhost')) return ApiConstants.baseUrl;

  // On web, localhost resolves correctly to the development server.
  if (kIsWeb) return ApiConstants.baseUrl;

  // Use defaultTargetPlatform to determine Android vs iOS.
  // For Android emulator, replace 'localhost' with 10.0.2.2 so the device
  // can reach the host machine.
  try {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return ApiConstants.baseUrl.replaceFirst('localhost', '10.0.2.2');
    }
  } catch (_) {}

  return ApiConstants.baseUrl;
}
class AppConstants {
  static const String appName = 'Blog App';
  static const int defaultPageSize = 10;
  static const String tokenKey = 'user_token';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String userFullNameKey = 'user_full_name';
}
