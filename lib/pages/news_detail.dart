import 'package:flutter/material.dart';
import '../theme/konsol_colors.dart';
import '../models/clipped.dart';

/// Halaman 3: Menampilkan detail lengkap berita yang dipilih dari tabel clipped_news
/// Dibuka lewat Named Route: AppRoutes.newsDetail (arguments: ClippedNewsItem)
class NewsDetailPage extends StatelessWidget {
  final ClippedNewsItem newsItem;

  const NewsDetailPage({super.key, required this.newsItem});

  @override
  Widget build(BuildContext context) {
    // Tanggal bisa berupa timestamp ISO, tampilkan YYYY-MM-DD saja
    final dateText = newsItem.date.length >= 10
        ? newsItem.date.substring(0, 10)
        : newsItem.date;

    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: KonsolColors.garis),
        ),
        title: const Text(
          'DETAIL BERITA // CLIPPED_NEWS',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: KonsolColors.panel,
            border: Border.all(color: KonsolColors.garis),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar Utama Artikel
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: KonsolColors.garis),
                  ),
                  child: Image.network(
                    newsItem.imageUrl.trim(),
                    // Di Flutter Web, kalau server gambar tidak mengirim
                    // header CORS, pakai tag <img> biasa.
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, __) {
                      debugPrint(
                          'GAMBAR DETAIL GAGAL: "${newsItem.imageUrl}" -> $error');
                      return Container(
                        height: 200,
                        color: KonsolColors.kotak,
                        alignment: Alignment.center,
                        child: const Text(
                          'ARSIP VISUAL MISI EUROPA CLIPPER',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: KonsolColors.redup,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Sumber & Tanggal Rilis
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: KonsolColors.kuning,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      newsItem.source,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Text(
                    dateText,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Judul Berita
              Text(
                newsItem.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),

              // Ringkasan Lengkap
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: KonsolColors.dasar,
                  border: Border.all(color: KonsolColors.garis),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RINGKASAN & LAPORAN LENGKAP',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: KonsolColors.kuning,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      newsItem.summary,
                      style: const TextStyle(
                        fontSize: 14,
                        color: KonsolColors.teks,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
