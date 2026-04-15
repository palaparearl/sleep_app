// This file contains the updated _showDateRecordsSheet method
// Copy the _showDateRecordsSheet method from here and replace it in home_screen.dart

  void _showDateRecordsSheet(BuildContext context, DateTime date, StateSetter? parentSetState) {
    setState(() {
      _selectedDay = date;
    });
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            // Helper to update both parent and sheet state
            void updateBothStates(VoidCallback fn) {
              setState(fn);
              setSheetState(() {});
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.3,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                final d = DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);
                final List<Widget> recordTiles = [];

                // Build record tiles inline with state update callbacks
                if (_showSleep) {
                  final List<SleepRecord> sleepRecords = [];
                  _sleepData.values.forEach((recordList) {
                    for (final record in recordList) {
                      final start = DateTime(
                        record.sleepDate.year,
                        record.sleepDate.month,
                        record.sleepDate.day,
                      );
                      final end = DateTime(
                        record.wakeDate.year,
                        record.wakeDate.month,
                        record.wakeDate.day,
                      );
                      if (!d.isBefore(start) && !d.isAfter(end)) {
                        sleepRecords.add(record);
                      }
                    }
                  });

                  sleepRecords.sort((a, b) {
                    final aStart = DateTime(
                      a.sleepDate.year,
                      a.sleepDate.month,
                      a.sleepDate.day,
                      a.sleepTime.hour,
                      a.sleepTime.minute,
                    );
                    final bStart = DateTime(
                      b.sleepDate.year,
                      b.sleepDate.month,
                      b.sleepDate.day,
                      b.sleepTime.hour,
                      b.sleepTime.minute,
                    );
                    return aStart.compareTo(bStart);
                  });

                  for (final record in sleepRecords) {
                    recordTiles.add(
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Card(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.indigo[900]
                              : Colors.indigo[50],
                          child: ListTile(
                            leading: const Icon(Icons.bedtime, color: Colors.indigo),
                            title: Text(
                              'Sleep: ${formatDate(record.sleepDate)} ${record.sleepTime.format(context)} → ${formatDate(record.wakeDate)} ${record.wakeTime.format(context)}',
                            ),
                            subtitle: Text(
                              'Duration: ${calculateDuration(record.sleepDate, record.sleepTime, record.wakeDate, record.wakeTime)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => showEditSleepDialog(
                                    context: context,
                                    record: record,
                                    onSave: (oldRecord, newRecord) {
                                      _editSleepRecord(oldRecord, newRecord);
                                      updateBothStates(() {});
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    final spansMultipleDays =
                                        record.sleepDate.year != record.wakeDate.year ||
                                        record.sleepDate.month != record.wakeDate.month ||
                                        record.sleepDate.day != record.wakeDate.day;
                                    if (spansMultipleDays) {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Delete Sleep Record'),
                                          content: const Text(
                                            'This sleep record spans multiple days. Are you sure you want to delete it?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirmed != true) return;
                                    }
                                    _deleteSleepRecord(
                                      record.sleepDate,
                                      _sleepData[DateTime(
                                            record.sleepDate.year,
                                            record.sleepDate.month,
                                            record.sleepDate.day,
                                          )]!
                                          .indexOf(record),
                                    );
                                    updateBothStates(() {});
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                }

                // Similar pattern for other record types...
                // (Coffee, Medicine, Alcohol, Notes)
                // Add them with updateBothStates(() {}) in edit/delete callbacks

                if (recordTiles.isEmpty) {
                  recordTiles.add(
                    const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(child: Text('No records for this day')),
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${formatDate(date)} — ${getDayName(date)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add Record'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              _showAddTypeDialog(context);
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: FilterChipsWidget(
                        showSleep: _showSleep,
                        showCoffee: _showCoffee,
                        showMedicine: _showMedicine,
                        showAlcohol: _showAlcohol,
                        showNotes: _showNotes,
                        onSleepChanged: (val) => updateBothStates(() => _showSleep = val),
                        onCoffeeChanged: (val) => updateBothStates(() => _showCoffee = val),
                        onMedicineChanged: (val) => updateBothStates(() => _showMedicine = val),
                        onAlcoholChanged: (val) => updateBothStates(() => _showAlcohol = val),
                        onNotesChanged: (val) => updateBothStates(() => _showNotes = val),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          children: recordTiles,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
