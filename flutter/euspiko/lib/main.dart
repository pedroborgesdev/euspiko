import 'package:euspiko/features/auth/views/register_page.dart';
import 'package:euspiko/features/auth/views/verification_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // Removido se não estiver usando aqui

import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/services/auth_service.dart';
import 'features/auth/views/auth_screen.dart';
import 'features/home/views/home_page.dart';
import './core/widgets/switcher_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = AuthService();
  bool loggedIn = await authService.isLoggedIn();

  runApp(
    BlocProvider(
      create: (context) => AuthBloc(authService),
      child: MyApp(startPage: loggedIn ? const HomePage() : const AuthScreen()),
    ),
  );
}

// NOVO WIDGET: Este builder simplesmente retorna a página sem nenhuma animação.
class NoAnimationPageTransitionsBuilder extends PageTransitionsBuilder {
  const NoAnimationPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Retorna o child diretamente, ignorando as animações.
    return child;
  }
}


class MyApp extends StatelessWidget {
  final Widget startPage;

  const MyApp({super.key, required this.startPage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ADICIONE ESTA SEÇÃO DE TEMA:
      // Aqui nós sobrescrevemos a transição de página padrão.
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            // Aplica o nosso builder sem animação para Android e iOS.
            TargetPlatform.android: NoAnimationPageTransitionsBuilder(),
            TargetPlatform.iOS: NoAnimationPageTransitionsBuilder(),
          },
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => startPage,
        '/home': (_) => const HomePage(),
        '/register': (_) => const RegisterPage(),
        '/verification': (_) => const CodeVerificationPage(),
      },
      builder: (context, child) {
        return SwitcherOverlay(
          // Você pode ajustar a duração aqui para o efeito de fade do seu overlay
          duration: const Duration(milliseconds: 300),
          color: Colors.white,
          child: KeyedSubtree(
            key: ValueKey(child.runtimeType.toString()), // Use uma chave consistente
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}