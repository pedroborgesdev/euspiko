import 'package:flutter/material.dart';
import '../theme/colors.dart';

class MinimalTextField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  // 1. Adicionado novo parâmetro opcional para o botão
  final Widget? button;

  const MinimalTextField({
    super.key,
    required this.label,
    required this.controller,
    this.button, // Adicionado ao construtor
  });

  @override
  State<MinimalTextField> createState() => _MinimalTextFieldState();
}

class _MinimalTextFieldState extends State<MinimalTextField> {
  bool hasFocus = false;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        hasFocus = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isActive = hasFocus || widget.controller.text.isNotEmpty;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        alignment: Alignment.center, // Alinha os filhos do Stack
        children: [
          // Label animado
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            left: 12,
            top: isActive ? 6 : 18,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: isActive ? 12 : 16,
                color: AppColors.neutral900,
              ),
              child: Text(widget.label),
            ),
          ),
          // TextField
          TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            cursorColor: Colors.black,
            style: const TextStyle(fontSize: 16, color: Colors.black),
            decoration: InputDecoration(
              border: InputBorder.none,
              // 2. Padding direito ajustado para dar espaço ao botão
              contentPadding: EdgeInsets.fromLTRB(
                12,
                18,
                widget.button != null ? 52 : 12, // Mais espaço se o botão existir
                12
              ),
            ),
          ),
          // 3. Renderiza o botão se ele for fornecido
          if (widget.button != null)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                // Padding para deixar o botão um pouco menor e espaçado
                padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
                child: widget.button!,
              ),
            ),
        ],
      ),
    );
  }
}