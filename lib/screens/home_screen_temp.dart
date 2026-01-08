import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/post_card.dart';
import '../widgets/category_chip.dart';
import 'admin_panel_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    // Post-frame callback ile build tamamlandıktan sonra veri yükle ve auth kontrol et
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Auth kontrolü - logout sonrası login'e yönlendir
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (!authProvider.isAuthenticated) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
        return;
      }
      
      _loadData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadData() {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    postProvider.loadCategories();
    postProvider.loadPosts(refresh: true);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final postProvider = Provider.of<PostProvider>(context, listen: false);
      if (!postProvider.isLoadingMore && postProvider.hasMore) {
        postProvider.loadMorePosts();
      }
    }
  }
