import '../../domain/entities/skin_analysis.dart';

class SkinAnalysisModel extends SkinAnalysis {
  const SkinAnalysisModel({
    required super.id,
    required super.userId,
    required super.imageUrl,
    required super.skinType,
    required super.conditions,
    required super.confidence,
    super.additionalData,
    required super.analyzedAt,
  });

  factory SkinAnalysisModel.fromJson(Map<String, dynamic> json) {
    return SkinAnalysisModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      imageUrl: json['imageUrl'] as String,
      skinType: _skinTypeFromString(json['skinType'] as String),
      conditions: (json['conditions'] as List)
          .map((condition) => _skinConditionFromString(condition as String))
          .toList(),
      confidence: (json['confidence'] as num).toDouble(),
      additionalData: json['additionalData'] as Map<String, dynamic>?,
      analyzedAt: DateTime.parse(json['analyzedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'imageUrl': imageUrl,
      'skinType': _skinTypeToString(skinType),
      'conditions': conditions.map(_skinConditionToString).toList(),
      'confidence': confidence,
      'additionalData': additionalData,
      'analyzedAt': analyzedAt.toIso8601String(),
    };
  }

  factory SkinAnalysisModel.fromEntity(SkinAnalysis analysis) {
    return SkinAnalysisModel(
      id: analysis.id,
      userId: analysis.userId,
      imageUrl: analysis.imageUrl,
      skinType: analysis.skinType,
      conditions: analysis.conditions,
      confidence: analysis.confidence,
      additionalData: analysis.additionalData,
      analyzedAt: analysis.analyzedAt,
    );
  }

  static SkinType _skinTypeFromString(String type) {
    switch (type.toLowerCase()) {
      case 'yagli':
        return SkinType.yagli;
      case 'kuru':
        return SkinType.kuru;
      case 'karma':
        return SkinType.karma;
      case 'normal':
        return SkinType.normal;
      default:
        return SkinType.normal;
    }
  }

  static String _skinTypeToString(SkinType type) {
    switch (type) {
      case SkinType.yagli:
        return 'yagli';
      case SkinType.kuru:
        return 'kuru';
      case SkinType.karma:
        return 'karma';
      case SkinType.normal:
        return 'normal';
    }
  }

  static SkinCondition _skinConditionFromString(String condition) {
    switch (condition.toLowerCase()) {
      case 'akne':
        return SkinCondition.akne;
      case 'kizarklik':
        return SkinCondition.kizarklik;
      case 'leke':
        return SkinCondition.leke;
      case 'iyaslasmaproblemi':
        return SkinCondition.iyaslasmaProblem;
      default:
        return SkinCondition.yok;
    }
  }

  static String _skinConditionToString(SkinCondition condition) {
    switch (condition) {
      case SkinCondition.akne:
        return 'akne';
      case SkinCondition.kizarklik:
        return 'kizarklik';
      case SkinCondition.leke:
        return 'leke';
      case SkinCondition.iyaslasmaProblem:
        return 'iyaslasmaproblemi';
      case SkinCondition.yok:
        return 'yok';
    }
  }
}