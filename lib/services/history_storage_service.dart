import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sentimen_result.dart';

class HistoryStorageService {
  HistoryStorageService._();
  static final HistoryStorageService instance = HistoryStorageService._();

  static const String _storageKey = 'tonesense_journal_history_v1';

  Future<List<SentimentResult>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_storageKey);
    if (rawJson == null || rawJson.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawJson) as List;
      return decoded.map((item) => SentimentResult.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<SentimentResult> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
