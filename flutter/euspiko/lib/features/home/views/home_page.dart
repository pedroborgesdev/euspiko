import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/navbar.dart';
import 'widgets/translate_section.dart';
import 'widgets/section2.dart';
import 'widgets/section3.dart';
import '../bloc/home_bloc.dart';
import '../../../core/theme/colors.dart';
import './widgets/animation.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PageController _pageController;
  late final List<Widget> _pages;
  late final HomeBloc _homeBloc;

  bool _showAnimation = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _homeBloc = HomeBloc();
    _pages = const [
      TranslateSection(),
      Section2(),
      Section3(),
      Section3(),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    _homeBloc.close();
    super.dispose();
  }

  void _onAnimationComplete() {
    setState(() {
      _showAnimation = false;
    });
  }

  void _onPageChanged(int index) {
    _homeBloc.add(HomeTabChanged(index));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _homeBloc,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: AppColors.white,
            // O GestureDetector agora fica aqui, envolvendo o corpo da tela
            body: GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              behavior: HitTestBehavior.opaque,
              child: Stack( // O Stack original agora é o child
                children: [
                  // --- Conteúdo Principal (Camada de Baixo) ---
                  Column(
                    children: [
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: _onPageChanged,
                          children: _pages,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                        child: Navbar(
                          currentIndex: state.currentIndex,
                          height: 64,
                          unselectedIconSize: 38,
                          selectedIconSize: 42,
                          onTap: (index) {
                            FocusManager.instance.primaryFocus?.unfocus();
                            _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                          imagePaths: const [
                            'assets/home.png',
                            'assets/raised.png',
                            'assets/chat.png',
                            'assets/gear.png',
                          ],
                        ),
                      )
                    ],
                  ),

                  // --- Animação de Boas-vindas (Camada de Cima) ---
                  AnimatedOpacity(
                    opacity: _showAnimation ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: IgnorePointer(
                      ignoring: !_showAnimation,
                      child: WelcomeAnimation(onComplete: _onAnimationComplete),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}