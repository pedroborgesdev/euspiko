// lib/features/auth/bloc/auth_flow_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

/// Qual tela está ativa
enum AuthFlowPage { login, register, codeVerification }

/// Estado
class AuthFlowState extends Equatable {
  final AuthFlowPage currentPage;
  const AuthFlowState(this.currentPage);

  @override
  List<Object?> get props => [currentPage];
}

/// Eventos
abstract class AuthFlowEvent extends Equatable {
  const AuthFlowEvent();
  @override
  List<Object?> get props => [];
}

class ChangeAuthPage extends AuthFlowEvent {
  final AuthFlowPage page;
  const ChangeAuthPage(this.page);

  @override
  List<Object?> get props => [page];
}

/// Bloc
class AuthFlowBloc extends Bloc<AuthFlowEvent, AuthFlowState> {
  AuthFlowBloc() : super(const AuthFlowState(AuthFlowPage.login)) {
    on<ChangeAuthPage>((event, emit) {
      emit(AuthFlowState(event.page));
    });
  }
}
