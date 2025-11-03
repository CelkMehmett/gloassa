# Gloassa - AI Cilt Analizi Uygulaması

Gloassa, kullanıcıların yüz fotoğraflarını çekerek cilt tiplerini (yağlı, kuru, karma) ve temel sorunlarını (akne, kızarıklık) analiz eden bir mobil uygulama MVP'sidir.

## 🎯 Proje Amacı

Bu proje, kullanıcıların:
- E-posta/şifre ile kayıt olup giriş yapmalarını
- Yüz fotoğrafı çekerek cilt analizi yapmalarını
- Analiz sonuçlarını görüntülemelerini
- Kişisel profillerini yönetmelerini sağlar

## 🏗️ Teknik Mimari

Proje **Clean Architecture** prensipleri ve **BLoC Pattern** kullanılarak geliştirilmiştir.

### Katman Yapısı

```
lib/
├── core/                    # Uygulama geneli ortak kodlar
│   ├── constants/          # Sabitler
│   ├── errors/             # Hata sınıfları
│   ├── utils/              # Yardımcı fonksiyonlar
│   └── themes/             # UI temaları
├── data/                   # Veri katmanı
│   ├── datasources/        # Veri kaynakları
│   │   ├── firebase/       # Firebase servisleri
│   │   └── remote/         # API servisleri
│   ├── models/             # Veri modelleri
│   └── repositories/       # Repository implementasyonları
├── domain/                 # İş mantığı katmanı
│   ├── entities/           # İş nesneleri
│   ├── repositories/       # Repository interface'leri
│   └── usecases/           # Kullanım senaryoları
├── presentation/           # UI katmanı
│   ├── blocs/              # BLoC state management
│   │   ├── auth/           # Kimlik doğrulama
│   │   └── analysis/       # Cilt analizi
│   ├── pages/              # Uygulama sayfaları
│   │   ├── auth/           # Giriş/Kayıt sayfaları
│   │   ├── home/           # Ana sayfa
│   │   ├── analysis/       # Analiz sayfası
│   │   └── result/         # Sonuç sayfası
│   └── widgets/            # Yeniden kullanılabilir bileşenler
├── services/               # Servisler
│   ├── injection_container.dart  # Dependency injection
│   └── navigation_service.dart   # Navigasyon yönetimi
└── main.dart               # Uygulama başlangıcı
```

## 📦 Kullanılan Teknolojiler

### State Management

- **flutter_bloc**: State management için
- **equatable**: BLoC state'lerini karşılaştırmak için

### Firebase

- **firebase_core**: Firebase servislerini başlatmak için
- **firebase_auth**: Kullanıcı kimlik doğrulaması
- **cloud_firestore**: Kullanıcı profili ve analiz sonuçları
- **firebase_storage**: Fotoğraf yükleme

### Network & API

- **dio**: Backend API çağrıları
- **image_picker**: Kameradan/galeriden fotoğraf seçme

### Navigation & DI

- **go_router**: Sayfa yönlendirmeleri
- **get_it**: Dependency injection

## 🚀 Kurulum

### 1. Gereksinimler

- Flutter SDK (3.0.0+)
- Dart SDK
- Firebase projesi
- FastAPI backend (analiz için)

### 2. Kurulum Adımları

```bash
# Projeyi klonla
git clone <repository-url>
cd gloassa

# Bağımlılıkları yükle
flutter pub get

# Firebase konfigürasyonunu ekle
# firebase_options.dart dosyasını oluştur ve Firebase konfigürasyonunu ekle

# Uygulamayı çalıştır
flutter run
```

### 3. Firebase Konfigürasyonu

1. Firebase Console'dan yeni proje oluşturun
2. Android/iOS uygulaması ekleyin
3. `firebase_options.dart` dosyasını indirip projeye ekleyin
4. Authentication'ı etkinleştirin (Email/Password)
5. Firestore Database oluşturun
6. Storage bucket'ı etkinleştirin

### 4. Backend API

Analiz işlemi için FastAPI backend gereklidir. Backend şu endpoint'i sağlamalıdır:

```
POST /analyze
{
  "image_url": "string",
  "user_id": "string"
}

Response:
{
  "skin_type": "yagli|kuru|karma|normal",
  "conditions": ["akne", "kizarklik", "leke"],
  "confidence": 0.85,
  "additional_data": {}
}
```

## 📱 Uygulama Akışı

### 1. Kimlik Doğrulama

- Kullanıcı e-posta/şifre ile kayıt olur veya giriş yapar
- Firebase Authentication kullanılır
- Kullanıcı bilgileri Firestore'da saklanır

### 2. Ana Sayfa

- Kullanıcı profil bilgileri gösterilir
- Cilt analizi başlatma butonu
- Geçmiş analizler (gelecek versiyon)

### 3. Cilt Analizi

- Kullanıcı kameradan veya galeriden fotoğraf seçer
- Fotoğraf Firebase Storage'a yüklenir
- Backend API'ye analiz isteği gönderilir
- Sonuç Firestore'da saklanır

### 4. Sonuç Görüntüleme

- Analiz sonuçları görüntülenir
- Cilt tipi ve tespit edilen sorunlar
- Kişiselleştirilmiş öneriler

## 🎨 UI/UX Özellikleri

- **Material Design 3** kullanılır
- Responsive tasarım
- Loading ve error state'leri
- Kullanıcı dostu hata mesajları
- Smooth navigasyon geçişleri

## 🔧 Geliştirme Notları

### BLoC Pattern

- Her feature için ayrı BLoC
- Event-driven architecture
- Immutable state'ler

### Error Handling

- Tüm hata durumları yönetilir
- Kullanıcı dostu hata mesajları
- Network, Firebase ve genel hatalar

### Code Quality

- Clean Architecture prensipleri
- SOLID prensipleri
- Separation of Concerns
- Dependency Injection

## 🚧 Gelecek Özellikler

- [ ] Geçmiş analizler sayfası
- [ ] Profil düzenleme
- [ ] Push notification'lar
- [ ] Offline destek
- [ ] Çoklu dil desteği
- [ ] Dark mode
- [ ] Sosyal medya paylaşımı

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add some amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## 📞 İletişim

Proje hakkında sorularınız için issue açabilirsiniz.
