import 'dart:io';
import '../../domain/entities/skin_analysis.dart';
import '../../domain/repositories/repositories.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/exceptions.dart';
import '../datasources/firebase/firebase_storage_data_source.dart';
import '../datasources/remote/api_data_source.dart';
import '../models/skin_analysis_model.dart';

class SkinAnalysisRepositoryImpl implements SkinAnalysisRepository {
  final FirebaseStorageDataSource firebaseStorageDataSource;
  final ApiDataSource apiDataSource;

  SkinAnalysisRepositoryImpl({
    required this.firebaseStorageDataSource,
    required this.apiDataSource,
  });

  @override
  Future<Either<Failure, String>> uploadImage(File imageFile) async {
    try {
      // userId geçici olarak boş string, gerçek implementasyonda mevcut kullanıcıdan alınacak
      final imageUrl = await firebaseStorageDataSource.uploadImage(imageFile, '');
      return Right(imageUrl);
    } on AppFirebaseException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(FirebaseFailure('Resim yüklenirken hata oluştu: $e'));
    }
  }

  @override
  Future<Either<Failure, SkinAnalysis>> analyzeImage({
    required String imageUrl,
    required String userId,
  }) async {
    try {
      final analysisModel = await apiDataSource.analyzeImage(
        imageUrl: imageUrl,
        userId: userId,
      );
      return Right(analysisModel);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Analiz sırasında hata oluştu: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveAnalysisResult(SkinAnalysis analysis) async {
    try {
      final analysisModel = SkinAnalysisModel.fromEntity(analysis);
      await firebaseStorageDataSource.saveAnalysisResult(analysisModel);
      return const Right(null);
    } on AppFirebaseException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(FirebaseFailure('Analiz sonucu kaydedilirken hata oluştu: $e'));
    }
  }

  @override
  Future<Either<Failure, List<SkinAnalysis>>> getUserAnalysisHistory(String userId) async {
    try {
      final analysisModels = await firebaseStorageDataSource.getUserAnalysisHistory(userId);
      final analyses = analysisModels.cast<SkinAnalysis>();
      return Right(analyses);
    } on AppFirebaseException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(FirebaseFailure('Analiz geçmişi alınırken hata oluştu: $e'));
    }
  }

  @override
  Future<Either<Failure, SkinAnalysis?>> getAnalysisById(String analysisId) async {
    try {
      final analysisModel = await firebaseStorageDataSource.getAnalysisById(analysisId);
      return Right(analysisModel);
    } on AppFirebaseException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(FirebaseFailure('Analiz alınırken hata oluştu: $e'));
    }
  }
}