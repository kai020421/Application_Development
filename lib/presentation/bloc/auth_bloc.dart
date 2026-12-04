import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mock_exam/domain/repositories/lost_found_respository.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent { const AuthStarted(); }
class _AuthUserChanged extends AuthEvent {
  final String? uid;
  const _AuthUserChanged(this.uid);
  @override
  List<Object?> get props => [uid];
}
class AuthSubmitted extends AuthEvent {
  final String email, password;
  final bool isSignUp;
  const AuthSubmitted({required this.email, required this.password, required this.isSignUp});
  @override
  List<Object?> get props => [email, password, isSignUp];
}
class AuthSignedOut extends AuthEvent { const AuthSignedOut(); }

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  final AuthStatus status;
  final String? userId;
  final bool busy;
  final String? error;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.userId,
    this.busy = false,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? userId,
    bool clearUid = false,
    bool? busy,
    String? error,
    bool clearError = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        userId: clearUid ? null : (userId ?? this.userId),
        busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [status, userId, busy, error];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;
  StreamSubscription<String?>? _sub;

  AuthBloc(this._repo) : super(const AuthState()) {
    on<AuthStarted>((_, _) {
      _sub?.cancel();
      _sub = _repo.authStateChanges().listen((uid) => add(_AuthUserChanged(uid)));
    });
    on<_AuthUserChanged>((e, emit) => emit(e.uid != null
        ? state.copyWith(status: AuthStatus.authenticated, userId: e.uid, clearError: true)
        : state.copyWith(status: AuthStatus.unauthenticated, clearUid: true)));
    on<AuthSubmitted>((e, emit) async {
      emit(state.copyWith(busy: true, clearError: true));
      try {
        if (e.isSignUp) {
          await _repo.signUp(e.email, e.password);
        } else {
          await _repo.signIn(e.email, e.password);
        }
        emit(state.copyWith(busy: false));
      } catch (err) {
        emit(state.copyWith(busy: false, error: err.toString()));
      }
    });
    on<AuthSignedOut>((_, _) async => _repo.signOut());
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}