import 'package:flutter/material.dart';

class CustomToast {
  static void show(
    BuildContext context, {
    required String message,
    Color backgroundColor = Colors.black87,
    Duration duration = const Duration(seconds: 5),
    VoidCallback? onDismiss,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) {
        return _ToastMessage(
          message: message,
          backgroundColor: backgroundColor,
          duration: duration,
          onDismissed: () {
            overlayEntry.remove();
            if (onDismiss != null) onDismiss(); // chama callback externo
          },
        );
      },
    );

    overlay.insert(overlayEntry);
  }
}

class _ToastMessage extends StatefulWidget {
  final String message;
  final Color backgroundColor;
  final Duration duration;
  final VoidCallback onDismissed;

  const _ToastMessage({
    Key? key,
    required this.message,
    required this.backgroundColor,
    required this.duration,
    required this.onDismissed,
  }) : super(key: key);

  @override
  State<_ToastMessage> createState() => _ToastMessageState();
}

class _ToastMessageState extends State<_ToastMessage> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    // entra
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _visible = true);
    });
    // sai
    Future.delayed(widget.duration, () {
      if (mounted) setState(() => _visible = false);
      Future.delayed(const Duration(milliseconds: 500), widget.onDismissed);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 80,
      left: 20,
      right: 20,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 500),
        opacity: _visible ? 1 : 0,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.message,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
