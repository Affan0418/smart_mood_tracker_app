import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/sentimen_result.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_pill_button.dart';
import '../widgets/liquid_glass_card.dart';

class ResultScreen extends StatefulWidget {
  final SentimentResult result;

  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  WordScore? _selectedWord;

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final isPositive = result.label == 1;
    final isNeutral = result.label == -1;

    const posGreenText = Color(0xFF129468);
    const posGreenBg = Color(0xFFDFF7EE);
    const negRedText = Color(0xFFD63B4D);
    const negRedBg = Color(0xFFFDECEC);

    final accentColor = isNeutral
        ? AppColors.neutralSlate
        : (isPositive ? posGreenText : AppColors.deepNavy);

    final wellnessColor = isNeutral
        ? AppColors.steelBlue
        : (isPositive ? posGreenText : negRedText);

    final faceIcon = isNeutral
        ? Icons.sentiment_neutral_outlined
        : (isPositive
              ? Icons.sentiment_satisfied_alt_outlined
              : Icons.sentiment_dissatisfied_outlined);

    final wellnessIcon = isNeutral
        ? Icons.lightbulb_outline_rounded
        : (isPositive ? Icons.favorite_border_rounded : Icons.spa_outlined);

    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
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
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 6, 22, 22),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Kartu Sentiment Result
                            _StaggeredEntrance(
                              delayMs: 0,
                              child: LiquidGlassCard(
                                width: double.infinity,
                                radius: 22,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                  horizontal: 20,
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      'Sentiment Result',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Icon(
                                      faceIcon,
                                      size: 62,
                                      color: accentColor,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      result.displaySentiment,
                                      style: TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w800,
                                        color: accentColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        begin: 0,
                                        end: result.confidence,
                                      ),
                                      duration: const Duration(
                                        milliseconds: 800,
                                      ),
                                      curve: Curves.easeOutQuart,
                                      builder: (context, val, _) {
                                        return Text(
                                          'Confidence Score: ${val.toStringAsFixed(0)}%',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textMuted,
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween(
                                          begin: 0.5,
                                          end: result.probPositif / 100.0,
                                        ),
                                        duration: const Duration(
                                          milliseconds: 850,
                                        ),
                                        curve: Curves.easeOutQuart,
                                        builder: (context, barVal, _) {
                                          return LinearProgressIndicator(
                                            value: barVal,
                                            minHeight: 8,
                                            backgroundColor: AppColors.deepNavy,
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                  Color
                                                >(AppColors.skyCyan),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Positif ${result.probPositif.toStringAsFixed(2)}%',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.steelBlue,
                                          ),
                                        ),
                                        Text(
                                          'Negatif ${result.probNegatif.toStringAsFixed(2)}%',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.deepNavy,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 2. Kartu Pesan Dianalisis
                            _StaggeredEntrance(
                              delayMs: 70,
                              child: LiquidGlassCard(
                                width: double.infinity,
                                radius: 18,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pesan Dianalisis',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '"${result.originalText}"',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontStyle: FontStyle.italic,
                                        color: AppColors.textDark,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 3. Kartu Interpretation
                            _StaggeredEntrance(
                              delayMs: 130,
                              child: LiquidGlassCard(
                                width: double.infinity,
                                radius: 18,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Interpretation',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      result.interpretationText,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textDark,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 4. Kartu Kata yang berpengaruh
                            _StaggeredEntrance(
                              delayMs: 190,
                              child: LiquidGlassCard(
                                width: double.infinity,
                                radius: 18,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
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
                                          fontSize: 12.5,
                                          color: AppColors.textMuted,
                                        ),
                                      )
                                    else ...[
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: result.topWords.map((word) {
                                          final isWordPos = word.skor >= 0;
                                          final isSelected =
                                              _selectedWord == word;
                                          final pillBg = isWordPos
                                              ? posGreenBg
                                              : negRedBg;
                                          final pillText = isWordPos
                                              ? posGreenText
                                              : negRedText;

                                          return GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _selectedWord = isSelected
                                                    ? null
                                                    : word;
                                              });
                                            },
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 220,
                                              ),
                                              curve: Curves.easeOutQuart,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 13,
                                                    vertical: 7,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: pillBg,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? pillText
                                                      : pillText.withValues(
                                                          alpha: 0.25,
                                                        ),
                                                  width: isSelected ? 1.6 : 1.0,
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
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      AnimatedSize(
                                        duration: const Duration(
                                          milliseconds: 260,
                                        ),
                                        curve: Curves.easeOutQuart,
                                        alignment: Alignment.topCenter,
                                        child: _selectedWord == null
                                            ? const SizedBox.shrink()
                                            : Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 10,
                                                ),
                                                child: Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 8,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.softWhite,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          AppColors.borderLight,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'Token "${_selectedWord!.kata}" menyumbang skor '
                                                    '${_selectedWord!.skor >= 0 ? '+' : ''}${_selectedWord!.skor.toStringAsFixed(4)} '
                                                    '(${_selectedWord!.skor >= 0 ? 'mendorong sentimen Positif' : 'mendorong sentimen Negatif'}).',
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors.textDark,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 5. Panel Audit Perhitungan Model (White-Box AI)
                            _StaggeredEntrance(
                              delayMs: 250,
                              child: Theme(
                                data: Theme.of(
                                  context,
                                ).copyWith(dividerColor: Colors.transparent),
                                child: LiquidGlassCard(
                                  radius: 18,
                                  child: ExpansionTile(
                                    tilePadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    childrenPadding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      14,
                                    ),
                                    title: const Text(
                                      'Audit Perhitungan Model (White-Box AI)',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepNavy,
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
                            ),
                            const SizedBox(height: 14),

                            // 6. Kartu Ruang Jeda & Refleksi Diri
                            _StaggeredEntrance(
                              delayMs: 310,
                              child: LiquidGlassCard(
                                width: double.infinity,
                                radius: 18,
                                tintColor: wellnessColor,
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.92,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: wellnessColor.withValues(
                                            alpha: 0.22,
                                          ),
                                        ),
                                      ),
                                      child: Icon(
                                        wellnessIcon,
                                        size: 20,
                                        color: wellnessColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            result.wellnessTitle,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              color: wellnessColor,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            result.wellnessPrompt,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppColors.textDark,
                                              height: 1.45,
                                            ),
                                          ),
                                        ],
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
                    const SizedBox(height: 14),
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

class _StaggeredEntrance extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _StaggeredEntrance({required this.child, required this.delayMs});

  @override
  State<_StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<_StaggeredEntrance> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutQuart,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.025),
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutQuart,
        child: widget.child,
      ),
    );
  }
}
