import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/analysis/analysis_bloc.dart';
import '../../blocs/analysis/analysis_state.dart';
import '../../blocs/analysis/analysis_event.dart';

class ResultView extends StatelessWidget {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz Sonucu'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.read<AnalysisBloc>().add(const AnalysisResetEvent());
            context.go('/home');
          },
        ),
      ),
      body: BlocBuilder<AnalysisBloc, AnalysisState>(
        builder: (context, state) {
          if (state is AnalysisLoaded) {
            final analysis = state.analysis;
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Başarı mesajı
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green.shade600),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Analiz başarıyla tamamlandı!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Analiz edilen fotoğraf
                  Container(
                    width: double.infinity,
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        analysis.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                size: 64,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator());
                        },
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Sonuçlar başlığı
                  const Text(
                    'Analiz Sonuçları',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Cilt tipi kartı
                  _buildResultCard(
                    title: 'Cilt Tipi',
                    value: analysis.skinTypeDisplayName,
                    icon: Icons.face,
                    color: Colors.blue,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Cilt durumu kartı
                  _buildResultCard(
                    title: 'Tespit Edilen Durumlar',
                    value: analysis.conditionDisplayNames.isNotEmpty
                        ? analysis.conditionDisplayNames.join(', ')
                        : 'Herhangi bir sorun tespit edilmedi',
                    icon: Icons.health_and_safety,
                    color: analysis.conditionDisplayNames.any((c) => c != 'Sorun Yok')
                        ? Colors.orange
                        : Colors.green,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Güven oranı kartı
                  _buildResultCard(
                    title: 'Güven Oranı',
                    value: '${(analysis.confidence * 100).toStringAsFixed(1)}%',
                    icon: Icons.analytics,
                    color: analysis.confidence > 0.8 ? Colors.green : Colors.orange,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Öneriler
                  _buildRecommendations(analysis.skinTypeDisplayName),
                  
                  const SizedBox(height: 24),
                  
                  // Alt butonlar
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            context.read<AnalysisBloc>().add(const AnalysisResetEvent());
                            context.go('/analysis');
                          },
                          child: const Text('Yeni Analiz Yap'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            context.read<AnalysisBloc>().add(const AnalysisResetEvent());
                            context.go('/home');
                          },
                          child: const Text('Ana Sayfaya Dön'),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Uyarı
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber, color: Colors.amber.shade700),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Bu analiz sadece bilgilendirme amaçlıdır. Ciddi cilt problemleri için mutlaka bir dermatolog ile görüşün.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          
          // Eğer analiz sonucu yoksa ana sayfaya yönlendir
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.go('/home');
          });
          
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }

  Widget _buildResultCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                color: color.withAlpha((0.1 * 255).toInt()),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendations(String skinType) {
    List<String> recommendations = [];
    
    switch (skinType) {
      case 'Yağlı':
        recommendations = [
          'Yağlı ciltler için oil-free ürünler kullanın',
          'Günlük temizlik rutinine özen gösterin',
          'Salisilik asit içeren ürünler faydalı olabilir',
          'Aşırı yıkamaktan kaçının',
        ];
        break;
      case 'Kuru':
        recommendations = [
          'Nemlendirici kullanımını artırın',
          'Hyaluronik asit içeren ürünler tercih edin',
          'Sıcak su ile yıkamaktan kaçının',
          'Güneş koruması kullanmayı ihmal etmeyin',
        ];
        break;
      case 'Karma':
        recommendations = [
          'T-bölgesi için farklı ürünler kullanın',
          'Dengeli temizlik ürünleri tercih edin',
          'Bölgesel bakım rutini uygulayın',
          'Aşırı kurutmaktan kaçının',
        ];
        break;
      default:
        recommendations = [
          'Mevcut cilt bakım rutininizi sürdürün',
          'Güneş koruması kullanmayı ihmal etmeyin',
          'Düzenli nemlendiricin kullanımını sürdürün',
          'Cilt değişiklikleri için takip edin',
        ];
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.orange.shade600),
                const SizedBox(width: 8),
                const Text(
                  'Öneriler',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...recommendations.map((recommendation) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontSize: 16)),
                  Expanded(
                    child: Text(
                      recommendation,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}