import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/sentimen_result.dart';

typedef JsonMap = Map<String, dynamic>;

class SentimentApiService {
  SentimentApiService._();
  static final SentimentApiService instance = SentimentApiService._();

  // Default 127.0.0.1 agar langsung terhubung saat dijalankan di Chrome / Windows
  String baseUrl = 'http://127.0.0.1:5000';

  // Notifier status koneksi live untuk badge di AppBar
  final ValueNotifier<bool?> isOnlineNotifier = ValueNotifier<bool?>(null);

  Future<JsonMap> checkConnection([String? customUrl]) async {
    final targetUrl = (customUrl ?? baseUrl).trim();
    try {
      final response = await http
          .get(Uri.parse('$targetUrl/'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        isOnlineNotifier.value = true;
        return jsonDecode(response.body) as JsonMap;
      }
      isOnlineNotifier.value = false;
      throw Exception('Server merespons status ${response.statusCode}');
    } catch (e) {
      isOnlineNotifier.value = false;
      rethrow;
    }
  }

  Future<SentimentResult> analyzeMessage(String text) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/predict'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        isOnlineNotifier.value = false;
        throw Exception('Gagal memproses prediksi (${response.statusCode})');
      }

      isOnlineNotifier.value = true;
      final data = jsonDecode(response.body);
      final rawWords = (data['top_words'] as List?) ?? [];
      final parsedWords = rawWords.map((w) => WordScore.fromJson(w)).toList();

      double probPos = (data['prob_positif'] as num? ?? 50.0).toDouble();
      double probNeg = (data['prob_negatif'] as num? ?? 50.0).toDouble();
      double conf = (data['confidence'] as num? ?? 50.0).toDouble();
      int parsedLabel = (data['label'] as num? ?? -1).toInt();
      String sentimentText = (data['sentiment'] ?? 'Netral').toString();

      // Kunci ke Neutral jika skor seimbang (50% vs 50%) atau tidak ada kata yang cocok
      if ((probPos - probNeg).abs() < 1.0 || parsedWords.isEmpty) {
        probPos = 50.0;
        probNeg = 50.0;
        conf = 50.0;
        parsedLabel = -1;
        sentimentText = 'Netral';
      }

      return SentimentResult(
        originalText: text,
        cleanedText: (data['cleaned_text'] ?? '').toString(),
        sentimentLabel: sentimentText,
        label: parsedLabel,
        confidence: conf,
        probPositif: probPos,
        probNegatif: probNeg,
        bias: (data['bias'] as num? ?? 0.0).toDouble(),
        topWords: parsedWords,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      isOnlineNotifier.value = false;
      rethrow;
    }
  }
}
