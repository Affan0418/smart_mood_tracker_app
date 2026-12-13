import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_pill_button.dart';
import '../widgets/liquid_glass_card.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, animation, __) =>
            FadeTransition(opacity: animation, child: const HomeScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fadeAnim = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    final slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(fadeAnim);

    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: FadeTransition(
                  opacity: fadeAnim,
                  child: SlideTransition(
                    position: slideAnim,
                    child: Column(
                      children: [
                        const Spacer(flex: 2),
                        // Emblem Melayang (Floating Animation)
                        AnimatedBuilder(
                          animation: _floatController,
                          builder: (context, child) {
                            final dy = (_floatController.value - 0.5) * 10;
                            return Transform.translate(
                              offset: Offset(0, dy),
                              child: child,
                            );
                          },
                          child: SizedBox(
                            width: 210,
                            height: 186,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  right: 18,
                                  bottom: 12,
                                  child: Container(
                                    width: 116,
                                    height: 116,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.skyCyan.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 22,
                                  top: 16,
                                  child: Container(
                                    width: 16,
                                    height: 16,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.skyCyan,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 24,
                                  top: 18,
                                  child: Container(
                                    width: 13,
                                    height: 13,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.deepNavy,
                                    ),
                                  ),
                                ),
                                LiquidGlassCard(
                                  radius: 75,
                                  padding: const EdgeInsets.all(13),
                                  child: Container(
                                    width: 114,
                                    height: 114,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.steelBlue,
                                          AppColors.deepNavy,
                                        ],
                                      ),
                                    ),
                                    child: const Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_rounded,
                                          size: 62,
                                          color: Colors.white,
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(bottom: 6),
                                          child: Icon(
                                            Icons
                                                .sentiment_satisfied_alt_rounded,
                                            size: 33,
                                            color: AppColors.deepNavy,
                                          ),
                                        ),
                                        Positioned(
                                          right: 22,
                                          top: 24,
                                          child: Icon(
                                            Icons.auto_awesome,
                                            size: 16,
                                            color: AppColors.skyCyan,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                            ),
                            children: [
                              TextSpan(
                                text: 'Tone',
                                style: TextStyle(color: AppColors.deepNavy),
                              ),
                              TextSpan(
                                text: 'Sense',
                                style: TextStyle(color: AppColors.steelBlue),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'AI-Powered Sentiment Analysis\nfor Chat & Journal',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: AppColors.textMuted,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 22),

                        // 3 Glass Feature Badges
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            _FeaturePill(
                              icon: Icons.visibility_outlined,
                              label: 'White-Box AI',
                            ),
                            _FeaturePill(
                              icon: Icons.swap_horiz_rounded,
                              label: 'Negation Aware',
                            ),
                            _FeaturePill(
                              icon: Icons.spa_outlined,
                              label: 'Mood Reflection',
                            ),
                          ],
                        ),
                        const Spacer(flex: 3),

                        GradientPillButton(
                          label: 'Get Started',
                          icon: Icons.arrow_circle_right_outlined,
                          iconAfterText: true,
                          onPressed: _navigateToHome,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.steelBlue),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
            ),
          ),
        ],
      ),
    );
  }
}
