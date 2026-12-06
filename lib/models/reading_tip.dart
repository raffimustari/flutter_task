class ReadingTip {
  final String id;
  final String title;
  final String category;
  final int readTimeMinutes;
  final String summary;
  final List<String> points;
  final String emoji;

  const ReadingTip({
    required this.id,
    required this.title,
    required this.category,
    required this.readTimeMinutes,
    required this.summary,
    required this.points,
    required this.emoji,
  });
}
