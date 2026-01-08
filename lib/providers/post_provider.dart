import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../models/category.dart' as blog_category;
import '../services/api_service.dart';

class PostProvider with ChangeNotifier {
  List<Post> _posts = [];
  List<Post> _userPosts = [];
  PostDetail? _currentPost;
  List<blog_category.Category> _categories = [];
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  
  int _currentPage = 1;
  bool _hasMore = false;
  int? _selectedCategoryId;

  // Getters
  List<Post> get posts => _posts;
  List<Post> get userPosts => _userPosts;
  PostDetail? get currentPost => _currentPost;
  List<blog_category.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  int? get selectedCategoryId => _selectedCategoryId;

  // Load Categories
  Future<void> loadCategories() async {
    try {
      final response = await ApiService.getCategories();
      
      if (response.success && response.data != null) {
        _categories = response.data!;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Kategoriler yüklenirken hata: $e');
    }
  }

  // Load Posts
  Future<void> loadPosts({bool refresh = false, int? categoryId}) async {
    if (refresh) {
      _currentPage = 1;
      _posts.clear();
      _selectedCategoryId = categoryId;
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await ApiService.getPosts(
        pageNumber: _currentPage,
        categoryId: _selectedCategoryId,
      );

      if (response.success && response.data != null) {
        final paginatedData = response.data!;
        
        if (refresh) {
          _posts = paginatedData.data;
        } else {
          _posts.addAll(paginatedData.data);
        }
        
        _hasMore = paginatedData.hasNextPage;
        _isLoading = false;
        notifyListeners();
      } else {
        _errorMessage = response.message;
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Blog yazıları yüklenirken hata oluştu: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load More Posts
  Future<void> loadMorePosts() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    _currentPage++;
    
    try {
      final response = await ApiService.getPosts(
        pageNumber: _currentPage,
        categoryId: _selectedCategoryId,
      );

      if (response.success && response.data != null) {
        final paginatedData = response.data!;
        _posts.addAll(paginatedData.data);
        _hasMore = paginatedData.hasNextPage;
        
        _isLoadingMore = false;
        notifyListeners();
      } else {
        _currentPage--; // Hata durumunda sayfa numarasını geri al
        _isLoadingMore = false;
        notifyListeners();
      }
    } catch (e) {
      _currentPage--;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Load Post Detail
  Future<bool> loadPostDetail(int postId) async {
    _isLoading = true;
    _errorMessage = null;
    _currentPost = null;
    notifyListeners();

    try {
      final response = await ApiService.getPostById(postId);

      if (response.success && response.data != null) {
        _currentPost = response.data;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Blog yazısı yüklenirken hata oluştu: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Create Post
  Future<bool> createPost({
    required String title,
    required String content,
    required int categoryId,
    String? imageBase64,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = CreatePostRequest(
        title: title,
        content: content,
        categoryId: categoryId,
        imageBase64: imageBase64,
      );

      final response = await ApiService.createPost(request);

      if (response.success && response.data != null) {
        // Yeni yazıyı listelere ekle
        _posts.insert(0, response.data!);
        _userPosts.insert(0, response.data!);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Blog yazısı oluşturulurken hata: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete Post
  Future<bool> deletePost(int postId) async {
    try {
      final response = await ApiService.deletePost(postId);

      if (response.success) {
        _posts.removeWhere((post) => post.id == postId);
        _userPosts.removeWhere((post) => post.id == postId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Blog yazısı silinirken hata: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Update Post
  Future<bool> updatePost({
    required int postId,
    required String title,
    required String content,
    required int categoryId,
    String? imageBase64,
    bool removeImage = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = UpdatePostRequest(
        title: title,
        content: content,
        categoryId: categoryId,
        imageBase64: imageBase64,
      );

      final response = await ApiService.updatePost(postId, request);

      if (response.success && response.data != null) {
        // Güncellenmiş yazıyı listelerde bul ve güncelle
        final index = _posts.indexWhere((post) => post.id == postId);
        if (index != -1) {
          _posts[index] = response.data!;
        }
        
        final userIndex = _userPosts.indexWhere((post) => post.id == postId);
        if (userIndex != -1) {
          _userPosts[userIndex] = response.data!;
        }
        
        // Detay sayfasını yeniden yükle
        await loadPostDetail(postId);
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Blog yazısı güncellenirken hata: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Add Comment to Current Post
  Future<bool> addComment(int postId, String content) async {
    if (_currentPost == null) return false;

    try {
      final request = CreateCommentRequest(
        content: content,
        postId: postId,
      );

      final response = await ApiService.createComment(request);

      if (response.success && response.data != null) {
        _currentPost!.comments.add(response.data!);
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Yorum eklenirken hata: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Load User Posts
  Future<void> loadUserPosts(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    _userPosts.clear();
    notifyListeners();

    try {
      final response = await ApiService.getUserPosts(userId);

      if (response.success && response.data != null) {
        _userPosts = response.data!;
        _isLoading = false;
        notifyListeners();
      } else {
        _errorMessage = response.message;
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Kullanıcı yazıları yüklenirken hata: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearCurrentPost() {
    _currentPost = null;
    notifyListeners();
  }
}
