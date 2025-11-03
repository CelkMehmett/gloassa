import 'dart:io';
import '../entities/skin_analysis.dart';
import '../repositories/repositories.dart';
import '../../core/errors/failures.dart';

class AnalyzeSkinImage {
  final SkinAnalysisRepository repository;

  AnalyzeSkinImage(this.repository);

  Future<Either<Failure, SkinAnalysis>> call({
    required File imageFile,
    required String userId,
  }) async {
    // Önce resmi yükle
    final uploadResult = await repository.uploadImage(imageFile);
    
    if (uploadResult is Left) {
      return Left((uploadResult as Left).value);
    }
    
    final imageUrl = (uploadResult as Right).value;
    
    // Sonra analiz et
    final analysisResult = await repository.analyzeImage(
      imageUrl: imageUrl,
      userId: userId,
    );
    
    if (analysisResult is Left) {
      return Left((analysisResult as Left).value);
    }
    
    final analysis = (analysisResult as Right).value;
    
    // Son olarak sonucu kaydet
    final saveResult = await repository.saveAnalysisResult(analysis);
    
    if (saveResult is Left) {
      return Left((saveResult as Left).value);
    }
    
    return Right(analysis);
  }
}