import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../data/fasting_repository.dart';

class FastingTrackerScreen extends StatefulWidget {
  const FastingTrackerScreen({super.key});

  @override
  State<FastingTrackerScreen> createState() => _FastingTrackerScreenState();
}

class _FastingTrackerScreenState extends State<FastingTrackerScreen> {
  final TextEditingController _noteController = TextEditingController();
  Database? _database;
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();
  FastingType _selectedType = FastingType.voluntary;
  String _noteText = '';
  bool _typeModifiedForDate = false;
  Future<List<FastingRecord>>? _recordsForYear;
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    if (!identical(database, _database)) {
      _database = database;
      _recordsForYear = database == null ? null : _loadYear(database);
    }

    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Fasting Tracker')),
      body: database == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<FastingRecord>>(
              future: _recordsForYear,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: LocalizedText(
                      'Fasting records could not be loaded.',
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _buildTracker(context, snapshot.data!);
              },
            ),
    );
  }

  Future<List<FastingRecord>> _loadYear(Database database) {
    final yearStart = DateTime(_focusedMonth.year, 1, 1);
    final now = DateTime.now();
    final yearEnd = _focusedMonth.year == now.year
        ? DateTime(now.year, now.month, now.day)
        : DateTime(_focusedMonth.year, 12, 31);
    return FastingRepository(database).getRecordsBetween(yearStart, yearEnd);
  }

  Widget _buildTracker(BuildContext context, List<FastingRecord> yearRecords) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final monthRecords = yearRecords
        .where(
          (record) =>
              record.date.year == _focusedMonth.year &&
              record.date.month == _focusedMonth.month,
        )
        .toList(growable: false);
    final recordsByDate = {
      for (final record in yearRecords) _dateKey(record.date): record,
    };
    final selectedRecord = recordsByDate[_dateKey(_selectedDate)];
    final displayedType = _typeModifiedForDate
        ? _selectedType
        : selectedRecord?.type ?? _selectedType;
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final weekdayNames = MaterialLocalizations.of(context).narrowWeekdays;
    final leadingCells =
        (DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday % 7 -
            firstWeekday +
            7) %
        7;
    final dayCount = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final totalCells = 7 + ((leadingCells + dayCount + 6) ~/ 7) * 7;
    final selectedIsFuture =
        _dateKey(_selectedDate).compareTo(_dateKey(now)) > 0;

    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LocalizedText(
                        'Fasting information is a personal record. Unmarked days are not considered missed.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.lock_outline_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: _CountTile(
                        label: 'Recorded days this month',
                        count: monthRecords.length,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _CountTile(
                        label: 'Recorded days this year',
                        count: yearRecords.length,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 14.h),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: context.tr('Previous month'),
                      onPressed: _previousMonth,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatMonthYear(_focusedMonth),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.tr('Next month'),
                      onPressed: _isCurrentMonth ? null : _nextMonth,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalCells,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 4.h,
                    crossAxisSpacing: 4.w,
                  ),
                  itemBuilder: (context, index) {
                    if (index < 7) {
                      final weekdayIndex = (firstWeekday + index) % 7;
                      return Center(
                        child: Text(
                          weekdayNames[weekdayIndex],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }
                    final dayNumber = index - 7 - leadingCells + 1;
                    if (dayNumber < 1 || dayNumber > dayCount) {
                      return const SizedBox.shrink();
                    }
                    final date = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month,
                      dayNumber,
                    );
                    final isFuture =
                        _dateKey(date).compareTo(_dateKey(now)) > 0;
                    final record = recordsByDate[_dateKey(date)];
                    final isSelected =
                        _dateKey(date) == _dateKey(_selectedDate);
                    return _CalendarDay(
                      date: date,
                      selected: isSelected,
                      completed: record != null,
                      enabled: !isFuture,
                      onTap: isFuture ? null : () => _selectDate(date, record),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 14.h),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatFullDate(_selectedDate),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                LocalizedText(
                  selectedRecord == null
                      ? 'No fasting record for this day.'
                      : 'Fasting completed',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selectedRecord == null
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.primary,
                  ),
                ),
                SizedBox(height: 14.h),
                DropdownButtonFormField<FastingType>(
                  key: ValueKey(
                    '${_dateKey(_selectedDate)}:${displayedType.storageKey}',
                  ),
                  initialValue: displayedType,
                  decoration: InputDecoration(
                    labelText: context.tr('Fast type'),
                    border: const OutlineInputBorder(),
                  ),
                  items: FastingType.values
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: LocalizedText(type.label),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: _saving
                      ? null
                      : (type) {
                          if (type != null) {
                            setState(() {
                              _selectedType = type;
                              _typeModifiedForDate = true;
                            });
                          }
                        },
                ),
                SizedBox(height: 10.h),
                TextField(
                  key: ValueKey(
                    '${_dateKey(_selectedDate)}:${selectedRecord?.note ?? ''}',
                  ),
                  controller: _noteController,
                  enabled: !_saving,
                  maxLength: 500,
                  maxLines: 2,
                  onChanged: (value) => _noteText = value,
                  decoration: InputDecoration(
                    labelText: context.tr('Optional note'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 4.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving || selectedIsFuture
                        ? null
                        : () => _saveRecord(displayedType),
                    icon: Icon(
                      selectedRecord == null
                          ? Icons.check_circle_outline_rounded
                          : Icons.save_outlined,
                    ),
                    label: LocalizedText(
                      selectedRecord == null ? 'Record fast' : 'Update record',
                    ),
                  ),
                ),
                if (selectedRecord != null) ...[
                  SizedBox(height: 6.h),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _saving ? null : _deleteRecord,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: LocalizedText('Delete record'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _focusedMonth.year == now.year && _focusedMonth.month == now.month;
  }

  void _selectDate(DateTime date, FastingRecord? record) {
    setState(() {
      _selectedDate = date;
      _selectedType = record?.type ?? FastingType.voluntary;
      _typeModifiedForDate = false;
      _noteText = record?.note ?? '';
      _noteController.text = _noteText;
    });
  }

  void _previousMonth() {
    final nextMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    _moveToMonth(nextMonth);
  }

  void _nextMonth() {
    if (_isCurrentMonth) return;
    _moveToMonth(DateTime(_focusedMonth.year, _focusedMonth.month + 1));
  }

  void _moveToMonth(DateTime month) {
    final now = DateTime.now();
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    var selected = DateTime(
      month.year,
      month.month,
      _selectedDate.day.clamp(1, lastDay),
    );
    if (_dateKey(selected).compareTo(_dateKey(now)) > 0) {
      selected = DateTime(now.year, now.month, now.day);
    }
    setState(() {
      _focusedMonth = DateTime(month.year, month.month);
      _selectedDate = selected;
      _selectedType = FastingType.voluntary;
      _typeModifiedForDate = false;
      _noteText = '';
      _noteController.clear();
      final database = _database;
      _recordsForYear = database == null ? null : _loadYear(database);
    });
  }

  Future<void> _saveRecord(FastingType type) async {
    final database = _database;
    if (database == null) return;
    setState(() => _saving = true);
    try {
      await FastingRepository(
        database,
      ).saveRecord(date: _selectedDate, type: type, note: _noteText);
      if (!mounted) return;
      setState(() {
        _selectedType = type;
        _typeModifiedForDate = false;
        _recordsForYear = _loadYear(database);
      });
      _showMessage(context.tr('Fasting record saved.'));
      await MotivationalCelebration.show(
        context,
        titleAr: 'تقبل الله صيامك!',
        titleEn: 'May Allah accept your fast!',
        messageAr: 'الصيام جُنة وباب للريان، بارك الله في همتك.',
        messageEn: 'Fasting is a shield and a path to Ar-Rayyan. Keep going!',
        points: 20,
        icon: Icons.nightlight_round,
      );
    } catch (_) {
      if (mounted) _showMessage(context.tr('Could not save fasting record.'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteRecord() async {
    final database = _database;
    if (database == null) return;
    setState(() => _saving = true);
    try {
      await FastingRepository(database).deleteRecord(_selectedDate);
      if (!mounted) return;
      setState(() {
        _selectedType = FastingType.voluntary;
        _typeModifiedForDate = false;
        _noteText = '';
        _recordsForYear = _loadYear(database);
      });
      _showMessage(context.tr('Fasting record deleted.'));
    } catch (_) {
      if (mounted) _showMessage(context.tr('Could not delete fasting record.'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LocalizedText(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.selected,
    required this.completed,
    required this.enabled,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool completed;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = selected
        ? theme.colorScheme.primary
        : completed
        ? theme.colorScheme.primaryContainer
        : Colors.transparent;
    final foreground = selected
        ? theme.colorScheme.onPrimary
        : enabled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurface.withValues(alpha: 0.3);
    return Material(
      color: background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text('${date.day}', style: TextStyle(color: foreground)),
            if (completed && !selected)
              Positioned(
                bottom: 4.h,
                child: Container(
                  width: 5.w,
                  height: 5.w,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
