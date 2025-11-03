import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/skin_analysis_model.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/constants/app_constants.dart';

abstract class FirebaseStorageDataSource {
  Future<String> uploadImage(File imageFile, String userId);
  Future<void> saveAnalysisResult(SkinAnalysisModel analysis);
  Future<List<SkinAnalysisModel>> getUserAnalysisHistory(String userId);
  Future<SkinAnalysisModel?> getAnalysisById(String analysisId);
}

class FirebaseStorageDataSourceImpl implements FirebaseStorageDataSource {
  final FirebaseStorage storage;
  final FirebaseFirestore firestore;

  FirebaseStorageDataSourceImpl({
    required this.storage,
    required this.firestore,
  });

  @override
  Future<String> uploadImage(File imageFile, String userId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${userId}.jpg';
      final ref = storage.ref().child('skin_images').child(fileName);
      
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw AppFirebaseException('Resim yüklenirken hata oluştu: $e');
    }
  }

  @override
  Future<void> saveAnalysisResult(SkinAnalysisModel analysis) async {
    try {
      await firestore
          .collection(AppConstants.analysisCollection)
          .doc(analysis.id)
          .set(analysis.toJson());
    } catch (e) {
      throw AppFirebaseException('Analiz sonucu kaydedilirken hata oluştu: $e');
    }
  }

  @override
  Future<List<SkinAnalysisModel>> getUserAnalysisHistory(String userId) async {
    try {
      final querySnapshot = await firestore
          .collection(AppConstants.analysisCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('analyzedAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SkinAnalysisModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw AppFirebaseException('Analiz geçmişi alınırken hata oluştu: $e');
    }
  }

  @override
  Future<SkinAnalysisModel?> getAnalysisById(String analysisId) async {
    try {
      final doc = await firestore
          .collection(AppConstants.analysisCollection)
          .doc(analysisId)
          .get();

      if (!doc.exists) return null;

      return SkinAnalysisModel.fromJson(doc.data()!);
    } catch (e) {
      throw AppFirebaseException('Analiz alınırken hata oluştu: $e');
    }
  }
}