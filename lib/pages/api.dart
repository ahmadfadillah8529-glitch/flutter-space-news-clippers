import 'package:flutter/material.dart';
import '../theme/konsol_colors.dart';
import '../models/mission_item.dart';
import '../models/clipped.dart';
import '../services/api_service.dart';
import '../routes/app_route.dart';

/// Halaman 2: CRUD Tabel missions (Milik User Login) & Tabel clipped_news
class ApiTablesPage extends StatefulWidget {
  const ApiTablesPage({super.key});

  @override
  State<ApiTablesPage> createState() => _ApiTablesPageState();
}

class _ApiTablesPageState extends State<ApiTablesPage> {
  List<MissionItem> _missions = [];
  List<ClippedNewsItem> _clippedNews = [];
  String _internalApiStatus = '/api/missions';
  String _extApiStatus = '/api/clipped-news';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _reloadAllApis();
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

  Future<void> _reloadAllApis() async {
    setState(() {
      _isLoading = true;
      _internalApiStatus = 'Memuat...';
      _extApiStatus = 'Memuat...';
    });

    // 1. Ambil data missions milik user dari API Internal (Laravel)
    try {
      final fetchedMissions = await ApiService.fetchInternalMissions();
      if (mounted) {
        setState(() {
          _missions = fetchedMissions;
          _internalApiStatus = '200 OK • ${fetchedMissions.length} data';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _missions = [];
          _internalApiStatus =
              'Gagal: ${e.toString().replaceAll('Exception: ', '')}';
        });
      }
    }

    // 2. Ambil data clipped_news dari API Eksternal (Laravel)
    try {
      final fetchedNews = await ApiService.fetchExternalClippedNews();
      if (mounted) {
        setState(() {
          _clippedNews = fetchedNews;
          _extApiStatus = '200 OK • ${fetchedNews.length} data';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _clippedNews = [];
          _extApiStatus =
              'Gagal: ${e.toString().replaceAll('Exception: ', '')}';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ===========================================================================
  // CRUD MISSIONS
  // ===========================================================================

  /// Dialog Form Tambah / Edit Misi milik user
  Future<void> _openMissionForm({MissionItem? existing}) async {
    final categoryC =
        TextEditingController(text: existing?.category ?? 'Planet');
    final nameC = TextEditingController(text: existing?.name ?? '');
    final targetC = TextEditingController(text: existing?.target ?? '');
    String selectedStatus = existing?.status.toUpperCase() ?? 'AKTIF';
    if (!['AKTIF', 'SIAGA', 'SELESAI'].contains(selectedStatus)) {
      selectedStatus = 'AKTIF';
    }

    final isEdit = existing != null;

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
              title: Text(
                isEdit ? 'UBAH MISI ANDA' : 'TAMBAH MISI BARU',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: KonsolColors.kuning,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: categoryC,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Kategori (cth: Roket, Planet)',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameC,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Nama Misi',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: targetC,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Target ',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      dropdownColor: KonsolColors.kotak,
                      style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Status Misi',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'AKTIF', child: Text('AKTIF')),
                        DropdownMenuItem(value: 'SIAGA', child: Text('SIAGA')),
                        DropdownMenuItem(
                            value: 'SELESAI', child: Text('SELESAI')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedStatus = val);
                        }
                      },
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
                          if (categoryC.text.trim().isEmpty ||
                              nameC.text.trim().isEmpty ||
                              targetC.text.trim().isEmpty) {
                            _showSnack('Semua kolom misi wajib diisi!',
                                isError: true);
                            return;
                          }
                          setDialogState(() => saving = true);
                          try {
                            if (isEdit) {
                              await ApiService.updateMission(
                                id: existing.id,
                                category: categoryC.text.trim(),
                                name: nameC.text.trim(),
                                target: targetC.text.trim(),
                                status: selectedStatus,
                              );
                              _showSnack('Misi berhasil diperbarui.');
                            } else {
                              await ApiService.createMission(
                                category: categoryC.text.trim(),
                                name: nameC.text.trim(),
                                target: targetC.text.trim(),
                                status: selectedStatus,
                              );
                              _showSnack('Misi baru berhasil ditambahkan.');
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                            _reloadAllApis();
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

  /// Konfirmasi & Hapus Misi
  Future<void> _confirmDeleteMission(MissionItem mission) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KonsolColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: KonsolColors.garis),
        ),
        title: const Text(
          'HAPUS MISI',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: KonsolColors.merah,
          ),
        ),
        content: Text(
          'Yakin ingin menghapus misi "${mission.name}"?',
          style: const TextStyle(fontSize: 13, color: KonsolColors.teks),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('BATAL',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: KonsolColors.redup)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KonsolColors.merah,
              foregroundColor: Colors.white,
            ),
            child: const Text('HAPUS',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ApiService.deleteMission(mission.id);
        _showSnack('Misi "${mission.name}" berhasil dihapus.');
        _reloadAllApis();
      } catch (e) {
        _showSnack(e.toString().replaceAll('Exception: ', ''), isError: true);
      }
    }
  }

  // ===========================================================================
  // CRUD CLIPPED NEWS
  // ===========================================================================

  /// Dialog Form Tambah / Edit Berita
  Future<void> _openNewsForm({ClippedNewsItem? existing}) async {
    final titleC = TextEditingController(text: existing?.title ?? '');
    final sourceC = TextEditingController(text: existing?.source ?? '');
    final imageC = TextEditingController(text: existing?.imageUrl ?? '');
    final summaryC = TextEditingController(text: existing?.summary ?? '');

    // Tanggal berita dalam format YYYY-MM-DD.
    // Data lama bisa berupa timestamp ISO, jadi ambil 10 karakter pertama.
    String initialDate = DateTime.now().toIso8601String().substring(0, 10);
    final existingDate = existing?.date ?? '';
    if (existingDate.length >= 10) {
      initialDate = existingDate.substring(0, 10);
    }
    final dateC = TextEditingController(text: initialDate);
    final isEdit = existing != null;

    // Misi terkait (opsional). Kalau mission_id lama tidak ada di daftar
    // misi user, anggap kosong supaya Dropdown tidak error.
    int? selectedMissionId = existing?.missionId;
    if (selectedMissionId != null &&
        !_missions.any((m) => m.id == selectedMissionId)) {
      selectedMissionId = null;
    }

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
              title: Text(
                isEdit ? 'UBAH BERITA' : 'TAMBAH BERITA BARU',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: KonsolColors.kuning,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleC,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Judul Berita',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: sourceC,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Sumber (cth: NASA, ESA)',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: dateC,
                      readOnly: true,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Berita',
                        labelStyle: TextStyle(fontSize: 12),
                        suffixIcon: Icon(Icons.calendar_today, size: 16),
                      ),
                      onTap: () async {
                        DateTime initial =
                            DateTime.tryParse(dateC.text) ?? DateTime.now();
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: initial,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          final m = picked.month.toString().padLeft(2, '0');
                          final d = picked.day.toString().padLeft(2, '0');
                          setDialogState(
                              () => dateC.text = '${picked.year}-$m-$d');
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: imageC,
                      keyboardType: TextInputType.url,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'URL Gambar',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: summaryC,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Ringkasan',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int?>(
                      value: selectedMissionId,
                      isExpanded: true,
                      dropdownColor: KonsolColors.kotak,
                      style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Misi Terkait (opsional)',
                        labelStyle: TextStyle(fontSize: 12),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('— Tanpa misi —'),
                        ),
                        ..._missions.map(
                          (m) => DropdownMenuItem<int?>(
                            value: m.id,
                            child: Text(
                              m.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setDialogState(() => selectedMissionId = val);
                      },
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
                          if (titleC.text.trim().isEmpty ||
                              sourceC.text.trim().isEmpty ||
                              summaryC.text.trim().isEmpty) {
                            _showSnack(
                                'Judul, sumber, dan ringkasan wajib diisi!',
                                isError: true);
                            return;
                          }
                          setDialogState(() => saving = true);
                          try {
                            if (isEdit) {
                              await ApiService.updateClippedNews(
                                id: existing.id,
                                missionId: selectedMissionId,
                                title: titleC.text.trim(),
                                source: sourceC.text.trim(),
                                imageUrl: imageC.text.trim(),
                                summary: summaryC.text.trim(),
                                date: dateC.text.trim(),
                              );
                              _showSnack('Berita berhasil diperbarui.');
                            } else {
                              await ApiService.createClippedNews(
                                missionId: selectedMissionId,
                                title: titleC.text.trim(),
                                source: sourceC.text.trim(),
                                imageUrl: imageC.text.trim(),
                                summary: summaryC.text.trim(),
                                date: dateC.text.trim(),
                              );
                              _showSnack('Berita baru berhasil ditambahkan.');
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                            _reloadAllApis();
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

  /// Konfirmasi & Hapus Berita
  Future<void> _confirmDeleteNews(ClippedNewsItem news) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KonsolColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: KonsolColors.garis),
        ),
        title: const Text(
          'HAPUS BERITA',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: KonsolColors.merah,
          ),
        ),
        content: Text(
          'Yakin ingin menghapus berita "${news.title}"?',
          style: const TextStyle(fontSize: 13, color: KonsolColors.teks),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('BATAL',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: KonsolColors.redup)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KonsolColors.merah,
              foregroundColor: Colors.white,
            ),
            child: const Text('HAPUS',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ApiService.deleteClippedNews(news.id);
        _showSnack('Berita "${news.title}" berhasil dihapus.');
        _reloadAllApis();
      } catch (e) {
        _showSnack(e.toString().replaceAll('Exception: ', ''), isError: true);
      }
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header & Tombol Aksi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'DATA API INTERNAL (USER) & EKSTERNAL',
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
                onPressed: _isLoading ? null : _reloadAllApis,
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
          const SizedBox(height: 14),

          // -------------------------------------------------------------------
          // TABEL 1: MISSIONS (CRUD KHUSUS MILIK USER LOGIN)
          // -------------------------------------------------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'TABEL 1: MISSIONS SAYA',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: KonsolColors.teks,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _internalApiStatus,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    color: KonsolColors.hijau,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _openMissionForm(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: KonsolColors.kuning,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                icon: const Icon(Icons.add, size: 15),
                label: const Text(
                  'Tambah',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: KonsolColors.panel,
              border: Border.all(color: KonsolColors.garis),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  color: KonsolColors.kotak,
                  child: Row(
                    children: const [
                      Expanded(
                        flex: 3,
                        child: Text('KATEGORI',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text('NAMA MISI',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('TARGET',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('STATUS',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                      SizedBox(
                        width: 64,
                        child: Text('AKSI',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                    ],
                  ),
                ),
                if (_missions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Belum ada data misi milik Anda. Klik "+ Tambah" untuk membuat data baru.',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: KonsolColors.redup,
                      ),
                    ),
                  )
                else
                  ..._missions.map((m) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: const BoxDecoration(
                        border:
                            Border(top: BorderSide(color: KonsolColors.garis)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: KonsolColors.kotak,
                                  border: Border.all(color: KonsolColors.garis),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Text(
                                  m.category,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                    color: KonsolColors.kuning,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              m.name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: KonsolColors.teks,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              m.target,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                color: KonsolColors.redup,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              m.status,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: m.status.toUpperCase() == 'SIAGA'
                                    ? KonsolColors.kuning
                                    : KonsolColors.hijau,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 64,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                InkWell(
                                  onTap: () => _openMissionForm(existing: m),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.edit,
                                        size: 16, color: KonsolColors.kuning),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => _confirmDeleteMission(m),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.delete_outline,
                                        size: 16, color: KonsolColors.merah),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // -------------------------------------------------------------------
          // TABEL 2: CLIPPED_NEWS (CRUD + KLIK UNTUK KE HALAMAN DETAIL)
          // -------------------------------------------------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'TABEL 2: CLIPPED_NEWS',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: KonsolColors.teks,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _extApiStatus,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    color: KonsolColors.kuning,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _openNewsForm(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: KonsolColors.kuning,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                icon: const Icon(Icons.add, size: 15),
                label: const Text(
                  'Tambah',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: KonsolColors.panel,
              border: Border.all(color: KonsolColors.garis),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  color: KonsolColors.kotak,
                  child: Row(
                    children: const [
                      SizedBox(
                        width: 72,
                        child: Text('GAMBAR',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text('JUDUL BERITA & SUMBER',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                      Expanded(
                        flex: 5,
                        child: Text('RINGKASAN',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                      SizedBox(
                        width: 68,
                        child: Text('AKSI',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.redup)),
                      ),
                    ],
                  ),
                ),
                if (_clippedNews.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Belum ada data dari endpoint Laravel /api/clipped-news.',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: KonsolColors.redup,
                      ),
                    ),
                  )
                else
                  ..._clippedNews.map((news) {
                    final missionLabel = (news.missionName != null &&
                            news.missionName!.isNotEmpty)
                        ? ' • Misi: ${news.missionName}'
                        : '';
                    final dateLabel = news.date.length >= 10
                        ? ' • ${news.date.substring(0, 10)}'
                        : (news.date.isNotEmpty ? ' • ${news.date}' : '');
                    return InkWell(
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.newsDetail,
                          arguments: news,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          border: Border(
                              top: BorderSide(color: KonsolColors.garis)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                news.imageUrl.trim(),
                                width: 62,
                                height: 46,
                                fit: BoxFit.cover,
                                // Di Flutter Web, kalau server gambar tidak
                                // mengirim header CORS, pakai tag <img> biasa.
                                webHtmlElementStrategy:
                                    WebHtmlElementStrategy.fallback,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 62,
                                  height: 46,
                                  color: KonsolColors.kotak,
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'IMG',
                                    style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 10,
                                        color: KonsolColors.redup),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    news.title,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${news.source}$dateLabel$missionLabel • Buka detail →',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 10,
                                      color: KonsolColors.kuning,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 5,
                              child: Text(
                                news.summary,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: KonsolColors.redup,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            SizedBox(
                              width: 64,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  InkWell(
                                    onTap: () => _openNewsForm(existing: news),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.edit,
                                          size: 16, color: KonsolColors.kuning),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  InkWell(
                                    onTap: () => _confirmDeleteNews(news),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.delete_outline,
                                          size: 16, color: KonsolColors.merah),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
