import 'dart:async';
import 'package:flutter/material.dart';
import '../models/sentimen_result.dart';
import '../services/sentiment_api_service.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';

class ProcessingScreen extends StatefulWidget {
  final String text;
  final void Function(SentimentResult result) onCompleted;
  final void Function(String errorMessage) onError;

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
    with SingleTickerProviderStateMixin {
  double _progress = 0.12;
  Timer? _progressTimer;
  bool _cancelled = false;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _startProgressAnimation();
    _runPrediction();
  }

  void _startProgressAnimation() {
    _progressTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      if (!mounted) return;
      setState(() {
        if (_progress < 0.94) {
          _progress += (0.95 - _progress) * 0.08;
        }
      });
    });
  }

  String _getPipelineStage(int percent) {
    if (percent < 40) return '1/3 • Preprocessing & Negation Scope...';
    if (percent < 75) return '2/3 • Pembobotan Vektor TF-IDF...';
    return '3/3 • Inferensi Logistic Regression...';
  }

  Future<void> _runPrediction() async {
    try {
      final result =
          await SentimentApiService.instance.analyzeMessage(widget.text);

      if (_cancelled || !mounted) return;
      _progressTimer?.cancel();
      setState(() => _progress = 1.0);

      await Future.delayed(const Duration(milliseconds: 300));
      if (_cancelled || !mounted) return;

      widget.onCompleted(result);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
      );
    } catch (_) {
      if (_cancelled || !mounted) return;
      _progressTimer?.cancel();
      Navigator.pop(context);
      widget.onError(
        'Gagal terhubung ke ${SentimentApiService.instance.baseUrl}. Pastikan py app_api.py sedang berjalan.',
      );
    }
  }

  @override
  void dispose() {
    _cancelled = true;
    _progressTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percentInt = (_progress * 100).round().clamp(1, 100);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            _cancelled = true;
            Navigator.pop(context);
          },
        ),
        title: const Text('Analyzing...'),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: AppTheme.mainBackgroundGradient,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated Radar Pulse + Ikon Otak AI
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final scale = 1.0 + (_pulseController.value * 0.08);
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 204,
                            height: 204,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Container(
                                width: 148,
                                height: 148,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
                                child: const Icon(
                                  Icons.psychology_outlined,
                                  size: 86,
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 36),
                    const Text(
                      'Sedang menganalisis pesan Anda',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _getPipelineStage(percentInt),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      '$percentInt%',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 9,
                        backgroundColor: Colors.white.withValues(alpha: 0.5),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primaryPurple,
                        ),
                      ),
                    ),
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