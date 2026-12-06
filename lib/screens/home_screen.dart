import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../models/book.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/book_card.dart';
import '../widgets/section_header.dart';
import 'book_detail_screen.dart';
import 'scan_flow/detected_topics_screen.dart';
import 'scan_flow/media_picker_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openScan(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const MediaPickerDialog(),
    );
  }

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailScreen(book: book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final recommended = state.detectedTopics.isNotEmpty
        ? state.matchedBooks.take(3).map((e) => e.book).toList()
        : state.allBooks.take(3).toList();
    final activeReading = state.activeReadingBooks;
    final featuredTip = SampleData.readingTips.first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Halo, Pembaca 👋',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Temukan buku tepat dari catatan atau sampul Anda.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: state.hasGeminiApiKey
                        ? AppTheme.secondary.withAlpha(30)
                        : AppTheme.primary.withAlpha(22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    state.hasGeminiApiKey ? 'AI Aktif' : 'Mode Demo',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: state.hasGeminiApiKey
                          ? AppTheme.secondary
                          : AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Banner Utama Pindai Sampul / Catatan
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A5F), Color(0xFF335C8E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded, color: Color(0xFFF6C768), size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Smart Library AI',
                        style: TextStyle(
                          color: Color(0xFFF6C768),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pindai Sampul Buku atau Catatan Kuliah',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ekstrak topik utama secara otomatis lewat kamera atau skenario demo untuk menemukan koleksi buku yang paling relevan.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _openScan(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.primary,
                        ),
                        icon: const Icon(Icons.document_scanner_rounded, size: 18),
                        label: const Text('Mulai Pindai'),
                      ),
                      if (state.detectedTopics.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DetectedTopicsScreen(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text('${state.detectedTopics.length} Topik'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Pintasan Cepat
            Row(
              children: [
                Expanded(
                  child: _QuickModuleTile(
                    icon: Icons.local_library_rounded,
                    color: AppTheme.primary,
                    title: 'Katalog',
                    subtitle: '${state.allBooks.length} judul',
                    onTap: () => state.setTabIndex(1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickModuleTile(
                    icon: Icons.bookmarks_rounded,
                    color: AppTheme.secondary,
                    title: 'Koleksi',
                    subtitle: '${state.borrowedBooks.length} dipinjam',
                    onTap: () => state.setTabIndex(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickModuleTile(
                    icon: Icons.lightbulb_rounded,
                    color: const Color(0xFF2E7D32),
                    title: 'Tips Baca',
                    subtitle: '${SampleData.readingTips.length} panduan',
                    onTap: () => state.setTabIndex(3),
                  ),
                ),
              ],
            ),

            // Progres Membaca Aktif
            if (activeReading.isNotEmpty) ...[
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Sedang Dibaca',
                actionLabel: 'Lihat Aktivitas',
                onActionTap: () => state.setTabIndex(2),
              ),
              const SizedBox(height: 8),
              ...activeReading.take(2).map((book) {
                final progress = state.readingProgress(book);
                final doneChapters = state.completedChaptersFor(book.id).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => _openBook(context, book),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.secondary.withAlpha(22),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.secondary.withAlpha(75),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(book.emoji, style: const TextStyle(fontSize: 20)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  book.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                              ),
                              Text(
                                '$doneChapters/${book.chapters.length} bab',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: Colors.white,
                              color: AppTheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],

            const SizedBox(height: 20),
            SectionHeader(
              title: state.detectedTopics.isNotEmpty
                  ? 'Rekomendasi Sesuai Topikmu'
                  : 'Koleksi Pilihan Hari Ini',
              actionLabel: 'Semua',
              onActionTap: () => state.setTabIndex(1),
            ),
            const SizedBox(height: 8),
            ...recommended.map(
              (book) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BookCard(
                  book: book,
                  onTap: () => _openBook(context, book),
                ),
              ),
            ),

            const SizedBox(height: 12),
            SectionHeader(
              title: 'Tips Literasi Cepat',
              actionLabel: 'Lainnya',
              onActionTap: () => state.setTabIndex(3),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => state.setTabIndex(3),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderSoft),
                ),
                child: Row(
                  children: [
                    Text(featuredTip.emoji, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            featuredTip.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            featuredTip.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickModuleTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickModuleTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderSoft),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
