import 'dart:async';

import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/notification/adhan_catalog.dart';
import '../../../core/notification/notification_service.dart';
import '../../../core/util/bloc/location/location_bloc.dart';
import '../../../core/util/bloc/notification/notification_bloc.dart';
import '../../../core/util/bloc/prayer_time_config/prayer_time_config_bloc.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import '../../../core/util/constants.dart';
import '../../setting/widget/adhan_preview_card.dart';
import '../../utils/bottom_sheet_select.dart';

class PrayerTimeSettingsScreen extends StatefulWidget {
  const PrayerTimeSettingsScreen({super.key});

  @override
  State<PrayerTimeSettingsScreen> createState() =>
      _PrayerTimeSettingsScreenState();
}

class _PrayerTimeSettingsScreenState extends State<PrayerTimeSettingsScreen> {
  final NotificationService _notifications = NotificationService();
  String _adhanVoiceId = AdhanCatalog.defaultVoiceId;
  String _adhanSoundMode = 'full';
  bool _backgroundCountdownEnabled = false;
  bool _loadingNotificationPrefs = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadNotificationPrefs());
  }

  Future<void> _loadNotificationPrefs() async {
    final values = await Future.wait<Object>([
      _notifications.getAdhanVoiceId(),
      _notifications.getAdhanSoundMode(),
      _notifications.getBackgroundCountdownEnabled(),
    ]);
    if (!mounted) return;
    setState(() {
      _adhanVoiceId = values[0] as String;
      _adhanSoundMode = values[1] as String;
      _backgroundCountdownEnabled = values[2] as bool;
      _loadingNotificationPrefs = false;
    });
  }

  void _refreshTimings(BuildContext context) {
    final locationState = BlocProvider.of<LocationBloc>(context).state;
    final notificationStatus = BlocProvider.of<NotificationBloc>(
      context,
    ).state.status;
    final config = BlocProvider.of<PrayerTimeConfigBloc>(context).state;

    BlocProvider.of<TimingBloc>(context).add(
      RequestTiming(
        notificationStatus,
        locationState,
        config.method.id,
        config.school.id,
        config.dayOffset,
        config.hijriAdjustmentDays,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Prayer time settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: kPagePadding,
            child: BlocBuilder<PrayerTimeConfigBloc, PrayerTimeConfigState>(
              builder: (context, state) {
                return Column(
                  children: [
                    SizedBox(height: 16.h),
                    BottomSheetSelect<PrayerTimeMethod>(
                      label: 'Calculation method',
                      value: state.method,
                      options: PrayerTimeMethod.values,
                      optionLabelBuilder: (m) => m.label,
                      onChanged: (method) {
                        BlocProvider.of<PrayerTimeConfigBloc>(
                          context,
                        ).add(SetPrayerTimeMethod(method));
                        _refreshTimings(context);
                      },
                    ),
                    const Divider(),
                    BottomSheetSelect<PrayerTimeSchool>(
                      label: 'Asr school',
                      value: state.school,
                      options: PrayerTimeSchool.values,
                      optionLabelBuilder: (s) => s.label,
                      onChanged: (school) {
                        BlocProvider.of<PrayerTimeConfigBloc>(
                          context,
                        ).add(SetPrayerTimeSchool(school));
                        _refreshTimings(context);
                      },
                    ),
                    const Divider(),
                    _StepSettingRow(
                      label: 'Prayer day offset',
                      value: state.dayOffset,
                      min: 0,
                      max: 2,
                      onChanged: (value) {
                        BlocProvider.of<PrayerTimeConfigBloc>(
                          context,
                        ).add(SetPrayerDayOffset(value));
                        _refreshTimings(context);
                      },
                    ),
                    const Divider(),
                    _StepSettingRow(
                      label: 'Hijri date adjustment',
                      value: state.hijriAdjustmentDays,
                      min: -2,
                      max: 2,
                      onChanged: (value) {
                        BlocProvider.of<PrayerTimeConfigBloc>(
                          context,
                        ).add(SetHijriAdjustmentDays(value));
                        _refreshTimings(context);
                      },
                    ),
                    const Divider(),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: _backgroundCountdownEnabled,
                      onChanged: _loadingNotificationPrefs
                          ? null
                          : (enabled) async {
                              setState(
                                () => _backgroundCountdownEnabled = enabled,
                              );
                              await _notifications
                                  .setBackgroundCountdownEnabled(enabled);
                            },
                      title: const LocalizedText(
                        'Live prayer countdown in background',
                      ),
                      subtitle: const LocalizedText(
                        'Keep a silent live countdown to the next prayer in your notification shade.',
                      ),
                    ),
                    AdhanPreviewCard(
                      selectedVoiceId: _adhanVoiceId,
                      adhanSoundMode: _adhanSoundMode,
                      onVoiceChanged: (voiceId) async {
                        setState(() => _adhanVoiceId = voiceId);
                        await _notifications.setAdhanVoiceId(voiceId);
                      },
                    ),
                    const Divider(),
                    SizedBox(height: 8.h),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () {
                          BlocProvider.of<PrayerTimeConfigBloc>(
                            context,
                          ).add(const ResetPrayerTimeConfig());
                          _refreshTimings(context);
                        },
                        child: const LocalizedText('Reset to defaults'),
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StepSettingRow extends StatelessWidget {
  const _StepSettingRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canDecrement = value > min;
    final canIncrement = value < max;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.0.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: LocalizedText(
              label,
              style: theme.textTheme.titleLarge!.copyWith(
                color: theme.primaryColor,
              ),
            ),
          ),
          IconButton(
            onPressed: canDecrement ? () => onChanged(value - 1) : null,
            icon: Icon(Icons.remove, color: theme.primaryColor),
          ),
          LocalizedText(
            value.toString(),
            style: theme.textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            onPressed: canIncrement ? () => onChanged(value + 1) : null,
            icon: Icon(Icons.add, color: theme.primaryColor),
          ),
        ],
      ),
    );
  }
}
