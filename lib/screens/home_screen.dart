import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/sentimen_result.dart';
import '../services/sentiment_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_pill_button.dart';
import 'processing_screen.dart';
import 'result_screen.dart';

class SampleMessage {
  final String tag;
  final String text;

  const SampleMessage({
    required this.tag,
    required this.text,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _messageController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<SentimentResult> _history = [];

  static const int _maxChars = 500;

  final List<SampleMessage> _sampleMessages = const [
    SampleMessage(
      tag: 'Positif',
      text: 'Makasih banyak yaa sudah mau bantuin, hari ini aku merasa jauh lebih tenang.',
    ),
    SampleMessage(
      tag: 'Negatif',
      text: 'Aku kecewa karena responnya lama banget dan tugas numpuk bikin stres.',
    ),
    SampleMessage(
      tag: 'Uji Negasi',
      text: 'Awalnya sempat cemas, tapi sekarang sudah tidak sedih dan tidak kecewa lagi.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() => setState(() {}));
    // Cek status server otomatis saat layar dibuka
    SentimentApiService.instance.checkConnection().then((_) {}, onError: (_) {});
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final pasted = data?.text?.trim() ?? '';
    if (pasted.isEmpty) {
      _showSnackBar('Clipboard kosong.', isError: true);
      return;
    }
    _messageController.text = pasted.length > _maxChars
        ? pasted.substring(0, _maxChars)
        : pasted;
  }

  void _startAnalysis() {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      _showSnackBar('Tuliskan atau tempel pesan terlebih dahulu.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProcessingScreen(
          text: text,
          onCompleted: (result) {
            setState(() {
              _history.insert(0, result);
              _messageController.clear();
            });
          },
          onError: (errorMessage) {
            _showSnackBar(errorMessage, isError: true);
          },
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.negativeRed : AppColors.deepPurple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openInfoAndApiDialog() {
    final urlController =
        TextEditingController(text: SentimentApiService.instance.baseUrl);
    String statusInfo = 'Klik Tes Koneksi untuk mengecek';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text(
            'Konfigurasi Backend AI',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: AppColors.textDark,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Model: Logistic Regression (NumPy From Scratch)\n'
                '• Chrome / Windows: http://127.0.0.1:5000\n'
                '• HP Android (Wi-Fi): http://[IP_LAPTOP]:5000',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: urlController,
                style: const TextStyle(fontSize: 13.5),
                decoration: InputDecoration(
                  labelText: 'Alamat Server Flask',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Status: $statusInfo',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepPurple,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                setDialogState(() => statusInfo = 'Menghubungkan...');
                try {
                  final info = await SentimentApiService.instance
                      .checkConnection(urlController.text);
                  setDialogState(() {
                    statusInfo =
                        'Online (${info['vocab_size']} kosakata siap)';
                  });
                } catch (_) {
                  setDialogState(() {
                    statusInfo = 'Offline. Pastikan py app_api.py berjalan.';
                  });
                }
              },
              child: const Text('Tes Koneksi'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
              ),
              onPressed: () {
                SentimentApiService.instance.baseUrl =
                    urlController.text.trim();
                Navigator.pop(ctx);
                SentimentApiService.instance
                    .checkConnection()
                    .then((_) {}, onError: (_) {});
                _showSnackBar('Alamat server disimpan.');
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLen = _messageController.text.length;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildHistoryDrawer(),
      body: Container(
        decoration: AppTheme.mainBackgroundGradient,
        child: SafeArea(
          child: Column(
            children: [
              // Custom AppBar dengan Live Status Pill
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Riwayat Analisis (${_history.length})',
                      icon: Badge(
                        isLabelVisible: _history.isNotEmpty,
                        label: Text('${_history.length}'),
                        backgroundColor: AppColors.primaryPurple,
                        child: const Icon(Icons.notes_rounded, size: 26),
                      ),
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    const Expanded(
                      child: Text(
                        'Detect Chat Tone',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    // Live API Status Pill
                    ValueListenableBuilder<bool?>(
                      valueListenable: SentimentApiService.instance.isOnlineNotifier,
                      builder: (context, isOnline, _) {
                        final dotColor = isOnline == null
                            ? Colors.amber
                            : (isOnline ? AppColors.positiveGreen : AppColors.negativeRed);
                        final label = isOnline == null
                            ? 'Cek'
                            : (isOnline ? 'Online' : 'Offline');

                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: _openInfoAndApiDialog,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: dotColor,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Konten Utama
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 6, 22, 22),
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Kartu Ringkasan Mood Sesi Ini
                                  if (_history.isNotEmpty) ...[
                                    _buildMoodSummaryCard(),
                                    const SizedBox(height: 16),
                                  ],

                                  // Header Input + Quick Actions
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Paste or type your message',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          _buildMiniAction(
                                            icon: Icons.content_paste_rounded,
                                            label: 'Paste',
                                            onTap: _pasteFromClipboard,
                                          ),
                                          if (currentLen > 0) ...[
                                            const SizedBox(width: 8),
                                            _buildMiniAction(
                                              icon: Icons.close_rounded,
                                              label: 'Clear',
                                              onTap: () =>
                                                  _messageController.clear(),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Kotak Input Glassmorphic
                                  Container(
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 14, 16, 12),
                                    decoration: AppTheme.glassCard(
                                      radius: 20,
                                      color: AppColors.cardInput,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        TextField(
                                          controller: _messageController,
                                          maxLines: 5,
                                          maxLength: _maxChars,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textDark,
                                            height: 1.45,
                                          ),
                                          decoration: const InputDecoration(
                                            hintText:
                                                'Tulis atau tempel chat / jurnal harianmu di sini...',
                                            hintStyle: TextStyle(
                                              color: AppColors.textMuted,
                                              fontSize: 13.5,
                                            ),
                                            border: InputBorder.none,
                                            counterText: '',
                                            isDense: true,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '$currentLen/$_maxChars',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textMuted,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  const Text(
                                    'Contoh pesan cepat:',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  ..._sampleMessages.map((item) {
                                    final tag = item.tag;
                                    final text = item.text;
                                    final isPos = tag == 'Positif';
                                    final isNeg = tag == 'Negatif';
                                    final tagColor = isPos
                                        ? AppColors.positiveGreen
                                        : (isNeg
                                            ? AppColors.negativeRed
                                            : AppColors.primaryPurple);

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () {
                                          _messageController.text = text;
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 11,
                                          ),
                                          decoration: AppTheme.glassCard(
                                            radius: 16,
                                            color: AppColors.cardInput,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: tagColor.withValues(
                                                      alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  tag,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: tagColor,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  '"$text"',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.textDark,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          GradientPillButton(
                            label: 'Analyze Tone',
                            icon: Icons.auto_awesome_rounded,
                            onPressed: _startAnalysis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 13.5, color: AppColors.deepPurple),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodSummaryCard() {
    final pos = _history.where((e) => e.label == 1).length;
    final neg = _history.where((e) => e.label == 0).length;
    final total = _history.length;
    final posRatio = total == 0 ? 0.5 : pos / total;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.glassCard(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Mood Sesi Ini',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                '$pos Positif • $neg Negatif',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: posRatio,
              minHeight: 7,
              backgroundColor: AppColors.negativeRed.withValues(alpha: 0.35),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.positiveGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryDrawer() {
    return Drawer(
      backgroundColor: AppColors.cardSurface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat Analisis',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (_history.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => _history.clear()),
                      child: const Text('Hapus'),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (_history.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'Belum ada riwayat pesan yang dianalisis.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _history.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = _history[index];
                    final isPos = item.label == 1;
                    final badgeColor = item.label == -1
                        ? AppColors.neutralSlate
                        : (isPos
                            ? AppColors.positiveGreen
                            : AppColors.negativeRed);

                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      tileColor: Colors.white.withValues(alpha: 0.75),
                      title: Text(
                        item.originalText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${item.displaySentiment} • ${item.confidence.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: badgeColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResultScreen(result: item),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}