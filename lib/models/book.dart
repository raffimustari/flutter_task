import 'topic_tag.dart';

enum BookLevel {
  pemula('Pemula'),
  menengah('Menengah'),
  lanjutan('Lanjutan');

  final String label;
  const BookLevel(this.label);
}

class ReadingChapter {
  final int chapterNumber;
  final String title;
  final String summary;
  final int estimatedMinutes;

  const ReadingChapter({
    required this.chapterNumber,
    required this.title,
    required this.summary,
    this.estimatedMinutes = 15,
  });

  factory ReadingChapter.fromJson(Map<String, dynamic> json, int fallbackIndex) {
    return ReadingChapter(
      chapterNumber: (json['chapterNumber'] is int)
          ? json['chapterNumber'] as int
          : fallbackIndex + 1,
      title: (json['title'] ?? 'Bab ${fallbackIndex + 1}').toString(),
      summary: (json['summary'] ?? '').toString(),
      estimatedMinutes: (json['estimatedMinutes'] is int)
          ? json['estimatedMinutes'] as int
          : 15,
    );
  }
}

class Book {
  final String id;
  final String title;
  final String author;
  final String subtitle;
  final String category;
  final String shelfCode;
  final int publishYear;
  final int pageCount;
  final int readingMinutes;
  final BookLevel level;
  final String emoji;
  final int accentColorValue;
  final List<TopicTag> topics;
  final List<ReadingChapter> chapters;
  final bool isAiRecommended;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.subtitle,
    required this.category,
    required this.shelfCode,
    required this.publishYear,
    required this.pageCount,
    required this.readingMinutes,
    required this.level,
    required this.emoji,
    required this.accentColorValue,
    required this.topics,
    required this.chapters,
    this.isAiRecommended = false,
  });
}

class BookMatchResult {
  final Book book;
  final List<TopicTag> matchedTopics;
  final List<TopicTag> unexploredTopics;
  final double matchPercentage;

  const BookMatchResult({
    required this.book,
    required this.matchedTopics,
    required this.unexploredTopics,
    required this.matchPercentage,
  });

  int get matchPercentInt => (matchPercentage * 100).round();
}
