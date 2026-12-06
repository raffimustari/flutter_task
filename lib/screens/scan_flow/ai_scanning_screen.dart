import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../models/reading_activity.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import 'detected_topics_screen.dart';

class AiScanningScreen extends StatefulWidget {
  final Uint8List? imageBytes;
  final DemoScanScenario? demoScenario;

  const AiScanningScreen({
    super.key,
    this.imageBytes,
    this.demoScenario,
  });

  @override
  State<AiScanningScreen> createState() => _AiScanningScreenState();
}

class _AiScanningScreenState extends State<AiScanningScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _runScan();
    }
  }

  Future<void> _runScan() async {
    final state = AppStateScope.of(context);
    if (widget.imageBytes != null) {
      await state.scanTopicsFromBytes(widget.imageBytes!);
    } else if (widget.demoScenario != null) {
      await state.runDemoScan(widget.demoScenario!);
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const DetectedTopicsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Memindai Topik')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.imageBytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.memory(
                    widget.imageBytes!,
                    width: 180,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(24),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.demoScenario?.emoji ?? '📚',
                    style: const TextStyle(fontSize: 48),
                  ),
                ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: AppTheme.primary),
              const SizedBox(height: 18),
              const Text(
                'Mengekstrak topik bacaan Anda...',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sebentar lagi kata kunci topik siap disesuaikan dan dicocokkan dengan katalog perpustakaan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
