import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/api_response.dart';
import '../models/user.dart';
import '../models/post.dart';
import '../models/category.dart';
import '../models/admin_statistics.dart';
import '../models/admin_user.dart';
import '../utils/constants.dart';

class ApiService {
  static final _cookieJar = CookieJar();
  
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: getHostAwareBaseUrl(),
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ),
  );

  static void init() {
    // Cookie manager ekle - tüm platformlar için
    _dio.interceptors.add(CookieManager(_cookieJar));
    
    // Web için cookie desteği - Her istekte extra ekle
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Web'de cookie'leri gönder
        if (kIsWeb) {
          options.extra['withCredentials'] = true;
        }
        print('🌐 Request: ${options.method} ${options.path}');
        print('📦 Data: ${options.data}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ Response: ${response.statusCode} ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print('❌ Error: ${error.message}');
        print('❌ Response: ${error.response?.data}');
        print('❌ Status: ${error.response?.statusCode}');
        return handler.next(error);
      },
    ));
  }

  static Future<ApiResponse<T>> _handleResponse<T>(
    Response response,
    T Function(dynamic)? fromJson,
  ) async {
    try {
      final jsonData = response.data;
      
      if (response.statusCode != null && 
          response.statusCode! >= 200 && 
          response.statusCode! < 300) {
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
      final response = await _dio.post(
        ApiConstants.authLogin,
        data: request.toJson(),
      );

      return _handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<AuthResponse>(
        success: false,
        message: 'Giriş başarısız: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<AuthResponse>> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.authRegister,
        data: request.toJson(),
      );

      return _handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<AuthResponse>(
        success: false,
        message: 'Kayıt başarısız: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<User>> getUserInfo(String userId) async {
    try {
      final response = await _dio.get('${ApiConstants.authMe}/$userId');

      return _handleResponse<User>(
        response,
        (data) => User.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<User>(
        success: false,
        message: 'Kullanıcı bilgisi alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<String>> logout() async {
    try {
      final response = await _dio.post(ApiConstants.authLogout);

      return _handleResponse<String>(
        response,
        (data) => data.toString(),
      );
    } on DioException catch (e) {
      return ApiResponse<String>(
        success: false,
        message: 'Çıkış yapılamadı: ${e.message}',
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

      final response = await _dio.get(
        ApiConstants.posts,
        queryParameters: queryParams,
      );

      return _handleResponse<PaginatedPosts>(
        response,
        (data) => PaginatedPosts.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<PaginatedPosts>(
        success: false,
        message: 'Blog yazıları alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<PostDetail>> getPostById(int id) async {
    try {
      final response = await _dio.get('${ApiConstants.posts}/$id');

      return _handleResponse<PostDetail>(
        response,
        (data) => PostDetail.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<PostDetail>(
        success: false,
        message: 'Blog yazısı alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<List<Post>>> getUserPosts(String userId) async {
    try {
      final response = await _dio.get('${ApiConstants.postsUser}/$userId');

      return _handleResponse<List<Post>>(
        response,
        (data) => (data as List).map((e) => Post.fromJson(e)).toList(),
      );
    } on DioException catch (e) {
      return ApiResponse<List<Post>>(
        success: false,
        message: 'Kullanıcı yazıları alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Post>> createPost(CreatePostRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.posts,
        data: request.toJson(),
      );

      return _handleResponse<Post>(
        response,
        (data) => Post.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<Post>(
        success: false,
        message: 'Blog yazısı oluşturulamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<bool>> deletePost(int postId) async {
    try {
      final response = await _dio.delete('${ApiConstants.posts}/$postId');

      return _handleResponse<bool>(
        response,
        (data) => true,
      );
    } on DioException catch (e) {
      return ApiResponse<bool>(
        success: false,
        message: 'Blog yazısı silinemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Post>> updatePost(int postId, UpdatePostRequest request) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.posts}/$postId',
        data: request.toJson(),
      );

      return _handleResponse<Post>(
        response,
        (data) => Post.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<Post>(
        success: false,
        message: 'Blog yazısı güncellenemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== COMMENTS API ====================

  static Future<ApiResponse<List<Comment>>> getPostComments(int postId) async {
    try {
      final response = await _dio.get('${ApiConstants.commentsPost}/$postId');

      return _handleResponse<List<Comment>>(
        response,
        (data) => (data as List).map((e) => Comment.fromJson(e)).toList(),
      );
    } on DioException catch (e) {
      return ApiResponse<List<Comment>>(
        success: false,
        message: 'Yorumlar alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Comment>> createComment(CreateCommentRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.comments,
        data: request.toJson(),
      );

      return _handleResponse<Comment>(
        response,
        (data) => Comment.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<Comment>(
        success: false,
        message: 'Yorum eklenemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== CATEGORIES API ====================

  static Future<ApiResponse<List<Category>>> getCategories() async {
    try {
      final response = await _dio.get(ApiConstants.categories);

      return _handleResponse<List<Category>>(
        response,
        (data) => (data as List).map((e) => Category.fromJson(e)).toList(),
      );
    } on DioException catch (e) {
      return ApiResponse<List<Category>>(
        success: false,
        message: 'Kategoriler alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== ADMIN API ====================

  static Future<ApiResponse<AdminStatistics>> getAdminStatistics() async {
    try {
      final response = await _dio.get(ApiConstants.adminStatistics);

      return _handleResponse<AdminStatistics>(
        response,
        (data) => AdminStatistics.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<AdminStatistics>(
        success: false,
        message: 'İstatistikler alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<List<AdminUser>>> getAdminUsers() async {
    try {
      final response = await _dio.get(ApiConstants.adminUsers);

      return _handleResponse<List<AdminUser>>(
        response,
        (data) => (data as List).map((e) => AdminUser.fromJson(e)).toList(),
      );
    } on DioException catch (e) {
      return ApiResponse<List<AdminUser>>(
        success: false,
        message: 'Kullanıcılar alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<AdminUser>> getAdminUser(String userId) async {
    try {
      final response = await _dio.get('${ApiConstants.adminUsers}/$userId');

      return _handleResponse<AdminUser>(
        response,
        (data) => AdminUser.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<AdminUser>(
        success: false,
        message: 'Kullanıcı alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<bool>> deleteAdminUser(String userId) async {
    try {
      final response = await _dio.delete('${ApiConstants.adminUsers}/$userId');

      return _handleResponse<bool>(
        response,
        (data) => true,
      );
    } on DioException catch (e) {
      return ApiResponse<bool>(
        success: false,
        message: 'Kullanıcı silinemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<List<Post>>> getAdminPosts() async {
    try {
      final response = await _dio.get(ApiConstants.adminPosts);

      return _handleResponse<List<Post>>(
        response,
        (data) => (data as List).map((e) => Post.fromJson(e)).toList(),
      );
    } on DioException catch (e) {
      return ApiResponse<List<Post>>(
        success: false,
        message: 'Yazılar alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<bool>> deleteAdminPost(int postId) async {
    try {
      final response = await _dio.delete('${ApiConstants.adminPosts}/$postId');

      return _handleResponse<bool>(
        response,
        (data) => true,
      );
    } on DioException catch (e) {
      return ApiResponse<bool>(
        success: false,
        message: 'Yazı silinemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Post>> updateAdminPost(int postId, UpdatePostRequest request) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.adminPosts}/$postId',
        data: request.toJson(),
      );

      return _handleResponse<Post>(
        response,
        (data) => Post.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<Post>(
        success: false,
        message: 'Yazı güncellenemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<List<Comment>>> getAdminComments() async {
    try {
      final response = await _dio.get(ApiConstants.adminComments);

      return _handleResponse<List<Comment>>(
        response,
        (data) => (data as List).map((e) => Comment.fromJson(e)).toList(),
      );
    } on DioException catch (e) {
      return ApiResponse<List<Comment>>(
        success: false,
        message: 'Yorumlar alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<bool>> deleteAdminComment(int commentId) async {
    try {
      final response = await _dio.delete('${ApiConstants.adminComments}/$commentId');

      return _handleResponse<bool>(
        response,
        (data) => true,
      );
    } on DioException catch (e) {
      return ApiResponse<bool>(
        success: false,
        message: 'Yorum silinemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Comment>> updateAdminComment(int commentId, String content) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.adminComments}/$commentId',
        data: {'Content': content},  // Backend PascalCase bekliyor
      );

      return _handleResponse<Comment>(
        response,
        (data) => Comment.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<Comment>(
        success: false,
        message: 'Yorum güncellenemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== PUBLIC USER PROFILE ====================
  // Some endpoints (like UsersApi) return a plain object instead of the
  // ApiResponse wrapper used elsewhere. Provide a helper that calls the
  // endpoint and returns an ApiResponse with the raw map as `data`.
  static Future<ApiResponse<Map<String, dynamic>>> getPublicUserProfile(String userId) async {
    try {
      final response = await _dio.get('/UsersApi/$userId');

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        final mapData = (response.data is Map) ? Map<String, dynamic>.from(response.data) : {'data': response.data};
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: '',
          data: mapData,
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data != null && response.data['message'] != null
            ? response.data['message']
            : 'Kullanıcı bulunamadı',
        errors: [],
      );
    } on DioException catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Profil alınamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  // ==================== CATEGORY MANAGEMENT ====================
  
  static Future<ApiResponse<Category>> createCategory(String name, String? description) async {
    try {
      final response = await _dio.post(
        ApiConstants.categories,
        data: {
          'Name': name,  // Backend PascalCase bekliyor
          'Description': description ?? '',  // null ise boş string gönder
        },
      );

      return _handleResponse<Category>(
        response,
        (data) => Category.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<Category>(
        success: false,
        message: 'Kategori oluşturulamadı: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<Category>> updateCategory(int id, String name, String? description) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.categories}/$id',
        data: {
          'Name': name,  // Backend PascalCase bekliyor
          'Description': description ?? '',  // null ise boş string gönder
        },
      );

      return _handleResponse<Category>(
        response,
        (data) => Category.fromJson(data),
      );
    } on DioException catch (e) {
      return ApiResponse<Category>(
        success: false,
        message: 'Kategori güncellenemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }

  static Future<ApiResponse<bool>> deleteCategory(int id) async {
    try {
      final response = await _dio.delete('${ApiConstants.categories}/$id');

      return _handleResponse<bool>(
        response,
        (data) => true,
      );
    } on DioException catch (e) {
      return ApiResponse<bool>(
        success: false,
        message: 'Kategori silinemedi: ${e.message}',
        errors: [e.toString()],
      );
    }
  }
}
