// translate_section.dart

import 'dart:ui';
import 'package:euspiko/core/widgets/minimal_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/navbar.dart';
import '../../bloc/translate/translate_bloc.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/custom_toast.dart';
import '../../services/home_service.dart';

class TranslateSection extends StatefulWidget {
  const TranslateSection({super.key});

  @override
  State<TranslateSection> createState() => _TranslateSectionState();
}

class _TranslateSectionState extends State<TranslateSection>
    with TickerProviderStateMixin {
  late final TextEditingController _textController;

  late final AnimationController _layoutAnimationController;
  late final Animation<double> _euspikoFadeAnimation;
  late final Animation<double> _layoutMoveAnimation;
  late final Animation<double> _cardsFadeAnimation;

  late final AnimationController _updateAnimationController;
  // O nome foi melhorado para refletir que a animação é do card
  late final Animation<double> _cardUpdateFadeAnimation;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();

    _layoutAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _euspikoFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _layoutAnimationController,
        curve: const Interval(0.0, 0.2, curve: Curves.easeOut),
      ),
    );
    _layoutMoveAnimation = CurvedAnimation(
      parent: _layoutAnimationController,
      curve: const Interval(0.2, 0.6, curve: Curves.easeInOutCubic),
    );
    _cardsFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _layoutAnimationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    _updateAnimationController = AnimationController(
      // Aumentei um pouco a duração para o efeito ficar mais visível
      duration: const Duration(milliseconds: 400),
      vsync: this,
      value: 1.0,
    );
    // A animação agora se chama _cardUpdateFadeAnimation
    _cardUpdateFadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_updateAnimationController);
  }

  @override
  void dispose() {
    _textController.dispose();
    _layoutAnimationController.dispose();
    _updateAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ... (O método build continua exatamente o mesmo)
    final screenHeight = MediaQuery.of(context).size.height;

    return BlocProvider(
      create: (context) => TranslateBloc(homeService: HomeService.instance),
      child: BlocListener<TranslateBloc, TranslateState>(
        listener: (context, state) {
          if (state.status == TranslateStatus.failure) {
            CustomToast.show(
              context,
              message: state.errorMessage ?? "Ocorreu um erro desconhecido",
              backgroundColor: AppColors.red800,
            );
          }

          final bool hasResultsOnScreen =
              _layoutAnimationController.status == AnimationStatus.completed;

          if (state.status == TranslateStatus.success && !hasResultsOnScreen) {
            _layoutAnimationController.forward();
          }

          if (state.status == TranslateStatus.loading && hasResultsOnScreen) {
            _updateAnimationController.reverse();
          }

          if (state.status == TranslateStatus.success && hasResultsOnScreen) {
            _updateAnimationController.forward();
          }
        },
        child: BlocBuilder<TranslateBloc, TranslateState>(
          builder: (context, state) {
            final bool isLoadingUpdate = state.status == TranslateStatus.loading &&
                _layoutAnimationController.status == AnimationStatus.completed;

            return AnimatedBuilder(
              animation: Listenable.merge(
                  [_layoutAnimationController, _updateAnimationController]),
              builder: (context, child) {
                final topSpacerHeight = lerpDouble(
                  screenHeight * 0.32,
                  screenHeight * 0.12,
                  _layoutMoveAnimation.value,
                );
                final euspikoHeight =
                    lerpDouble(38.0, 0.0, _layoutMoveAnimation.value);
                final euspikoBottomSpace =
                    lerpDouble(12.0, 0.0, _layoutMoveAnimation.value);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      SizedBox(height: topSpacerHeight),
                      FadeTransition(
                        opacity: _euspikoFadeAnimation,
                        child: SizedBox(
                          height: euspikoHeight,
                          child: const Center(
                            child: Text("Euspiko",
                                style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      SizedBox(height: euspikoBottomSpace),
                      Center(
                        child: Navbar(
                          currentIndex: state.selectedIndex,
                          height: 58.0,
                          unselectedIconSize: 52.0,
                          selectedIconSize: 58.0,
                          cursorType: NavbarCursorType.square,
                          onTap: (index) {
                            FocusManager.instance.primaryFocus?.unfocus();
                            context
                                .read<TranslateBloc>()
                                .add(NavbarItemSelected(index));
                          },
                          imagePaths: const [
                            'assets/US.png',
                            'assets/ES.png',
                            'assets/BR.png'
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: FadeTransition(
                          opacity: _cardsFadeAnimation,
                          child: state.translationResult != null
                              ? _buildTranslationCards(state, isLoadingUpdate)
                              : const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      MinimalTextField(
                        label: 'Insira o texto aqui...',
                        controller: _textController,
                        button: Container(
                          width: 72,
                          decoration: BoxDecoration(
                              color: AppColors.black800,
                              borderRadius: BorderRadius.circular(8)),
                          alignment: Alignment.center,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: (state.status == TranslateStatus.loading)
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.send,
                                    color: Colors.white, size: 32),
                            onPressed: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              final text = _textController.text;
                              if (text.trim().isNotEmpty) {
                                context
                                    .read<TranslateBloc>()
                                    .add(TranslateTextRequested(text: text));
                              } else {
                                CustomToast.show(context,
                                    message: "Insira uma frase válida!",
                                    backgroundColor: AppColors.red800);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // 👇 PONTO-CHAVE 1: A MUDANÇA ESTÁ AQUI DENTRO 👇
  Widget _buildTranslationCards(TranslateState state, bool isLoadingUpdate) {
    // A animação de fade agora é aplicada em volta de cada card
    return Column(
      children: [
        Expanded(
          child: FadeTransition(
            opacity: _cardUpdateFadeAnimation, // Animação aplicada aqui
            child: TranslationCard(
              title: 'Formal',
              text: state.translationResult!.formal,
              backgroundColor: AppColors.green200,
              imagePath: 'assets/formal.png',
              isLoading: isLoadingUpdate,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FadeTransition(
            opacity: _cardUpdateFadeAnimation, // Animação aplicada aqui
            child: TranslationCard(
              title: 'Informal',
              text: state.translationResult!.informal,
              backgroundColor: AppColors.blue200,
              imagePath: 'assets/informal.png',
              isLoading: isLoadingUpdate,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FadeTransition(
            opacity: _cardUpdateFadeAnimation, // Animação aplicada aqui
            child: TranslationCard(
              title: 'Gírias',
              text: state.translationResult!.street,
              backgroundColor: AppColors.orange200,
              imagePath: 'assets/street.png',
              isLoading: isLoadingUpdate,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FadeTransition(
            opacity: _cardUpdateFadeAnimation, // Animação aplicada aqui
            child: TranslationCard(
              title: 'Internet',
              text: state.translationResult!.internet,
              backgroundColor: AppColors.purple200,
              imagePath: 'assets/internet.png',
              isLoading: isLoadingUpdate,
            ),
          ),
        ),
      ],
    );
  }
}

// =========================================================================

// 👇 PONTO-CHAVE 2: O WIDGET TRANSLATIONCARD FOI SIMPLIFICADO 👇
class TranslationCard extends StatefulWidget {
  final String title;
  final String text;
  final Color backgroundColor;
  final String imagePath;
  final bool isLoading;
  // A propriedade 'textFadeAnimation' foi REMOVIDA

  const TranslationCard({
    super.key,
    required this.title,
    required this.text,
    required this.backgroundColor,
    required this.imagePath,
    required this.isLoading,
  });

  @override
  State<TranslationCard> createState() => _TranslationCardState();
}

class _TranslationCardState extends State<TranslationCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController.unbounded(vsync: this)
      ..repeat(min: -0.5, max: 1.5, period: const Duration(milliseconds: 1200));
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double imageSize = 62.0;

    return Stack(
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: imageSize / 2),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  // Conteúdo de texto (agora sem o FadeTransition interno)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: imageSize / 2 + 16,
                      right: 16,
                      top: 12,
                      bottom: 12,
                    ),
                    // O FadeTransition foi REMOVIDO daqui
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.black800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          widget.text,
                          style: const TextStyle(
                              color: AppColors.black900, fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  // Efeito Shimmer
                  if (widget.isLoading)
                    AnimatedBuilder(
                      animation: _shimmerController,
                      builder: (context, child) {
                        final color = widget.backgroundColor;
                        return ShaderMask(
                          blendMode: BlendMode.srcATop,
                          shaderCallback: (bounds) {
                            return LinearGradient(
                              colors: [
                                color.withOpacity(0.5),
                                color.withOpacity(0.8),
                                color.withOpacity(0.5),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              transform: _SlidingGradientTransform(
                                  slidePercent: _shimmerController.value),
                            ).createShader(bounds);
                          },
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: Colors.white,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
        // Emoji/Imagem
        Image.asset(
          widget.imagePath,
          width: imageSize,
          height: imageSize,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}

// Classe helper para o shimmer (permanece a mesma)
class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({
    required this.slidePercent,
  });

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}