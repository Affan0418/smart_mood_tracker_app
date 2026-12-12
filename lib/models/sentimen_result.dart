class WordScore {
  final String kata;
  final double skor;
  final String arah;

  WordScore({
    required this.kata,
    required this.skor,
    required this.arah,
  });

  factory WordScore.fromJson(dynamic json) {
    return WordScore(
      kata: (json['kata'] ?? '').toString(),
      skor: (json['skor'] as num? ?? 0).toDouble(),
      arah: (json['arah'] ?? 'Netral').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kata': kata,
      'skor': skor,
      'arah': arah,
    };
  }
}

class SentimentResult {
  final String originalText;
  final String cleanedText;
  final String sentimentLabel;
  final int label; // 1 = Positive, 0 = Negative, -1 = Neutral
  final double confidence;
  final double probPositif;
  final double probNegatif;
  final double bias;
  final List<WordScore> topWords;
  final DateTime timestamp;

  SentimentResult({
    required this.originalText,
    required this.cleanedText,
    required this.sentimentLabel,
    required this.label,
    required this.confidence,
    required this.probPositif,
    required this.probNegatif,
    required this.bias,
    required this.topWords,
    required this.timestamp,
  });

  factory SentimentResult.fromJson(dynamic json) {
    final rawWords = (json['topWords'] as List?) ?? [];
    final wordList = rawWords.map((w) => WordScore.fromJson(w)).toList();

    double probPos = (json['probPositif'] as num? ?? 50.0).toDouble();
    double probNeg = (json['probNegatif'] as num? ?? 50.0).toDouble();
    double conf = (json['confidence'] as num? ?? 50.0).toDouble();
    int parsedLabel = (json['label'] as num? ?? -1).toInt();

    if ((probPos - probNeg).abs() < 1.0 || wordList.isEmpty) {
      probPos = 50.0;
      probNeg = 50.0;
      conf = 50.0;
      parsedLabel = -1;
    }

    return SentimentResult(
      originalText: (json['originalText'] ?? '').toString(),
      cleanedText: (json['cleanedText'] ?? '').toString(),
      sentimentLabel: parsedLabel == -1
          ? 'Netral'
          : (json['sentimentLabel'] ?? 'Netral').toString(),
      label: parsedLabel,
      confidence: conf,
      probPositif: probPos,
      probNegatif: probNeg,
      bias: (json['bias'] as num? ?? 0.0).toDouble(),
      topWords: wordList,
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'originalText': originalText,
      'cleanedText': cleanedText,
      'sentimentLabel': sentimentLabel,
      'label': label,
      'confidence': confidence,
      'probPositif': probPositif,
      'probNegatif': probNegatif,
      'bias': bias,
      'topWords': topWords.map((w) => w.toJson()).toList(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  String get displaySentiment {
    if (label == 1) return 'Positive';
    if (label == 0) return 'Negative';
    return 'Neutral';
  }

  String get interpretationText {
    if (label == 1) {
      if (confidence >= 80) {
        return 'Pesan ini memiliki tone positif yang kuat. Terdeteksi ekspresi apresiasi, kelegaan, atau suasana hati yang baik.';
      }
      return 'Pesan ini cenderung memiliki tone positif dengan nuansa ramah atau optimis.';
    } else if (label == 0) {
      if (confidence >= 80) {
        return 'Pesan ini terdeteksi memiliki tone negatif yang kuat. Terdapat indikasi kelelahan emosional, stres, atau kekecewaan.';
      }
      return 'Pesan ini terdeteksi memiliki tone negatif. Terdapat indikasi ketidakpuasan atau kekecewaan.';
    }
    return 'Pesan ini bersifat netral atau belum mengandung kata kunci emosional yang dominan di dalam kosakata model.';
  }

  String get wellnessTitle {
    if (label == 1) return 'Pertahankan Energi Positifmu';
    if (label == 0) return 'Ruang Jeda & Refleksi Diri';
    return 'Catatan Observasi Netral';
  }

  String get wellnessPrompt {
    if (label == 1) {
      return 'Momen baik layak dicatat. Hal kecil apa hari ini yang paling ingin kamu syukuri atau ulangi besok?';
    } else if (label == 0) {
      return 'Tidak apa-apa merasa lelah atau kecewa. Tarik napas sejenak—satu hal ringan apa yang bisa kamu lakukan untuk menenangkan pikiran hari ini?';
    }
    return 'Suasana hatimu terpantau stabil. Coba tuliskan satu target sederhana agar harimu terasa lebih terarah.';
  }
}