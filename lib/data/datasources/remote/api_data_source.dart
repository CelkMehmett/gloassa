import 'package:dio/dio.dart';
import '../../models/skin_analysis_model.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/skin_analysis.dart';

abstract class ApiDataSource {
  Future<SkinAnalysisModel> analyzeImage({
    required String imageUrl,
    required String userId,
  });
}

class ApiDataSourceImpl implements ApiDataSource {
  final Dio dio;

  ApiDataSourceImpl({required this.dio});

  @override
  Future<SkinAnalysisModel> analyzeImage({
    required String imageUrl,
    required String userId,
  }) async {
    try {
      final response = await dio.post(
        '${AppConstants.baseApiUrl}${AppConstants.analyzeEndpoint}',
        data: {
          'image_url': imageUrl,
          'user_id': userId,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        
        // API'den gelen response'u SkinAnalysisModel'e dönüştür
        return SkinAnalysisModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          imageUrl: imageUrl,
          skinType: _mapSkinType(data['skin_type'] as String),
          conditions: _mapConditions(data['conditions'] as List),
          confidence: (data['confidence'] as num?)?.toDouble() ?? 0.8,
          additionalData: data['additional_data'] as Map<String, dynamic>?,
          analyzedAt: DateTime.now(),
        );
      } else {
        throw ServerException('API hatası: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException('Bağlantı zaman aşımı');
      } else if (e.type == DioExceptionType.connectionError) {
        throw NetworkException('İnternet bağlantısı hatası');
      } else {
        throw ServerException('Sunucu hatası: ${e.message}');
      }
    } catch (e) {
      throw ServerException('Analiz sırasında hata oluştu: $e');
    }
  }

  SkinType _mapSkinType(String skinType) {
    switch (skinType.toLowerCase()) {
      case 'oily':
      case 'yagli':
        return SkinType.yagli;
      case 'dry':
      case 'kuru':
        return SkinType.kuru;
      case 'combination':
      case 'karma':
        return SkinType.karma;
      case 'normal':
        return SkinType.normal;
      default:
        return SkinType.normal;
    }
  }

  List<SkinCondition> _mapConditions(List conditions) {
    return conditions.map((condition) {
      switch (condition.toString().toLowerCase()) {
        case 'acne':
        case 'akne':
          return SkinCondition.akne;
        case 'redness':
        case 'kizarklik':
          return SkinCondition.kizarklik;
        case 'spots':
        case 'leke':
          return SkinCondition.leke;
        case 'healing_issues':
        case 'iyaslasmaproblemi':
          return SkinCondition.iyaslasmaProblem;
        default:
          return SkinCondition.yok;
      }
    }).toList();
  }
}