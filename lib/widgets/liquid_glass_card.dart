import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LiquidGlassBackground extends StatefulWidget {
  final Widget child;

  const LiquidGlassBackground({super.key, required this.child});

  @override
  State<LiquidGlassBackground> createState() => _LiquidGlassBackgroundState();
}

class _LiquidGlassBackgroundState extends State<LiquidGlassBackground>
    with SingleTickerProviderStateMixin {
  AnimationController? _orbController;

  AnimationController _ensureController() {
    return _orbController ??= AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void initState() {
    super.initState();
    _ensureController();
  }

  @override
  void dispose() {
    _orbController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _ensureController();

    return Container(
      color: AppColors.pureWhite,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final wave = Curves.easeInOutSine.transform(controller.value);
              final shift = (wave - 0.5) * 26;
              return Stack(
                children: [
                  Positioned(
                    top: -85 + shift,
                    right: -65 - (shift * 0.5),
                    child: Container(
                      width: 270,
                      height: 270,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.skyCyan.withValues(alpha: 0.30),
                            AppColors.skyCyan.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 230 - shift,
                    left: -95 + (shift * 0.4),
                    child: Container(
                      width: 290,
                      height: 290,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.steelBlue.withValues(alpha: 0.15),
                            AppColors.steelBlue.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -75 - (shift * 0.6),
                    right: -45 + shift,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.skyCyan.withValues(alpha: 0.24),
                            AppColors.skyCyan.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          widget.child,
        ],
      ),
    );
  }
}

class LiquidGlassCard extends StatefulWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Color? tintColor;
  final Color? borderHighlightColor;
  final double blurSigma;
  final VoidCallback? onTap;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.width,
    this.height,
    this.tintColor,
    this.borderHighlightColor,
    this.blurSigma = 16,
    this.onTap,
  });

  @override
  State<LiquidGlassCard> createState() => _LiquidGlassCardState();
}

class _LiquidGlassCardState extends State<LiquidGlassCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final hasTint = widget.tintColor != null;

    final gradientColors = hasTint
        ? [
            Color.alphaBlend(
              widget.tintColor!.withValues(alpha: 0.12),
              Colors.white.withValues(alpha: 0.90),
            ),
            Color.alphaBlend(
              widget.tintColor!.withValues(alpha: 0.07),
              Colors.white.withValues(alpha: 0.80),
            ),
          ]
        : [
            Colors.white.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.62),
            AppColors.skyCyan.withValues(alpha: 0.07),
          ];

    final defaultBorder = hasTint
        ? Color.alphaBlend(
            widget.tintColor!.withValues(alpha: 0.24),
            Colors.white.withValues(alpha: 0.94),
          )
        : Colors.white.withValues(alpha: 0.94);

    final activeBorder = widget.borderHighlightColor ?? defaultBorder;

    Widget cardBody = AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutQuart,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.radius),
        boxShadow: [
          BoxShadow(
            color: (widget.tintColor ?? AppColors.deepNavy).withValues(
              alpha: _isPressed ? 0.09 : 0.055,
            ),
            blurRadius: _isPressed ? 14 : 22,
            offset: Offset(0, _isPressed ? 4 : 8),
          ),
          BoxShadow(
            color: (widget.tintColor ?? AppColors.skyCyan).withValues(
              alpha: 0.08,
            ),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: widget.blurSigma,
            sigmaY: widget.blurSigma,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutQuart,
            padding: widget.padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: Border.all(
                color: activeBorder,
                width: widget.borderHighlightColor != null ? 1.6 : 1.4,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    );

    if (widget.onTap == null) return cardBody;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.982 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutQuart,
        child: cardBody,
      ),
    );
  }
}
