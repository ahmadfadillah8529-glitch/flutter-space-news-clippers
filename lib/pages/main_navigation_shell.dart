import 'package:flutter/material.dart';
import '../routes/app_route.dart';
import '../services/auth_service.dart';
import '../theme/konsol_colors.dart';
import 'telemetry.dart';
import 'api.dart';
import 'spaceflight_news.dart';
import 'profile.dart';

/// Kerangka utama setelah login: AppBar + BottomNavigationBar (2 tab).
class MainNavigationShell extends StatefulWidget {
  /// 0 = Telemetri, 1 = Tabel API
  final int initialIndex;
  const MainNavigationShell({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    TelemetryPage(),
    ApiTablesPage(),
    SpaceflightNewsPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _pages.length - 1);
  }

  Future<void> _handleLogout() async {
    try {
      await AuthService().logout();
    } catch (_) {
      // Tetap lanjutkan navigasi ke halaman login meskipun koneksi server bermasalah
    }

    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: KonsolColors.garis),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _handleLogout,
              style: TextButton.styleFrom(
                foregroundColor: KonsolColors.merah,
                backgroundColor: KonsolColors.kotak,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: const BorderSide(color: KonsolColors.garis),
                ),
              ),
              icon: const Icon(Icons.logout, size: 15),
              label: const Text(
                'KELUAR',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: KonsolColors.kuning,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'EC-2030',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'EUROPA CLIPPER — STASIUN PANTAU',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: KonsolColors.garis)),
        ),
        child: BottomNavigationBar(
          // fixed: wajib kalau item lebih dari 3, supaya warna & label tetap
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: KonsolColors.panel,
          selectedItemColor: KonsolColors.kuning,
          unselectedItemColor: KonsolColors.redup,
          selectedLabelStyle: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.radar),
              label: '01. TELEMETRI',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.table_chart_outlined),
              label: '02. TABEL',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.public),
              label: '03. BERITA',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: '04. PROFIL',
            ),
          ],
        ),
      ),
    );
  }
}
