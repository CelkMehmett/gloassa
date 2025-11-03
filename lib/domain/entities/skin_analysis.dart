import 'package:equatable/equatable.dart';

enum SkinType { yagli, kuru, karma, normal }

enum SkinCondition { akne, kizarklik, leke, iyaslasmaProblem, yok }

class SkinAnalysis extends Equatable {
  final String id;
  final String userId;
  final String imageUrl;
  final SkinType skinType;
  final List<SkinCondition> conditions;
  final double confidence;
  final Map<String, dynamic>? additionalData;
  final DateTime analyzedAt;

  const SkinAnalysis({
    required this.id,
    required this.userId,
    required this.imageUrl,
    required this.skinType,
    required this.conditions,
    required this.confidence,
    this.additionalData,
    required this.analyzedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        imageUrl,
        skinType,
        conditions,
        confidence,
        additionalData,
        analyzedAt,
      ];

  SkinAnalysis copyWith({
    String? id,
    String? userId,
    String? imageUrl,
    SkinType? skinType,
    List<SkinCondition>? conditions,
    double? confidence,
    Map<String, dynamic>? additionalData,
    DateTime? analyzedAt,
  }) {
    return SkinAnalysis(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imageUrl: imageUrl ?? this.imageUrl,
      skinType: skinType ?? this.skinType,
      conditions: conditions ?? this.conditions,
      confidence: confidence ?? this.confidence,
      additionalData: additionalData ?? this.additionalData,
      analyzedAt: analyzedAt ?? this.analyzedAt,
    );
  }

  String get skinTypeDisplayName {
    switch (skinType) {
      case SkinType.yagli:
        return 'Yağlı';
      case SkinType.kuru:
        return 'Kuru';
      case SkinType.karma:
        return 'Karma';
      case SkinType.normal:
        return 'Normal';
    }
  }

  List<String> get conditionDisplayNames {
    return conditions.map((condition) {
      switch (condition) {
        case SkinCondition.akne:
          return 'Akne';
        case SkinCondition.kizarklik:
          return 'Kızarıklık';
        case SkinCondition.leke:
          return 'Leke';
        case SkinCondition.iyaslasmaProblem:
          return 'İyileşme Problemi';
        case SkinCondition.yok:
          return 'Sorun Yok';
      }
    }).toList();
  }
}