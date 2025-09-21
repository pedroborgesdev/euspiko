import 'package:flutter/material.dart';
import 'package:euspiko/core/theme/colors.dart'; // Mantendo seu import original
import 'dart:math' as math;
import 'dart:ui';

// Adicione este enum no topo do seu arquivo
enum NavbarCursorType { circle, square }

// A classe NavbarItem não precisa de alterações
class NavbarItem extends StatelessWidget {
  final String imagePath;
  final bool isSelected;
  final VoidCallback onTap;
  final double unselectedSize;
  final double selectedSize;

  static const double _maxRotationAngle = -math.pi / 20;

  const NavbarItem({
    super.key,
    required this.imagePath,
    required this.isSelected,
    required this.onTap,
    required this.unselectedSize,
    required this.selectedSize,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      builder: (context, progress, child) {
        final size = lerpDouble(unselectedSize, selectedSize, progress)!;
        final angle = _maxRotationAngle * math.sin(progress * math.pi);

        return GestureDetector(
          onTap: onTap,
          child: Transform.rotate(
            angle: angle,
            child: Image.asset(
              imagePath,
              width: size,
              height: size,
            ),
          ),
        );
      },
    );
  }
}


// ===================================================================
// A classe Navbar foi atualizada para aceitar o 'cursorType'
// ===================================================================

class Navbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<String> imagePaths;
  final double height;
  final double unselectedIconSize;
  final double selectedIconSize;
  final NavbarCursorType cursorType; // << NOVO PARÂMETRO

  const Navbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.imagePaths,
    this.height = 75.0,
    this.unselectedIconSize = 48.0,
    this.selectedIconSize = 56.0,
    this.cursorType = NavbarCursorType.circle, // << VALOR PADRÃO
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final navBarWidth = screenWidth - 40;
    final iconSlotWidth = navBarWidth / imagePaths.length;

    // --- Lógica condicional para o cursor ---
    double cursorWidth;
    double cursorHeight;
    double cursorTopPosition;
    BoxDecoration cursorDecoration;
    // A altura total do SizedBox externo, para evitar saltos no layout
    final double totalWidgetHeight = height + 10.0;

    if (cursorType == NavbarCursorType.circle) {
      cursorWidth = totalWidgetHeight;
      cursorHeight = totalWidgetHeight;
      cursorTopPosition = 0; // Alinhado ao topo do SizedBox para vazar
      cursorDecoration = BoxDecoration(
        color: AppColors.black800,
        shape: BoxShape.circle,
      );
    } else { // Para o tipo 'square'
      cursorWidth = iconSlotWidth; // Um pouco menor que o espaço do ícone
      cursorHeight = height - 8; // Menor que a altura da navbar para ter um respiro
      cursorTopPosition = (totalWidgetHeight - cursorHeight) / 2;
      cursorDecoration = BoxDecoration(
        color: AppColors.black800,
        borderRadius: BorderRadius.circular(8),
      );
    }

    final cursorLeftPosition = (currentIndex * iconSlotWidth) + (iconSlotWidth / 2) - (cursorWidth / 2);

    return Center(
      child: SizedBox(
        height: totalWidgetHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Fundo da Navbar
            Container(
              height: this.height,
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            // Cursor animado (agora dinâmico)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              top: cursorTopPosition, // Posição vertical dinâmica
              left: cursorLeftPosition,
              child: Container(
                width: cursorWidth,     // Largura dinâmica
                height: cursorHeight,    // Altura dinâmica
                decoration: cursorDecoration, // Forma dinâmica
              ),
            ),
            // Camada dos ícones
            SizedBox(
              height: this.height,
              child: Row(
                children: List.generate(imagePaths.length, (index) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onTap(index),
                      child: Container(
                        color: Colors.transparent,
                        alignment: Alignment.center,
                        child: NavbarItem(
                          key: ValueKey(imagePaths[index]),
                          imagePath: imagePaths[index],
                          isSelected: currentIndex == index,
                          onTap: () => onTap(index),
                          unselectedSize: this.unselectedIconSize,
                          selectedSize: this.selectedIconSize,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}