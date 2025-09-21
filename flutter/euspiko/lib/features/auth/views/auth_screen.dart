import 'package:euspiko/core/widgets/switcher_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_flow_bloc.dart';
import 'login_page.dart';
import 'register_page.dart';
import 'verification_page.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthFlowBloc(),
      child: const AuthFlow(),
    );
  }
}

class AuthFlow extends StatelessWidget {
  const AuthFlow({super.key});

  Widget _getPage(AuthFlowPage page) {
    switch (page) {
      case AuthFlowPage.login:
        return const LoginPage();
      case AuthFlowPage.register:
        return const RegisterPage();
      case AuthFlowPage.codeVerification:
        return const CodeVerificationPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthFlowBloc, AuthFlowState>(
      builder: (context, state) {
        return SwitcherOverlay(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(
            key: ValueKey(state.currentPage), // garante que detecta troca
            child: _getPage(state.currentPage),
          ),
        );
      },
    );
  }
}
