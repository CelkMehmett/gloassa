import '../entities/skin_analysis.dart';
import '../repositories/repositories.dart';
import '../../core/errors/failures.dart';

class GetUserAnalysisHistory {
  final SkinAnalysisRepository repository;

  GetUserAnalysisHistory(this.repository);

  Future<Either<Failure, List<SkinAnalysis>>> call(String userId) async {
    return await repository.getUserAnalysisHistory(userId);
  }
}