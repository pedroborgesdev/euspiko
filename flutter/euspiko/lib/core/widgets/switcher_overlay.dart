import 'package:flutter/material.dart';

class SwitcherOverlay extends StatefulWidget {
  final Widget child;        
  final Duration duration;   
  final Color color;

  const SwitcherOverlay({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 10000),
    this.color = Colors.white,
  });

  @override
  State<SwitcherOverlay> createState() => _SwitcherOverlayState();

  static Future<void> fadeTo(BuildContext context, String routeName) async {
    final state = context.findAncestorStateOfType<_SwitcherOverlayState>();
    if (state != null) {
      await state._fadeAndNavigate(routeName);
    } else {
      Navigator.pushReplacementNamed(context, routeName);
    }
  }
}

class _SwitcherOverlayState extends State<SwitcherOverlay> {
  late Widget _displayedChild;
  bool _overlayVisible = false;
  bool _isTransitioning = false;
  Widget? _pendingChild;           

  @override
  void initState() {
    super.initState();
    _displayedChild = widget.child;
  }

  @override
  void didUpdateWidget(covariant SwitcherOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.child.key != widget.child.key) {
      if (_isTransitioning) {
        _pendingChild = widget.child;
      } else {
        _startTransition(widget.child);
      }
    }
  }

  Future<void> _startTransition(Widget nextChild) async {
    _isTransitioning = true;

    setState(() => _overlayVisible = true);
    await Future.delayed(widget.duration);

    setState(() => _displayedChild = nextChild);

    await Future.delayed(widget.duration);
    setState(() => _overlayVisible = false);
    _isTransitioning = false;

    if (_pendingChild != null) {
      final queued = _pendingChild!;
      _pendingChild = null;
      _startTransition(queued);
    }
  }

  Future<void> _fadeAndNavigate(String routeName) async {
    if (_isTransitioning) return; 
    _isTransitioning = true;

    setState(() => _overlayVisible = true);
    await Future.delayed(widget.duration);

    Navigator.pushReplacementNamed(context, routeName);

    await Future.delayed(widget.duration);
    setState(() => _overlayVisible = false);
    _isTransitioning = false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _displayedChild,

        IgnorePointer(
          ignoring: true,
          child: AnimatedOpacity(
            opacity: _overlayVisible ? 1 : 0,
            duration: widget.duration,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: widget.color)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
