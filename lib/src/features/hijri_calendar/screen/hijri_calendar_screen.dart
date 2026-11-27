import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hijri_calendar/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/location/location_bloc.dart';
import '../../../core/util/bloc/notification/notification_bloc.dart';
import '../../../core/util/bloc/prayer_time_config/prayer_time_config_bloc.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';

class _IslamicEvent {
  const _IslamicEvent({
    required this.month,
    required this.day,
    required this.titleKey,
    this.isFastingDay = false,
  });

  final int month;
  final int day;
  final String titleKey;
  final bool isFastingDay;
}

const List<_IslamicEvent> _islamicEvents = [
  _IslamicEvent(month: 1, day: 1, titleKey: 'Islamic New Year (1 Muharram)'),
  _IslamicEvent(
    month: 1,
    day: 9,
    titleKey: 'Tasu’a (9 Muharram)',
    isFastingDay: true,
  ),
  _IslamicEvent(
    month: 1,
    day: 10,
    titleKey: 'Day of Ashura (10 Muharram)',
    isFastingDay: true,
  ),
  _IslamicEvent(month: 3, day: 12, titleKey: '12 Rabi’ al-Awwal'),
  _IslamicEvent(month: 7, day: 27, titleKey: 'Al-Isra’ wal-Mi’raj (27 Rajab)'),
  _IslamicEvent(month: 8, day: 15, titleKey: 'Mid-Sha’ban (15 Sha’ban)'),
  _IslamicEvent(
    month: 9,
    day: 1,
    titleKey: 'Start of Ramadan (1 Ramadan)',
    isFastingDay: true,
  ),
  _IslamicEvent(
    month: 9,
    day: 27,
    titleKey: '27th Night of Ramadan',
    isFastingDay: true,
  ),
  _IslamicEvent(month: 10, day: 1, titleKey: 'Eid al-Fitr (1 Shawwal)'),
  _IslamicEvent(
    month: 12,
    day: 9,
    titleKey: 'Day of Arafah (9 Dhul-Hijjah)',
    isFastingDay: true,
  ),
  _IslamicEvent(month: 12, day: 10, titleKey: 'Eid al-Adha (10 Dhul-Hijjah)'),
];

