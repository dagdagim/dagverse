// lib/core/utils/animation_utils.dart
import 'package:flutter/material.dart';

class AnimationUtils {
  static Widget fadeInSlide({
    required Widget child,
    required Animation<double> animation,
    Offset offset = const Offset(0, 0.5),
    double begin = 0.0,
    double end = 1.0,
  }) {
    return FadeTransition(
      opacity: Tween<double>(begin: begin, end: end).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeIn,
        ),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: offset,
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
        ),
        child: child,
      ),
    );
  }

  static Widget staggeredAnimation({
    required List<Widget> children,
    required Animation<double> parentAnimation,
    int intervalCount = 4,
  }) {
    return Column(
      children: List.generate(children.length, (index) {
        final intervalStart = (index / intervalCount).clamp(0.0, 1.0);
        final intervalEnd = ((index + 1) / intervalCount).clamp(0.0, 1.0);
        
        return AnimatedBuilder(
          animation: parentAnimation,
          builder: (context, child) {
            final animation = CurvedAnimation(
              parent: parentAnimation,
              curve: Interval(intervalStart, intervalEnd, curve: Curves.easeInOut),
            );
            
            return fadeInSlide(
              animation: animation,
              child: children[index],
            );
          },
        );
      }),
    );
  }

  static Widget scaleAnimation({
    required Widget child,
    required Animation<double> animation,
    double begin = 0.5,
    double end = 1.0,
  }) {
    return ScaleTransition(
      scale: Tween<double>(begin: begin, end: end).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.elasticOut,
        ),
      ),
      child: child,
    );
  }
}

class HoverAnimation extends StatefulWidget {
  final Widget child;
  final double scale;
  final Duration duration;

  const HoverAnimation({
    super.key,
    required this.child,
    this.scale = 1.05,
    this.duration = const Duration(milliseconds: 200),
  });

  @override
  State<HoverAnimation> createState() => _HoverAnimationState();
}

class _HoverAnimationState extends State<HoverAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: widget.scale).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _controller.forward(),
      onExit: (_) => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}