import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/sentimen_result.dart';
import '../services/history_storage_service.dart';
import '../services/sentiment_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_pill_button.dart';
import '../widgets/liquid_glass_card.dart';
import 'processing_screen.dart';
import 'result_screen.dart';

class SampleTagItem {
  final String label;
  final String sampleText;

  const SampleTagItem({
    required this.label,
    required this.sampleText,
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
  List<SentimentResult> _history = [];
  String? _selectedSampleTag;

  static const int _maxChars = 500;

  final List<SampleTagItem> _sampleTags = const [
    SampleTagItem(
      label: 'Positif',
      sampleText:
          'Makasih banyak yaa sudah mau bantuin, hari ini aku merasa jauh lebih tenang.',
    ),
    SampleTagItem(
      label: 'Negatif',
      sampleText:
          'Aku kecewa karena responnya lama banget dan tugas numpuk bikin stres.',
    ),
    SampleTagItem(
      label: 'Uji Negasi',
      sampleText:
          'Awalnya sempat cemas, tapi sekarang sudah tidak sedih dan tidak kecewa lagi.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() => setState(() {}));
    _loadSavedHistory();
    SentimentApiService.instance.checkConnection().then((_) {}, onError: (_) {});
  }

  Future<void> _loadSavedHistory() async {
    final saved = await HistoryStorageService.instance.loadHistory();
    if (!mounted) return;
    setState(() {
      _history = saved;
    });
  }

  Future<void> _addAndPersistResult(SentimentResult result) async {
    setState(() {
      _history.insert(0, result);
      _messageController.clear();
      _selectedSampleTag = null;
    });
    await HistoryStorageService.instance.saveHistory(_history);
  }

  Future<void> _removeHistoryItem(int index) async {
    setState(() {
      _history.removeAt(index);
    });
    await HistoryStorageService.instance.saveHistory(_history);
  }

  Future<void> _clearAllHistory() async {
    setState(() {
      _history.clear();
    });
    await HistoryStorageService.instance.clearHistory();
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
    setState(() {
      _selectedSampleTag = null;
      _messageController.text = pasted.length > _maxChars
          ? pasted.substring(0, _maxChars)
          : pasted;
    });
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
            _addAndPersistResult(result);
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
        backgroundColor:
            isError ? AppColors.negativeCoral : AppColors.deepNavy,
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
        builder: (ctx, setDialogState) => DefaultTabController(
          length: 2,
          child: AlertDialog(
            backgroundColor: AppColors.pureWhite,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ToneSense AI Engine',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: TabBar(
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppColors.deepNavy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textMuted,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: const [
                      Tab(text: 'Benchmark Model'),
                      Tab(text: 'Server API'),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 340,
              height: 230,
              child: TabBarView(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.skyCyan.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.steelBlue.withValues(alpha: 0.30),
                            ),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Champion: Logistic Regression (NumPy)',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.deepNavy,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Akurasi Uji: 87.44% (581 sampel uji)\n'
                                'Hyperparameter: C = 5.0 • lr = 0.2 • epochs = 500',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textDark,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Perbandingan 3 Kandidat Model (From Scratch):',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildBenchmarkRow(
                          '1. Logistic Regression',
                          '87.44% • Terpilih',
                          true,
                        ),
                        _buildBenchmarkRow(
                          '2. Support Vector Machine',
                          'Linear Margin (Tuned C, lr)',
                          false,
                        ),
                        _buildBenchmarkRow(
                          '3. Multinomial Naive Bayes',
                          'Laplace Smoothing (Tuned α)',
                          false,
                        ),
                      ],
                    ),
                  ),
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '• Chrome / Windows: http://127.0.0.1:5000\n'
                          '• HP Android (Wi-Fi): http://[IP_LAPTOP]:5000',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: urlController,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            labelText: 'Alamat Server Flask',
                            filled: true,
                            fillColor: AppColors.softWhite,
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
                            color: AppColors.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            setDialogState(
                                () => statusInfo = 'Menghubungkan...');
                            try {
                              final info = await SentimentApiService.instance
                                  .checkConnection(urlController.text);
                              setDialogState(() {
                                statusInfo =
                                    'Online (${info['vocab_size']} kosakata siap)';
                              });
                            } catch (_) {
                              setDialogState(() {
                                statusInfo =
                                    'Offline. Pastikan python app_api.py jalan.';
                              });
                            }
                          },
                          icon: const Icon(Icons.wifi_tethering, size: 16),
                          label: const Text('Tes Koneksi'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepNavy,
                ),
                onPressed: () {
                  SentimentApiService.instance.baseUrl =
                      urlController.text.trim();
                  Navigator.pop(ctx);
                  SentimentApiService.instance
                      .checkConnection()
                      .then((_) {}, onError: (_) {});
                  _showSnackBar('Konfigurasi server diperbarui.');
                },
                child: const Text('Simpan IP'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBenchmarkRow(String title, String subtitle, bool isChampion) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isChampion ? FontWeight.w800 : FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isChampion ? AppColors.steelBlue : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  String _formatShortTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final currentLen = _messageController.text.length;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.pureWhite,
      drawer: _buildHistoryDrawer(),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Riwayat Jurnal (${_history.length})',
                      icon: Badge(
                        isLabelVisible: _history.isNotEmpty,
                        label: Text('${_history.length}'),
                        backgroundColor: AppColors.deepNavy,
                        child: const Icon(
                          Icons.menu_rounded,
                          size: 24,
                          color: AppColors.textDark,
                        ),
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
                    ValueListenableBuilder<bool?>(
                      valueListenable:
                          SentimentApiService.instance.isOnlineNotifier,
                      builder: (context, isOnline, _) {
                        final dotColor = isOnline == null
                            ? Colors.amber
                            : (isOnline
                                ? AppColors.positiveTeal
                                : AppColors.negativeCoral);
                        final label = isOnline == null
                            ? 'Cek'
                            : (isOnline ? 'Online' : 'Offline');

                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: _openInfoAndApiDialog,
                          child: LiquidGlassCard(
                            radius: 20,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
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
                                    color: AppColors.deepNavy,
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
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_history.isNotEmpty) ...[
                                    _buildMoodSummaryCard(),
                                    const SizedBox(height: 18),
                                  ],
                                  const Text(
                                    'Paste or type your message',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // Kartu Input Liquid Glass
                                  LiquidGlassCard(
                                    radius: 20,
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 14, 16, 12),
                                    child: Column(
                                      children: [
                                        TextField(
                                          controller: _messageController,
                                          maxLines: 5,
                                          maxLength: _maxChars,
                                          onChanged: (_) {
                                            if (_selectedSampleTag != null) {
                                              _selectedSampleTag = null;
                                            }
                                          },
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
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '$currentLen/$_maxChars',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textMuted,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                if (currentLen > 0) ...[
                                                  InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    onTap: () {
                                                      setState(() {
                                                        _messageController
                                                            .clear();
                                                        _selectedSampleTag =
                                                            null;
                                                      });
                                                    },
                                                    child: const Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      child: Text(
                                                        'Clear',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .textMuted,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                ],
                                                InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  onTap: _pasteFromClipboard,
                                                  child: const Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 4,
                                                      vertical: 2,
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .content_paste_rounded,
                                                          size: 14,
                                                          color: AppColors
                                                              .steelBlue,
                                                        ),
                                                        SizedBox(width: 4),
                                                        Text(
                                                          'Paste',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: AppColors
                                                                .deepNavy,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  // Sample Tags Liquid Glass
                                  const Text(
                                    'Sample Tags:',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _sampleTags.map((tag) {
                                      final isSelected =
                                          _selectedSampleTag == tag.label;
                                      return InkWell(
                                        borderRadius: BorderRadius.circular(20),
                                        onTap: () {
                                          setState(() {
                                            _selectedSampleTag = tag.label;
                                            _messageController.text =
                                                tag.sampleText;
                                          });
                                        },
                                        child: isSelected
                                            ? Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 7,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.deepNavy,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  tag.label,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              )
                                            : LiquidGlassCard(
                                                radius: 20,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 7,
                                                ),
                                                child: Text(
                                                  tag.label,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.textDark,
                                                  ),
                                                ),
                                              ),
                                      );
                                    }).toList(),
                                  ),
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

  Widget _buildMoodSummaryCard() {
    final pos = _history.where((e) => e.label == 1).length;
    final neg = _history.where((e) => e.label == 0).length;
    final total = _history.length;
    final posRatio = total == 0 ? 0.5 : pos / total;

    return LiquidGlassCard(
      width: double.infinity,
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Mood:',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$pos Positif  •  $neg Negatif',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: posRatio,
              minHeight: 7,
              backgroundColor: AppColors.trackMuted,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.skyCyan),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryDrawer() {
    return Drawer(
      backgroundColor: AppColors.pureWhite,
      child: LiquidGlassBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Riwayat Jurnal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    if (_history.isNotEmpty)
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: _clearAllHistory,
                        child: const Text('Hapus Semua'),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.borderLight),
              if (_history.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      'Belum ada riwayat pesan tersimpan.',
                      style:
                          TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: _history.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = _history[index];
                      final isPos = item.label == 1;
                      final badgeColor = item.label == -1
                          ? AppColors.neutralSlate
                          : (isPos
                              ? AppColors.positiveTeal
                              : AppColors.negativeCoral);

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResultScreen(result: item),
                            ),
                          );
                        },
                        child: LiquidGlassCard(
                          radius: 16,
                          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.originalText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${item.displaySentiment} (${item.confidence.toStringAsFixed(0)}%) • ${_formatShortTime(item.timestamp)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: badgeColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Hapus item',
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: AppColors.textMuted,
                                ),
                                onPressed: () => _removeHistoryItem(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}