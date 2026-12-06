import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/book_card.dart';
import '../book_detail_screen.dart';

class BookRecommendationScreen extends StatelessWidget {
  const BookRecommendationScreen({super.key});

  Future<void> _generateAiGuide(BuildContext context, AppState state) async {
    final result = await state.generateAiGuideFromDetected();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailScreen(book: result.book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final matches = state.matchedBooks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Buku'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Berdasarkan ${state.detectedTopics.length} topik terdeteksi:',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.detectedTopics.join(', '),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: state.isGeneratingAiGuide
                        ? null
                        : () => _generateAiGuide(context, state),
                    icon: state.isGeneratingAiGuide
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded),
                    label: Text(
                      state.isGeneratingAiGuide
                          ? 'Menyusun panduan belajar...'
                          : 'Buat Panduan Bacaan dengan AI',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Urutan Relevansi Tertinggi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 10),
          ...matches.map(
            (match) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BookCard(
                book: match.book,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BookDetailScreen(book: match.book),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
