import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GradientPillButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool iconAfterText;
  final VoidCallback? onPressed;

  const GradientPillButton({
    super.key,
    required this.label,
    this.icon,
    this.iconAfterText = false,
    required this.onPressed,
  });

  @override
  State<GradientPillButton> createState() => _GradientPillButtonState();
}

class _GradientPillButtonState extends State<GradientPillButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _isPressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _isPressed = false) : null,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: enabled
                  ? const [AppColors.steelBlue, AppColors.deepNavy]
                  : [
                      AppColors.textMuted.withValues(alpha: 0.4),
                      AppColors.textMuted.withValues(alpha: 0.5),
                    ],
            ),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: AppColors.deepNavy.withValues(
                        alpha: _isPressed ? 0.16 : 0.26,
                      ),
                      blurRadius: _isPressed ? 10 : 18,
                      offset: Offset(0, _isPressed ? 4 : 8),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null && !widget.iconAfterText) ...[
                Icon(widget.icon, size: 19, color: AppColors.skyCyan),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.25,
                ),
              ),
              if (widget.icon != null && widget.iconAfterText) ...[
                const SizedBox(width: 8),
                Icon(widget.icon, size: 19, color: AppColors.skyCyan),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
