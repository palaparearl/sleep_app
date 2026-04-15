import 'package:flutter/material.dart';

/// Represents a journal entry where users process their thoughts and worries
class JournalEntry {
  final String id;
  final DateTime timestamp;
  
  // Core content
  final String entryText;
  final String? userCounterargument;
  final List<AiSuggestion> aiSuggestions;
  
  // Metadata
  final JournalCategory? category;
  final int intensityBefore; // 1-10 scale
  final int? intensityAfter; // After writing counterargument
  final List<String> tags;
  
  // Context
  final String? triggerContext;
  
  // Resolution tracking
  final bool resolved;
  final DateTime? resolvedAt;
  final String? resolutionNote;
  
  // Follow-up
  final DateTime? scheduledCheckIn;
  final JournalOutcome? actualOutcome;
  
  // Link to sleep record
  final DateTime? linkedSleepDate; // References SleepRecord by date

  JournalEntry({
    required this.id,
    required this.timestamp,
    required this.entryText,
    this.userCounterargument,
    this.aiSuggestions = const [],
    this.category,
    required this.intensityBefore,
    this.intensityAfter,
    this.tags = const [],
    this.triggerContext,
    this.resolved = false,
    this.resolvedAt,
    this.resolutionNote,
    this.scheduledCheckIn,
    this.actualOutcome,
    this.linkedSleepDate,
  });

  // JSON serialization for SharedPreferences storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'entryText': entryText,
      'userCounterargument': userCounterargument,
      'aiSuggestions': aiSuggestions.map((s) => s.toJson()).toList(),
      'category': category?.name,
      'intensityBefore': intensityBefore,
      'intensityAfter': intensityAfter,
      'tags': tags,
      'triggerContext': triggerContext,
      'resolved': resolved,
      'resolvedAt': resolvedAt?.toIso8601String(),
      'resolutionNote': resolutionNote,
      'scheduledCheckIn': scheduledCheckIn?.toIso8601String(),
      'actualOutcome': actualOutcome?.name,
      'linkedSleepDate': linkedSleepDate?.toIso8601String(),
    };
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      entryText: json['entryText'] as String,
      userCounterargument: json['userCounterargument'] as String?,
      aiSuggestions: (json['aiSuggestions'] as List?)
              ?.map((s) => AiSuggestion.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      category: json['category'] != null
          ? JournalCategory.values.firstWhere(
              (e) => e.name == json['category'],
              orElse: () => JournalCategory.other,
            )
          : null,
      intensityBefore: json['intensityBefore'] as int,
      intensityAfter: json['intensityAfter'] as int?,
      tags: (json['tags'] as List?)?.cast<String>() ?? [],
      triggerContext: json['triggerContext'] as String?,
      resolved: json['resolved'] as bool? ?? false,
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'] as String)
          : null,
      resolutionNote: json['resolutionNote'] as String?,
      scheduledCheckIn: json['scheduledCheckIn'] != null
          ? DateTime.parse(json['scheduledCheckIn'] as String)
          : null,
      actualOutcome: json['actualOutcome'] != null
          ? JournalOutcome.values.firstWhere(
              (e) => e.name == json['actualOutcome'],
              orElse: () => JournalOutcome.notApplicable,
            )
          : null,
      linkedSleepDate: json['linkedSleepDate'] != null
          ? DateTime.parse(json['linkedSleepDate'] as String)
          : null,
    );
  }

  // Create a copy with updated fields
  JournalEntry copyWith({
    String? id,
    DateTime? timestamp,
    String? entryText,
    String? userCounterargument,
    List<AiSuggestion>? aiSuggestions,
    JournalCategory? category,
    int? intensityBefore,
    int? intensityAfter,
    List<String>? tags,
    String? triggerContext,
    bool? resolved,
    DateTime? resolvedAt,
    String? resolutionNote,
    DateTime? scheduledCheckIn,
    JournalOutcome? actualOutcome,
    DateTime? linkedSleepDate,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      entryText: entryText ?? this.entryText,
      userCounterargument: userCounterargument ?? this.userCounterargument,
      aiSuggestions: aiSuggestions ?? this.aiSuggestions,
      category: category ?? this.category,
      intensityBefore: intensityBefore ?? this.intensityBefore,
      intensityAfter: intensityAfter ?? this.intensityAfter,
      tags: tags ?? this.tags,
      triggerContext: triggerContext ?? this.triggerContext,
      resolved: resolved ?? this.resolved,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolutionNote: resolutionNote ?? this.resolutionNote,
      scheduledCheckIn: scheduledCheckIn ?? this.scheduledCheckIn,
      actualOutcome: actualOutcome ?? this.actualOutcome,
      linkedSleepDate: linkedSleepDate ?? this.linkedSleepDate,
    );
  }
}

/// AI-generated suggestion to help reframe thoughts
class AiSuggestion {
  final String id;
  final String suggestionText;
  final AiSuggestionType type;
  final DateTime generatedAt;
  
  // User feedback
  bool? helpful;
  String? userNote;

  AiSuggestion({
    required this.id,
    required this.suggestionText,
    required this.type,
    required this.generatedAt,
    this.helpful,
    this.userNote,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'suggestionText': suggestionText,
      'type': type.name,
      'generatedAt': generatedAt.toIso8601String(),
      'helpful': helpful,
      'userNote': userNote,
    };
  }

