import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/skin_analysis.dart';

abstract class AnalysisState extends Equatable {
  const AnalysisState();

  @override
  List<Object?> get props => [];
}

class AnalysisInitial extends AnalysisState {
  const AnalysisInitial();
}

class ImagePicking extends AnalysisState {
  const ImagePicking();
}

class ImagePicked extends AnalysisState {
  final File imageFile;

  const ImagePicked(this.imageFile);

  @override
  List<Object?> get props => [imageFile];
}

class Uploading extends AnalysisState {
  final File imageFile;

  const Uploading(this.imageFile);

  @override
  List<Object?> get props => [imageFile];
}

class Analyzing extends AnalysisState {
  final File imageFile;
  final String imageUrl;

  const Analyzing({
    required this.imageFile,
    required this.imageUrl,
  });

  @override
  List<Object?> get props => [imageFile, imageUrl];
}

class AnalysisLoaded extends AnalysisState {
  final SkinAnalysis analysis;

  const AnalysisLoaded(this.analysis);

  @override
  List<Object?> get props => [analysis];
}

class AnalysisError extends AnalysisState {
  final String message;

  const AnalysisError(this.message);

  @override
  List<Object?> get props => [message];
}