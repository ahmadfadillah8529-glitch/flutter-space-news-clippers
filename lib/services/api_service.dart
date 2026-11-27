import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constant.dart';
import '../models/mission_item.dart';
import '../models/clipped.dart';
import '../models/spaceflight_article.dart';
import 'auth_service.dart';

/// Layanan penghubung antara UI Flutter dan Backend API (Laravel)
class ApiService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService().getToken();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ---------------------------------------------------------------------------
  // MISSIONS
  // ---------------------------------------------------------------------------

  /// GET: Mengambil daftar missions khusus milik user yang sedang login
  static Future<List<MissionItem>> fetchInternalMissions() async {
    final uri = Uri.parse(ApiConstant.missions);
    final headers = await _authHeaders();
    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> rawList =
          decoded is Map<String, dynamic> && decoded['data'] is List
              ? decoded['data'] as List<dynamic>
              : (decoded is List ? decoded : []);

      return rawList
          .map((jsonItem) =>
              MissionItem.fromJson(jsonItem as Map<String, dynamic>))
          .toList();
    }

    throw Exception(
        'Gagal memuat data missions (HTTP ${response.statusCode})');
  }

  /// POST: Menambah data mission baru milik user yang login
  static Future<MissionItem> createMission({
    required String category,
    required String name,
    required String target,
    required String status,
  }) async {
    final uri = Uri.parse(ApiConstant.missions);
    final headers = await _authHeaders();
    final response = await http
        .post(
          uri,
          headers: headers,
          body: json.encode({
            'category': category,
            'name': name,
            'target': target,
            'status': status,
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 201 || response.statusCode == 200) {
      final decoded = json.decode(response.body) as Map<String, dynamic>;
      return MissionItem.fromJson(decoded['data'] as Map<String, dynamic>);
    }

    throw Exception(
        'Gagal menambah mission (HTTP ${response.statusCode}): ${response.body}');
  }

  /// PUT: Memperbarui data mission milik user yang login
  static Future<MissionItem> updateMission({
    required int id,
    required String category,
    required String name,
    required String target,
    required String status,
  }) async {
    final uri = Uri.parse('${ApiConstant.missions}/$id');
    final headers = await _authHeaders();
    final response = await http
        .put(
          uri,
          headers: headers,
          body: json.encode({
            'category': category,
            'name': name,
            'target': target,
            'status': status,
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body) as Map<String, dynamic>;
      return MissionItem.fromJson(decoded['data'] as Map<String, dynamic>);
    }

    throw Exception(
        'Gagal mengubah mission (HTTP ${response.statusCode}): ${response.body}');
  }

  /// DELETE: Menghapus data mission milik user yang login
  static Future<void> deleteMission(int id) async {
    final uri = Uri.parse('${ApiConstant.missions}/$id');
    final headers = await _authHeaders();
    final response = await http
        .delete(uri, headers: headers)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception(
          'Gagal menghapus mission (HTTP ${response.statusCode}): ${response.body}');
    }
  }

  // ---------------------------------------------------------------------------
  // CLIPPED NEWS
  // ---------------------------------------------------------------------------

  /// Kalau yang disimpan adalah link hasil Google Images
  /// (google.com/imgres?imgurl=...), ambil URL gambar aslinya.
  /// Selain itu URL dikembalikan apa adanya (sudah di-trim).
  static String cleanImageUrl(String raw) {
    final url = raw.trim();
    final uri = Uri.tryParse(url);
    if (uri != null && uri.host.contains('google.') && uri.path == '/imgres') {
      final direct = uri.queryParameters['imgurl'];
      if (direct != null && direct.isNotEmpty) return direct;
    }
    return url;
  }

  /// Mengubah satu objek JSON menjadi ClippedNewsItem
  static ClippedNewsItem _parseClippedNews(Map<String, dynamic> map) {
    final missionObj = map['mission'] is Map<String, dynamic>
        ? map['mission'] as Map<String, dynamic>
        : null;
    return ClippedNewsItem(
      id: map['id'] is int
          ? map['id'] as int
          : int.tryParse((map['id'] ?? '0').toString()) ?? 0,
      missionId: map['mission_id'] is int
          ? map['mission_id'] as int
          : int.tryParse((map['mission_id'] ?? '').toString()),
      missionName: missionObj?['name']?.toString(),
      title: (map['title'] ?? '').toString(),
      source: (map['source'] ?? '').toString(),
      date: (map['date'] ?? map['published_at'] ?? map['created_at'] ?? '')
          .toString(),
      imageUrl: cleanImageUrl((map['image_url'] ?? '').toString()),
      summary: (map['summary'] ?? '').toString(),
    );
  }

  /// GET: Mengambil daftar clipped_news dari endpoint API Laravel
  static Future<List<ClippedNewsItem>> fetchExternalClippedNews() async {
    final uri = Uri.parse(ApiConstant.clippedNews);
    final headers = await _authHeaders();
    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> rawList =
          decoded is Map<String, dynamic> && decoded['data'] is List
              ? decoded['data'] as List<dynamic>
              : (decoded is List ? decoded : []);

      return rawList
          .map((jsonItem) =>
              _parseClippedNews(jsonItem as Map<String, dynamic>))
          .toList();
    }

    throw Exception(
        'Gagal memuat data clipped_news (HTTP ${response.statusCode})');
  }

  /// POST: Menambah clipped_news baru
  static Future<void> createClippedNews({
    int? missionId,
    required String title,
    required String source,
    required String imageUrl,
    required String summary,
    required String date,
  }) async {
    final uri = Uri.parse(ApiConstant.clippedNews);
    final headers = await _authHeaders();
    final response = await http
        .post(
          uri,
          headers: headers,
          body: json.encode({
            'mission_id': missionId,
            'title': title,
            'source': source,
            'image_url': cleanImageUrl(imageUrl),
            'summary': summary,
            'date': date,
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 201 || response.statusCode == 200) return;

    throw Exception(
        'Gagal menambah berita (HTTP ${response.statusCode}): ${response.body}');
  }

  /// PUT: Memperbarui clipped_news
  static Future<void> updateClippedNews({
    required int id,
    int? missionId,
    required String title,
    required String source,
    required String imageUrl,
    required String summary,
    required String date,
  }) async {
    final uri = Uri.parse('${ApiConstant.clippedNews}/$id');
    final headers = await _authHeaders();
    final response = await http
        .put(
          uri,
          headers: headers,
          body: json.encode({
            'mission_id': missionId,
            'title': title,
            'source': source,
            'image_url': cleanImageUrl(imageUrl),
            'summary': summary,
            'date': date,
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) return;

    throw Exception(
        'Gagal mengubah berita (HTTP ${response.statusCode}): ${response.body}');
  }

  // ---------------------------------------------------------------------------
  // API EKSTERNAL: SPACEFLIGHT NEWS
  // ---------------------------------------------------------------------------

  /// GET: Mengambil artikel dari https://api.spaceflightnewsapi.net/v4/articles
  /// Tidak memakai token Laravel, karena ini API publik pihak lain.
  static Future<List<SpaceflightArticle>> fetchSpaceflightArticles({
    int limit = 10,
    int offset = 0,
    String? search,
  }) async {
    final uri = Uri.https('api.spaceflightnewsapi.net', '/v4/articles/', {
      'limit': '$limit',
      'offset': '$offset',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> results =
          decoded is Map<String, dynamic> && decoded['results'] is List
              ? decoded['results'] as List<dynamic>
              : [];

      return results
          .map((e) => SpaceflightArticle.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw Exception(
        'Gagal memuat artikel Spaceflight News (HTTP ${response.statusCode})');
  }

  /// DELETE: Menghapus clipped_news
  static Future<void> deleteClippedNews(int id) async {
    final uri = Uri.parse('${ApiConstant.clippedNews}/$id');
    final headers = await _authHeaders();
    final response = await http
        .delete(uri, headers: headers)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200 || response.statusCode == 204) return;

    throw Exception(
        'Gagal menghapus berita (HTTP ${response.statusCode}): ${response.body}');
  }
}
