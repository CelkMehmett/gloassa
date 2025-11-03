import 'dart:io';
import '../entities/user.dart';
import '../entities/skin_analysis.dart';
import '../../core/errors/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, User>> signUpWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> signOut();

  Future<Either<Failure, User?>> getCurrentUser();

  Stream<User?> get authStateChanges;
}

abstract class SkinAnalysisRepository {
  Future<Either<Failure, String>> uploadImage(File imageFile);

  Future<Either<Failure, SkinAnalysis>> analyzeImage({
    required String imageUrl,
    required String userId,
  });

  Future<Either<Failure, void>> saveAnalysisResult(SkinAnalysis analysis);

  Future<Either<Failure, List<SkinAnalysis>>> getUserAnalysisHistory(String userId);

  Future<Either<Failure, SkinAnalysis?>> getAnalysisById(String analysisId);
}

// Helper class for Either type (Result pattern)
abstract class Either<L, R> {
  const Either();

  T fold<T>(T Function(L l) ifLeft, T Function(R r) ifRight);

  bool get isLeft;
  bool get isRight;
}

class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);

  @override
  T fold<T>(T Function(L l) ifLeft, T Function(R r) ifRight) => ifLeft(value);

  @override
  bool get isLeft => true;

  @override
  bool get isRight => false;
}

class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);

  @override
  T fold<T>(T Function(L l) ifLeft, T Function(R r) ifRight) => ifRight(value);

  @override
  bool get isLeft => false;

  @override
  bool get isRight => true;
}