class ReadingActivity {
  final String bookId;
  final String bookTitle;
  final DateTime completedAt;
  final int completedChapters;
  final int totalChapters;

  const ReadingActivity({
    required this.bookId,
    required this.bookTitle,
    required this.completedAt,
    required this.completedChapters,
    required this.totalChapters,
  });
}

class DemoScanScenario {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final List<String> topics;

  const DemoScanScenario({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.topics,
  });
}
