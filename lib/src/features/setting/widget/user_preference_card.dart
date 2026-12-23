import 'dart:async';

import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/language_cubit.dart';
import '../../../core/notification/adhan_catalog.dart';
import '../../../core/notification/notification_service.dart';
import '../../../core/update/app_update_service.dart';
import '../../../core/util/bloc/notification/notification_bloc.dart';
import '../../../core/util/bloc/location/location_bloc.dart';
import '../../../core/util/bloc/theme/theme_bloc.dart';
import '../../../core/util/bloc/time_format/time_format_bloc.dart';
import '../../utils/sirat_card.dart';
import '../controller/setting_controller.dart';
import 'adhan_preview_card.dart';
import 'change_format_switch.dart';
import 'change_notification_switch.dart';

class UserPreferenceCard extends StatefulWidget {
  const UserPreferenceCard({super.key});

  @override
  State<UserPreferenceCard> createState() => _UserPreferenceCardState();
}

class _UserPreferenceCardState extends State<UserPreferenceCard>
    with WidgetsBindingObserver {
  final NotificationService _notifications = NotificationService();
  bool _salawatEnabled = false;
  int _salawatInterval = 3;
  bool _dndAccess = false;
  bool _dndBypassEnabled = false;
  bool _locationGranted = false;
  bool _locationPermissionLoading = true;
  bool _loadingReminderSettings = true;
  bool _savingReminderSettings = false;
  String _adhanSoundMode = 'full';
  String _adhanVoiceId = AdhanCatalog.defaultVoiceId;
  bool _backgroundCountdownEnabled = false;
  bool _savingAdhanSound = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadReminderSettings());
    unawaited(_refreshLocationPermission());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshDndAccess());
      unawaited(_refreshLocationPermission());
    }
  }

  Future<void> _loadReminderSettings() async {
    try {
      final values = await Future.wait<Object>([
        _notifications.getSalawatReminderEnabled(),
        _notifications.getSalawatReminderInterval(),
        _notifications.hasAdhanDndAccess(),
        _notifications.getAdhanDndBypassRequested(),
        _notifications.getAdhanSoundMode(),
        _notifications.getAdhanVoiceId(),
        _notifications.getBackgroundCountdownEnabled(),
      ]);
      if (!mounted) return;
      setState(() {
        _salawatEnabled = values[0] as bool;
        _salawatInterval = values[1] as int;
        _dndAccess = values[2] as bool;
        _dndBypassEnabled = values[3] as bool;
        _adhanSoundMode = values[4] as String;
        _adhanVoiceId = values[5] as String;
        _backgroundCountdownEnabled = values[6] as bool;
        _loadingReminderSettings = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingReminderSettings = false);
    }
  }

  Future<void> _refreshDndAccess() async {
    final values = await Future.wait<bool>([
      _notifications.hasAdhanDndAccess(),
      _notifications.getAdhanDndBypassRequested(),
    ]);
    final hasAccess = values[0];
    if (!mounted) return;
    final changed = hasAccess != _dndAccess;
    setState(() {
      _dndAccess = hasAccess;
      _dndBypassEnabled = hasAccess && values[1];
    });
    if (changed) {
      await _notifications.rescheduleLastPrayerTimes();
    }
  }

  Future<void> _refreshLocationPermission() async {
    final permission = await Permission.location.status;
    final granted = permission.isGranted;
    if (!mounted) return;
    final wasGranted = _locationGranted;
    setState(() {
      _locationGranted = granted;
      _locationPermissionLoading = false;
    });
    if (granted && !wasGranted) {
      final locationState = context.read<LocationBloc>().state;
      if (locationState is! LocationSuccess &&
          locationState is! LocationLoading) {
        context.read<LocationBloc>().add(InitLocation());
      }
    }
  }

  Future<void> _changeLocationPermission(bool enabled) async {
    if (!enabled) {
      await openAppSettings();
      return;
    }

    final current = await Permission.location.status;
    if (current.isPermanentlyDenied || current.isRestricted) {
      await openAppSettings();
    } else {
      await Permission.location.request();
    }
    await _refreshLocationPermission();
  }

  Future<void> _updateSalawatReminder({
    bool? enabled,
    int? intervalHours,
  }) async {
    final nextEnabled = enabled ?? _salawatEnabled;
    final nextInterval = intervalHours ?? _salawatInterval;
    setState(() => _savingReminderSettings = true);
    try {
      await _notifications.updateSalawatReminder(
        enabled: nextEnabled,
        intervalHours: nextInterval,
      );
      if (mounted) {
        setState(() {
          _salawatEnabled = nextEnabled;
          _salawatInterval = nextInterval;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Could not save reminder settings.')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _savingReminderSettings = false);
    }
  }

  Future<void> _requestDndAccess() async {
    await _notifications.setAdhanDndBypassRequested(true);
    await _notifications.requestAdhanDndAccess();
    await _refreshDndAccess();
  }

  Future<void> _setAdhanSoundMode(String mode) async {
    setState(() => _savingAdhanSound = true);
    try {
      await _notifications.setAdhanSoundMode(mode);
      if (mounted) setState(() => _adhanSoundMode = mode);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not save Adhan sound.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _savingAdhanSound = false);
    }
  }

  Future<void> _setAdhanVoice(String voiceId) async {
    setState(() => _adhanVoiceId = voiceId);
    await _notifications.setAdhanVoiceId(voiceId);
  }

  Future<void> _setBackgroundCountdown(bool enabled) async {
    setState(() => _backgroundCountdownEnabled = enabled);
    await _notifications.setBackgroundCountdownEnabled(enabled);
  }

  Future<void> _setDndBypass(bool enabled) async {
    await _notifications.setAdhanDndBypassRequested(enabled);
    if (!mounted) return;
    setState(() => _dndBypassEnabled = enabled);
    await _refreshDndAccess();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final intervals = NotificationService.salawatReminderIntervals;

    return SiratCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LocalizedText(
            'User Preferences',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          LocalizedText(
            'Language and appearance',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LocalizedText(
                'Language',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              BlocBuilder<LanguageCubit, Locale>(
                builder: (context, locale) => DropdownButtonHideUnderline(
                  child: DropdownButton<Locale>(
                    value: locale,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    items: const [Locale('en'), Locale('ar')]
                        .map(
                          (option) => DropdownMenuItem(
                            value: option,
                            child: LocalizedText(
                              option.languageCode == 'ar'
                                  ? 'Arabic'
                                  : 'English',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (option) {
                      if (option != null) {
                        context.read<LanguageCubit>().setLanguage(option);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LocalizedText(
                'Theme',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, state) => DropdownButtonHideUnderline(
                  child: DropdownButton<ThemeMode>(
                    value: state.themeMode,
                    isDense: true,
                    items: ThemeMode.values
                        .map(
                          (mode) => DropdownMenuItem(
                            value: mode,
                            child: LocalizedText(switch (mode) {
                              ThemeMode.system => 'System',
                              ThemeMode.light => 'Light',
                              ThemeMode.dark => 'Dark',
                            }),
                          ),
                        )
                        .toList(),
                    onChanged: (mode) {
                      if (mode != null) {
                        context.read<ThemeBloc>().add(SetThemeMode(mode));
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LocalizedText(
                'Time Format',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              BlocBuilder<TimeFormatBloc, TimeFormatState>(
                builder: (context, state) => ChangeFormatSwitch(
                  value: state.is24,
                  onChanged: (_) =>
                      context.read<TimeFormatBloc>().add(ToggleFormat()),
                ),
              ),
            ],
          ),
          const Divider(),
          LocalizedText(
            'Notifications and reminders',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _locationGranted,
            onChanged: _locationPermissionLoading
                ? null
                : _changeLocationPermission,
            title: LocalizedText(
              'Use location for prayer times and Qibla',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            subtitle: LocalizedText(
              _locationGranted
                  ? 'Location access is enabled. You can turn it off in Android app settings.'
                  : 'Allow location to calculate local prayer times and Qibla direction.',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LocalizedText(
                'Notification',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              BlocBuilder<NotificationBloc, NotificationState>(
                builder: (context, state) => ChangeNotificationSwitch(
                  value: state.status == PermissionStatus.granted,
                  onChanged: (_) => notificationSwitchOnToggle(state, context),
                ),
              ),
            ],
          ),
          const Divider(),
          Padding(
            padding: EdgeInsetsDirectional.only(start: 8.w, bottom: 8.h),
            child: LocalizedText(
              'Prayer and dhikr alerts are scheduled by Android and can arrive while the app is closed or removed from recent apps. Android force stop, disabled notifications, or strict battery settings can stop or delay them.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _salawatEnabled,
            onChanged: _loadingReminderSettings || _savingReminderSettings
                ? null
                : (value) => _updateSalawatReminder(enabled: value),
            title: LocalizedText(
              'Salawat and Tasbih reminders',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            subtitle: LocalizedText(
              'Remind me to remember Allah and send blessings upon the Prophet ﷺ.',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          if (_salawatEnabled)
            Padding(
              padding: EdgeInsetsDirectional.only(start: 8.w, bottom: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const LocalizedText('Repeat reminder'),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: '-',
                        onPressed:
                            _savingReminderSettings ||
                                intervals.indexOf(_salawatInterval) <= 0
                            ? null
                            : () {
                                final idx = intervals.indexOf(_salawatInterval);
                                _updateSalawatReminder(
                                  intervalHours: intervals[idx - 1],
                                );
                              },
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _salawatInterval,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          onChanged: _savingReminderSettings
                              ? null
                              : (value) {
                                  if (value != null) {
                                    _updateSalawatReminder(
                                      intervalHours: value,
                                    );
                                  }
                                },
                          items: intervals
                              .map(
                                (hours) => DropdownMenuItem(
                                  value: hours,
                                  child: LocalizedText(
                                    hours == 1
                                        ? 'Every 1 hour'
                                        : 'Every $hours hours',
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      IconButton(
                        tooltip: '+',
                        onPressed:
                            _savingReminderSettings ||
                                intervals.indexOf(_salawatInterval) >=
                                    intervals.length - 1
                            ? null
                            : () {
                                final idx = intervals.indexOf(_salawatInterval);
                                _updateSalawatReminder(
                                  intervalHours: intervals[idx + 1],
                                );
                              },
                        icon: const Icon(Icons.add_circle_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          if (_salawatEnabled)
            Padding(
              padding: EdgeInsetsDirectional.only(start: 8.w, bottom: 10.h),
              child: LocalizedText(
                'Reminders run from 8:00 AM to 8:00 PM. The interval is a personal reminder setting, not a prescribed religious time.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LocalizedText(
                      'Prayer alert sound',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    LocalizedText(
                      'Choose the built-in full Adhan, the device alert sound, or silence.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _adhanSoundMode,
                  isDense: true,
                  onChanged: _savingAdhanSound || _loadingReminderSettings
                      ? null
                      : (value) {
                          if (value != null) _setAdhanSoundMode(value);
                        },
                  items: const ['full', 'device', 'silent']
                      .map(
                        (mode) => DropdownMenuItem(
                          value: mode,
                          child: LocalizedText(switch (mode) {
                            'full' => 'Full Adhan',
                            'device' => 'Device sound',
                            _ => 'Silent',
                          }),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
          AdhanPreviewCard(
            selectedVoiceId: _adhanVoiceId,
            adhanSoundMode: _adhanSoundMode,
            onVoiceChanged: _setAdhanVoice,
          ),
          const Divider(),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _backgroundCountdownEnabled,
            onChanged: _loadingReminderSettings ? null : _setBackgroundCountdown,
            title: LocalizedText(
              'Live prayer countdown in background',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            subtitle: LocalizedText(
              'Keep a silent live countdown to the next prayer in your notification shade.',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const Divider(),
          if (_dndAccess)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _dndBypassEnabled,
              onChanged: _setDndBypass,
              title: LocalizedText(
                'Allow Adhan during Do Not Disturb',
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
              subtitle: LocalizedText(
                'Android may still silence this in Total silence mode or when alarm volume is muted. The app never changes your phone volume.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            Padding(
              padding: EdgeInsetsDirectional.only(top: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LocalizedText(
                    'Adhan alert sound',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  const LocalizedText(
                    'Uses the phone alarm sound level. Android may still silence it in Total silence mode or when alarm volume is muted. The app cannot raise your phone volume. To allow it through supported Do Not Disturb modes, grant Android access below.',
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: _requestDndAccess,
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: const LocalizedText(
                        'Allow Adhan during Do Not Disturb',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(),
          FutureBuilder<String>(
            future: AppUpdateService.instance.getVersionLabel(),
            builder: (context, snapshot) {
              final version = snapshot.data ?? '1.0.0';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.system_update_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: LocalizedText(
                  'Check for updates',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${context.tr('Version')} $version',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: FilledButton.tonal(
                  onPressed: () => AppUpdateService.instance.checkForUpdate(
                    context,
                    userInitiated: true,
                  ),
                  child: const LocalizedText('Check'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
