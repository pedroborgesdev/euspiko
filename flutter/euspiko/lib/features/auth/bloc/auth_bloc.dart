import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/auth_service.dart';

/// Eventos
abstract class AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;

  AuthLoginRequested(this.username, this.password);
}

class AuthRegisterRequested extends AuthEvent {
  final String username;
  final String email;
  final String password;

  AuthRegisterRequested(this.username, this.email, this.password);
}


/// Estados
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

class AuthSuccess extends AuthState {}

/// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService authService;

  AuthBloc(this.authService) : super(AuthInitial()) {
    on<AuthLoginRequested>((event, emit) async {
      emit(AuthLoading());

      final success = await authService.login(event.username, event.password);

      if (success) {
        emit(AuthSuccess());
      } else {
        emit(AuthFailure("Credenciais inválidas"));
      }
    });

    on<AuthRegisterRequested>((event, emit) async {
      emit(AuthLoading());

      final success = await authService.register(event.username, event.password);

      if (success) {
        emit(AuthSuccess());
      } else {
        emit(AuthFailure("Credenciais inválidas"));
      }
    });
  }
}
