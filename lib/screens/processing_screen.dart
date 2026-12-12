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

class _ProcessingScreenState extends State<ProcessingScreen> {
  double _progress = 0.12;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startProgressSimulation();
    _executeInference();
  }

  void _startProgressSimulation() {
    _timer = Timer.periodic(const Duration(milliseconds: 90), (timer) {
      if (!mounted) return;
      setState(() {
        if (_progress < 0.88) {
          _progress += 0.04;
        }
      });
    });
  }

  Future<void> _executeInference() async {
    try {
      final resultFuture =
          SentimentApiService.instance.analyzeMessage(widget.text);
      final minDelay = Future.delayed(const Duration(milliseconds: 950));
      final results = await Future.wait([resultFuture, minDelay]);

      if (!mounted) return;
      _timer?.cancel();
      setState(() => _progress = 1.0);

      await Future.delayed(const Duration(milliseconds: 220));
      if (!mounted) return;

      final sentimentResult = results[0] as SentimentResult;
      widget.onCompleted(sentimentResult);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(result: sentimentResult),
        ),
      );
    } catch (e) {
      _timer?.cancel();
      if (!mounted) return;
      Navigator.pop(context);
      widget.onError(
        'Server AI tidak terjangkau. Pastikan python app_api.py aktif.',
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_progress * 100).round();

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
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LiquidGlassCard(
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
                                value: _progress,
                                strokeWidth: 7,
                                backgroundColor: AppColors.trackMuted,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.steelBlue,
                                ),
                              ),
                            ),
                            Container(
                              width: 94,
                              height: 94,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.deepNavy,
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
                    const SizedBox(height: 28),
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
                    const SizedBox(height: 8),
                    const Text(
                      'TF-IDF Vectorizer & Logistic Regression',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 7,
                        backgroundColor: AppColors.trackMuted,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.deepNavy,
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