import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/notification/adhan_catalog.dart';
import '../../../core/notification/notification_service.dart';
import '../../prayer_timing/screen/prayer_alarm_screen.dart';

class AdhanPreviewCard extends StatefulWidget {
  const AdhanPreviewCard({
    super.key,
    required this.selectedVoiceId,
    required this.adhanSoundMode,
    required this.onVoiceChanged,
  });

  final String selectedVoiceId;
  final String adhanSoundMode;
  final ValueChanged<String> onVoiceChanged;

  @override
  State<AdhanPreviewCard> createState() => _AdhanPreviewCardState();
}

class _AdhanPreviewCardState extends State<AdhanPreviewCard> {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _playerSub;
  bool _isPlaying = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _playerSub = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      final completed = state.processingState == ProcessingState.completed;
      if (completed) {
        unawaited(_player.stop());
      }
      setState(() {
        _isLoading =
            state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering;
        _isPlaying = state.playing && !completed;
      });
    });
  }

  @override
  void dispose() {
    unawaited(_playerSub?.cancel());
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _togglePreviewAudio() async {
    if (_isPlaying || _isLoading) {
      await _player.stop();
      return;
    }

    final voice = AdhanCatalog.byId(widget.selectedVoiceId);
    setState(() => _isLoading = true);
    try {
      if (voice.previewUrl != null) {
        try {
          await _player.setUrl(voice.previewUrl!);
          await _player.play();
          return;
        } catch (_) {
          // Fall back to the bundled offline Adhan asset if offline.
        }
      }
      await _player.setAsset(voice.assetPath);
      await _player.play();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Could not play Adhan preview.'))),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _openFullScreenPreview() async {
    await _player.stop();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PrayerAlarmScreen(
          details: PrayerAlarmDetails(
            notificationId: -1,
            prayerKey: 'Fajr',
            prayerTime: '05:00',
          ),
          isPreview: true,
        ),
      ),
    );
  }

  Future<void> _sendTestNotification() async {
    var status = await Permission.notification.status;
    if (!status.isGranted) {
      status = await Permission.notification.request();
    }
    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Notifications are currently disabled')),
        ),
      );
      return;
    }
    await NotificationService().sendTestAdhanNotification();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('Test Adhan notification sent.'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedVoice = AdhanCatalog.byId(widget.selectedVoiceId);

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.x3),
      padding: const EdgeInsets.all(AppSpacing.x4),
      decoration: BoxDecoration(
        color: AppColors.softSurface(context),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.spatial_audio_off_rounded,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.x2),
              Expanded(
                child: LocalizedText(
                  'Adhan voice & preview',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          LocalizedText(
            'Choose a muezzin voice and preview how the Adhan alert looks and sounds.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          ...AdhanCatalog.voices.map((voice) {
            final selected = voice.id == selectedVoice.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x2),
              child: InkWell(
                onTap: () {
                  if (_isPlaying) {
                    unawaited(_player.stop());
                  }
                  widget.onVoiceChanged(voice.id);
                },
                borderRadius: BorderRadius.circular(AppRadius.medium),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x3,
                    vertical: AppSpacing.x2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.colorScheme.primary.withValues(alpha: 0.12)
                        : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(
                      color: selected
                          ? theme.colorScheme.primary
                          : AppColors.border(context),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.x2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LocalizedText(
                              voice.titleKey,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            LocalizedText(
                              voice.subtitleKey,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.x2),
          Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: [
              FilledButton.icon(
                onPressed: _togglePreviewAudio,
                icon: _isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        _isPlaying
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                      ),
                label: LocalizedText(
                  _isPlaying ? 'Stop preview' : 'Listen to Adhan',
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _openFullScreenPreview,
                icon: const Icon(Icons.fullscreen_rounded),
                label: const LocalizedText('Preview Adhan screen'),
              ),
              OutlinedButton.icon(
                onPressed: _sendTestNotification,
                icon: const Icon(Icons.notifications_active_outlined),
                label: const LocalizedText('Test notification'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
