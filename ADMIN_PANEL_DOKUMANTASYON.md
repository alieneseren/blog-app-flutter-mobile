# 🛡️ Admin Panel - Mobil Uygulama

## Özellikler

### Admin Kullanıcı Kontrolü
- User modeline `role` field'ı eklendi
- `isAdmin` getter ile kolay kontrol
- Backend'den role bilgisi gelir (Admin/User)

### Admin Panel Ekranları

#### 1. Ana Admin Paneli (`AdminPanelScreen`)
- **İstatistikler**
  - Toplam Kullanıcı
  - Toplam Blog
  - Toplam Yorum
  - Kategori Sayısı
  
- **Yönetim Menüsü**
  - Kullanıcı Yönetimi
  - Blog Yönetimi
  - Yorum Yönetimi
  - Kategori Yönetimi

#### 2. Kullanıcı Yönetimi (`AdminUsersScreen`)
- Tüm kullanıcıları listele
- Arama özelliği (ad, email, kullanıcı adı)
- Kullanıcı detaylarını görüntüle
- Kullanıcı silme (Admin hariç)
- Admin badge gösterimi

**Özellikler:**
- Avatar gösterimi
- Blog ve yorum sayıları
- Kayıt tarihi
- Role badge (Admin/User)

#### 3. Blog Yönetimi (`AdminPostsScreen`)
- Tüm blogları listele
- Arama özelliği
- Blog detayına git
- Blog silme
- İstatistikler (toplam, gösterilen)

