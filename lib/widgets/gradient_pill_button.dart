import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GradientPillButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null && !iconAfterText) ...[
              Icon(icon, size: 19, color: AppColors.skyCyan),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            if (icon != null && iconAfterText) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 19, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}
