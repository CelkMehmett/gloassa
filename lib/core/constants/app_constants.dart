class AppConstants {
  // API Endpoints
  static const String baseApiUrl = 'https://api.example.com';
  static const String analyzeEndpoint = '/analyze';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String analysisCollection = 'skin_analysis';
  
  // Image Settings
  static const double maxImageWidth = 1024;
  static const double maxImageHeight = 1024;
  static const int imageQuality = 85;
  
  // App Strings
  static const String appName = 'Gloassa';
  static const String appDescription = 'AI Cilt Analizi Uygulaması';
  
  // Error Messages
  static const String networkError = 'İnternet bağlantısı hatası';
  static const String serverError = 'Sunucu hatası';
  static const String authError = 'Kimlik doğrulama hatası';
  static const String imagePickError = 'Fotoğraf seçme hatası';
  
  // Success Messages
  static const String loginSuccess = 'Başarıyla giriş yapıldı';
  static const String registerSuccess = 'Hesap başarıyla oluşturuldu';
  static const String analysisSuccess = 'Analiz tamamlandı';
}