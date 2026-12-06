import 'package:flutter/material.dart';
import '../models/book.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class BookDetailScreen extends StatelessWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isSaved = state.isBookmarked(book.id);
    final isBorrowed = state.isBorrowed(book.id);
    final match = state.evaluateBookMatch(book);
    final progress = state.readingProgress(book);
    final doneCount = state.completedChaptersFor(book.id).length;
    final accent = Color(book.accentColorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
        actions: [
          IconButton(
            onPressed: () => state.toggleBookmark(book.id),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? AppTheme.secondary : AppTheme.textDark,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: accent.withAlpha(24),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(book.emoji, style: const TextStyle(fontSize: 42)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${book.author} (${book.publishYear})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            book.subtitle,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetaPill(icon: Icons.location_on_outlined, label: book.shelfCode),
                    _MetaPill(icon: Icons.auto_stories_outlined, label: '${book.pageCount} halaman'),
                    _MetaPill(icon: Icons.schedule_rounded, label: '${book.readingMinutes} menit'),
                    _MetaPill(icon: Icons.bar_chart_rounded, label: book.level.label),
                    if (state.detectedTopics.isNotEmpty)
                      _MetaPill(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Relevan ${match.matchPercentInt}%',
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      state.toggleBorrowBook(book.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.isBorrowed(book.id)
                                ? '"${book.title}" ditambahkan ke daftar pinjaman Anda.'
                                : '"${book.title}" ditandai sudah dikembalikan.',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isBorrowed ? AppTheme.secondary : AppTheme.primary,
                    ),
                    icon: Icon(
                      isBorrowed
                          ? Icons.assignment_turned_in_rounded
                          : Icons.library_add_rounded,
                    ),
                    label: Text(
                      isBorrowed ? 'Sedang Dipinjam (Kembalikan)' : 'Pinjam Buku Ini',
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Daftar Topik Pembahasan
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Topik Pembahasan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              if (state.detectedTopics.isNotEmpty)
                Text(
                  '${match.matchedTopics.length}/${book.topics.length} sesuai',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: book.topics.map((tag) {
              final matched = state.isTopicMatched(tag.name);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: matched
                      ? AppTheme.primary.withAlpha(24)
                      : AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: matched
                        ? AppTheme.primary.withAlpha(90)
                        : AppTheme.borderSoft,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      matched
                          ? Icons.check_circle_rounded
                          : Icons.tag_rounded,
                      size: 15,
                      color: matched ? AppTheme.primary : AppTheme.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tag.name,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: matched ? AppTheme.primary : AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 22),

          // Progres Bab Interaktif
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Bab & Progres Baca',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              Text(
                '$doneCount/${book.chapters.length} bab',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.secondary,
                ),
              ),
              if (doneCount > 0)
                TextButton(
                  onPressed: () => state.resetReadingProgress(book.id),
                  child: const Text('Reset'),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppTheme.borderSoft,
              color: AppTheme.secondary,
            ),
          ),
          const SizedBox(height: 12),

          ...book.chapters.map((chapter) {
            final isDone = state.isChapterCompleted(book.id, chapter.chapterNumber);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => state.toggleChapterDone(book.id, chapter.chapterNumber),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppTheme.secondary.withAlpha(20)
                        : AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDone
                          ? AppTheme.secondary.withAlpha(90)
                          : AppTheme.borderSoft,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: isDone,
                        activeColor: AppTheme.secondary,
                        onChanged: (_) =>
                            state.toggleChapterDone(book.id, chapter.chapterNumber),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Bab ${chapter.chapterNumber}: ${chapter.title}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                ),
                                Text(
                                  '~${chapter.estimatedMinutes} mnt',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              chapter.summary,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textMuted,
                                height: 1.4,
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
          }),

          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              state.logReadingCompletion(book);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Aktivitas membaca "${book.title}" dicatat!'),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Catat Selesai Membaca'),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textDark),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
