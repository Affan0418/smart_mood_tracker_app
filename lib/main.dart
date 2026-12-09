import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const SmartMoodApp());
}

class SmartMoodApp extends StatelessWidget {
  const SmartMoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Mood & Journal Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8),
          primary: const Color(0xFF1E3A8A),
          secondary: const Color(0xFF2563EB),
          tertiary: const Color(0xFF0284C7),
          surface: const Color(0xFFF8FAFC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      home: const MoodTrackerHomePage(),
    );
  }
}

class WordScore {
  final String kata;
  final double skor;
  final String arah;

  WordScore({required this.kata, required this.skor, required this.arah});

  factory WordScore.fromJson(dynamic json) {
    return WordScore(
      kata: (json['kata'] ?? '').toString(),
      skor: (json['skor'] as num? ?? 0).toDouble(),
      arah: (json['arah'] ?? 'Netral').toString(),
    );
  }
}

class MoodEntry {
  final String text;
  final String cleanedText;
  final String sentiment;
  final int label;
  final double confidence;
  final double probPositif;
  final double probNegatif;
  final double bias;
  final List<WordScore> topWords;
  final DateTime timestamp;

  MoodEntry({
    required this.text,
    required this.cleanedText,
    required this.sentiment,
    required this.label,
    required this.confidence,
    required this.probPositif,
    required this.probNegatif,
    required this.bias,
    required this.topWords,
    required this.timestamp,
  });
}

class MoodTrackerHomePage extends StatefulWidget {
  const MoodTrackerHomePage({super.key});

  @override
  State<MoodTrackerHomePage> createState() => _MoodTrackerHomePageState();
}

class _MoodTrackerHomePageState extends State<MoodTrackerHomePage> {
  final TextEditingController _journalController = TextEditingController();

  // Default 127.0.0.1 agar langsung terhubung di Chrome & Windows laptop
  String _serverUrl = 'http://127.0.0.1:5000';
  bool _isLoading = false;
  MoodEntry? _latestResult;
  final List<MoodEntry> _history = [];

  final List<String> _contohCurhatan = [
    'Hari ini aku merasa jauh lebih tenang, senang, dan bersyukur atas pencapaian kecilku.',
    'Rasanya capek banget sama tugas kuliah, tidak senang dan mulai burnout.',
    'Awalnya sempat cemas dan ovt, tapi setelah istirahat sekarang sudah membaik.',
  ];

