import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<User?>? _authStateSubscription;

  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthPasswordResetRequested>(_onAuthPasswordResetRequested);
    on<AuthUserProfileRequested>(_onAuthUserProfileRequested);
    on<AuthUpdateProfileRequested>(_onAuthUpdateProfileRequested);

    // Listen to auth state changes
    _authStateSubscription = _authRepository.authStateChanges.listen((
      User? user,
    ) {
      if (user != null) {
        add(AuthUserProfileRequested(userId: user.uid));
      } else {
        emit(const AuthUnauthenticated());
      }
    });
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final user = _authRepository.currentUser;
    if (user != null) {
      add(AuthUserProfileRequested(userId: user.uid));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      // The auth state listener will handle the authenticated state
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<void> _onAuthRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.createUserWithEmailAndPassword(
        email: event.email,
        password: event.password,
        name: event.name,
        userType: event.userType,
      );

      emit(const AuthSuccess(message: 'Registration successful!'));
      // The auth state listener will handle the authenticated state
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.signOut();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<void> _onAuthPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.sendPasswordResetEmail(event.email);
      emit(
        const PasswordResetSent(
          message: 'Password reset email sent successfully!',
        ),
      );
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<void> _onAuthUserProfileRequested(
    AuthUserProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final userProfile = await _authRepository.getUserProfile(event.userId);
      if (userProfile != null) {
        emit(AuthAuthenticated(user: userProfile));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<void> _onAuthUpdateProfileRequested(
    AuthUpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.updateUserProfile(
        userId: event.user.id,
        data: event.user.toMap(),
      );
      emit(const AuthProfileUpdated(message: 'Profile updated successfully!'));

      // Update the current authenticated state with the new user data
      emit(AuthAuthenticated(user: event.user));
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
