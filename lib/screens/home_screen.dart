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
  final IconData icon;
  final String sampleText;

  const SampleTagItem({
    required this.label,
    required this.icon,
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
  final FocusNode _inputFocusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<SentimentResult> _history = [];
  String? _selectedSampleTag;
  String _historyFilter = 'Semua';
  bool _isInputFocused = false;

  static const int _maxChars = 500;

  final List<SampleTagItem> _sampleTags = const [
    SampleTagItem(
      label: 'Positif',
      icon: Icons.sentiment_satisfied_alt_rounded,
      sampleText:
          'Makasih banyak yaa sudah mau bantuin, hari ini aku merasa jauh lebih tenang.',
    ),
    SampleTagItem(
      label: 'Negatif',
      icon: Icons.sentiment_dissatisfied_rounded,
      sampleText:
          'Aku kecewa karena responnya lama banget dan tugas numpuk bikin stres.',
    ),
    SampleTagItem(
      label: 'Uji Negasi',
      icon: Icons.auto_fix_high_rounded,
      sampleText:
          'Awalnya sempat cemas, tapi sekarang sudah tidak sedih dan tidak kecewa lagi.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() => setState(() {}));
    _inputFocusNode.addListener(() {
      setState(() => _isInputFocused = _inputFocusNode.hasFocus);
    });
    _loadSavedHistory();
    SentimentApiService.instance.checkConnection().then(
      (_) {},
      onError: (_) {},
    );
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

  Future<void> _removeHistoryItem(SentimentResult item) async {
    setState(() {
      _history.remove(item);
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
    _inputFocusNode.dispose();
    super.dispose();
  }

  Route<void> _smoothRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutQuart,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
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
      _showSnackBar(
        'Tuliskan atau tempel pesan terlebih dahulu.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.push(
      context,
      _smoothRoute(
        ProcessingScreen(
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
        backgroundColor: isError ? AppColors.negativeCoral : AppColors.deepNavy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  int _countWords(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  void _openInfoAndApiDialog() {
    final urlController = TextEditingController(
      text: SentimentApiService.instance.baseUrl,
    );
    String statusInfo = 'Klik Tes Koneksi untuk mengecek';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => DefaultTabController(
          length: 2,
          child: AlertDialog(
            backgroundColor: AppColors.pureWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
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
                              color: AppColors.steelBlue.withValues(
                                alpha: 0.30,
                              ),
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
                              () => statusInfo = 'Menghubungkan...',
                            );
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
                  SentimentApiService.instance.baseUrl = urlController.text
                      .trim();
                  Navigator.pop(ctx);
                  SentimentApiService.instance.checkConnection().then(
                    (_) {},
                    onError: (_) {},
                  );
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
    final wordCount = _countWords(_messageController.text);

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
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

                        return LiquidGlassCard(
                          radius: 20,
                          onTap: _openInfoAndApiDialog,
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
                                      AnimatedOpacity(
                                        opacity: wordCount > 0 ? 1.0 : 0.0,
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        child: Text(
                                          '$wordCount kata',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.steelBlue,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Kartu Input Liquid Glass dengan Focus Glow
                                  LiquidGlassCard(
                                    radius: 20,
                                    borderHighlightColor: _isInputFocused
                                        ? AppColors.steelBlue.withValues(
                                            alpha: 0.65,
                                          )
                                        : null,
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      14,
                                      16,
                                      12,
                                    ),
                                    child: Column(
                                      children: [
                                        TextField(
                                          focusNode: _inputFocusNode,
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
                                                          8,
                                                        ),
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
                                                          horizontal: 6,
                                                          vertical: 3,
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

                                  // Sample Tags Interaktif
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
                                      return isSelected
                                          ? GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _selectedSampleTag = null;
                                                  _messageController.clear();
                                                });
                                              },
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 220,
                                                ),
                                                curve: Curves.easeOutQuart,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 8,
                                                    ),
                                                decoration: BoxDecoration(
                                                  gradient:
                                                      const LinearGradient(
                                                        colors: [
                                                          AppColors.steelBlue,
                                                          AppColors.deepNavy,
                                                        ],
                                                      ),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppColors.deepNavy
                                                          .withValues(
                                                            alpha: 0.2,
                                                          ),
                                                      blurRadius: 8,
                                                      offset: const Offset(
                                                        0,
                                                        3,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      tag.icon,
                                                      size: 14,
                                                      color: AppColors.skyCyan,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      tag.label,
                                                      style: const TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          : LiquidGlassCard(
                                              radius: 20,
                                              onTap: () {
                                                setState(() {
                                                  _selectedSampleTag =
                                                      tag.label;
                                                  _messageController.text =
                                                      tag.sampleText;
                                                });
                                              },
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 14,
                                                    vertical: 8,
                                                  ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    tag.icon,
                                                    size: 14,
                                                    color: AppColors.steelBlue,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    tag.label,
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors.textDark,
                                                    ),
                                                  ),
                                                ],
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
      onTap: () => _scaffoldKey.currentState?.openDrawer(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Mood',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              Row(
                children: [
                  Text(
                    '$total jurnal',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.steelBlue,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.steelBlue,
                  ),
                ],
              ),
            ],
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
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: posRatio),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutQuart,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: AppColors.trackMuted,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.skyCyan,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryDrawer() {
    final filteredHistory = _history.where((item) {
      if (_historyFilter == 'Positif') return item.label == 1;
      if (_historyFilter == 'Negatif') return item.label == 0;
      if (_historyFilter == 'Netral') return item.label == -1;
      return true;
    }).toList();

    const filterOptions = ['Semua', 'Positif', 'Negatif', 'Netral'];

    return Drawer(
      width: 320,
      backgroundColor: AppColors.pureWhite,
      child: LiquidGlassBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 12, 10),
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

              // Baris Filter Proporsional (Tidak Terpotong)
              if (_history.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: List.generate(filterOptions.length, (idx) {
                      final filterName = filterOptions[idx];
                      final active = _historyFilter == filterName;

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: idx == filterOptions.length - 1 ? 0 : 6,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _historyFilter = filterName);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutQuart,
                              padding: const EdgeInsets.symmetric(
                                vertical: 7,
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.deepNavy
                                    : Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: active
                                      ? AppColors.deepNavy
                                      : AppColors.borderLight,
                                ),
                                boxShadow: active
                                    ? [
                                        BoxShadow(
                                          color: AppColors.deepNavy.withValues(
                                            alpha: 0.18,
                                          ),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    filterName,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? Colors.white
                                          : AppColors.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

              const Divider(height: 1, color: AppColors.borderLight),

              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutQuart,
                  switchOutCurve: Curves.easeInCubic,
                  child: filteredHistory.isEmpty
                      ? Center(
                          key: ValueKey('empty_$_historyFilter'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _history.isEmpty
                                  ? 'Belum ada riwayat pesan tersimpan.'
                                  : 'Tidak ada catatan dengan kategori $_historyFilter.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          key: ValueKey('list_$_historyFilter'),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          itemCount: filteredHistory.length,
                          separatorBuilder: (_, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filteredHistory[index];
                            final isPos = item.label == 1;
                            final badgeColor = item.label == -1
                                ? AppColors.neutralSlate
                                : (isPos
                                      ? const Color(0xFF129468)
                                      : const Color(0xFFD63B4D));

                            return Dismissible(
                              key: ValueKey(
                                '${item.timestamp.toIso8601String()}_${item.originalText.hashCode}',
                              ),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _removeHistoryItem(item),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 18),
                                decoration: BoxDecoration(
                                  color: AppColors.negativeCoral.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.negativeCoral,
                                ),
                              ),
                              child: LiquidGlassCard(
                                radius: 16,
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    _smoothRoute(ResultScreen(result: item)),
                                  );
                                },
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  11,
                                  6,
                                  11,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.originalText,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textDark,
                                              height: 1.35,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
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
                                      onPressed: () => _removeHistoryItem(item),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
