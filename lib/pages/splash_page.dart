import 'package:flutter/material.dart';
import '../routes/app_route.dart';
import '../services/auth_service.dart';
import '../theme/konsol_colors.dart';

/// Halaman pembuka (Splash / Landing Page) dengan animasi saat aplikasi dibuka
/// atau saat browser Chrome di-refresh, lalu otomatis mengarahkan ke rute tujuan.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    // Animasi masuk (fade + scale) serta putaran radar pembuka
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );

    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();
    _initAndNavigate();
  }

  Future<void> _initAndNavigate() async {
    // Tampilkan animasi splash selama 2.2 detik sambil mengecek status token login
    final results = await Future.wait([
      Future.delayed(const Duration(milliseconds: 2200)),
      _checkToken(),
    ]);

    final bool isLoggedIn = results[1] as bool;
    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed(
      isLoggedIn ? AppRoutes.telemetry : AppRoutes.login,
    );
  }

  Future<bool> _checkToken() async {
    try {
      final token = await AuthService().getToken();
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KonsolColors.dasar,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ikon Radar / Wahana Beranimasi
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      RotationTransition(
                        turns: _controller,
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: KonsolColors.kuning.withOpacity(0.45),
                              width: 1.5,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: KonsolColors.kuning,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: KonsolColors.panel,
                          shape: BoxShape.circle,
                          border: Border.all(color: KonsolColors.garis),
                        ),
                        child: const Icon(
                          Icons.radar,
                          color: KonsolColors.kuning,
                          size: 34,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Lencana Misi
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: KonsolColors.kuning,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text(
                      'MISI // EC-2030',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Judul Utama
                  const Text(
                    'EUROPA CLIPPER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'STASIUN PANTAU & KONSOL TELEMETRI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: KonsolColors.redup,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Bilah Progres Memuat Sistem
                  SizedBox(
                    width: 220,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: _controller.value,
                                minHeight: 3,
                                backgroundColor: KonsolColors.kotak,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  KonsolColors.kuning,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'MENGINISIALISASI TELEMETRI...',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: KonsolColors.hijau,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}