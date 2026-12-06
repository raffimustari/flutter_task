import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import 'book_recommendation_screen.dart';

class DetectedTopicsScreen extends StatefulWidget {
  const DetectedTopicsScreen({super.key});

  @override
  State<DetectedTopicsScreen> createState() => _DetectedTopicsScreenState();
}

class _DetectedTopicsScreenState extends State<DetectedTopicsScreen> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _addManualTopic(AppState state) {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    state.addTopic(text);
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final items = state.detectedTopics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Topik Terdeteksi'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: state.clearDetectedTopics,
              child: const Text('Bersihkan'),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.lastScanMessage.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  state.lastScanMessage,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    onSubmitted: (_) => _addManualTopic(state),
                    decoration: const InputDecoration(
                      hintText: 'Tambah topik lain (mis. Flutter, SQL)...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _addManualTopic(state),
                  child: const Text('Tambah'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Kata Kunci Topik (${items.length})',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada topik. Tambahkan kata kunci secara manual di atas.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: items.map((topic) {
                          return InputChip(
                            label: Text(topic),
                            onDeleted: () => state.removeTopic(topic),
                            backgroundColor: AppTheme.surface,
                            side: const BorderSide(color: AppTheme.borderSoft),
                          );
                        }).toList(),
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: items.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const BookRecommendationScreen(),
                          ),
                        );
                      },
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text('Lihat Rekomendasi Buku'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
