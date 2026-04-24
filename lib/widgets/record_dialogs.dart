import 'package:flutter/material.dart';

import '../models/models.dart';

enum RecordType { sleep, coffee, medicine, alcohol, note }

Future<void> showAddRecordDialog({
  required BuildContext context,
  required DateTime selectedDay,
  required void Function(DateTime, TimeOfDay, DateTime, TimeOfDay) onSaveSleep,
  required void Function(String, DateTime, TimeOfDay, DateTime, TimeOfDay) onSaveActivity,
  required void Function(String) onSaveNote,
}) async {
  RecordType selectedType = RecordType.sleep;
  DateTime? startDate = selectedDay;
  TimeOfDay? startTime;
  DateTime? endDate = selectedDay;
  TimeOfDay? endTime;
  final noteController = TextEditingController();
  String? errorText;

  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final isNote = selectedType == RecordType.note;
          final isSleep = selectedType == RecordType.sleep;
          final startLabel = isSleep ? 'Sleep' : 'Start';
          final endLabel = isSleep ? 'Wake' : 'End';

          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            title: const Text('Add Record'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: DropdownButtonFormField<RecordType>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(labelText: 'Type'),
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: RecordType.sleep, child: Text('Sleep')),
                        DropdownMenuItem(value: RecordType.coffee, child: Text('Coffee/Cola/Tea')),
                        DropdownMenuItem(value: RecordType.medicine, child: Text('Medicine')),
                        DropdownMenuItem(value: RecordType.alcohol, child: Text('Alcohol')),
                        DropdownMenuItem(value: RecordType.note, child: Text('Note')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() { selectedType = val; errorText = null; });
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (isNote)
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note',
                        hintText: 'Enter your note...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 4,
                      autofocus: true,
                    )
                  else ...[
                    ListTile(
                      title: Text('$startLabel Date'),
                      subtitle: Text(
                        startDate != null
                            ? '${startDate!.year}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}'
                            : 'Select date',
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: startDate ?? selectedDay,
                          firstDate: DateTime(2020, 1, 1),
                          lastDate: DateTime(2030, 12, 31),
                        );
                        if (date != null) setState(() { startDate = date; errorText = null; });
                      },
                    ),
                    ListTile(
                      title: Text('$startLabel Time'),
                      subtitle: Text(startTime?.format(context) ?? 'Select time'),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: startTime ?? const TimeOfDay(hour: 22, minute: 0),
                        );
                        if (time != null) setState(() { startTime = time; errorText = null; });
                      },
                    ),
                    ListTile(
                      title: Text('$endLabel Date'),
                      subtitle: Text(
                        endDate != null
                            ? '${endDate!.year}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}'
                            : 'Select date',
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: endDate ?? selectedDay,
                          firstDate: DateTime(2020, 1, 1),
                          lastDate: DateTime(2030, 12, 31),
                        );
                        if (date != null) setState(() { endDate = date; errorText = null; });
                      },
                    ),
                    ListTile(
                      title: Text('$endLabel Time'),
                      subtitle: Text(endTime?.format(context) ?? 'Select time'),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: endTime ?? const TimeOfDay(hour: 6, minute: 0),
                        );
                        if (time != null) setState(() { endTime = time; errorText = null; });
                      },
                    ),
                  ],
                  if (errorText != null) ...
                    [
                      const SizedBox(height: 8),
                      Text(
                        errorText!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13),
                      ),
                    ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  if (isNote) {
                    final text = noteController.text.trim();
                    if (text.isEmpty) return;
                    onSaveNote(text);
                    Navigator.pop(context);
                    return;
                  }
                  if (startDate == null || startTime == null || endDate == null || endTime == null) return;
                  final startDT = DateTime(startDate!.year, startDate!.month, startDate!.day, startTime!.hour, startTime!.minute);
                  final endDT = DateTime(endDate!.year, endDate!.month, endDate!.day, endTime!.hour, endTime!.minute);
                  if (endDT.isBefore(startDT)) {
                    setState(() {
                      errorText = isSleep
                          ? 'Wake time must be after sleep time.'
                          : 'End time must be after start time.';
                    });
                    return;
                  }
                  if (isSleep) {
                    onSaveSleep(startDate!, startTime!, endDate!, endTime!);
                  } else {
                    final label = switch (selectedType) {
                      RecordType.coffee => 'Coffee/Cola/Tea',
                      RecordType.medicine => 'Medicine',
                      RecordType.alcohol => 'Alcohol',
                      _ => '',
                    };
                    onSaveActivity(label, startDate!, startTime!, endDate!, endTime!);
                  }
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> showAddSleepDialog({
  required BuildContext context,
  required DateTime selectedDay,
  required void Function(DateTime, TimeOfDay, DateTime, TimeOfDay) onSave,
}) async {
  DateTime? sleepDate = selectedDay;
  TimeOfDay? sleepTime;
  DateTime? wakeDate = selectedDay;
  TimeOfDay? wakeTime;

  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add Sleep Record'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('Sleep Date'),
                    subtitle: Text(
                      sleepDate != null
                          ? '${sleepDate!.year}-${sleepDate!.month.toString().padLeft(2, '0')}-${sleepDate!.day.toString().padLeft(2, '0')}'
                          : 'Select date',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: sleepDate ?? DateTime.now(),
                        firstDate: DateTime(2020, 1, 1),
                        lastDate: DateTime(2030, 12, 31),
                      );
                      if (date != null) setState(() => sleepDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('Sleep Time'),
                    subtitle: Text(sleepTime?.format(context) ?? 'Select time'),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime:
                            sleepTime ?? const TimeOfDay(hour: 6, minute: 0),
                      );
                      if (time != null) setState(() => sleepTime = time);
                    },
                  ),
                  ListTile(
                    title: const Text('Wake Date'),
                    subtitle: Text(
                      wakeDate != null
                          ? '${wakeDate!.year}-${wakeDate!.month.toString().padLeft(2, '0')}-${wakeDate!.day.toString().padLeft(2, '0')}'
                          : 'Select date',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: wakeDate ?? DateTime.now(),
                        firstDate: DateTime(2020, 1, 1),
                        lastDate: DateTime(2030, 12, 31),
                      );
                      if (date != null) setState(() => wakeDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('Wake Time'),
                    subtitle: Text(wakeTime?.format(context) ?? 'Select time'),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime:
                            wakeTime ?? const TimeOfDay(hour: 14, minute: 0),
                      );
                      if (time != null) setState(() => wakeTime = time);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  if (sleepDate != null &&
                      sleepTime != null &&
                      wakeDate != null &&
                      wakeTime != null) {
                    final sleepDateTime = DateTime(
                      sleepDate!.year,
                      sleepDate!.month,
                      sleepDate!.day,
                      sleepTime!.hour,
                      sleepTime!.minute,
                    );
                    final wakeDateTime = DateTime(
                      wakeDate!.year,
                      wakeDate!.month,
                      wakeDate!.day,
                      wakeTime!.hour,
                      wakeTime!.minute,
                    );
                    if (wakeDateTime.isBefore(sleepDateTime)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Wake time must be after sleep time'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
                    onSave(sleepDate!, sleepTime!, wakeDate!, wakeTime!);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> showEditSleepDialog({
  required BuildContext context,
  required SleepRecord record,
  required void Function(SleepRecord oldRecord, SleepRecord newRecord) onSave,
}) async {
  DateTime? sleepDate = record.sleepDate;
  TimeOfDay? sleepTime = record.sleepTime;
  DateTime? wakeDate = record.wakeDate;
  TimeOfDay? wakeTime = record.wakeTime;

  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Edit Sleep Record'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('Sleep Date'),
                    subtitle: Text(
                      '${sleepDate!.year}-${sleepDate!.month.toString().padLeft(2, '0')}-${sleepDate!.day.toString().padLeft(2, '0')}',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: sleepDate!,
                        firstDate: DateTime(2020, 1, 1),
                        lastDate: DateTime(2030, 12, 31),
                      );
                      if (date != null) setState(() => sleepDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('Sleep Time'),
                    subtitle: Text(sleepTime!.format(context)),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: sleepTime!,
                      );
                      if (time != null) setState(() => sleepTime = time);
                    },
                  ),
                  ListTile(
                    title: const Text('Wake Date'),
                    subtitle: Text(
                      '${wakeDate!.year}-${wakeDate!.month.toString().padLeft(2, '0')}-${wakeDate!.day.toString().padLeft(2, '0')}',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: wakeDate!,
                        firstDate: DateTime(2020, 1, 1),
                        lastDate: DateTime(2030, 12, 31),
                      );
                      if (date != null) setState(() => wakeDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('Wake Time'),
                    subtitle: Text(wakeTime!.format(context)),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: wakeTime!,
                      );
                      if (time != null) setState(() => wakeTime = time);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  final sleepDateTime = DateTime(
                    sleepDate!.year,
                    sleepDate!.month,
                    sleepDate!.day,
                    sleepTime!.hour,
                    sleepTime!.minute,
                  );
                  final wakeDateTime = DateTime(
                    wakeDate!.year,
                    wakeDate!.month,
                    wakeDate!.day,
                    wakeTime!.hour,
                    wakeTime!.minute,
                  );
                  if (wakeDateTime.isBefore(sleepDateTime)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Wake time must be after sleep time'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
                  final newRecord = SleepRecord(
                    sleepDate: sleepDate!,
                    sleepTime: sleepTime!,
                    wakeDate: wakeDate!,
                    wakeTime: wakeTime!,
                  );
                  onSave(record, newRecord);
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> showAddActivityDialog({
  required BuildContext context,
  required String title,
  required DateTime selectedDay,
  required void Function(DateTime, TimeOfDay, DateTime, TimeOfDay) onSave,
}) async {
  DateTime? startDate = selectedDay;
  TimeOfDay? startTime;
  DateTime? endDate = selectedDay;
  TimeOfDay? endTime;

  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Add $title'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('Start Date'),
                    subtitle: Text(
                      startDate != null
                          ? '${startDate!.year}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}'
                          : 'Select date',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: startDate ?? selectedDay,
                        firstDate: DateTime.utc(2020, 1, 1),
                        lastDate: DateTime.utc(2030, 12, 31),
                      );
                      if (date != null) setState(() => startDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('Start Time'),
                    subtitle: Text(startTime?.format(context) ?? 'Select time'),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime:
                            startTime ?? const TimeOfDay(hour: 6, minute: 0),
                      );
                      if (time != null) setState(() => startTime = time);
                    },
                  ),
                  ListTile(
                    title: const Text('End Date'),
                    subtitle: Text(
                      endDate != null
                          ? '${endDate!.year}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}'
                          : 'Select date',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: endDate ?? selectedDay,
                        firstDate: DateTime.utc(2020, 1, 1),
                        lastDate: DateTime.utc(2030, 12, 31),
                      );
                      if (date != null) setState(() => endDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('End Time'),
                    subtitle: Text(endTime?.format(context) ?? 'Select time'),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime:
                            endTime ?? const TimeOfDay(hour: 14, minute: 0),
                      );
                      if (time != null) setState(() => endTime = time);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  if (startDate != null &&
                      startTime != null &&
                      endDate != null &&
                      endTime != null) {
                    onSave(startDate!, startTime!, endDate!, endTime!);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> showEditActivityDialog({
  required BuildContext context,
  required String title,
  required DateTime startDateInit,
  required TimeOfDay startTimeInit,
  required DateTime endDateInit,
  required TimeOfDay endTimeInit,
  required void Function(DateTime, TimeOfDay, DateTime, TimeOfDay) onSave,
}) async {
  DateTime? startDate = startDateInit;
  TimeOfDay? startTime = startTimeInit;
  DateTime? endDate = endDateInit;
  TimeOfDay? endTime = endTimeInit;

  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Edit $title'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('Start Date'),
                    subtitle: Text(
                      '${startDate!.year}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: startDate!,
                        firstDate: DateTime.utc(2020, 1, 1),
                        lastDate: DateTime.utc(2030, 12, 31),
                      );
                      if (date != null) setState(() => startDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('Start Time'),
                    subtitle: Text(startTime!.format(context)),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: startTime!,
                      );
                      if (time != null) setState(() => startTime = time);
                    },
                  ),
                  ListTile(
                    title: const Text('End Date'),
                    subtitle: Text(
                      '${endDate!.year}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: endDate!,
                        firstDate: DateTime.utc(2020, 1, 1),
                        lastDate: DateTime.utc(2030, 12, 31),
                      );
                      if (date != null) setState(() => endDate = date);
                    },
                  ),
                  ListTile(
                    title: const Text('End Time'),
                    subtitle: Text(endTime!.format(context)),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: endTime!,
                      );
                      if (time != null) setState(() => endTime = time);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  onSave(startDate!, startTime!, endDate!, endTime!);
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}
