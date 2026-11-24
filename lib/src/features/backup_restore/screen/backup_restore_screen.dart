import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_table.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../quran/cubit/quran_wird_cubit.dart';
import '../data/user_backup_service.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  bool _busy = false;

  Future<void> _createBackup() async {
    final database = context.read<DatabaseBloc>().db;
    if (database == null) {
      _showMessage(context.tr('User data is not ready yet.'));
      return;
    }
    setState(() => _busy = true);
    try {
      final bytes = await UserBackupService(database).createArchive();
      final now = DateTime.now();
      final date =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';
      final output = await FilePicker.saveFile(
        dialogTitle: context.tr('Save user backup'),
        fileName: 'sirate-mustaqeem-$date.zip',
        bytes: bytes,
      );
      if (!mounted) return;
      _showMessage(
        output == null
            ? context.tr('Backup export cancelled.')
            : context.tr('Backup saved successfully.'),
      );
    } catch (_) {
      if (mounted) _showMessage(context.tr('Could not create the backup.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final database = context.read<DatabaseBloc>().db;
    if (database == null) {
      _showMessage(context.tr('User data is not ready yet.'));
      return;
    }
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
      );
      if (!mounted || file == null) return;
      final service = UserBackupService(database);
      final preview = service.inspectArchive(await file.readAsBytes());
      if (!mounted) return;

      final mode = await _showPreview(preview);
      if (!mounted || mode == null) return;
      final confirmed = await _confirmRestore(mode);
      if (!mounted || confirmed != true) return;
      await _applyRestore(database, service, preview, mode);
    } on FormatException catch (error) {
      if (mounted) {
        _showMessage(
          error.message.contains('integrity')
              ? context.tr('Backup integrity check failed.')
              : context.tr('This backup file is invalid or unsupported.'),
        );
      }
    } catch (error) {
      _showRestoreError(error);
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  Future<void> _restoreLatestSafetyBackup() async {
    final database = context.read<DatabaseBloc>().db;
    if (database == null) {
      _showMessage(context.tr('User data is not ready yet.'));
      return;
    }
    try {
      final service = UserBackupService(database);
      final preview = await service.inspectLatestSafetyBackup();
      if (!mounted) return;
      if (preview == null) {
        _showMessage(context.tr('No valid safety backup was found.'));
        return;
      }
      final mode = await _showPreview(preview);
      if (!mounted || mode == null) return;
      final confirmed = await _confirmRestore(mode);
      if (!mounted || confirmed != true) return;
      await _applyRestore(database, service, preview, mode);
    } catch (error) {
      _showRestoreError(error);
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  Future<void> _applyRestore(
    Database database,
    UserBackupService service,
    UserBackupPreview preview,
    BackupRestoreMode mode,
  ) async {
    setState(() => _busy = true);
    await service.restore(preview, mode: mode);
    if (!mounted) return;
    try {
      await DatabaseTable.cachedDataFromDb(database, context);
    } catch (_) {
      if (mounted) {
        _showMessage(
          context.tr(
            'Backup restored. Restart the app to refresh the saved data.',
          ),
        );
      }
      return;
    }
    final currentWird = context.read<QuranWirdCubit>().state;
    if (mode == BackupRestoreMode.replace || !currentWird.isActive) {
      context.read<QuranWirdCubit>().restoreFromBackup(preview.quranWirdState);
    }
    if (!mounted) return;
    _showMessage(
      mode == BackupRestoreMode.replace
          ? '${context.tr('Backup restored successfully.')} '
                '${context.tr('Restart the app to apply restored settings.')}'
          : context.tr('Backup restored successfully.'),
    );
  }

  void _showRestoreError(Object error) {
    if (!mounted) return;
    final message =
        error is StateError &&
            error.message.toString().contains('rollback also failed')
        ? context.tr('Restore and automatic rollback both failed.')
        : error is StateError &&
              error.message.toString().contains('rolled back')
        ? context.tr('Restore failed and previous data was restored.')
        : error is StateError &&
              error.message.toString().contains('safety backup could not')
        ? context.tr(
            'Restore not started because a safety copy could not be created.',
          )
        : context.tr('Could not restore the backup.');
    _showMessage(message);
  }

  Future<BackupRestoreMode?> _showPreview(UserBackupPreview preview) {
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(preview.createdAt);
    return showDialog<BackupRestoreMode>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: LocalizedText('Restore preview'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${context.tr('Backup created')}: $date'),
              SizedBox(height: 10.h),
              _PreviewLine('Prayer records', preview.prayerRecords),
              _PreviewLine('Prayer goals', preview.prayerGoals),
              _PreviewLine('Quran bookmarks', preview.quranBookmarks),
              _PreviewLine(
                'Saved Quran reading progress',
                preview.savedQuranReadingProgress,
              ),
              _PreviewLine('Active Khatmah plans', preview.activeKhatmahPlans),
              _PreviewLine('Saved Tasbih items', preview.tasbihItems),
              _PreviewLine('Saved Tasbih progress', preview.tasbihProgress),
              _PreviewLine('Tasbih sessions', preview.tasbihSessions),
              _PreviewLine('Azkar completion records', preview.azkarRecords),
              _PreviewLine('Fasting records', preview.fastingRecords),
              _PreviewLine('Zakat calculations', preview.zakatCalculations),
              if (preview.hasSalawatReminderSettings)
                _PreviewLine(
                  'Salawat reminders',
                  preview.salawatReminderEnabled
                      ? '${context.tr('Enabled')} • ${context.tr('Every ${preview.salawatReminderIntervalHours} hour${preview.salawatReminderIntervalHours == 1 ? '' : 's'}')}'
                      : context.tr('Disabled'),
                ),
              _PreviewLine('Favorite duas', preview.favoriteDuas),
              _PreviewLine('Favorite Hadiths', preview.favoriteHadiths),
              _PreviewLine('Saved reading settings', preview.hydratedSettings),
              SizedBox(height: 8.h),
              LocalizedText(
                'Restore preview privacy note',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: LocalizedText('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(BackupRestoreMode.merge),
            child: LocalizedText('Merge data'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(BackupRestoreMode.replace),
            child: LocalizedText('Replace personal data'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmRestore(BackupRestoreMode mode) => showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: LocalizedText('Confirm restore'),
      content: LocalizedText(
        mode == BackupRestoreMode.merge
            ? 'Confirm merge restore details'
            : 'Confirm replace restore details',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: LocalizedText('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: LocalizedText('Restore now'),
        ),
      ],
    ),
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Backup & Restore')),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.backup_outlined,
                    color: theme.colorScheme.primary,
                    size: 32.sp,
                  ),
                  SizedBox(height: 10.h),
                  LocalizedText(
                    'Local backup privacy description',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          FilledButton.icon(
            onPressed: _busy ? null : _createBackup,
            icon: const Icon(Icons.save_alt_rounded),
            label: LocalizedText('Create backup'),
          ),
          SizedBox(height: 8.h),
          OutlinedButton.icon(
            onPressed: _busy ? null : _restoreBackup,
            icon: const Icon(Icons.restore_rounded),
            label: LocalizedText('Restore from backup'),
          ),
          SizedBox(height: 8.h),
          OutlinedButton.icon(
            onPressed: _busy ? null : _restoreLatestSafetyBackup,
            icon: const Icon(Icons.history_rounded),
            label: LocalizedText('Restore last safety backup'),
          ),
          if (_busy) ...[
            SizedBox(height: 18.h),
            const Center(child: CircularProgressIndicator()),
          ],
          SizedBox(height: 14.h),
          LocalizedText(
            'Backup coverage note',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewLine extends StatelessWidget {
  const _PreviewLine(this.label, this.value);

  final String label;
  final Object value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 2.h),
    child: Text('${context.tr(label)}: $value'),
  );
}
