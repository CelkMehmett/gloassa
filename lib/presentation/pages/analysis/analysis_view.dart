import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/analysis/analysis_bloc.dart';
import '../../blocs/analysis/analysis_event.dart';
import '../../blocs/analysis/analysis_state.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';

class AnalysisView extends StatelessWidget {
  const AnalysisView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cilt Analizi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: BlocListener<AnalysisBloc, AnalysisState>(
        listener: (context, state) {
          if (state is AnalysisLoaded) {
            // Analiz tamamlandığında result sayfasına git
            context.go('/result');
          } else if (state is AnalysisError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        child: BlocBuilder<AnalysisBloc, AnalysisState>(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Başlık ve açıklama
                  const Text(
                    'Cilt Analizi',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Yüzünüzün fotoğrafını çekerek cilt tipinizi ve sorunlarınızı analiz edelim',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  
                  // Durum bazlı görünüm
                  Expanded(
                    child: _buildStateContent(context, state),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStateContent(BuildContext context, AnalysisState state) {
    if (state is AnalysisInitial) {
      return _buildInitialContent(context);
    } else if (state is ImagePicking) {
      return _buildLoadingContent('Fotoğraf seçiliyor...');
    } else if (state is ImagePicked) {
      return _buildImagePickedContent(context, state.imageFile);
    } else if (state is Uploading) {
      return _buildUploadingContent(state.imageFile);
    } else if (state is Analyzing) {
      return _buildAnalyzingContent(state.imageFile);
    } else if (state is AnalysisError) {
      return _buildErrorContent(context, state.message);
    }
    
    return _buildInitialContent(context);
  }

  Widget _buildInitialContent(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300, width: 2),
          ),
          child: Column(
            children: [
              Icon(
                Icons.add_a_photo,
                size: 64,
                color: Colors.grey.shade600,
              ),
              const SizedBox(height: 16),
              const Text(
                'Fotoğraf Ekleyin',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Analiz için yüzünüzün net bir fotoğrafını çekin',
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        
        // Fotoğraf seçme butonları
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _pickImage(context, fromCamera: true),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Kamera'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(context, fromCamera: false),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galeri'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // İpuçları
        _buildTips(),
      ],
    );
  }

  Widget _buildImagePickedContent(BuildContext context, File imageFile) {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                imageFile,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        Expanded(
          child: Column(
            children: [
              const Text(
                'Fotoğraf seçildi!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Analizi başlatmak için butona basın',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _resetAnalysis(context),
                      child: const Text('Yeni Fotoğraf'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () => _startAnalysis(context, imageFile),
                      child: const Text('Analizi Başlat'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadingContent(File imageFile) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              imageFile,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
        ),
        const SizedBox(height: 32),
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        const Text(
          'Fotoğraf yükleniyor...',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const Text(
          'Lütfen bekleyin',
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildAnalyzingContent(File imageFile) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              imageFile,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
        ),
        const SizedBox(height: 32),
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        const Text(
          'AI analiz yapıyor...',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const Text(
          'Bu işlem birkaç saniye sürebilir',
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildLoadingContent(String message) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(
          message,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildErrorContent(BuildContext context, String message) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.error_outline,
          size: 64,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(height: 16),
        Text(
          'Hata Oluştu',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: const TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => _resetAnalysis(context),
          child: const Text('Tekrar Dene'),
        ),
      ],
    );
  }

  Widget _buildTips() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Text(
                'İpuçları',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '• İyi aydınlatılmış bir ortamda fotoğraf çekin\n'
            '• Yüzünüzün tamamını dahil edin\n'
            '• Makyajsız ve temiz cilt tercih edin\n'
            '• Fotoğraf net ve bulanık olmamalı',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _pickImage(BuildContext context, {required bool fromCamera}) {
    context.read<AnalysisBloc>().add(
          AnalysisPickImageEvent(fromCamera: fromCamera),
        );
  }

  void _startAnalysis(BuildContext context, File imageFile) {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<AnalysisBloc>().add(
            AnalysisStartEvent(
              imageFile: imageFile,
              userId: authState.user.id,
            ),
          );
    }
  }

  void _resetAnalysis(BuildContext context) {
    context.read<AnalysisBloc>().add(const AnalysisResetEvent());
  }
}