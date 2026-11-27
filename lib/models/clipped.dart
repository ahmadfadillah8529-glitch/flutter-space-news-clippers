class ClippedNewsItem {
  final int id;
  final int? missionId;
  final String? missionName;
  final String title;
  final String source;
  final String date;
  final String imageUrl;
  final String summary;

  const ClippedNewsItem({
    required this.id,
    this.missionId,
    this.missionName,
    required this.title,
    required this.source,
    required this.date,
    required this.imageUrl,
    required this.summary,
  });
}