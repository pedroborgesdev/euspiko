import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:math';

class LoadingOverlay extends StatefulWidget {
  final bool isLoading;
  final Widget child;

  const LoadingOverlay({
    Key? key,
    required this.isLoading,
    required this.child,
  }) : super(key: key);

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay> with TickerProviderStateMixin {
  late final AnimationController _circleController;
  late final Animation<double> _circleAnimation;
  late final Animation<double> _opacityAnimation;

  final List<String> loadingPhrases = [
    "Segura aí, puxando dados do além...",
    "Quase lá... só ajeitando uns fios invisíveis!",
    "Carregando energia... quase tipo café.",
    "Ei, sabia que o polvo tem 3 corações? Pois é, sortudo!",
    "Preparando a mágica... abracadabra!",
    "O cérebro humano tem mais conexões que seu Wi-Fi, loucura!",
    "As formigas não dormem... e você reclamando de sono!",
    "Borboletas provam com os pés!",
    "Os golfinhos têm nome próprios.. sabia?",
    "Um raio pode fritar o ar... não tente isso em casa...",
    "O tubarão existe há mais tempo que seus ancestrais lembram.",
    "Lua se afasta 3,8 cm por ano... pega leve...",
    "Coração de camarão na cabeça... sim, sério...",
    "O Sol é praticamente a mãe de todas as massas do sistema solar...",
    "O animal mais rápido? Falcão-peregrino! Até o Flash ia ficar com inveja!",
    "A cada minuto, 200 milhões de e-mails são enviados...",
    "Segura firme… carregando com estilo!",
    "Quase lá… prometo que não vai demorar",
    "Relax, tá quase pronto… respira...",
    "Só mais um pouquinho… a paciência é uma virtude..."
  ];

  late String currentPhrase;

  final random = Random();


  @override
  void initState() {
    super.initState();

    currentPhrase = loadingPhrases[random.nextInt(loadingPhrases.length)];

    // Controla crescimento do círculo
    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _circleAnimation = CurvedAnimation(
      parent: _circleController,
      curve: Curves.easeOut,
    );

    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _circleController,
        curve: const Interval(
          0.2, // começa a opacidade aos 30% da animação do círculo
          1.0,
          curve: Curves.easeIn,
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant LoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading) {
      currentPhrase = loadingPhrases[random.nextInt(loadingPhrases.length)];
      _circleController.forward();
    } else {
      _circleController.reverse();
    }
  }

  @override
  void dispose() {
    _circleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxRadius = sqrt(size.width * size.width + size.height * size.height);

    return Stack(
      children: [
        widget.child,
        IgnorePointer(
          ignoring: !widget.isLoading,
          child: AnimatedBuilder(
            animation: _circleAnimation,
            builder: (context, child) {
              final radius = maxRadius * _circleAnimation.value;
              final opacity = _opacityAnimation.value; // Conteúdo aparece junto com o círculo

              return Stack(
                children: [
                  // Círculo que cresce a partir do centro
                  Positioned(
                    left: size.width / 2 - radius,
                    top: size.height / 2 - radius,
                    child: Container(
                      width: radius * 2,
                      height: radius * 2,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  // Conteúdo que aparece junto com o círculo
                  Opacity(
                    opacity: opacity,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LoadingAnimationWidget.fourRotatingDots(
                            color: Colors.green,
                            size: 40,
                          ),
                          const SizedBox(height: 40),
                          SizedBox(
                            width: 300, // largura máxima do texto
                            child: Text(
                              currentPhrase,
                              textAlign: TextAlign.center, // centraliza o texto dentro do box
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
