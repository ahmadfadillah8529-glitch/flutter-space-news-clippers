import 'package:flutter/material.dart';
import 'pages/splash_page.dart';
import 'routes/app_route.dart';
import 'theme/konsol_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EuropaClipperApp());
}

class EuropaClipperApp extends StatelessWidget {
  const EuropaClipperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KONSOL TELEMETRI — EUROPA CLIPPER',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: KonsolColors.dasar,
        appBarTheme: const AppBarTheme(
          backgroundColor: KonsolColors.panel,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        colorScheme: const ColorScheme.dark(
          primary: KonsolColors.kuning,
          secondary: KonsolColors.hijau,
          surface: KonsolColors.panel,
        ),
      ),
      // Halaman pertama saat aplikasi dibuka atau Chrome di-refresh adalah SplashPage
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashPage(),
        ...AppRoutes.routes,
      },
      onGenerateRoute: AppRoutes.onGenerateRoute,
      onUnknownRoute: AppRoutes.onUnknownRoute,
    );
  }
}