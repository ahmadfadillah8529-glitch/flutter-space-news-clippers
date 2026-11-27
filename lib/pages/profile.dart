import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../routes/app_route.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../theme/konsol_colors.dart';

/// Halaman 4: Profil user yang sedang login.
/// Menampilkan data akun (dari /api/user) dan ringkasan aktivitasnya
/// (jumlah misi milik user dan jumlah berita yang tersimpan).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _auth = AuthService();

  UserModel? _user;
  String? _error;
  int? _missionCount;
  int? _newsCount;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // 1. Data akun
    try {
      final user = await _auth.getUser();
      if (!mounted) return;
      setState(() => _user = user);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _user = null;
        _error = e.toString().replaceAll('Exception: ', '');
      });
    }

    // 2. Ringkasan aktivitas (gagal tidak menghentikan halaman)
    int? missions;
    int? news;
    try {
      missions = (await ApiService.fetchInternalMissions()).length;
    } catch (_) {}
    try {
      news = (await ApiService.fetchExternalClippedNews()).length;
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _missionCount = missions;
      _newsCount = news;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    try {
      await _auth.logout();
    } catch (_) {
      // Tetap ke halaman login meskipun server tidak bisa dihubungi
    }
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error ?? 'Data profil tidak tersedia',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: KonsolColors.merah,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _load,
                child: const Text('Coba Lagi'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _logout,
                child: const Text('Kembali ke Login'),
              ),
            ],
          ),
        ),
      );
    }

    final user = _user!;
    final name = user.name.toString();
    final email = user.email.toString();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kartu identitas
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: KonsolColors.panel,
              border: Border.all(color: KonsolColors.garis),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: KonsolColors.kuning,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: KonsolColors.redup,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Ringkasan aktivitas
          Row(
            children: [
              Expanded(
                child: _statBox(
                  'MISI SAYA',
                  _missionCount?.toString() ?? '-',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statBox(
                  'BERITA TERSIMPAN',
                  _newsCount?.toString() ?? '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Detail akun
          Container(
            decoration: BoxDecoration(
              color: KonsolColors.panel,
              border: Border.all(color: KonsolColors.garis),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                _infoRow('NAMA', name),
                Container(height: 1, color: KonsolColors.garis),
                _infoRow('EMAIL', email),
              ],
            ),
          ),
          const SizedBox(height: 20),

          OutlinedButton.icon(
            onPressed: _isLoading ? null : _load,
            style: OutlinedButton.styleFrom(
              foregroundColor: KonsolColors.kuning,
              backgroundColor: KonsolColors.kotak,
              padding: const EdgeInsets.symmetric(vertical: 13),
              side: const BorderSide(color: KonsolColors.garis),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4)),
            ),
            icon: const Icon(Icons.sync, size: 16),
            label: const Text(
              'MUAT ULANG PROFIL',
              style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _logout,
            style: ElevatedButton.styleFrom(
              backgroundColor: KonsolColors.merah,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4)),
            ),
            icon: const Icon(Icons.logout, size: 16),
            label: const Text(
              'KELUAR',
              style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KonsolColors.panel,
        border: Border.all(color: KonsolColors.garis),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              color: KonsolColors.redup,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: KonsolColors.kuning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                color: KonsolColors.redup,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: KonsolColors.teks,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
