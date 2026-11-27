import 'package:flutter/material.dart';
import '../theme/konsol_colors.dart';
import '../models/mission_item.dart';
import '../models/spaceflight_article.dart';
import '../services/api_service.dart';

/// Halaman 3: Konsumsi API eksternal Spaceflight News.
/// Tiap artikel bisa disimpan ke tabel clipped_news (Tabel 2) dan
/// dihubungkan ke salah satu misi milik user (Tabel 1).
class SpaceflightNewsPage extends StatefulWidget {
  const SpaceflightNewsPage({super.key});

  @override
  State<SpaceflightNewsPage> createState() => _SpaceflightNewsPageState();
}

class _SpaceflightNewsPageState extends State<SpaceflightNewsPage> {
  final _searchC = TextEditingController();
  List<SpaceflightArticle> _articles = [];
  String _status = 'Memuat...';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? KonsolColors.merah : KonsolColors.kotak,
        content: Text(
          msg,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            color: isError ? Colors.white : KonsolColors.kuning,
          ),
        ),
      ),
    );
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _status = 'Memuat...';
    });
    try {
      final data = await ApiService.fetchSpaceflightArticles(
        limit: 10,
        search: _searchC.text,
      );
      if (!mounted) return;
      setState(() {
        _articles = data;
        _status = '200 OK • ${data.length} artikel';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _articles = [];
        _status = 'Gagal: ${e.toString().replaceAll('Exception: ', '')}';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Dialog pilih misi (Tabel 1), lalu simpan artikel ke clipped_news (Tabel 2)
  Future<void> _openSaveDialog(SpaceflightArticle article) async {
    List<MissionItem> missions = [];
    try {
      missions = await ApiService.fetchInternalMissions();
    } catch (_) {
      // Tetap bisa menyimpan tanpa misi
    }
    if (!mounted) return;

    int? selectedMissionId;

    await showDialog(
      context: context,
      builder: (ctx) {
        bool saving = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: KonsolColors.panel,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: const BorderSide(color: KonsolColors.garis),
              ),
              title: const Text(
                'SIMPAN KE CLIPPED_NEWS',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: KonsolColors.kuning,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${article.newsSite} • ${article.dateOnly}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: KonsolColors.redup,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int?>(
                      value: selectedMissionId,
                      isExpanded: true,
                      dropdownColor: KonsolColors.kotak,
                      style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Hubungkan ke misi (opsional)',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('— Tanpa misi —'),
                        ),
                        ...missions.map(
                          (m) => DropdownMenuItem<int?>(
                            value: m.id,
                            child: Text(m.name, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: (val) =>
                          setDialogState(() => selectedMissionId = val),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(ctx),
                  child: const Text(
                    'BATAL',
                    style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: KonsolColors.redup),
                  ),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialogState(() => saving = true);
                          try {
                            await ApiService.createClippedNews(
                              missionId: selectedMissionId,
                              title: article.title,
                              source: article.newsSite,
                              imageUrl: article.imageUrl,
                              summary: article.summary,
                              date: article.dateOnly,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            _showSnack(
                                'Tersimpan. Buka tab TABEL API lalu "Muat Ulang".');
                          } catch (e) {
                            setDialogState(() => saving = false);
                            _showSnack(
                                e.toString().replaceAll('Exception: ', ''),
                                isError: true);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KonsolColors.kuning,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(
                    saving ? 'MENYIMPAN...' : 'SIMPAN',
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'API EKSTERNAL: SPACEFLIGHT NEWS',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: KonsolColors.kuning,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _load,
                style: OutlinedButton.styleFrom(
                  foregroundColor: KonsolColors.kuning,
                  backgroundColor: KonsolColors.kotak,
                  side: const BorderSide(color: KonsolColors.garis),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                icon: const Icon(Icons.sync, size: 15),
                label: const Text(
                  'Muat Ulang',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _status,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              color: KonsolColors.hijau,
            ),
          ),
          const SizedBox(height: 12),

          // Pencarian
          TextField(
            controller: _searchC,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _load(),
            style: const TextStyle(fontSize: 13, color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Cari artikel (cth: europa, nasa, spacex)',
              hintStyle: const TextStyle(fontSize: 12),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search, size: 18),
                onPressed: _isLoading ? null : _load,
              ),
            ),
          ),
          const SizedBox(height: 12),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_articles.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Tidak ada artikel. Coba kata kunci lain atau Muat Ulang.',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: KonsolColors.redup,
                ),
              ),
            )
          else
            ..._articles.map(_buildArticleCard),
        ],
      ),
    );
  }

  Widget _buildArticleCard(SpaceflightArticle a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KonsolColors.panel,
        border: Border.all(color: KonsolColors.garis),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(
                  a.imageUrl.trim(),
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  width: 88,
                  height: 66,
                  fit: BoxFit.cover,
                  errorBuilder: (_, error, __) {
                    debugPrint('GAMBAR GAGAL: "${a.imageUrl}" -> $error');
                    return Container(
                      width: 88,
                      height: 66,
                      color: KonsolColors.kotak,
                      alignment: Alignment.center,
                      child: const Text(
                        'IMG',
                        style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            color: KonsolColors.redup),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${a.newsSite} • ${a.dateOnly}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: KonsolColors.kuning,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            a.summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: KonsolColors.redup,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(
            a.url,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              color: KonsolColors.hijau,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () => _openSaveDialog(a),
              style: ElevatedButton.styleFrom(
                backgroundColor: KonsolColors.kuning,
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),
              icon: const Icon(Icons.bookmark_add_outlined, size: 15),
              label: const Text(
                'SIMPAN KE CLIPPED_NEWS',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
