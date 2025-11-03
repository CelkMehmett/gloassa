import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/sign_in_with_email_and_password.dart';
import '../../../domain/usecases/sign_up_with_email_and_password.dart';
import '../../../domain/usecases/sign_out.dart';
import '../../../domain/repositories/repositories.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmailAndPassword signInWithEmailAndPassword;
  final SignUpWithEmailAndPassword signUpWithEmailAndPassword;
  final SignOut signOut;
  final AuthRepository authRepository;
  
  late StreamSubscription _authStateSubscription;

  AuthBloc({
    required this.signInWithEmailAndPassword,
    required this.signUpWithEmailAndPassword,
    required this.signOut,
    required this.authRepository,
  }) : super(const AuthInitial()) {
    on<AuthCheckStatusEvent>(_onAuthCheckStatus);
    on<AuthLoginEvent>(_onAuthLogin);
    on<AuthRegisterEvent>(_onAuthRegister);
    on<AuthLogoutEvent>(_onAuthLogout);
    on<AuthUpdatedEvent>(_onAuthUpdated);

    // Auth state değişikliklerini dinle ve event olarak dispatch et
    _authStateSubscription = authRepository.authStateChanges.listen((user) {
      add(AuthUpdatedEvent(user));
    });

    // Başlangıçta mevcut kullanıcıyı kontrol et
    add(const AuthCheckStatusEvent());
  }

  Future<void> _onAuthCheckStatus(
    AuthCheckStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    
    final result = await authRepository.getCurrentUser();
    
    result.fold(
      (failure) => emit(const UnAuthenticated()),
      (user) {
        if (user != null) {
          emit(Authenticated(user));
        } else {
          emit(const UnAuthenticated());
        }
      },
    );
  }

  Future<void> _onAuthUpdated(
    AuthUpdatedEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (event.user != null) {
      emit(Authenticated(event.user!));
    } else {
      emit(const UnAuthenticated());
    }
  }

  Future<void> _onAuthLogin(
    AuthLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    
    final result = await signInWithEmailAndPassword(
      email: event.email,
      password: event.password,
    );
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onAuthRegister(
    AuthRegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    
    final result = await signUpWithEmailAndPassword(
      email: event.email,
      password: event.password,
    );
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onAuthLogout(
    AuthLogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    
    final result = await signOut();
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const UnAuthenticated()),
    );
  }

  @override
  Future<void> close() {
    _authStateSubscription.cancel();
    return super.close();
  }
}