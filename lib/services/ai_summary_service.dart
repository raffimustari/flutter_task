import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/book.dart';
import '../models/topic_tag.dart';

class AiBookRecommendationResult {
  final Book book;
  final bool isFromAi;
  final String message;

  const AiBookRecommendationResult({
    required this.book,
    required this.isFromAi,
    required this.message,
  });
}

class AiSummaryService {
  Future<AiBookRecommendationResult> generateReadingGuide({
    required List<String> topics,
    required String apiKey,
  }) async {
    final cleanTopics =
        topics.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final cleanKey = apiKey.trim();

    if (cleanKey.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 850));
      return AiBookRecommendationResult(
        book: _buildLocalReadingGuide(cleanTopics),
        isFromAi: false,
        message: 'Panduan bacaan dibuat dengan generator lokal (mode demo).',
      );
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: cleanKey,
      );

      final prompt = '''
Buat 1 rekomendasi modul/buku panduan belajar terstruktur dalam Bahasa Indonesia untuk topik: ${cleanTopics.join(', ')}.
Balas HANYA JSON valid tanpa markdown dengan struktur:
{
  "title": "Judul Modul Bacaan",
  "author": "Tim Kurasi AI PustakaPintar",
  "subtitle": "Ringkasan singkat 1 kalimat",
  "category": "Pemrograman",
  "pageCount": 180,
  "readingMinutes": 90,
  "topics": [{"name": "Flutter", "domain": "Mobile"}],
  "chapters": [{"chapterNumber": 1, "title": "Pengenalan", "summary": "...", "estimatedMinutes": 25}]
}
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final rawText = (response.text ?? '').trim();
      final book = _parseBookJson(rawText, cleanTopics);

      return AiBookRecommendationResult(
        book: book,
        isFromAi: true,
        message: 'Rekomendasi panduan belajar berhasil disusun oleh Gemini AI.',
      );
    } catch (e) {
      return AiBookRecommendationResult(
        book: _buildLocalReadingGuide(cleanTopics),
        isFromAi: false,
        message: 'Gemini AI tidak dapat diakses ($e). Menampilkan panduan bacaan lokal.',
      );
    }
  }

  Book _parseBookJson(String rawText, List<String> fallbackTopics) {
    final cleaned = rawText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start == -1 || end <= start) {
      return _buildLocalReadingGuide(fallbackTopics);
    }

    final decoded =
        jsonDecode(cleaned.substring(start, end + 1)) as Map<String, dynamic>;

    final rawTopics = (decoded['topics'] as List?) ?? [];
    final parsedTopics = rawTopics
        .whereType<Map<String, dynamic>>()
        .map(TopicTag.fromJson)
        .toList();

    final rawChapters = (decoded['chapters'] as List?) ?? [];
    final parsedChapters = <ReadingChapter>[];
    for (var i = 0; i < rawChapters.length; i++) {
      final item = rawChapters[i];
      if (item is Map<String, dynamic>) {
        parsedChapters.add(ReadingChapter.fromJson(item, i));
      }
    }

    return Book(
      id: 'ai_book_${DateTime.now().millisecondsSinceEpoch}',
      title: (decoded['title'] ?? 'Panduan Belajar Terarah').toString(),
      author: (decoded['author'] ?? 'Kurasi AI PustakaPintar').toString(),
      subtitle: (decoded['subtitle'] ??
              'Modul bacaan khusus berdasarkan topik hasil pemindaian Anda.')
          .toString(),
      category: (decoded['category'] ?? 'Riset & Belajar').toString(),
      shelfCode: 'DIGITAL-AI',
      publishYear: 2026,
      pageCount:
          (decoded['pageCount'] is int) ? decoded['pageCount'] as int : 160,
      readingMinutes: (decoded['readingMinutes'] is int)
          ? decoded['readingMinutes'] as int
          : 90,
      level: BookLevel.menengah,
      emoji: '✨',
      accentColorValue: 0xFF1E3A5F,
      topics: parsedTopics.isNotEmpty
          ? parsedTopics
          : fallbackTopics.map((name) => TopicTag(name: name)).toList(),
      chapters: parsedChapters.isNotEmpty
          ? parsedChapters
          : _buildLocalReadingGuide(fallbackTopics).chapters,
      isAiRecommended: true,
    );
  }

  Book _buildLocalReadingGuide(List<String> topics) {
    final highlights =
        topics.isEmpty ? ['Literasi Digital', 'Riset'] : topics.take(3).toList();

    return Book(
      id: 'ai_local_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Panduan Praktis ${highlights.join(' & ')}',
      author: 'Kurasi PustakaPintar',
      subtitle:
          'Rencana bacaan terstruktur mencakup ${topics.length} kata kunci yang Anda pindai.',
      category: 'Riset & Belajar',
      shelfCode: 'DIGITAL-AI',
      publishYear: 2026,
      pageCount: 150,
      readingMinutes: 85,
      level: BookLevel.pemula,
      emoji: '✨',
      accentColorValue: 0xFF1E3A5F,
      topics: (topics.isEmpty ? highlights : topics)
          .map((item) => TopicTag(name: item, domain: 'Pilihan'))
          .toList(),
      chapters: [
        ReadingChapter(
          chapterNumber: 1,
          title: 'Pemetaan Konsep Dasar ${highlights.first}',
          summary:
              'Memahami istilah inti dan kerangka kerja utama sebelum masuk ke studi kasus.',
          estimatedMinutes: 25,
        ),
        ReadingChapter(
          chapterNumber: 2,
          title: 'Penerapan & Contoh Kasus Terarah',
          summary:
              'Menghubungkan ${highlights.join(', ')} dalam latihan bertahap yang mudah diikuti.',
          estimatedMinutes: 30,
        ),
        ReadingChapter(
          chapterNumber: 3,
          title: 'Rangkuman & Daftar Bacaan Lanjutan',
          summary:
              'Menyusun catatan ringkas serta memilih buku rujukan lanjutan di katalog perpustakaan.',
          estimatedMinutes: 30,
        ),
      ],
      isAiRecommended: true,
    );
  }
}