**Filtreler:**
- Tümü
- Yayınlananlar
- Taslaklar (backend'de isPublished eklenince aktif olacak)

#### 4. Yorum Yönetimi (`AdminCommentsScreen`)
- Tüm yorumları listele
- Arama özelliği
- Hangi bloga ait olduğunu göster
- Yorum silme
- Kullanıcı bilgisi

#### 5. Kategori Yönetimi (`AdminCategoriesScreen`)
- Kategori listesi
- Yeni kategori ekleme
- Kategori düzenleme
- Kategori silme
- Açıklama desteği

---

## Erişim Kontrolleri

### Home Screen
```dart
// Sadece admin kullanıcılara admin panel ikonu göster
if (user != null && user.isAdmin)
  IconButton(
    icon: const Icon(Icons.admin_panel_settings),
    onPressed: () => Navigator.push(...),
    tooltip: 'Admin Paneli',
  ),
```

### Profile Screen
```dart
// Admin kullanıcılar için AppBar'da admin ikonu
if (user.isAdmin)
  IconButton(
    icon: const Icon(Icons.admin_panel_settings),
    onPressed: () => Navigator.push(...),
    tooltip: 'Admin Paneli',
  ),
```

### Admin Panel Screen
```dart
// Admin olmayan kullanıcılar için erişim engellendi mesajı
if (user == null || !user.isAdmin) {
  return Center(
    child: Column(
      children: [
        Icon(Icons.lock),
        Text('Bu sayfaya erişim yetkiniz yok'),
      ],
    ),
  );
}
```

---

## Backend Değişiklikleri

### 1. UserDto'ya Role Eklendi
```csharp
public class UserDto
{
    public string Id { get; set; } = string.Empty;
    public string UserName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
    public int PostCount { get; set; }
    public int CommentCount { get; set; }
    public string? Role { get; set; } // YENİ
}
```

### 2. AuthApiController Güncellendi

#### Login Endpoint
```csharp
// Kullanıcının rolünü al
var roles = await _userManager.GetRolesAsync(user);
var userRole = roles.FirstOrDefault() ?? "User";

var userDto = new UserDto
{
    // ... diğer alanlar
    Role = userRole // Rol eklendi
};
```

#### Register Endpoint
```csharp
var userDto = new UserDto
{
    // ... diğer alanlar
    Role = "User" // Yeni kullanıcılar User rolü alır
};
```

#### GetCurrentUser Endpoint
```csharp
// Kullanıcının rolünü al
var roles = await _userManager.GetRolesAsync(user);
var userRole = roles.FirstOrDefault() ?? "User";

var userDto = new UserDto
{
    // ... diğer alanlar
    Role = userRole
};
```

---

## Flutter Model Değişiklikleri

### User Model
```dart
class User {
  final String id;
  final String userName;
  final String email;
  final String fullName;
  final DateTime? createdAt;
  final int postCount;
  final int commentCount;
  final String? role; // YENİ

  User({
    required this.id,
    required this.userName,
    required this.email,
    required this.fullName,
    this.createdAt,
    this.postCount = 0,
    this.commentCount = 0,
    this.role, // YENİ
  });

  // Admin kontrolü için getter
  bool get isAdmin => role?.toLowerCase() == 'admin';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      // ... diğer alanlar
      role: json['role'], // YENİ
    );
  }
}
```

### Statistics Model (Yeni)
```dart
class Statistics {
  final int totalUsers;
  final int totalPosts;
  final int totalComments;
  final int totalCategories;
  final int activeUsers;
  final int publishedPosts;
  final int pendingComments;

  // Backend'den gelecek istatistikler
}
```

---

## Kullanım Senaryoları

### 1. Admin Kullanıcı Girişi
```
1. Login: admin@blog.com / Admin123!
2. Home screen'de sağ üstte admin ikonu görünür
3. Admin ikonuna tıkla
4. Admin paneli açılır
```

### 2. Kullanıcı Yönetimi
```
1. Admin Panel → Kullanıcı Yönetimi
2. Kullanıcıları listele
3. Arama yapabilir
4. Kullanıcı detaylarını görüntüle
5. İstenmeyen kullanıcıyı sil
```

### 3. Blog Yönetimi
```
1. Admin Panel → Blog Yönetimi
2. Tüm blogları listele
3. İstenmeyen blogu sil
4. Blog detayına git
```

### 4. Yorum Yönetimi
```
1. Admin Panel → Yorum Yönetimi
2. Tüm yorumları listele
3. Spam yorumları sil
4. Yorumun hangi bloga ait olduğunu gör
```

### 5. Kategori Yönetimi
```
1. Admin Panel → Kategori Yönetimi
2. Yeni kategori ekle
3. Mevcut kategorileri düzenle
4. Kullanılmayan kategorileri sil
```

---

## Dosya Yapısı

```
lib/
├── models/
│   ├── user.dart (role eklendi, isAdmin getter)
│   └── statistics.dart (YENİ)
│
├── screens/
│   ├── home_screen.dart (admin ikonu eklendi)
│   ├── profile_screen.dart (admin ikonu eklendi)
│   ├── admin_panel_screen.dart (YENİ)
│   ├── admin_users_screen.dart (YENİ)
│   ├── admin_posts_screen.dart (YENİ)
│   ├── admin_comments_screen.dart (YENİ)
│   └── admin_categories_screen.dart (YENİ)
│
└── ...
```

---

## Backend API Endpoints (Gelecekte Eklenecek)

Admin panel şu anda mock data kullanıyor. Backend'de şu endpoint'ler eklenmelidir:

### İstatistikler
```
GET /api/Admin/statistics
Response: {
  totalUsers: 50,
  totalPosts: 120,
  totalComments: 340,
  totalCategories: 8,
  activeUsers: 35,
  publishedPosts: 115,
  pendingComments: 5
}
```

### Kullanıcı Yönetimi
```
GET /api/Admin/users
DELETE /api/Admin/users/{id}
```

### Blog Yönetimi
```
GET /api/Admin/posts (tüm bloglar)
DELETE /api/Admin/posts/{id} (herhangi bir blogu sil)
```

### Yorum Yönetimi
```
GET /api/Admin/comments (tüm yorumlar)
DELETE /api/Admin/comments/{id}
```

### Kategori Yönetimi
```
POST /api/Admin/categories (yeni kategori)
PUT /api/Admin/categories/{id} (kategori güncelle)
DELETE /api/Admin/categories/{id} (kategori sil)
```

---

## Test Kullanıcısı

### Admin Kullanıcı
```
Email: admin@blog.com
Password: Admin123!
Role: Admin
```

### Normal Kullanıcı
```
Email: user@blog.com
Password: User123!
Role: User
```

---

## Güvenlik Notları

1. **Backend Kontrolü**: Tüm admin işlemleri backend'de de kontrol edilmelidir
2. **[Authorize(Roles = "Admin")]**: Backend'de admin endpoint'lerine eklenmeli
3. **Frontend Kontrolü**: Sadece UI'ı gizler, asıl güvenlik backend'de
4. **Role Validation**: Rol değişiklikleri sadece backend'den yapılmalı

---

## Sonraki Adımlar

### Backend
- [x] UserDto'ya Role eklendi
- [x] Login/Register/GetCurrentUser'da role döndürülüyor
- [ ] Admin endpoint'leri oluşturulacak
- [ ] [Authorize(Roles = "Admin")] attribute'ları eklenecek
- [ ] Statistics endpoint'i eklenecek

### Flutter
- [x] User model'e role eklendi
- [x] Admin panel ekranları oluşturuldu
- [x] Home ve Profile'da admin ikonu eklendi
- [x] Erişim kontrolleri eklendi
- [ ] Backend endpoint'leri hazır olunca gerçek API çağrıları yapılacak

---

## Önemli

Şu anda admin panel **mock data** kullanıyor. Tam fonksiyonel olması için backend'de ilgili endpoint'lerin oluşturulması gerekiyor. Ancak tüm UI ve akış hazır durumda!

**Status**: ✅ UI Hazır | ⏳ Backend API Bekliyor

---

**Son Güncelleme**: 1 Ekim 2025  
**Durum**: Admin panel mobil uygulamaya eklendi