class HijriCalendarScreen extends StatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  late int _displayYear;
  late int _displayMonth;
  late int _selectedDay;

  DateTime _converterGregorian = DateTime.now();
  late int _convHijriYear;
  late int _convHijriMonth;
  late int _convHijriDay;
  bool _gregorianToHijriMode = true;

  @override
  void initState() {
    super.initState();
    final adjustment = context
        .read<PrayerTimeConfigBloc>()
        .state
        .hijriAdjustmentDays;
    final todayHijri = _todayHijri(adjustment);
    _displayYear = todayHijri.hYear;
    _displayMonth = todayHijri.hMonth;
    _selectedDay = todayHijri.hDay;
    _convHijriYear = todayHijri.hYear;
    _convHijriMonth = todayHijri.hMonth;
    _convHijriDay = todayHijri.hDay;
  }

  HijriCalendarConfig _todayHijri(int adjustmentDays) {
    final now = DateTime.now();
    final adjusted = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: adjustmentDays));
    return HijriCalendarConfig.fromGregorian(adjusted);
  }

  void _updateAdjustment(int newAdjustment) {
    final clamped = newAdjustment.clamp(-2, 2);
    context.read<PrayerTimeConfigBloc>().add(SetHijriAdjustmentDays(clamped));
    final locationState = context.read<LocationBloc>().state;
    final notificationStatus = context.read<NotificationBloc>().state.status;
    final config = context.read<PrayerTimeConfigBloc>().state;
    context.read<TimingBloc>().add(
      RequestTiming(
        notificationStatus,
        locationState,
        config.method.id,
        config.school.id,
        config.dayOffset,
        clamped,
      ),
    );
    final updatedToday = _todayHijri(clamped);
    setState(() {
      _displayYear = updatedToday.hYear;
      _displayMonth = updatedToday.hMonth;
      _selectedDay = updatedToday.hDay;
    });
  }

  void _changeMonth(int delta) {
    var nextMonth = _displayMonth + delta;
    var nextYear = _displayYear;
    if (nextMonth < 1) {
      nextMonth = 12;
      nextYear--;
    } else if (nextMonth > 12) {
      nextMonth = 1;
      nextYear++;
    }
    if (nextYear < 1356 || nextYear > 1500) return;
    final maxDays = HijriCalendarConfig().getDaysInMonth(nextYear, nextMonth);
    setState(() {
      _displayYear = nextYear;
      _displayMonth = nextMonth;
      _selectedDay = _selectedDay.clamp(1, maxDays);
    });
  }

  void _jumpToToday(int adjustmentDays) {
    final today = _todayHijri(adjustmentDays);
    setState(() {
      _displayYear = today.hYear;
      _displayMonth = today.hMonth;
      _selectedDay = today.hDay;
    });
  }

  List<_IslamicEvent> _eventsForDay(int month, int day) {
    return _islamicEvents
        .where((e) => e.month == month && e.day == day)
        .toList(growable: false);
  }

  Future<void> _pickGregorianDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _converterGregorian,
      firstDate: DateTime(1938),
      lastDate: DateTime(2075),
    );
    if (picked != null && mounted) {
      setState(() => _converterGregorian = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    HijriCalendarConfig.language = locale == 'ar' ? 'ar' : 'en';

    final adjustment = context
        .watch<PrayerTimeConfigBloc>()
        .state
        .hijriAdjustmentDays;
    final todayHijri = _todayHijri(adjustment);
    final theme = Theme.of(context);
    final helper = HijriCalendarConfig();
    final daysInMonth = helper.getDaysInMonth(_displayYear, _displayMonth);
    final firstDayConfig = HijriCalendarConfig.fromHijri(
      _displayYear,
      _displayMonth,
      1,
    );
    final firstGregorian = helper.hijriToGregorian(
      _displayYear,
      _displayMonth,
      1,
    );
    // Grid starts on Sunday (0) .. Saturday (6)
    final leadingEmptyCells = firstGregorian.weekday % 7;

    final selectedHijri = HijriCalendarConfig.fromHijri(
      _displayYear,
      _displayMonth,
      _selectedDay.clamp(1, daysInMonth),
    );
    final selectedGregorian = helper
        .hijriToGregorian(
          _displayYear,
          _displayMonth,
          _selectedDay.clamp(1, daysInMonth),
        )
        .subtract(Duration(days: adjustment));

    final weekdayLabels = locale == 'ar'
        ? const ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س']
        : const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    final selectedEvents = _eventsForDay(_displayMonth, _selectedDay);
    final isWhiteDay =
        _selectedDay == 13 || _selectedDay == 14 || _selectedDay == 15;
    final isMonOrThu =
        selectedGregorian.weekday == DateTime.monday ||
        selectedGregorian.weekday == DateTime.thursday;

    return Scaffold(
      appBar: AppBar(
        title: const LocalizedText('Hijri Calendar'),
        actions: [
          TextButton.icon(
            onPressed: () => _jumpToToday(adjustment),
            icon: const Icon(Icons.today_rounded),
            label: const LocalizedText('Today'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Today & Adjustment Header Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.x4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: AppColors.isDark(context)
                            ? const [
                                AppColors.darkSurface,
                                AppColors.darkElevatedSurface,
                              ]
                            : const [AppColors.deepEmerald, AppColors.emerald],
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          todayHijri.toFormat('DDDD, dd MMMM yyyy'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x1),
                        Text(
                          DateFormat.yMMMMEEEEd(locale).format(DateTime.now()),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x3),
                        Row(
                          children: [
                            Expanded(
                              child: LocalizedText(
                                'Hijri date adjustment',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: AppColors.darkAccent,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: adjustment > -2
                                  ? () => _updateAdjustment(adjustment - 1)
                                  : null,
                              icon: const Icon(Icons.remove_rounded, size: 18),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.x2,
                              ),
                              child: Text(
                                adjustment > 0 ? '+$adjustment' : '$adjustment',
                                style: AppTypography.tabular(
                                  theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: adjustment < 2
                                  ? () => _updateAdjustment(adjustment + 1)
                                  : null,
                              icon: const Icon(Icons.add_rounded, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),

                  // Monthly Calendar Grid Card
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => _changeMonth(-1),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Expanded(
                              child: Text(
                                firstDayConfig.toFormat('MMMM yyyy'),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => _changeMonth(1),
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        Row(
                          children: weekdayLabels
                              .map(
                                (label) => Expanded(
                                  child: Text(
                                    label,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: AppColors.secondaryText(
                                            context,
                                          ),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              )
                              .toList(growable: false),
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                childAspectRatio: 0.92,
                                mainAxisSpacing: 4,
                                crossAxisSpacing: 4,
                              ),
                          itemCount: leadingEmptyCells + daysInMonth,
                          itemBuilder: (context, index) {
                            if (index < leadingEmptyCells) {
                              return const SizedBox.shrink();
                            }
                            final day = index - leadingEmptyCells + 1;
                            final isToday =
                                _displayYear == todayHijri.hYear &&
                                _displayMonth == todayHijri.hMonth &&
                                day == todayHijri.hDay;
                            final isSelected = day == _selectedDay;
                            final greg = helper
                                .hijriToGregorian(
                                  _displayYear,
                                  _displayMonth,
                                  day,
                                )
                                .subtract(Duration(days: adjustment));
                            final hasEvent = _eventsForDay(
                              _displayMonth,
                              day,
                            ).isNotEmpty;
                            final whiteDay = day == 13 || day == 14 || day == 15;
                            final isFriday = greg.weekday == DateTime.friday;

                            return InkWell(
                              onTap: () => setState(() => _selectedDay = day),
                              borderRadius: BorderRadius.circular(
                                AppRadius.small,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : isToday
                                      ? theme.colorScheme.primary.withValues(
                                          alpha: 0.16,
                                        )
                                      : whiteDay
                                      ? theme.colorScheme.tertiary.withValues(
                                          alpha: 0.10,
                                        )
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.small,
                                  ),
                                  border: isToday && !isSelected
                                      ? Border.all(
                                          color: theme.colorScheme.primary,
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '$day',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? theme.colorScheme.onPrimary
                                            : isFriday
                                            ? theme.colorScheme.primary
                                            : null,
                                      ),
                                    ),
                                    Text(
                                      '${greg.day}',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        color: isSelected
                                            ? theme.colorScheme.onPrimary
                                                  .withValues(alpha: 0.85)
                                            : AppColors.secondaryText(context),
                                      ),
                                    ),
                                    if (hasEvent || whiteDay)
                                      Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.only(top: 1),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isSelected
                                              ? theme.colorScheme.onPrimary
                                              : hasEvent
                                              ? AppColors.darkAccent
                                              : theme.colorScheme.primary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.x3),
                        Wrap(
                          spacing: AppSpacing.x3,
                          runSpacing: AppSpacing.x1,
                          children: [
                            _LegendDot(
                              color: AppColors.darkAccent,
                              label: 'Islamic occasion',
                            ),
                            _LegendDot(
                              color: theme.colorScheme.primary,
                              label: 'White Days (13-15)',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),

                  // Selected Day Details
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LocalizedText(
                          'Selected day details',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        Text(
                          selectedHijri.toFormat('DDDD, dd MMMM yyyy'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x1),
                        Text(
                          DateFormat.yMMMMEEEEd(
                            locale,
                          ).format(selectedGregorian),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.secondaryText(context),
                          ),
                        ),
                        if (selectedEvents.isNotEmpty ||
                            isWhiteDay ||
                            isMonOrThu) ...[
                          const SizedBox(height: AppSpacing.x3),
                          Wrap(
                            spacing: AppSpacing.x2,
                            runSpacing: AppSpacing.x2,
                            children: [
                              for (final event in selectedEvents)
                                Chip(
                                  avatar: Icon(
                                    event.isFastingDay
                                        ? Icons.nightlight_round
                                        : Icons.star_rounded,
                                    size: 16,
                                  ),
                                  label: LocalizedText(event.titleKey),
                                ),
                              if (isWhiteDay)
                                const Chip(
                                  avatar: Icon(
                                    Icons.brightness_3_rounded,
                                    size: 16,
                                  ),
                                  label: LocalizedText('White Day fasting'),
                                ),
                              if (isMonOrThu)
                                const Chip(
                                  avatar: Icon(
                                    Icons.wb_twilight_rounded,
                                    size: 16,
                                  ),
                                  label: LocalizedText('Sunnah fasting day'),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),

                  // Date Converter Card
                  _buildConverterCard(context, locale, helper),
                  const SizedBox(height: AppSpacing.x4),

                  // Upcoming Islamic Events
                  _buildUpcomingEventsCard(context, locale, todayHijri, helper),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConverterCard(
    BuildContext context,
    String locale,
    HijriCalendarConfig helper,
  ) {
    final theme = Theme.of(context);
    final maxHijriDays = helper.getDaysInMonth(_convHijriYear, _convHijriMonth);
    final safeHijriDay = _convHijriDay.clamp(1, maxHijriDays);
    final convertedHijri = HijriCalendarConfig.fromGregorian(
      _converterGregorian,
    );
    final convertedGregorian = helper.hijriToGregorian(
      _convHijriYear,
      _convHijriMonth,
      safeHijriDay,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LocalizedText(
            'Hijri & Gregorian Converter',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: true,
                label: LocalizedText('Gregorian to Hijri'),
              ),
              ButtonSegment<bool>(
                value: false,
                label: LocalizedText('Hijri to Gregorian'),
              ),
            ],
            selected: {_gregorianToHijriMode},
            onSelectionChanged: (values) {
              setState(() => _gregorianToHijriMode = values.first);
            },
          ),
          const SizedBox(height: AppSpacing.x3),
          if (_gregorianToHijriMode) ...[
            OutlinedButton.icon(
              onPressed: _pickGregorianDate,
              icon: const Icon(Icons.date_range_rounded),
              label: Text(
                DateFormat.yMMMMd(locale).format(_converterGregorian),
              ),
            ),
            const SizedBox(height: AppSpacing.x3),
            Container(
              padding: const EdgeInsets.all(AppSpacing.x3),
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Text(
                convertedHijri.toFormat('DDDD, dd MMMM yyyy'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: safeHijriDay,
                    decoration: InputDecoration(labelText: context.tr('Day')),
                    items: List.generate(
                      maxHijriDays,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text('${i + 1}'),
                      ),
                    ),
                    onChanged: (v) {
                      if (v != null) setState(() => _convHijriDay = v);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<int>(
                    initialValue: _convHijriMonth,
                    decoration: InputDecoration(labelText: context.tr('Month')),
                    items: List.generate(12, (i) {
                      final m = i + 1;
                      final sample = HijriCalendarConfig.fromHijri(
                        _convHijriYear,
                        m,
                        1,
                      );
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          sample.toFormat('MMMM'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                    onChanged: (v) {
                      if (v != null) setState(() => _convHijriMonth = v);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _convHijriYear,
                    decoration: InputDecoration(labelText: context.tr('Year')),
                    items: List.generate(30, (i) {
                      final y = 1435 + i;
                      return DropdownMenuItem(value: y, child: Text('$y'));
                    }),
                    onChanged: (v) {
                      if (v != null) setState(() => _convHijriYear = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x3),
            Container(
              padding: const EdgeInsets.all(AppSpacing.x3),
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Text(
                DateFormat.yMMMMEEEEd(locale).format(convertedGregorian),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpcomingEventsCard(
    BuildContext context,
    String locale,
    HijriCalendarConfig todayHijri,
    HijriCalendarConfig helper,
  ) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);

    final upcoming = _islamicEvents.map((event) {
      var year = todayHijri.hYear;
      if (event.month < todayHijri.hMonth ||
          (event.month == todayHijri.hMonth && event.day < todayHijri.hDay)) {
        year++;
      }
      final gDate = helper.hijriToGregorian(year, event.month, event.day);
      final diffDays = gDate.difference(todayDate).inDays;
      return (event: event, gDate: gDate, diffDays: diffDays, year: year);
    }).toList()
      ..sort((a, b) => a.diffDays.compareTo(b.diffDays));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LocalizedText(
            'Upcoming Islamic events',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          for (final item in upcoming.take(6))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.12,
                ),
                child: Icon(
                  item.event.isFastingDay
                      ? Icons.nightlight_round
                      : Icons.event_available_rounded,
                  color: theme.colorScheme.primary,
                  size: 18,
                ),
              ),
              title: LocalizedText(
                item.event.titleKey,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(DateFormat.yMMMd(locale).format(item.gDate)),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.diffDays == 0
                      ? context.tr('Today')
                      : '${item.diffDays} ${context.tr('days')}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        LocalizedText(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
