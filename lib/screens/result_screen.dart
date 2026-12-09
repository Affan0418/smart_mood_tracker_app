import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/sentimen_result.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_pill_button.dart';

class ResultScreen extends StatelessWidget {
  final SentimentResult result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final isPositive = result.label == 1;
    final isNeutral = result.label == -1;

    final accentColor = isNeutral
        ? AppColors.neutralSlate
        : (isPositive ? AppColors.positiveGreen : AppColors.negativeRed);

    final faceIcon = isNeutral
        ? Icons.sentiment_neutral_rounded
        : (isPositive
            ? Icons.sentiment_satisfied_alt_rounded
            : Icons.sentiment_dissatisfied_rounded);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Result'),
        actions: [
          IconButton(
            tooltip: 'Salin Hasil Analisis',
            icon: const Icon(Icons.copy_rounded, size: 20),
            onPressed: () {
              final summary =
                  'Pesan: "${result.originalText}"\nHasil: ${result.displaySentiment} (${result.confidence.toStringAsFixed(0)}%)';
              Clipboard.setData(ClipboardData(text: summary));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Hasil analisis disalin ke clipboard.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: AppTheme.mainBackgroundGradient,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Kartu Utama Sentimen Result
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 24,
                                horizontal: 20,
                              ),
                              decoration: AppTheme.glassCard(radius: 26),
                              child: Column(
                                children: [
                                  const Text(
                                    'Sentiment Result',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: accentColor.withValues(alpha: 0.12),
                                    ),
                                    child: Icon(
                                      faceIcon,
                                      size: 84,
                                      color: accentColor,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    result.displaySentiment,
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: accentColor,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Confidence Score',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    '${result.confidence.toStringAsFixed(0)}%',
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: accentColor,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  // Visual Split Bar Probabilitas Positif vs Negatif
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: result.probPositif / 100.0,
                                      minHeight: 8,
                                      backgroundColor: AppColors.negativeRed
                                          .withValues(alpha: 0.35),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        AppColors.positiveGreen,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Positif ${result.probPositif}%',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.positiveGreen,
                                        ),
                                      ),
                                      Text(
                                        'Negatif ${result.probNegatif}%',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.negativeRed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Pratinjau Pesan yang Dianalisis
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: AppTheme.glassCard(radius: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Pesan Dianalisis',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '"${result.originalText}"',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.textDark,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Bagian Interpretation
                            Text(
                              'Interpretation',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              result.interpretationText,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textDark,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Bagian Kata yang Berpengaruh
                            const Text(
                              'Kata yang berpengaruh',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (result.topWords.isEmpty)
                              const Text(
                                'Tidak ada kata yang cocok dengan kosakata model.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: result.topWords.map((word) {
                                  final isWordPos = word.skor >= 0;
                                  final pillBg = isWordPos
                                      ? AppColors.positivePillBg
                                      : AppColors.negativePillBg;
                                  final pillText = isWordPos
                                      ? AppColors.positiveGreen
                                      : AppColors.negativeRed;

                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: pillBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: pillText.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Text(
                                      '${word.kata} (${isWordPos ? '+' : ''}${word.skor.toStringAsFixed(2)})',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: pillText,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            const SizedBox(height: 18),

                            // Panel White-Box AI (Untuk Demo / Presentasi)
                            Theme(
                              data: Theme.of(context)
                                  .copyWith(dividerColor: Colors.transparent),
                              child: Container(
                                decoration: AppTheme.glassCard(radius: 16),
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  childrenPadding:
                                      const EdgeInsets.fromLTRB(14, 0, 14, 14),
                                  title: const Text(
                                    'Audit Perhitungan Model (White-Box AI)',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepPurple,
                                    ),
                                  ),
                                  children: [
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Cleaned Text: "${result.cleanedText}"\n'
                                        'Intercept / Bias (b): ${result.bias >= 0 ? '+' : ''}${result.bias}\n'
                                        'Formula: z = Σ(TF-IDF × w) + b → σ(z)',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textDark,
                                          height: 1.5,
                                        ),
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
                    const SizedBox(height: 12),
                    GradientPillButton(
                      label: 'Analyze Another',
                      icon: Icons.refresh_rounded,
                      onPressed: () => Navigator.pop(context),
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