import 'dart:math';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/ai_chat_service.dart';
import '../services/journal_service.dart';
import '../services/storage_service.dart';
import 'ai_settings_dialog.dart';

class JournalTab extends StatefulWidget {
  final StorageService storage;

  const JournalTab({super.key, required this.storage});

  @override
  State<JournalTab> createState() => _JournalTabState();
}

class _JournalTabState extends State<JournalTab>
    with AutomaticKeepAliveClientMixin {
  late JournalService _journalService;
  List<JournalEntry> _entries = [];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _journalService = JournalService(widget.storage);
    _loadEntries();
  }

  void _loadEntries() {
    setState(() {
      _entries = _journalService.loadEntries();
      _entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  Future<void> _createNewEntry() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => JournalEntryScreen(
          storage: widget.storage,
          journalService: _journalService,
        ),
      ),
    );

    if (result == true) {
      _loadEntries();
    }
  }

  Future<void> _viewEntry(JournalEntry entry) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => JournalEntryScreen(
          storage: widget.storage,
          journalService: _journalService,
          entry: entry,
        ),
      ),
    );

    if (result == true) {
      _loadEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_entries.isEmpty) {
      return Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_note,
                    size: 80,
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No journal entries yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Process your thoughts and worries to help you sleep better',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[500] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _createNewEntry,
                    icon: const Icon(Icons.add),
                    label: const Text('Create First Entry'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              onPressed: _createNewEntry,
              icon: const Icon(Icons.add),
              label: const Text('New Entry'),
              backgroundColor: Colors.deepPurple,
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 80),
          itemCount: _entries.length,
          itemBuilder: (context, index) {
            return _buildEntryCard(_entries[index], isDark);
          },
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: _createNewEntry,
            icon: const Icon(Icons.add),
            label: const Text('New Entry'),
            backgroundColor: Colors.deepPurple,
          ),
        ),
      ],
    );
  }

  Widget _buildEntryCard(JournalEntry entry, bool isDark) {
    final categoryColor = entry.category?.color ?? Colors.grey;
    final intensityColor = _getIntensityColor(entry.intensityBefore);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isDark ? Colors.grey[850] : null,
      child: InkWell(
        onTap: () => _viewEntry(entry),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (entry.category != null) ...[
                    Icon(
                      entry.category!.icon,
                      size: 16,
                      color: categoryColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      entry.category!.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: categoryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: intensityColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Intensity: ${entry.intensityBefore}/10',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: intensityColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatTimestamp(entry.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[500] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.entryText,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
              if (entry.userCounterargument != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 14,
                      color: Colors.amber[700],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        entry.userCounterargument!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[700],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (entry.aiSuggestions.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 14,
                      color: Colors.deepPurple[300],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${entry.aiSuggestions.length} AI suggestions',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.deepPurple[300],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getIntensityColor(int intensity) {
    if (intensity <= 3) return Colors.green;
    if (intensity <= 6) return Colors.orange;
    return Colors.red;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    }
  }
}

/// Screen for creating/editing journal entries
class JournalEntryScreen extends StatefulWidget {
  final StorageService storage;
  final JournalService journalService;
  final JournalEntry? entry; // null for new entry

  const JournalEntryScreen({
    super.key,
    required this.storage,
    required this.journalService,
    this.entry,
  });

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  final _entryController = TextEditingController();
  final _counterargumentController = TextEditingController();
  
  JournalCategory? _selectedCategory;
  int _intensityBefore = 5;
  int? _intensityAfter;
  List<AiSuggestion> _suggestions = [];
  bool _loadingSuggestions = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.entry != null;
    
    if (_isEditing) {
      _entryController.text = widget.entry!.entryText;
      _counterargumentController.text = widget.entry!.userCounterargument ?? '';
      _selectedCategory = widget.entry!.category;
      _intensityBefore = widget.entry!.intensityBefore;
      _intensityAfter = widget.entry!.intensityAfter;
      _suggestions = widget.entry!.aiSuggestions;
    }
    
    // Listen to counterargument changes to show/hide intensity slider
    _counterargumentController.addListener(() {
      setState(() {}); // Rebuild to show/hide slider
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _counterargumentController.dispose();
    super.dispose();
  }

  Future<void> _generateSuggestions() async {
    if (_entryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write your thought first')),
      );
      return;
    }

    setState(() {
      _loadingSuggestions = true;
      _suggestions = [];
    });

    // Always generate rule-based suggestions
    final ruleBasedSuggestions = widget.journalService.generateRuleBasedSuggestions(
      JournalEntry(
        id: 'temp',
        timestamp: DateTime.now(),
        entryText: _entryController.text,
        userCounterargument: _counterargumentController.text.isEmpty
            ? null
            : _counterargumentController.text,
        intensityBefore: _intensityBefore,
        category: _selectedCategory,
      ),
    );

    setState(() {
      _suggestions = ruleBasedSuggestions;
    });

    // If API key is available, try to get AI suggestions
    if (widget.storage.aiApiKey.isNotEmpty) {
      try {
        // Build context for AI
        final tempEntry = JournalEntry(
          id: 'temp',
          timestamp: DateTime.now(),
          entryText: _entryController.text,
          userCounterargument: _counterargumentController.text.isEmpty
              ? null
              : _counterargumentController.text,
          intensityBefore: _intensityBefore,
          category: _selectedCategory,
        );
        
        final historicalContext = widget.journalService.buildHistoricalContext(tempEntry);
        final sleepContext = widget.journalService.buildSleepContext();
        
        final aiResponse = await AiChatService.generateJournalSuggestions(
          apiKey: widget.storage.aiApiKey,
          provider: widget.storage.aiProvider == 'openai'
              ? AiProvider.openai
              : AiProvider.gemini,
          entryText: _entryController.text,
          userCounterargument: _counterargumentController.text.isEmpty
              ? null
              : _counterargumentController.text,
          intensity: _intensityBefore,
          historicalContext: historicalContext.isEmpty ? null : historicalContext,
          sleepContext: sleepContext.isEmpty ? null : sleepContext,
          model: widget.storage.aiProvider == 'openai'
              ? widget.storage.aiOpenAiModel
              : widget.storage.aiGeminiModel,
        );

        // Parse AI response and create suggestions
        final aiSuggestions = _parseAiResponse(aiResponse);
        
        if (aiSuggestions.isNotEmpty) {
          setState(() {
            _suggestions = aiSuggestions;
          });
        }
      } catch (e) {
        // Keep rule-based suggestions if AI fails
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('AI suggestions unavailable: $e')),
          );
        }
      }
    }

    setState(() {
      _loadingSuggestions = false;
    });
  }

  List<AiSuggestion> _parseAiResponse(String response) {
    final suggestions = <AiSuggestion>[];
    
    // Split by double newlines or numbered lists
    final parts = response.split(RegExp(r'\n\s*\n|(?=\d+\.\s)|(?=\*\*(?:Reframe|Evidence|Perspective|Action|Compassion)\*\*)'));
    
    for (final part in parts) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;
      
      // Remove leading numbers
      var text = trimmed.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), '');
      
      // Detect type from label
      AiSuggestionType type = AiSuggestionType.reframe; // default
      
      if (text.contains(RegExp(r'\*\*Reframe\*\*', caseSensitive: false))) {
        type = AiSuggestionType.reframe;
        text = text.replaceFirst(RegExp(r'\*\*Reframe\*\*:?\s*', caseSensitive: false), '');
      } else if (text.contains(RegExp(r'\*\*Evidence', caseSensitive: false))) {
        type = AiSuggestionType.evidence;
        text = text.replaceFirst(RegExp(r'\*\*Evidence[^*]*\*\*:?\s*', caseSensitive: false), '');
      } else if (text.contains(RegExp(r'\*\*Perspective', caseSensitive: false))) {
        type = AiSuggestionType.perspective;
        text = text.replaceFirst(RegExp(r'\*\*Perspective[^*]*\*\*:?\s*', caseSensitive: false), '');
      } else if (text.contains(RegExp(r'\*\*Action', caseSensitive: false))) {
        type = AiSuggestionType.action;
        text = text.replaceFirst(RegExp(r'\*\*Action[^*]*\*\*:?\s*', caseSensitive: false), '');
      } else if (text.contains(RegExp(r'\*\*Compassion', caseSensitive: false)) || 
                 text.contains(RegExp(r'\*\*Self-Compassion', caseSensitive: false))) {
        type = AiSuggestionType.compassion;
        text = text.replaceFirst(RegExp(r'\*\*(?:Self-)?Compassion[^*]*\*\*:?\s*', caseSensitive: false), '');
      }
      
      // Clean up any remaining markdown
      text = text.replaceAll(RegExp(r'\*\*'), '').trim();
      
      // Only include substantial suggestions
      if (text.length > 30) {
        suggestions.add(AiSuggestion(
          id: '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}',
          suggestionText: text,
          type: type,
          generatedAt: DateTime.now(),
        ));
      }
    }

    // Ensure we return up to 3 suggestions
    return suggestions.take(3).toList();
  }

  Future<void> _saveEntry() async {
    if (_entryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write your thought')),
      );
      return;
    }

    final entry = JournalEntry(
      id: _isEditing
          ? widget.entry!.id
          : '${DateTime.now().millisecondsSinceEpoch}',
      timestamp: _isEditing ? widget.entry!.timestamp : DateTime.now(),
      entryText: _entryController.text.trim(),
      userCounterargument: _counterargumentController.text.trim().isEmpty
          ? null
          : _counterargumentController.text.trim(),
      aiSuggestions: _suggestions,
      category: _selectedCategory,
      intensityBefore: _intensityBefore,
      intensityAfter: _intensityAfter,
    );

    if (_isEditing) {
      await widget.journalService.updateEntry(entry);
    } else {
      await widget.journalService.createEntry(entry);
    }

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Entry' : 'New Journal Entry'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Delete Entry',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Entry'),
                    content: const Text(
                      'Are you sure you want to delete this journal entry? This cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await widget.journalService.deleteEntry(widget.entry!.id);
                  if (mounted) {
                    Navigator.of(context).pop(true); // Return to list
                  }
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'AI Settings',
            onPressed: () => showAiSettingsDialog(
              context,
              widget.storage,
              onSaved: () => setState(() {}),
            ),
          ),
          TextButton(
            onPressed: _saveEntry,
            child: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Entry text
            Text(
            'What\'s on your mind?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _entryController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Write your thoughts or worries here...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Intensity slider
          Text(
            'How intense is this feeling? ($_intensityBefore/10)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[400] : Colors.grey[700],
            ),
          ),
          Slider(
            value: _intensityBefore.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: _intensityBefore.toString(),
            onChanged: (value) {
              setState(() {
                _intensityBefore = value.toInt();
              });
            },
          ),
          const SizedBox(height: 16),

          // Category selection
          Text(
            'Category (optional)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[400] : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: JournalCategory.values.map((category) {
              final isSelected = _selectedCategory == category;
              return FilterChip(
                label: Text(category.displayName),
                avatar: Icon(category.icon, size: 16),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = selected ? category : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Generate suggestions button
          FilledButton.icon(
            onPressed: _loadingSuggestions ? null : _generateSuggestions,
            icon: _loadingSuggestions
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(_loadingSuggestions
                ? 'Generating...'
                : 'Get Suggestions'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 16),

          // Display suggestions
          if (_suggestions.isNotEmpty) ...[
            Text(
              'Suggestions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            ..._suggestions.map((suggestion) => _buildSuggestionCard(
                  suggestion,
                  isDark,
                )),
            const SizedBox(height: 16),
          ],

          // Your response
          Text(
            'Your response (optional)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _counterargumentController,
            maxLines: null, // Allow unlimited lines
            minLines: 4, // Start with 4 lines
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: 'How do you respond to these thoughts?',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Intensity after (if counterargument provided)
          if (_counterargumentController.text.isNotEmpty) ...[
            Text(
              'How do you feel now? ${_intensityAfter ?? _intensityBefore}/10',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
            Slider(
              value: (_intensityAfter ?? _intensityBefore).toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: (_intensityAfter ?? _intensityBefore).toString(),
              onChanged: (value) {
                setState(() {
                  _intensityAfter = value.toInt();
                });
              },
            ),
          ],

            const SizedBox(height: 80), // Space for bottom padding
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionCard(AiSuggestion suggestion, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isDark ? Colors.deepPurple[900] : Colors.deepPurple[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  suggestion.type.icon,
                  size: 20,
                  color: Colors.deepPurple[300],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        suggestion.type.displayName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepPurple[300],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        suggestion.suggestionText,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[300] : Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  // Add suggestion to counterargument field
                  final currentText = _counterargumentController.text;
                  final newText = currentText.isEmpty
                      ? suggestion.suggestionText
                      : '$currentText\n\n${suggestion.suggestionText}';
                  _counterargumentController.text = newText;
                  
                  // Show feedback
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Added to your response'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                  
                  setState(() {}); // Trigger rebuild to show slider
                },
                icon: const Icon(Icons.add_circle_outline, size: 16),
                label: const Text('Use This', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.deepPurple[300],
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
