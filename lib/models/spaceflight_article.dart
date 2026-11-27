/// Model artikel dari API eksternal Spaceflight News
/// https://api.spaceflightnewsapi.net/v4/articles
///
/// Hanya 6 field yang diambil: image_url, title, news_site,
/// published_at, summary, url.
class SpaceflightArticle {
  final String imageUrl;
  final String title;
  final String newsSite;
  final String publishedAt;
  final String summary;
  final String url;

  const SpaceflightArticle({
    required this.imageUrl,
    required this.title,
    required this.newsSite,
    required this.publishedAt,
    required this.summary,
    required this.url,
  });

  factory SpaceflightArticle.fromJson(Map<String, dynamic> json) {
    return SpaceflightArticle(
      imageUrl: (json['image_url'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      newsSite: (json['news_site'] ?? '').toString(),
      publishedAt: (json['published_at'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
    );
  }

  /// Tanggal saja (YYYY-MM-DD) dari published_at yang berupa timestamp ISO.
  String get dateOnly =>
      publishedAt.length >= 10 ? publishedAt.substring(0, 10) : publishedAt;
}
