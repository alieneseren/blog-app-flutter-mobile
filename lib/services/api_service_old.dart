import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/user.dart';
import '../models/post.dart';
import '../models/category.dart';
import '../utils/constants.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders() async {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  static Future<ApiResponse<T>> _handleResponse<T>(
    http.Response response,
    T Function(dynamic)? fromJson,
  ) async {
    try {
      final jsonData = json.decode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse<T>.fromJson(jsonData, fromJson);
      } else {
        return ApiResponse<T>(
          success: false,
          message: jsonData['message'] ?? 'Bir hata oluştu',
          errors: (jsonData['errors'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [],
        );
      }
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Bağlantı hatası: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== AUTH API ====================
  
  static Future<ApiResponse<AuthResponse>> login(LoginRequest request) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.authLogin}');
      final headers = await _getHeaders();
      
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      return _handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );
    } catch (e) {
      return ApiResponse<AuthResponse>(
        success: false,
        message: 'Giriş yapılamadı: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<AuthResponse>> register(RegisterRequest request) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.authRegister}');
      final headers = await _getHeaders();
      
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      return _handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );
    } catch (e) {
      return ApiResponse<AuthResponse>(
        success: false,
        message: 'Kayıt olunamadı: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<User>> getUserInfo(String userId) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.authMe}/$userId');
      final headers = await _getHeaders();
      
      final response = await http.get(url, headers: headers);

      return _handleResponse<User>(
        response,
        (data) => User.fromJson(data),
      );
    } catch (e) {
      return ApiResponse<User>(
        success: false,
        message: 'Kullanıcı bilgisi alınamadı: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== POSTS API ====================
  
  static Future<ApiResponse<PaginatedPosts>> getPosts({
    int pageNumber = 1,
    int pageSize = 10,
    int? categoryId,
  }) async {
    try {
      final queryParams = {
        'pageNumber': pageNumber.toString(),
        'pageSize': pageSize.toString(),
        if (categoryId != null) 'categoryId': categoryId.toString(),
      };
      
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.posts}')
          .replace(queryParameters: queryParams);
      final headers = await _getHeaders();
      
      final response = await http.get(url, headers: headers);

      return _handleResponse<PaginatedPosts>(
        response,
        (data) => PaginatedPosts.fromJson(data),
      );
    } catch (e) {
      return ApiResponse<PaginatedPosts>(
        success: false,
        message: 'Blog yazıları yüklenemedi: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<PostDetail>> getPostById(int id) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.posts}/$id');
      final headers = await _getHeaders();
      
      final response = await http.get(url, headers: headers);

      return _handleResponse<PostDetail>(
        response,
        (data) => PostDetail.fromJson(data),
      );
    } catch (e) {
      return ApiResponse<PostDetail>(
        success: false,
        message: 'Blog yazısı yüklenemedi: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<List<Post>>> getUserPosts(String userId) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.postsUser}/$userId');
      final headers = await _getHeaders();
      
      final response = await http.get(url, headers: headers);

      return _handleResponse<List<Post>>(
        response,
        (data) => (data as List<dynamic>).map((p) => Post.fromJson(p)).toList(),
      );
    } catch (e) {
      return ApiResponse<List<Post>>(
        success: false,
        message: 'Kullanıcı yazıları yüklenemedi: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Post>> createPost(
    CreatePostRequest request,
  ) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.posts}');
      final headers = await _getHeaders();
      
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      return _handleResponse<Post>(
        response,
        (data) => Post.fromJson(data),
      );
    } catch (e) {
      return ApiResponse<Post>(
        success: false,
        message: 'Blog yazısı oluşturulamadı: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<bool>> deletePost(int postId) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.posts}/$postId');
      final headers = await _getHeaders();
      
      final response = await http.delete(url, headers: headers);

      final result = await _handleResponse<bool>(
        response,
        (data) => true,
      );
      
      return result;
    } catch (e) {
      return ApiResponse<bool>(
        success: false,
        message: 'Blog yazısı silinemedi: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== COMMENTS API ====================
  
  static Future<ApiResponse<List<Comment>>> getPostComments(int postId) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.commentsPost}/$postId');
      final headers = await _getHeaders();
      
      final response = await http.get(url, headers: headers);

      return _handleResponse<List<Comment>>(
        response,
        (data) => (data as List<dynamic>).map((c) => Comment.fromJson(c)).toList(),
      );
    } catch (e) {
      return ApiResponse<List<Comment>>(
        success: false,
        message: 'Yorumlar yüklenemedi: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Comment>> createComment(
    CreateCommentRequest request,
  ) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.comments}');
      final headers = await _getHeaders();
      
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      return _handleResponse<Comment>(
        response,
        (data) => Comment.fromJson(data),
      );
    } catch (e) {
      return ApiResponse<Comment>(
        success: false,
        message: 'Yorum eklenemedi: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== CATEGORIES API ====================
  
  static Future<ApiResponse<List<Category>>> getCategories() async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.categories}');
      final headers = await _getHeaders();
      
      final response = await http.get(url, headers: headers);

      return _handleResponse<List<Category>>(
        response,
        (data) => (data as List<dynamic>).map((c) => Category.fromJson(c)).toList(),
      );
    } catch (e) {
      return ApiResponse<List<Category>>(
        success: false,
        message: 'Kategoriler yüklenemedi: ${e.toString()}',
        errors: [e.toString()],
      );
    }
  }
}
