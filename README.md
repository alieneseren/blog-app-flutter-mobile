# Blog Mobile App - Flutter

ASP.NET Core Blog API için geliştirilmiş tam özellikli Flutter mobil uygulaması.

## 🚀 Özellikler

### ✅ Tamamlanan Özellikler
- **Kullanıcı Yönetimi**
  - Kayıt olma ve giriş yapma
  - Otomatik giriş (token tabanlı)
  - Profil görüntüleme
  - Güvenli çıkış

- **Blog İşlemleri**
  - Tüm blog yazılarını listeleme
  - Kategoriye göre filtreleme
  - Sonsuz kaydırma (infinite scroll)
  - Aşağı çekerek yenileme (pull-to-refresh)
  - Blog detaylarını görüntüleme
  - Yeni blog yazısı oluşturma
  - Resim ekleme (galeri seçimi)
  - Kendi yazılarını silme

- **Yorum Sistemi**
  - Blog yazılarına yorum yapma
  - Yorumları listeleme
  - Gerçek zamanlı yorum güncelleme

## 📦 Kurulum

### 1. Bağımlılıkları yükleyin
```bash
flutter pub get
```

### 2. API URL'sini yapılandırın
`lib/utils/constants.dart` dosyasını açın ve backend IP'nizi yazın:
```dart
static const String baseUrl = 'http://YOUR_IP:5000/api';
```

### 3. Uygulamayı çalıştırın
```bash
flutter run
```

## 🔐 Test Kullanıcıları
```
Admin: admin@blog.com / Admin123!
Test: ahmet@test.com / Test123!
```

## 📱 Ekranlar
- Splash Screen
- Login/Register
- Home (Blog listesi)
- Post Detail (Detay + yorumlar)
- Create Post (Yeni yazı)
- Profile (Kullanıcı profili)

## 🛠️ Teknolojiler
- Flutter 3.35.5
- Provider (State Management)
- HTTP Client
- SharedPreferences
- Image Picker
