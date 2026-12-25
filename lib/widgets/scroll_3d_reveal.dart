import 'package:flutter/material.dart';

/// Scroll-triggered 3D perspective entrance wrapper.
/// Smoothly tilts and rises a section into view when it enters the viewport.
class Scroll3DReveal extends StatefulWidget {
  final Widget child;
  final double scrollOffset;

  const Scroll3DReveal({
    super.key,
    required this.child,
    required this.scrollOffset,
  });

  @override
  State<Scroll3DReveal> createState() => _Scroll3DRevealState();
}

class _Scroll3DRevealState extends State<Scroll3DReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _anim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didUpdateWidget(covariant Scroll3DReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_revealed && oldWidget.scrollOffset != widget.scrollOffset) {
      _checkVisibility();
    }
  }

  void _checkVisibility() {
    if (_revealed || !mounted) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.attached) return;

    final top = renderObject.localToGlobal(Offset.zero).dy;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    if (top < viewportHeight * 0.92) {
      _revealed = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final t = _anim.value;
        final inv = 1.0 - t;
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..translateByDouble(0.0, 36.0 * inv, 0.0, 1.0)
          ..rotateX(0.14 * inv)
          ..scaleByDouble(0.95 + 0.05 * t, 0.95 + 0.05 * t, 1.0, 1.0);

        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform(
            transform: matrix,
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
