import 'dart:convert';
import 'dart:math';

import '../models/models.dart';
import 'storage_service.dart';

/// Service for managing journal entries and generating suggestions
class JournalService {
  final StorageService _storage;

  JournalService(this._storage);

  // ─── CRUD Operations ───

  /// Load all journal entries from storage
  List<JournalEntry> loadEntries() {
    final data = _storage.prefs.getString('journalEntries');
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list
        .map((r) => JournalEntry.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Save all journal entries to storage
  Future<void> saveEntries(List<JournalEntry> entries) async {
    await _storage.prefs.setString(
      'journalEntries',
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  /// Create a new journal entry
  Future<JournalEntry> createEntry(JournalEntry entry) async {
    final entries = loadEntries();
    entries.add(entry);
    await saveEntries(entries);
    return entry;
  }

  /// Update an existing journal entry
  Future<JournalEntry> updateEntry(JournalEntry entry) async {
    final entries = loadEntries();
    final index = entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      entries[index] = entry;
      await saveEntries(entries);
    }
    return entry;
  }

  /// Delete a journal entry
  Future<void> deleteEntry(String id) async {
    final entries = loadEntries();
    entries.removeWhere((e) => e.id == id);
    await saveEntries(entries);
  }

  /// Get a single entry by ID
  JournalEntry? getEntry(String id) {
    final entries = loadEntries();
    try {
      return entries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─── Filtering & Queries ───

  /// Get entries within a date range
  List<JournalEntry> getEntriesByDateRange(DateTime start, DateTime end) {
    final entries = loadEntries();
    return entries.where((e) {
      return e.timestamp.isAfter(start) && e.timestamp.isBefore(end);
    }).toList();
  }

  /// Get entries by category
  List<JournalEntry> getEntriesByCategory(JournalCategory category) {
    final entries = loadEntries();
    return entries.where((e) => e.category == category).toList();
  }

  /// Get unresolved entries
  List<JournalEntry> getUnresolvedEntries() {
    final entries = loadEntries();
    return entries.where((e) => !e.resolved).toList();
  }

  /// Search entries by text
  List<JournalEntry> searchEntries(String query) {
    final entries = loadEntries();
    final lowerQuery = query.toLowerCase();
    return entries.where((e) {
      return e.entryText.toLowerCase().contains(lowerQuery) ||
          (e.userCounterargument?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Get entries linked to a specific sleep date
  List<JournalEntry> getEntriesForSleepDate(DateTime sleepDate) {
    final entries = loadEntries();
    return entries.where((e) {
      if (e.linkedSleepDate == null) return false;
      return e.linkedSleepDate!.year == sleepDate.year &&
          e.linkedSleepDate!.month == sleepDate.month &&
          e.linkedSleepDate!.day == sleepDate.day;
    }).toList();
  }

  // ─── Suggestion Generation ───

  /// Generate suggestions for a journal entry
  /// Returns rule-based suggestions (always available, no API key needed)
  List<AiSuggestion> generateRuleBasedSuggestions(JournalEntry entry) {
    return RuleBasedSuggestionEngine.generateSuggestions(entry);
  }

  // ─── Pattern Analysis ───

  /// Get category distribution
  Map<JournalCategory, int> getCategoryDistribution() {
    final entries = loadEntries();
    final distribution = <JournalCategory, int>{};
    for (final entry in entries) {
      if (entry.category != null) {
        distribution[entry.category!] = (distribution[entry.category!] ?? 0) + 1;
      }
    }
    return distribution;
  }

  /// Calculate average intensity before and after
  Map<String, double> getAverageIntensity() {
    final entries = loadEntries();
    if (entries.isEmpty) return {'before': 0, 'after': 0};

    final totalBefore = entries.fold<int>(0, (sum, e) => sum + e.intensityBefore);
    final avgBefore = totalBefore / entries.length;

    final entriesWithAfter = entries.where((e) => e.intensityAfter != null).toList();
    final avgAfter = entriesWithAfter.isEmpty
        ? 0.0
        : entriesWithAfter.fold<int>(0, (sum, e) => sum + e.intensityAfter!) /
            entriesWithAfter.length;

    return {'before': avgBefore, 'after': avgAfter};
  }

  /// Get resolution rate
  double getResolutionRate() {
    final entries = loadEntries();
    if (entries.isEmpty) return 0;
    final resolved = entries.where((e) => e.resolved).length;
    return resolved / entries.length;
  }

  /// Find similar entries based on text similarity (simple keyword matching)
  List<JournalEntry> findSimilarEntries(JournalEntry entry, {int limit = 3}) {
    final entries = loadEntries();
    entries.removeWhere((e) => e.id == entry.id); // Exclude current entry

    // Extract keywords from entry text
    final keywords = _extractKeywords(entry.entryText);
    if (keywords.isEmpty) return [];

    // Score each entry based on keyword matches
    final scored = entries.map((e) {
      final entryKeywords = _extractKeywords(e.entryText);
      final matches = keywords.where((k) => entryKeywords.contains(k)).length;
      return (entry: e, score: matches);
    }).where((item) => item.score > 0).toList();

    // Sort by score and return top matches
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(limit).map((item) => item.entry).toList();
  }

  /// Build historical context string for AI
  String buildHistoricalContext(JournalEntry currentEntry) {
    final similarEntries = findSimilarEntries(currentEntry, limit: 3);
    
    if (similarEntries.isEmpty) {
      return '';
    }

    final buffer = StringBuffer();
    buffer.writeln('User has worried about similar topics before:');
    
    for (int i = 0; i < similarEntries.length; i++) {
      final entry = similarEntries[i];
      final daysAgo = DateTime.now().difference(entry.timestamp).inDays;
      
      buffer.writeln('\n${i + 1}. ($daysAgo days ago)');
      buffer.writeln('   Worry: "${entry.entryText.substring(0, entry.entryText.length > 100 ? 100 : entry.entryText.length)}${entry.entryText.length > 100 ? '...' : ''}"');
      
      if (entry.userCounterargument != null && entry.userCounterargument!.isNotEmpty) {
        buffer.writeln('   User\'s response: "${entry.userCounterargument}"');
      }
      
      if (entry.intensityAfter != null) {
        final reduction = entry.intensityBefore - entry.intensityAfter!;
        buffer.writeln('   Intensity: ${entry.intensityBefore}/10 → ${entry.intensityAfter}/10 (reduced by $reduction)');
      }
      
      if (entry.resolved) {
        buffer.writeln('   Status: Resolved');
      }
    }
    
    return buffer.toString();
  }

  /// Build sleep context from recent sleep records
  String buildSleepContext() {
    final sleepData = _storage.loadSleepData();
    if (sleepData.isEmpty) return '';

    // Get last 7 days of sleep
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    
    final recentSleep = <SleepRecord>[];
    sleepData.forEach((date, records) {
      if (date.isAfter(sevenDaysAgo)) {
        recentSleep.addAll(records);
      }
    });

    if (recentSleep.isEmpty) return '';

    // Calculate average sleep duration
    double totalHours = 0;
    int count = 0;
    
    for (final record in recentSleep) {
      final sleepDateTime = DateTime(
        record.sleepDate.year,
        record.sleepDate.month,
        record.sleepDate.day,
        record.sleepTime.hour,
        record.sleepTime.minute,
      );
      final wakeDateTime = DateTime(
        record.wakeDate.year,
        record.wakeDate.month,
        record.wakeDate.day,
        record.wakeTime.hour,
        record.wakeTime.minute,
      );
      
      final duration = wakeDateTime.difference(sleepDateTime);
      totalHours += duration.inMinutes / 60.0;
      count++;
    }

    final avgHours = totalHours / count;
    final buffer = StringBuffer();
    buffer.writeln('Recent sleep data (past 7 days):');
    buffer.writeln('- Average sleep duration: ${avgHours.toStringAsFixed(1)} hours');
    buffer.writeln('- Number of sleep records: $count');
    
    // Check for recent poor sleep
    final lastRecord = recentSleep.last;
    final lastSleepDateTime = DateTime(
      lastRecord.sleepDate.year,
      lastRecord.sleepDate.month,
      lastRecord.sleepDate.day,
      lastRecord.sleepTime.hour,
      lastRecord.sleepTime.minute,
    );
    final lastWakeDateTime = DateTime(
      lastRecord.wakeDate.year,
      lastRecord.wakeDate.month,
      lastRecord.wakeDate.day,
      lastRecord.wakeTime.hour,
      lastRecord.wakeTime.minute,
    );
    final lastDuration = lastWakeDateTime.difference(lastSleepDateTime).inMinutes / 60.0;
    
    if (lastDuration < 6) {
      buffer.writeln('- Most recent sleep: ${lastDuration.toStringAsFixed(1)} hours (below recommended)');
    }

    return buffer.toString();
  }

  /// Extract keywords from text (simple implementation)
  Set<String> _extractKeywords(String text) {
    final stopWords = {
      'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for',
      'of', 'with', 'by', 'from', 'as', 'is', 'was', 'are', 'were', 'been',
      'be', 'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would',
      'could', 'should', 'may', 'might', 'can', 'i', 'me', 'my', 'mine',
      'you', 'your', 'yours', 'it', 'its', 'that', 'this', 'these', 'those'
    };

    final words = text.toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 3 && !stopWords.contains(w))
        .toSet();

    return words;
  }
}

/// Rule-based suggestion engine (no API key required)
/// Provides CBT-I based prompts and cognitive restructuring questions
class RuleBasedSuggestionEngine {
  static List<AiSuggestion> generateSuggestions(JournalEntry entry) {
    final suggestions = <AiSuggestion>[];
    final distortions = _detectCognitiveDistortions(entry.entryText);
    final isNightTime = entry.timestamp.hour >= 22 || entry.timestamp.hour <= 5;
    final isSleepRelated = _isSleepRelated(entry.entryText);

    // Catastrophizing detected
    if (distortions.contains(CognitiveDistortion.catastrophizing)) {
      suggestions.add(AiSuggestion(
        id: _generateId(),
        suggestionText: 'What evidence do I have that this worst-case scenario will actually happen? What are some more realistic outcomes?',
        type: AiSuggestionType.evidence,
        generatedAt: DateTime.now(),
      ));
    }

    // Black-and-white thinking
    if (distortions.contains(CognitiveDistortion.blackAndWhite)) {
      suggestions.add(AiSuggestion(
        id: _generateId(),
        suggestionText: 'What middle ground or gray area exists here? Are there options between the extremes I\'m imagining?',
        type: AiSuggestionType.perspective,
        generatedAt: DateTime.now(),
      ));
    }

    // Fortune telling
    if (distortions.contains(CognitiveDistortion.fortuneTelling)) {
      suggestions.add(AiSuggestion(
        id: _generateId(),
        suggestionText: 'Am I predicting the future without evidence? What other outcomes are possible?',
        type: AiSuggestionType.reframe,
        generatedAt: DateTime.now(),
      ));
    }

    // Night-time specific
    if (isNightTime) {
      suggestions.add(AiSuggestion(
        id: _generateId(),
        suggestionText: 'This thought feels bigger at night. I can revisit this in the morning when I\'m rested and thinking more clearly.',
        type: AiSuggestionType.perspective,
        generatedAt: DateTime.now(),
      ));
    }

    // Sleep-related worries
    if (isSleepRelated) {
      suggestions.add(AiSuggestion(
        id: _generateId(),
        suggestionText: 'Worrying about sleep makes it harder to sleep. What can I do right now to feel more relaxed? (Try the Breathe tab)',
        type: AiSuggestionType.action,
        generatedAt: DateTime.now(),
      ));
    }

    // High intensity
    if (entry.intensityBefore >= 8) {
      suggestions.add(AiSuggestion(
        id: _generateId(),
        suggestionText: 'This feels overwhelming right now. What\'s one small thing I can control in this moment?',
        type: AiSuggestionType.action,
        generatedAt: DateTime.now(),
      ));
    }

    // Generic compassionate response (always include)
    suggestions.add(AiSuggestion(
      id: _generateId(),
      suggestionText: 'It\'s okay to have this thought. Many people experience similar worries. I don\'t need to solve this right now—I can let it be.',
      type: AiSuggestionType.compassion,
      generatedAt: DateTime.now(),
    ));

    // Generic reframe (if no specific distortions detected)
    if (distortions.isEmpty) {
      suggestions.add(AiSuggestion(
        id: _generateId(),
        suggestionText: 'If a friend shared this worry with me, what would I tell them? Can I offer myself the same kindness?',
        type: AiSuggestionType.compassion,
        generatedAt: DateTime.now(),
      ));
    }

    // Return top 3 suggestions
    return suggestions.take(3).toList();
  }

  /// Detect cognitive distortions in text
  static List<CognitiveDistortion> _detectCognitiveDistortions(String text) {
    final lower = text.toLowerCase();
    final distortions = <CognitiveDistortion>[];

    // Catastrophizing keywords
    if (lower.contains(RegExp(r'\b(always|never|worst|terrible|disaster|ruined|awful|horrible)\b'))) {
      distortions.add(CognitiveDistortion.catastrophizing);
    }

    // Black-and-white thinking
    if (lower.contains(RegExp(r'\b(must|should|have to|need to|either|or|all|nothing|completely|totally)\b'))) {
      distortions.add(CognitiveDistortion.blackAndWhite);
    }

    // Fortune telling
    if (lower.contains(RegExp(r'\b(will|going to|definitely|certainly|sure|know|inevitable)\b'))) {
      distortions.add(CognitiveDistortion.fortuneTelling);
    }

    // Mind reading
    if (lower.contains(RegExp(r'\b(thinks|thought|believes|judging|judged)\b'))) {
      distortions.add(CognitiveDistortion.mindReading);
    }

    // Overgeneralization
    if (lower.contains(RegExp(r'\b(everyone|nobody|no one|everything|nothing)\b'))) {
      distortions.add(CognitiveDistortion.overgeneralization);
    }

    return distortions;
  }

  /// Check if text is sleep-related
  static bool _isSleepRelated(String text) {
    final lower = text.toLowerCase();
    return lower.contains(RegExp(r'\b(sleep|insomnia|tired|exhausted|rest|bed|wake|awake|night)\b'));
  }

  /// Generate unique ID
  static String _generateId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
  }
}
