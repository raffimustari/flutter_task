import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/book_card.dart';
import 'book_detail_screen.dart';

class CollectionAndActivityScreen extends StatelessWidget {
  const CollectionAndActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final bookmarked = state.bookmarkedBooks;
    final borrowed = state.borrowedBooks;
    final activeReading = state.activeReadingBooks;
    final activities = state.activities;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Koleksi & Aktivitas'),
          bottom: const TabBar(
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textMuted,
            indicatorColor: AppTheme.primary,
            tabs: [
              Tab(text: 'Koleksi Saya'),
              Tab(text: 'Aktivitas Baca'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Dipinjam & Bookmark
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                Text(
                  'Sedang Dipinjam (${borrowed.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                if (borrowed.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSoft),
                    ),
                    child: const Text(
                      'Belum ada buku yang sedang dipinjam. Buka detail buku untuk meminjam koleksi.',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                else
                  ...borrowed.map(
                    (book) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BookCard(
                        book: book,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BookDetailScreen(book: book),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  'Daftar Bookmark (${bookmarked.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                if (bookmarked.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSoft),
                    ),
                    child: const Text(
                      'Belum ada buku tersimpan. Tekan ikon bookmark pada kartu buku untuk menyimpannya.',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                else
                  ...bookmarked.map(
                    (book) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BookCard(
                        book: book,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BookDetailScreen(book: book),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),

            // Tab 2: Aktivitas Membaca
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                if (activeReading.isNotEmpty) ...[
                  const Text(
                    'Progres Bab Berjalan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...activeReading.map(
                    (book) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BookCard(
                        book: book,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BookDetailScreen(book: book),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                const Text(
                  'Riwayat Selesai Membaca',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                if (activities.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSoft),
                    ),
                    child: const Text(
                      'Belum ada riwayat selesai membaca. Centang bab di halaman detail buku lalu tekan "Catat Selesai Membaca".',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                else
                  ...activities.map((item) {
                    final hh = item.completedAt.hour.toString().padLeft(2, '0');
                    final mm = item.completedAt.minute.toString().padLeft(2, '0');
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderSoft),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            color: AppTheme.secondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.bookTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                                Text(
                                  '${item.completedChapters}/${item.totalChapters} bab • Pukul $hh:$mm',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