  Future<void> _testServerConnection(String urlToTest) async {
    try {
      final res = await http
          .get(Uri.parse('$urlToTest/'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        _showSnackBar(
          'Terhubung! Model: ${body['model']} (${body['vocab_size']} kosakata)',
          isError: false,
        );
      } else {
        _showSnackBar(
          'Server merespons status ${res.statusCode}',
          isError: true,
        );
      }
    } catch (_) {
      _showSnackBar(
        'Tidak dapat menjangkau $urlToTest. Cek IP & app_api.py.',
        isError: true,
      );
    }
  }

  Future<void> _analyzeSentiment() async {
    final text = _journalController.text.trim();
    if (text.isEmpty) {
      _showSnackBar(
        'Tuliskan catatan jurnal atau perasaanmu terlebih dahulu.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final response = await http
          .post(
            Uri.parse('$_serverUrl/predict'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rawWords = (data['top_words'] as List?) ?? [];
        final parsedWords = rawWords
            .map((item) => WordScore.fromJson(item))
            .toList();

        final entry = MoodEntry(
          text: text,
          cleanedText: (data['cleaned_text'] ?? '').toString(),
          sentiment: (data['sentiment'] ?? 'Tidak Diketahui').toString(),
          label: (data['label'] as num? ?? 0).toInt(),
          confidence: (data['confidence'] as num? ?? 0).toDouble(),
          probPositif: (data['prob_positif'] as num? ?? 0).toDouble(),
          probNegatif: (data['prob_negatif'] as num? ?? 0).toDouble(),
          bias: (data['bias'] as num? ?? 0.0).toDouble(),
          topWords: parsedWords,
          timestamp: DateTime.now(),
        );

        setState(() {
          _latestResult = entry;
          _history.insert(0, entry);
          _journalController.clear();
        });
      } else {
        _showSnackBar(
          'Server merespons error (${response.statusCode}).',
          isError: true,
        );
      }
    } catch (_) {
      _showSnackBar(
        'Gagal terhubung ke $_serverUrl. Pastikan py app_api.py sedang berjalan.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError
            ? const Color(0xFFB91C1C)
            : const Color(0xFF1E3A8A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openServerConfigDialog() {
    final urlController = TextEditingController(text: _serverUrl);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Pengaturan Server API',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '• Chrome / Windows: http://127.0.0.1:5000\n'
              '• Emulator Android: http://10.0.2.2:5000\n'
              '• HP Android Fisik: http://[IP_WIFI_LAPTOP]:5000',
              style: TextStyle(
                fontSize: 12.5,
                color: Color(0xFF475569),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'Alamat Backend Flask',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => _testServerConnection(urlController.text.trim()),
            child: const Text('Tes Koneksi'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
            ),
            onPressed: () {
              final newUrl = urlController.text.trim();
              setState(() => _serverUrl = newUrl);
              Navigator.pop(context);
              _testServerConnection(newUrl);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m WIB';
  }

  @override
  void dispose() {
    _journalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posCount = _history.where((e) => e.label == 1).length;
    final negCount = _history.where((e) => e.label == 0).length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Smart Mood & Journal Tracker',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              'Mental Health Sentiment AI • From Scratch',
              style: TextStyle(fontSize: 11.5, color: Color(0xFFBFDBFE)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Atur IP Server API',
            onPressed: _openServerConfigDialog,
            icon: const Icon(Icons.settings_ethernet),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner Ringkasan Mood
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x331E3A8A),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Total Jurnal',
                        '${_history.length}',
                        Icons.auto_stories_outlined,
                      ),
                      _buildStatItem(
                        'Positif',
                        '$posCount',
                        Icons.sentiment_satisfied_alt,
                      ),
                      _buildStatItem(
                        'Negatif',
                        '$negCount',
                        Icons.sentiment_dissatisfied,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Kartu Input Jurnal
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFDBEAFE)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bagaimana perasaanmu hari ini?',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _journalController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText:
                                'Tulis curhatan atau catatan harianmu di sini...',
                            hintStyle: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13.5,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Contoh kalimat uji cepat:',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: List.generate(_contohCurhatan.length, (i) {
                            return ActionChip(
                              backgroundColor: const Color(0xFFEFF6FF),
                              side: const BorderSide(color: Color(0xFFBFDBFE)),
                              label: Text(
                                'Contoh ${i + 1}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF1D4ED8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () {
                                _journalController.text = _contohCurhatan[i];
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF1D4ED8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _isLoading ? null : _analyzeSentiment,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.psychology_alt),
                            label: Text(
                              _isLoading
                                  ? 'Menganalisis Sentimen...'
                                  : 'Analisis Sentimen Mood',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Kartu Hasil Analisis & Audit Kata (White-Box AI)
                if (_latestResult != null) ...[
                  const SizedBox(height: 16),
                  _buildResultCard(_latestResult!),
                ],

                // Riwayat Jurnal
                if (_history.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Riwayat Jurnal & Mood',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _history.clear();
                            _latestResult = null;
                          });
                        },
                        child: const Text(
                          'Hapus Semua',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ..._history.map((item) => _buildHistoryTile(item)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFBFDBFE), size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Color(0xFFDBEAFE), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildResultCard(MoodEntry res) {
    final isPos = res.label == 1;
    final isNeutral = res.label == -1;
    final statusColor = isNeutral
        ? const Color(0xFF475569)
        : (isPos ? const Color(0xFF047857) : const Color(0xFFB91C1C));
    final bgBadge = isNeutral
        ? const Color(0xFFE2E8F0)
        : (isPos ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2));

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF93C5FD), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: bgBadge,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isNeutral
                            ? Icons.help_outline
                            : (isPos
                                  ? Icons.check_circle
                                  : Icons.warning_rounded),
                        color: statusColor,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Sentimen ${res.sentiment}',
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${res.confidence.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: res.probPositif / 100.0,
                minHeight: 10,
                backgroundColor: const Color(0xFFFECACA),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF10B981),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Positif: ${res.probPositif}%',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF047857),
                  ),
                ),
                Text(
                  'Negatif: ${res.probNegatif}%',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFB91C1C),
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Text(
              'Hasil Preprocessing: "${res.cleanedText}"',
              style: const TextStyle(
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Bias Model (b): ${res.bias >= 0 ? '+' : ''}${res.bias}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 10),
            const Text(
              'Audit Bobot Fitur Aktif (TF-IDF × w):',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 6),
            if (res.topWords.isEmpty)
              const Text(
                'Tidak ada kata yang cocok dengan kosakata model.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: res.topWords.map((w) {
                  final positif = w.skor >= 0;
                  return Chip(
                    backgroundColor: positif
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFEF2F2),
                    side: BorderSide(
                      color: positif
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFFFCA5A5),
                    ),
                    label: Text(
                      '${w.kata} (${positif ? '+' : ''}${w.skor.toStringAsFixed(2)})',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: positif
                            ? const Color(0xFF065F46)
                            : const Color(0xFF991B1B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(MoodEntry item) {
    final isPos = item.label == 1;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: () => setState(() => _latestResult = item),
        leading: CircleAvatar(
          backgroundColor: isPos
              ? const Color(0xFFD1FAE5)
              : const Color(0xFFFEE2E2),
          child: Icon(
            isPos
                ? Icons.sentiment_satisfied_alt
                : Icons.sentiment_dissatisfied,
            color: isPos ? const Color(0xFF047857) : const Color(0xFFB91C1C),
          ),
        ),
        title: Text(
          item.text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '${item.sentiment} (${item.confidence.toStringAsFixed(1)}%) • ${_formatTime(item.timestamp)}',
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
      ),
    );
  }
}
