import 'dart:async';
import 'package:flutter/material.dart';
import '../models/sentimen_result.dart';
import '../services/sentiment_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass_card.dart';
import 'result_screen.dart';

class ProcessingScreen extends StatefulWidget {
  final String text;
  final ValueChanged<SentimentResult> onCompleted;
  final ValueChanged<String> onError;

  const ProcessingScreen({
    super.key,
    required this.text,
    required this.onCompleted,
    required this.onError,
  });

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late final Animation<double> _smoothProgress;
  late final AnimationController _pulseController;
  late final Animation<double> _smoothPulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _smoothPulse = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOutSine,
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _smoothProgress = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    );

    _progressController.animateTo(0.88);
    _executeInference();
  }

  Future<void> _executeInference() async {
    try {
      final resultFuture = SentimentApiService.instance.analyzeMessage(
        widget.text,
      );
      final minDelay = Future.delayed(const Duration(milliseconds: 1150));
      final results = await Future.wait([resultFuture, minDelay]);

      if (!mounted) return;
      await _progressController.animateTo(
        1.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutQuart,
      );

      if (!mounted) return;
      final sentimentResult = results[0] as SentimentResult;
      widget.onCompleted(sentimentResult);

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, animation, __) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutQuart,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.03),
                  end: Offset.zero,
                ).animate(curved),
                child: ResultScreen(result: sentimentResult),
              ),
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      widget.onError(
        'Server AI tidak terjangkau. Pastikan python app_api.py aktif.',
      );
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Analyzing...'),
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: AnimatedBuilder(
                  animation: Listenable.merge([_smoothProgress, _smoothPulse]),
                  builder: (context, _) {
                    final progressVal = _smoothProgress.value;
                    final percent = (progressVal * 100).round();
                    final scale = 1.0 + (_smoothPulse.value * 0.045);

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Lingkaran Progres dengan Pulse Glow 60fps
                        Transform.scale(
                          scale: scale,
                          child: LiquidGlassCard(
                            radius: 90,
                            padding: const EdgeInsets.all(14),
                            child: SizedBox(
                              width: 146,
                              height: 146,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 134,
                                    height: 134,
                                    child: CircularProgressIndicator(
                                      value: progressVal,
                                      strokeWidth: 7,
                                      backgroundColor: AppColors.trackMuted,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            AppColors.steelBlue,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    width: 94,
                                    height: 94,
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
                                    child: const Icon(
                                      Icons.psychology_outlined,
                                      size: 48,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Sedang menganalisis\npesan Anda',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '$percent%',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progressVal,
                            minHeight: 7,
                            backgroundColor: AppColors.trackMuted,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.deepNavy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Kartu Live Pipeline Steps
                        LiquidGlassCard(
                          width: double.infinity,
                          radius: 18,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              _PipelineStepRow(
                                title: 'Text Cleaning & Negation Tagging',
                                isDone: progressVal >= 0.40,
                                isActive: progressVal < 0.40,
                              ),
                              const SizedBox(height: 10),
                              _PipelineStepRow(
                                title: 'TF-IDF Feature Vectorization',
                                isDone: progressVal >= 0.72,
                                isActive:
                                    progressVal >= 0.40 && progressVal < 0.72,
                              ),
                              const SizedBox(height: 10),
                              _PipelineStepRow(
                                title: 'Logistic Regression Probability σ(z)',
                                isDone: progressVal >= 0.96,
                                isActive:
                                    progressVal >= 0.72 && progressVal < 0.96,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PipelineStepRow extends StatelessWidget {
  final String title;
  final bool isDone;
  final bool isActive;

  const _PipelineStepRow({
    required this.title,
    required this.isDone,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isDone
        ? const Color(0xFF129468)
        : (isActive ? AppColors.steelBlue : AppColors.textMuted);

    return AnimatedOpacity(
      opacity: (isDone || isActive) ? 1.0 : 0.65,
      duration: const Duration(milliseconds: 260),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: Icon(
              isDone
                  ? Icons.check_circle_rounded
                  : (isActive
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded),
              key: ValueKey('$title-$isDone-$isActive'),
              size: 18,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: (isDone || isActive)
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: (isDone || isActive)
                    ? AppColors.textDark
                    : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
