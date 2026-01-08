import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/admin_statistics.dart';
import '../services/api_service.dart';
import 'admin_users_screen.dart';
import 'admin_posts_screen.dart';
import 'admin_comments_screen.dart';
import 'admin_categories_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  AdminStatistics? _statistics;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStatistics();
    });
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getAdminStatistics();
      
      if (response.success && response.data != null) {
        setState(() {
          _statistics = response.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.message ?? 'İstatistikler yüklenemedi';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'İstatistikler yüklenirken bir hata oluştu: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth < 440 ? 12.0 : 16.0;

    // Admin kontrolü
    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Admin Paneli'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Bu sayfaya erişim yetkiniz yok',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Paneli'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadStatistics,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadStatistics,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // İstatistik Kartları
                        _buildStatisticsSection(),
                        const SizedBox(height: 24),

                        // Yönetim Menüsü
                        const Text(
                          'Yönetim',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildManagementMenu(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStatisticsSection() {
    if (_statistics == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'İstatistikler',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        // Responsive grid: switch to 1 column on narrow screens to avoid overflow
        LayoutBuilder(
            builder: (context, constraints) {
            final width = constraints.maxWidth;
            // Use a slightly higher threshold so very narrow phones get a single column
            final crossAxis = width < 480 ? 1 : 2;
            // Adjust aspect ratio more conservatively for narrow widths to reduce vertical
            // footprint and avoid RenderFlex overflows on devices around 416px.
            // Compute a desired card height so narrow screens get taller cards
            // (avoids content being cramped and causing small overflows).
            double desiredHeight;
            if (width < 360) {
              desiredHeight = 120.0;
            } else if (width < 480) {
              desiredHeight = 120.0; // a bit taller for single-column phones
            } else {
              desiredHeight = 88.0; // shorter cards on wide screens
            }
            double childAspect = width / desiredHeight;
            // Clamp to reasonable bounds
            if (childAspect < 1.2) childAspect = 1.2;
            if (childAspect > 4.0) childAspect = 4.0;

            return GridView.count(
              crossAxisCount: crossAxis,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: childAspect,
              children: [
                _buildStatCard(
                  'Toplam Kullanıcı',
                  _statistics!.totalUsers.toString(),
                  Icons.people,
                  Colors.blue,
                ),
                _buildStatCard(
                  'Toplam Blog',
                  _statistics!.totalPosts.toString(),
                  Icons.article,
                  Colors.green,
                ),
                _buildStatCard(
                  'Toplam Yorum',
                  _statistics!.totalComments.toString(),
                  Icons.comment,
                  Colors.orange,
                ),
                _buildStatCard(
                  'Kategoriler',
                  _statistics!.totalCategories.toString(),
                  Icons.category,
                  Colors.purple,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            // If the card is very short, force smaller sizes to avoid overflow
            final bool veryShort = h > 0 && h < 100;
            // Responsive sizes based on available width — use slightly larger
            // thresholds so text/icon scale down earlier on narrow cards.
            double iconSize = w < 140 ? 20.0 : (w < 200 ? 24.0 : 28.0);
            double valueFont = w < 140 ? 14.0 : (w < 200 ? 18.0 : 22.0);
            double titleFont = w < 140 ? 10.0 : 12.0;

            if (veryShort) {
              // shrink further when vertical space is tight
              iconSize = (iconSize * 0.75).clamp(14.0, 28.0);
              valueFont = (valueFont * 0.75).clamp(12.0, 22.0);
              titleFont = (titleFont * 0.85).clamp(9.0, 12.0);
            }

            return FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: iconSize, color: color),
                  SizedBox(height: veryShort ? 2 : (w < 140 ? 4 : 6)),
                  FittedBox(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: valueFont,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: veryShort ? 2 : (w < 140 ? 2 : 4)),
                  FittedBox(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: titleFont,
                        color: Colors.grey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildManagementMenu() {
    return Column(
      children: [
        _buildMenuCard(
          'Kullanıcı Yönetimi',
          'Kullanıcıları görüntüle ve yönet',
          Icons.people,
          Colors.blue,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminUsersScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          'Blog Yönetimi',
          'Blog yazılarını görüntüle ve yönet',
          Icons.article,
          Colors.green,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminPostsScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          'Yorum Yönetimi',
          'Yorumları görüntüle ve yönet',
          Icons.comment,
          Colors.orange,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminCommentsScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          'Kategori Yönetimi',
          'Kategorileri görüntüle ve yönet',
          Icons.category,
          Colors.purple,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminCategoriesScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMenuCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    // Constrain the leading widget so on very narrow screens it doesn't
    // consume the full tile width (which causes layout exceptions).
    return Card(
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: SizedBox(
          width: 52,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: onTap,
      ),
    );
  }
}
