import 'package:flutter/material.dart';

import '../models/clipped.dart';
import '../page_auth/login.dart';
import '../page_auth/register.dart';
import '../pages/main_navigation_shell.dart';
import '../pages/news_detail.dart';

/// Semua navigasi halaman didaftarkan di sini (Named Routes).
/// Dipakai di MaterialApp (main.dart) lewat:
///   initialRoute, routes, onGenerateRoute, onUnknownRoute
class AppRoutes {
  AppRoutes._();

  // ---- Nama route ----
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home'; // Shell, tab 0 (Telemetri)
  static const String telemetry = '/telemetry'; // Shell, tab 0 (Telemetri)
  static const String apiTables = '/api-tables'; // Shell, tab 1 (Tabel API)
  static const String externalNews = '/external-news'; // Shell, tab 2 (API luar)
  static const String profile = '/profile'; // Shell, tab 3 (Profil user)
  static const String newsDetail = '/news-detail'; // arguments: ClippedNewsItem

  /// Route tanpa argument.
  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginPage(),
        register: (_) => const RegisterPage(),
        home: (_) => const MainNavigationShell(initialIndex: 0),
        telemetry: (_) => const MainNavigationShell(initialIndex: 0),
        apiTables: (_) => const MainNavigationShell(initialIndex: 1),
        externalNews: (_) => const MainNavigationShell(initialIndex: 2),
        profile: (_) => const MainNavigationShell(initialIndex: 3),
      };

  /// Route yang membawa argument.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case newsDetail:
        final args = settings.arguments;
        if (args is ClippedNewsItem) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => NewsDetailPage(newsItem: args),
          );
        }
        return _unknown(settings);
    }
    return null;
  }

  /// Route yang tidak dikenal.
  static Route<dynamic> onUnknownRoute(RouteSettings settings) =>
      _unknown(settings);

  static Route<dynamic> _unknown(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const MainNavigationShell(initialIndex: 0),
    );
  }
}
