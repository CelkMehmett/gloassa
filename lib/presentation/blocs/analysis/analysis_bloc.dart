import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/analyze_skin_image.dart';
import '../../../core/utils/image_utils.dart';
import 'analysis_event.dart';
import 'analysis_state.dart';

class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  final AnalyzeSkinImage analyzeSkinImage;

  AnalysisBloc({
    required this.analyzeSkinImage,
  }) : super(const AnalysisInitial()) {
    on<AnalysisPickImageEvent>(_onPickImage);
    on<AnalysisStartEvent>(_onStartAnalysis);
    on<AnalysisResetEvent>(_onReset);
  }

  Future<void> _onPickImage(
    AnalysisPickImageEvent event,
    Emitter<AnalysisState> emit,
  ) async {
    emit(const ImagePicking());

    try {
      File? imageFile;
      
      if (event.fromCamera) {
        imageFile = await ImageUtils.pickImageFromCamera();
      } else {
        imageFile = await ImageUtils.pickImageFromGallery();
      }

      if (imageFile != null) {
        emit(ImagePicked(imageFile));
      } else {
        emit(const AnalysisInitial());
      }
    } catch (e) {
      emit(AnalysisError('Fotoğraf seçilirken hata oluştu: $e'));
    }
  }

  Future<void> _onStartAnalysis(
    AnalysisStartEvent event,
    Emitter<AnalysisState> emit,
  ) async {
    emit(Uploading(event.imageFile));

    final result = await analyzeSkinImage(
      imageFile: event.imageFile,
      userId: event.userId,
    );

    result.fold(
      (failure) => emit(AnalysisError(failure.message)),
      (analysis) => emit(AnalysisLoaded(analysis)),
    );
  }

  Future<void> _onReset(
    AnalysisResetEvent event,
    Emitter<AnalysisState> emit,
  ) async {
    emit(const AnalysisInitial());
  }
}