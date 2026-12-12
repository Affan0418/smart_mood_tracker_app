import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_pill_button.dart';
import '../widgets/liquid_glass_card.dart';
import 'home_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    SizedBox(
                      width: 200,
                      height: 180,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            right: 16,
                            bottom: 10,
                            child: Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.skyCyan.withValues(alpha: 0.38),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 22,
                            top: 14,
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
                            top: 16,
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
                            radius: 70,
                            padding: const EdgeInsets.all(12),
                            child: Container(
                              width: 112,
                              height: 112,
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
                                    size: 60,
                                    color: Colors.white,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 6),
                                    child: Icon(
                                      Icons.sentiment_satisfied_alt_rounded,
                                      size: 32,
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
                    const SizedBox(height: 22),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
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
                    const Spacer(flex: 3),
                    GradientPillButton(
                      label: 'Get Started',
                      icon: Icons.arrow_circle_right_outlined,
                      iconAfterText: true,
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}