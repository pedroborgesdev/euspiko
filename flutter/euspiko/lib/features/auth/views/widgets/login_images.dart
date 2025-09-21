import 'package:flutter/material.dart';

class AnimatedImages extends StatefulWidget {
  const AnimatedImages({Key? key}) : super(key: key);

  @override
  _AnimatedImagesState createState() => _AnimatedImagesState();
}

class _AnimatedImagesState extends State<AnimatedImages>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<Offset> _tree1;
  late Animation<Offset> _tree2;
  late Animation<Offset> _duck;

  late Animation<double> _tree1Scale;
  late Animation<double> _tree2Scale;
  late Animation<double> _duckScale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // --- Animações de posição ---
    _tree1 = Tween<Offset>(
      begin: const Offset(0, 1.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOut),
      ),
    );

    _tree2 = Tween<Offset>(
      begin: const Offset(0, 1.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 1.0, curve: Curves.easeOut),
      ),
    );

    _duck = Tween<Offset>(
      begin: const Offset(-5.0, 1.0), // diagonal: baixo-esquerda
      end: const Offset(0, 0),   // diagonal: topo-direita
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.easeOut),
      ),
    );

    // --- Animações de escala (crescer e voltar ao tamanho original) ---
    _tree1Scale = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.3)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 50),
      TweenSequenceItem(
          tween: Tween(begin: 1.3, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.1)),
    );

    _tree2Scale = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.3)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 50),
      TweenSequenceItem(
          tween: Tween(begin: 1.3, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 1.0)),
    );

    _duckScale = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.3)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 50),
      TweenSequenceItem(
          tween: Tween(begin: 1.3, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 1.0)),
    );

    // Delay antes de iniciar a animação
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: -3,
      left: 0,
      right: 0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(width: 20),

          // Tree 1
          SlideTransition(
            position: _tree1,
            child: ScaleTransition(
              scale: _tree1Scale,
              child: Image.asset(
                'assets/tree.png',
                width: MediaQuery.of(context).size.width * 0.2,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 48),

          // Tree 2
          SlideTransition(
            position: _tree2,
            child: ScaleTransition(
              scale: _tree2Scale,
              child: Image.asset(
                'assets/tree.png',
                width: MediaQuery.of(context).size.width * 0.15,
                fit: BoxFit.contain,
              ),
            ),
          ),

          const Spacer(),

          // Duck
          Padding(
            padding: const EdgeInsets.only(bottom: 120),
            child: SlideTransition(
              position: _duck,
              child: ScaleTransition(
                scale: _duckScale,
                child: Image.asset(
                  'assets/duck_fly.png',
                  width: MediaQuery.of(context).size.width * 0.175,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const SizedBox(width: 80),
        ],
      ),
    );
  }
}
