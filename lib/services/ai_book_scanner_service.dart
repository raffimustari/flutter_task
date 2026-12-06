import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../data/sample_data.dart';
import '../models/reading_activity.dart';

class TopicDetectionResult {
  final List<String> topics;
  final bool isFromAi;
  final String statusMessage;

  const TopicDetectionResult({
    required this.topics,
    required this.isFromAi,
    required this.statusMessage,
  });
}

class AiBookScannerService {
  Future<TopicDetectionResult> detectTopicsFromImage({
    required Uint8List imageBytes,
    required String apiKey,
    String mimeType = 'image/jpeg',
  }) async {
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 1050));
      final fallback = SampleData.demoScenarios.first;
      return TopicDetectionResult(
        topics: List<String>.from(fallback.topics),
        isFromAi: false,
        statusMessage:
            'Mode demo aktif (API key belum diatur). Menampilkan ekstraksi topik contoh: ${fallback.title}.',
      );
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: cleanKey,
      );

      const prompt = '''
Analisis foto sampul buku, rak buku, silabus, atau catatan belajar ini dan ekstrak 4 sampai 6 kata kunci topik utama.
Balas HANYA dalam format JSON valid tanpa markdown fence, dengan struktur:
{"topics": ["Flutter", "State Management", "Clean Code"]}
Gunakan istilah singkat dalam Bahasa Indonesia atau istilah teknis umum.
''';

      final response = await model.generateContent([
        Content.multi([
          TextPart(prompt),
          DataPart(mimeType, imageBytes),
        ]),
      ]);

      final rawText = (response.text ?? '').trim();
      final parsed = _extractTopics(rawText);

      if (parsed.isEmpty) {
        return const TopicDetectionResult(
          topics: ['Pemrograman', 'Algoritma', 'Clean Code'],
          isFromAi: false,
          statusMessage:
              'AI tidak menemukan topik yang jelas dari gambar. Anda dapat menambahkan kata kunci secara manual.',
        );
      }

      return TopicDetectionResult(
        topics: parsed,
        isFromAi: true,
        statusMessage: 'Berhasil mengekstrak ${parsed.length} topik dengan Gemini AI.',
      );
    } catch (e) {
      final fallback = SampleData.demoScenarios.first;
      return TopicDetectionResult(
        topics: List<String>.from(fallback.topics),
        isFromAi: false,
        statusMessage:
            'Gagal terhubung ke Gemini AI ($e). Beralih ke hasil demo agar alur tetap berjalan.',
      );
    }
  }

  Future<TopicDetectionResult> detectFromDemoScenario(
    DemoScanScenario scenario,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return TopicDetectionResult(
      topics: List<String>.from(scenario.topics),
      isFromAi: false,
      statusMessage: 'Simulasi pemindaian selesai untuk "${scenario.title}".',
    );
  }

  List<String> _extractTopics(String rawText) {
    final cleaned = rawText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    try {
      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');
      if (start != -1 && end > start) {
        final decoded = jsonDecode(cleaned.substring(start, end + 1));
        if (decoded is Map<String, dynamic> && decoded['topics'] is List) {
          return (decoded['topics'] as List)
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toSet()
              .toList();
        }
      }
    } catch (_) {
      // Fallback ke pemisahan teks biasa jika respons bukan JSON murni.
    }

    return cleaned
        .split(RegExp(r'[,\n•\-]+'))
        .map((e) => e.replaceAll('"', '').trim())
        .where((e) => e.length > 1 && e.length < 40)
        .toSet()
        .toList();
  }
}