  factory AiSuggestion.fromJson(Map<String, dynamic> json) {
    return AiSuggestion(
      id: json['id'] as String,
      suggestionText: json['suggestionText'] as String,
      type: AiSuggestionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AiSuggestionType.reframe,
      ),
      generatedAt: DateTime.parse(json['generatedAt'] as String),
      helpful: json['helpful'] as bool?,
      userNote: json['userNote'] as String?,
    );
  }

  AiSuggestion copyWith({
    String? id,
    String? suggestionText,
    AiSuggestionType? type,
    DateTime? generatedAt,
    bool? helpful,
    String? userNote,
  }) {
    return AiSuggestion(
      id: id ?? this.id,
      suggestionText: suggestionText ?? this.suggestionText,
      type: type ?? this.type,
      generatedAt: generatedAt ?? this.generatedAt,
      helpful: helpful ?? this.helpful,
      userNote: userNote ?? this.userNote,
    );
  }
}

/// Categories for journal entries
enum JournalCategory {
  health,
  work,
  relationships,
  finances,
  family,
  future,
  sleep,
  other;

  String get displayName {
    switch (this) {
      case JournalCategory.health:
        return 'Health';
      case JournalCategory.work:
        return 'Work';
      case JournalCategory.relationships:
        return 'Relationships';
      case JournalCategory.finances:
        return 'Finances';
      case JournalCategory.family:
        return 'Family';
      case JournalCategory.future:
        return 'Future';
      case JournalCategory.sleep:
        return 'Sleep';
      case JournalCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case JournalCategory.health:
        return Icons.favorite;
      case JournalCategory.work:
        return Icons.work;
      case JournalCategory.relationships:
        return Icons.people;
      case JournalCategory.finances:
        return Icons.attach_money;
      case JournalCategory.family:
        return Icons.family_restroom;
      case JournalCategory.future:
        return Icons.calendar_today;
      case JournalCategory.sleep:
        return Icons.bedtime;
      case JournalCategory.other:
        return Icons.more_horiz;
    }
  }

  Color get color {
    switch (this) {
      case JournalCategory.health:
        return Colors.red;
      case JournalCategory.work:
        return Colors.blue;
      case JournalCategory.relationships:
        return Colors.pink;
      case JournalCategory.finances:
        return Colors.green;
      case JournalCategory.family:
        return Colors.orange;
      case JournalCategory.future:
        return Colors.purple;
      case JournalCategory.sleep:
        return Colors.indigo;
      case JournalCategory.other:
        return Colors.grey;
    }
  }
}

/// Types of AI suggestions
enum AiSuggestionType {
  reframe,      // Cognitive reframing
  evidence,     // Evidence-based challenge
  perspective,  // Alternative perspective
  action,       // Actionable steps
  compassion;   // Self-compassion

  String get displayName {
    switch (this) {
      case AiSuggestionType.reframe:
        return 'Reframe';
      case AiSuggestionType.evidence:
        return 'Evidence';
      case AiSuggestionType.perspective:
        return 'Perspective';
      case AiSuggestionType.action:
        return 'Action';
      case AiSuggestionType.compassion:
        return 'Compassion';
    }
  }

  IconData get icon {
    switch (this) {
      case AiSuggestionType.reframe:
        return Icons.refresh;
      case AiSuggestionType.evidence:
        return Icons.fact_check;
      case AiSuggestionType.perspective:
        return Icons.visibility;
      case AiSuggestionType.action:
        return Icons.directions_run;
      case AiSuggestionType.compassion:
        return Icons.favorite_border;
    }
  }
}

/// Outcome tracking for follow-ups
enum JournalOutcome {
  didNotHappen,
  happenedButOkay,
  happenedAsExpected,
  notApplicable;

  String get displayName {
    switch (this) {
      case JournalOutcome.didNotHappen:
        return 'Didn\'t happen';
      case JournalOutcome.happenedButOkay:
        return 'Happened but was okay';
      case JournalOutcome.happenedAsExpected:
        return 'Happened as expected';
      case JournalOutcome.notApplicable:
        return 'Not applicable';
    }
  }
}

/// Cognitive distortions detected in journal entries
enum CognitiveDistortion {
  catastrophizing,
  blackAndWhite,
  fortuneTelling,
  mindReading,
  overgeneralization;

  String get displayName {
    switch (this) {
      case CognitiveDistortion.catastrophizing:
        return 'Catastrophizing';
      case CognitiveDistortion.blackAndWhite:
        return 'Black-and-white thinking';
      case CognitiveDistortion.fortuneTelling:
        return 'Fortune telling';
      case CognitiveDistortion.mindReading:
        return 'Mind reading';
      case CognitiveDistortion.overgeneralization:
        return 'Overgeneralization';
    }
  }

  String get description {
    switch (this) {
      case CognitiveDistortion.catastrophizing:
        return 'Expecting the worst possible outcome';
      case CognitiveDistortion.blackAndWhite:
        return 'Seeing things as all good or all bad';
      case CognitiveDistortion.fortuneTelling:
        return 'Predicting negative outcomes without evidence';
      case CognitiveDistortion.mindReading:
        return 'Assuming you know what others think';
      case CognitiveDistortion.overgeneralization:
        return 'Drawing broad conclusions from single events';
    }
  }
}
