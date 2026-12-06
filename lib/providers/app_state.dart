import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import '../data/sample_data.dart';
import '../models/book.dart';
import '../models/reading_activity.dart';
import '../models/reading_tip.dart';
import '../models/topic_tag.dart';
import '../services/ai_book_scanner_service.dart';
import '../services/ai_summary_service.dart';

class AppState extends ChangeNotifier {
  final AiBookScannerService _scannerService;
  final AiSummaryService _summaryService;

  AppState({
    AiBookScannerService? scannerService,
    AiSummaryService? summaryService,
    String? initialApiKey,
  })  : _scannerService = scannerService ?? AiBookScannerService(),
        _summaryService = summaryService ?? AiSummaryService(),
        _geminiApiKey = initialApiKey ??
            const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '') {
    _catalog.addAll(SampleData.books);
  }

  // --- Data Utama ---
  final List<Book> _catalog = [];
  final List<String> _detectedTopics = [];
  final Set<String> _bookmarkedBookIds = {'bk_flutter_clean'};
  final Set<String> _borrowedBookIds = {};
  final Map<String, Set<int>> _completedChaptersByBook = {};
  final List<ReadingActivity> _activities = [];

  int _currentTabIndex = 0;
  String _searchQuery = '';
  String _selectedBookCategory = 'Semua';
  String _selectedTipCategory = 'Semua';
  String _geminiApiKey;
  String _lastScanMessage = '';
  bool _isScanning = false;
  bool _isGeneratingAiGuide = false;

  // --- Getter Dasar ---
  int get currentTabIndex => _currentTabIndex;
  String get searchQuery => _searchQuery;
  String get selectedBookCategory => _selectedBookCategory;
  String get selectedTipCategory => _selectedTipCategory;
  String get geminiApiKey => _geminiApiKey;
  bool get hasGeminiApiKey => _geminiApiKey.trim().isNotEmpty;
  String get lastScanMessage => _lastScanMessage;
  bool get isScanning => _isScanning;
  bool get isGeneratingAiGuide => _isGeneratingAiGuide;

  List<Book> get allBooks => List.unmodifiable(_catalog);
  List<String> get detectedTopics => List.unmodifiable(_detectedTopics);
  List<ReadingActivity> get activities => List.unmodifiable(_activities);

  // --- Data Informasi (Turunan / Komputasi) ---
  List<Book> get filteredCatalog {
    final query = _searchQuery.trim().toLowerCase();
    return _catalog.where((book) {
      final matchesCategory = _selectedBookCategory == 'Semua' ||
          book.category.toLowerCase() == _selectedBookCategory.toLowerCase();
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;

      final inTitle = book.title.toLowerCase().contains(query);
      final inAuthor = book.author.toLowerCase().contains(query);
      final inShelf = book.shelfCode.toLowerCase().contains(query);
      final inTopics =
          book.topics.any((tag) => tag.normalizedName.contains(query));
      return inTitle || inAuthor || inShelf || inTopics;
    }).toList();
  }

  List<Book> get bookmarkedBooks =>
      _catalog.where((b) => _bookmarkedBookIds.contains(b.id)).toList();

  List<Book> get borrowedBooks =>
      _catalog.where((b) => _borrowedBookIds.contains(b.id)).toList();

  List<ReadingTip> get filteredTips {
    if (_selectedTipCategory == 'Semua') {
      return SampleData.readingTips;
    }
    return SampleData.readingTips
        .where((t) => t.category == _selectedTipCategory)
        .toList();
  }

  bool isBookmarked(String bookId) => _bookmarkedBookIds.contains(bookId);
  bool isBorrowed(String bookId) => _borrowedBookIds.contains(bookId);

  bool isTopicMatched(String topicName) {
    final target = topicName.trim().toLowerCase();
    if (target.isEmpty) return false;
    return _detectedTopics.any((owned) {
      final normalized = owned.trim().toLowerCase();
      return normalized == target ||
          normalized.contains(target) ||
          target.contains(normalized);
    });
  }

  BookMatchResult evaluateBookMatch(Book book) {
    final matched = <TopicTag>[];
    final unexplored = <TopicTag>[];

    for (final tag in book.topics) {
      if (isTopicMatched(tag.name)) {
        matched.add(tag);
      } else {
        unexplored.add(tag);
      }
    }

    final ratio = book.topics.isEmpty ? 0.0 : matched.length / book.topics.length;

    return BookMatchResult(
      book: book,
      matchedTopics: matched,
      unexploredTopics: unexplored,
      matchPercentage: ratio,
    );
  }

  double matchPercentage(Book book) => evaluateBookMatch(book).matchPercentage;

  List<TopicTag> unexploredTopics(Book book) =>
      evaluateBookMatch(book).unexploredTopics;

  List<BookMatchResult> get matchedBooks {
    final results = _catalog.map(evaluateBookMatch).toList();
    results.sort((a, b) {
      final byPercent = b.matchPercentage.compareTo(a.matchPercentage);
      if (byPercent != 0) return byPercent;
      return b.matchedTopics.length.compareTo(a.matchedTopics.length);
    });
    return results;
  }

  Set<int> completedChaptersFor(String bookId) =>
      Set.unmodifiable(_completedChaptersByBook[bookId] ?? const <int>{});

  bool isChapterCompleted(String bookId, int chapterNumber) =>
      _completedChaptersByBook[bookId]?.contains(chapterNumber) ?? false;

  double readingProgress(Book book) {
    if (book.chapters.isEmpty) return 0;
    final done = _completedChaptersByBook[book.id]?.length ?? 0;
    return (done / book.chapters.length).clamp(0.0, 1.0);
  }

  List<Book> get activeReadingBooks {
    return _catalog.where((book) {
      final done = _completedChaptersByBook[book.id]?.length ?? 0;
      return done > 0;
    }).toList();
  }

  // --- Data Aksi ---
  void setTabIndex(int index) {
    if (index == _currentTabIndex) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setBookCategory(String category) {
    _selectedBookCategory = category;
    notifyListeners();
  }

  void setTipCategory(String category) {
    _selectedTipCategory = category;
    notifyListeners();
  }

  void setGeminiApiKey(String key) {
    _geminiApiKey = key.trim();
    notifyListeners();
  }

  void toggleBookmark(String bookId) {
    if (_bookmarkedBookIds.contains(bookId)) {
      _bookmarkedBookIds.remove(bookId);
    } else {
      _bookmarkedBookIds.add(bookId);
    }
    notifyListeners();
  }

  void toggleBorrowBook(String bookId) {
    if (_borrowedBookIds.contains(bookId)) {
      _borrowedBookIds.remove(bookId);
    } else {
      _borrowedBookIds.add(bookId);
    }
    notifyListeners();
  }

  void toggleChapterDone(String bookId, int chapterNumber) {
    final chapters = _completedChaptersByBook.putIfAbsent(bookId, () => <int>{});
    if (chapters.contains(chapterNumber)) {
      chapters.remove(chapterNumber);
    } else {
      chapters.add(chapterNumber);
    }
    notifyListeners();
  }

  void resetReadingProgress(String bookId) {
    _completedChaptersByBook.remove(bookId);
    notifyListeners();
  }

  void logReadingCompletion(Book book) {
    final doneCount =
        _completedChaptersByBook[book.id]?.length ?? book.chapters.length;
    _activities.insert(
      0,
      ReadingActivity(
        bookId: book.id,
        bookTitle: book.title,
        completedAt: DateTime.now(),
        completedChapters: doneCount,
        totalChapters: book.chapters.length,
      ),
    );
    notifyListeners();
  }

  void setDetectedTopics(List<String> items, {String? message}) {
    _detectedTopics
      ..clear()
      ..addAll(items.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet());
    if (message != null) {
      _lastScanMessage = message;
    }
    notifyListeners();
  }

  void addTopic(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    final exists =
        _detectedTopics.any((item) => item.toLowerCase() == clean.toLowerCase());
    if (!exists) {
      _detectedTopics.add(clean);
      notifyListeners();
    }
  }

  void removeTopic(String name) {
    _detectedTopics
        .removeWhere((item) => item.toLowerCase() == name.toLowerCase());
    notifyListeners();
  }

  void clearDetectedTopics() {
    _detectedTopics.clear();
    _lastScanMessage = '';
    notifyListeners();
  }

  Future<TopicDetectionResult> scanTopicsFromBytes(
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    _isScanning = true;
    notifyListeners();
    try {
      final result = await _scannerService.detectTopicsFromImage(
        imageBytes: imageBytes,
        apiKey: _geminiApiKey,
        mimeType: mimeType,
      );
      setDetectedTopics(result.topics, message: result.statusMessage);
      return result;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<TopicDetectionResult> runDemoScan(DemoScanScenario scenario) async {
    _isScanning = true;
    notifyListeners();
    try {
      final result = await _scannerService.detectFromDemoScenario(scenario);
      setDetectedTopics(result.topics, message: result.statusMessage);
      return result;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<AiBookRecommendationResult> generateAiGuideFromDetected() async {
    _isGeneratingAiGuide = true;
    notifyListeners();
    try {
      final result = await _summaryService.generateReadingGuide(
        topics: _detectedTopics,
        apiKey: _geminiApiKey,
      );
      _catalog.insert(0, result.book);
      return result;
    } finally {
      _isGeneratingAiGuide = false;
      notifyListeners();
    }
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope tidak ditemukan dalam widget tree.');
    return scope!.notifier!;
  }
}
