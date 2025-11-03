import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class AnalysisEvent extends Equatable {
  const AnalysisEvent();

  @override
  List<Object?> get props => [];
}

class AnalysisPickImageEvent extends AnalysisEvent {
  final bool fromCamera;

  const AnalysisPickImageEvent({required this.fromCamera});

  @override
  List<Object?> get props => [fromCamera];
}

class AnalysisStartEvent extends AnalysisEvent {
  final File imageFile;
  final String userId;

  const AnalysisStartEvent({
    required this.imageFile,
    required this.userId,
  });

  @override
  List<Object?> get props => [imageFile, userId];
}

class AnalysisResetEvent extends AnalysisEvent {
  const AnalysisResetEvent();
}