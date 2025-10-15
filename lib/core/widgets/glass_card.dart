// lib/core/widgets/glass_card.dart
import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool showBorder;
  final List<BoxShadow>? customShadows;
  final Color? backgroundColor;
  final Gradient? gradient;

  const GlassCard({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.showBorder = true,
    this.customShadows,
    this.backgroundColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.surfaceCard.withOpacity(0.6),
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder
            ? Border.all(
                color: AppColors.primaryBlue.withOpacity(0.3),
                width: 1,
              )
            : null,
        boxShadow: customShadows ??
            [
              BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
      ),
      child: child,
    );
  }
}