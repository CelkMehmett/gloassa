import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

// Domain
import '../domain/repositories/repositories.dart';
import '../domain/usecases/sign_in_with_email_and_password.dart';
import '../domain/usecases/sign_up_with_email_and_password.dart';
import '../domain/usecases/sign_out.dart';
import '../domain/usecases/analyze_skin_image.dart';
import '../domain/usecases/get_user_analysis_history.dart';

// Data
import '../data/datasources/firebase/firebase_auth_data_source.dart';
import '../data/datasources/firebase/firebase_storage_data_source.dart';
import '../data/datasources/remote/api_data_source.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/skin_analysis_repository_impl.dart';

// Presentation
import '../presentation/blocs/auth/auth_bloc.dart';
import '../presentation/blocs/analysis/analysis_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Blocs
  sl.registerFactory(
    () => AuthBloc(
      signInWithEmailAndPassword: sl(),
      signUpWithEmailAndPassword: sl(),
      signOut: sl(),
      authRepository: sl(),
    ),
  );

  sl.registerFactory(
    () => AnalysisBloc(
      analyzeSkinImage: sl(),
    ),
  );

  //! Use cases
  sl.registerLazySingleton(() => SignInWithEmailAndPassword(sl()));
  sl.registerLazySingleton(() => SignUpWithEmailAndPassword(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => AnalyzeSkinImage(sl()));
  sl.registerLazySingleton(() => GetUserAnalysisHistory(sl()));

  //! Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      firebaseAuthDataSource: sl(),
    ),
  );

  sl.registerLazySingleton<SkinAnalysisRepository>(
    () => SkinAnalysisRepositoryImpl(
      firebaseStorageDataSource: sl(),
      apiDataSource: sl(),
    ),
  );

  //! Data sources
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSourceImpl(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  sl.registerLazySingleton<FirebaseStorageDataSource>(
    () => FirebaseStorageDataSourceImpl(
      storage: sl(),
      firestore: sl(),
    ),
  );

  sl.registerLazySingleton<ApiDataSource>(
    () => ApiDataSourceImpl(
      dio: sl(),
    ),
  );

  //! External
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);

  // Dio
  sl.registerLazySingleton(() {
    final dio = Dio();
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.options.sendTimeout = const Duration(seconds: 30);
    
    // Interceptors eklenebilir
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false,
      ),
    );
    
    return dio;
  });
}