import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/notification/notification_service.dart';
import '../../hadith/data/hadith_repository.dart';
import '../../zakat/data/zakat_calculator.dart';

enum BackupRestoreMode { merge, replace }

class UserBackupPreview {
  const UserBackupPreview({
    required this.createdAt,
    required this.formatVersion,
    required this.prayerRecords,
    required this.prayerGoals,
    required this.quranBookmarks,
    required this.tasbihItems,
    required this.tasbihProgress,
    required this.tasbihSessions,
    required this.azkarRecords,
    required this.fastingRecords,
    required this.zakatCalculations,
    required this.hasSalawatReminderSettings,
    required this.salawatReminderEnabled,
    required this.salawatReminderIntervalHours,
    required this.favoriteDuas,
    required this.favoriteHadiths,
    required this.hydratedSettings,
    required Map<String, dynamic> payload,
  }) : _payload = payload;

  final DateTime createdAt;
  final int formatVersion;
  final int prayerRecords;
  final int prayerGoals;
  final int quranBookmarks;
  final int tasbihItems;
  final int tasbihProgress;
  final int tasbihSessions;
  final int azkarRecords;
  final int fastingRecords;
  final int zakatCalculations;
  final bool hasSalawatReminderSettings;
  final bool salawatReminderEnabled;
  final int salawatReminderIntervalHours;
  final int favoriteDuas;
  final int favoriteHadiths;
  final int hydratedSettings;
  final Map<String, dynamic> _payload;

  int get savedQuranReadingProgress {
    final hydrated = _asStringMap(_payload['hydrated']);
    final state = hydrated['QuranReadingCubit'];
    return state is Map && state.isNotEmpty ? 1 : 0;
  }

  int get activeKhatmahPlans {
    final hydrated = _asStringMap(_payload['hydrated']);
    final state = hydrated['QuranWirdCubit'];
    return state is Map && state['isActive'] == true ? 1 : 0;
  }

  Map<String, dynamic>? get quranWirdState {
    final hydrated = _asStringMap(_payload['hydrated']);
    final state = hydrated['QuranWirdCubit'];
    return state is Map ? _jsonSafeMap(state) : null;
  }
}

class UserBackupService {
  UserBackupService(this._database, {Directory? safetyBackupDirectory})
    : _safetyBackupDirectoryOverride = safetyBackupDirectory;

  static const String _format = 'sirate-mustaqeem-user-backup';
  static const int _formatVersion = 7;
  static const Set<int> _supportedFormatVersions = {
    1,
    2,
    3,
    4,
    5,
    6,
    _formatVersion,
  };
  static const int _maxArchiveBytes = 32 * 1024 * 1024;
  static const int _maxPayloadBytes = 24 * 1024 * 1024;
  static const List<String> _hydratedKeys = [
    'LanguageCubit',
    'ThemeBloc',
    'TimeFormatBloc',
    'PrayerTimeConfigBloc',
    'QuranAudioBloc',
    'QuranReadingCubit',
    'QuranThemeBloc',
    'QuranWirdCubit',
  ];
  static const String _hadithFavoritesKey = 'hadith_favorites_v1';

  final Database _database;
  final Directory? _safetyBackupDirectoryOverride;

  Future<Uint8List> createArchive() async {
    final payload = await _createPayload();
    final payloadBytes = utf8.encode(jsonEncode(payload));
    if (payloadBytes.length > _maxPayloadBytes) {
      throw StateError('Backup data is larger than the supported limit.');
    }
    final manifest = <String, Object?>{
      'format': _format,
      'version': _formatVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'payloadSha256': sha256.convert(payloadBytes).toString(),
    };
    final manifestBytes = utf8.encode(jsonEncode(manifest));
    final archive = Archive()
      ..addFile(
        ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
      )
      ..addFile(ArchiveFile('payload.json', payloadBytes.length, payloadBytes));
    final bytes = Uint8List.fromList(ZipEncoder().encode(archive));
    if (bytes.length > _maxArchiveBytes) {
      throw StateError('Backup file is larger than the supported limit.');
    }
    return bytes;
  }

  Future<UserBackupPreview?> inspectLatestSafetyBackup() async {
    final directory = await _safetyBackupDirectory();
    if (!await directory.exists()) return null;
    final files = await directory
        .list(followLinks: false)
        .where(
          (entity) =>
              entity is File &&
              entity.uri.pathSegments.last.startsWith('safety-') &&
              entity.path.toLowerCase().endsWith('.zip'),
        )
        .cast<File>()
        .toList();
    files.sort((first, second) => second.path.compareTo(first.path));
    for (final file in files) {
      try {
        final bytes = await file.readAsBytes();
        return inspectArchive(bytes);
      } catch (_) {
        // Continue to the next older valid safety copy.
      }
    }
    return null;
  }

  UserBackupPreview inspectArchive(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > _maxArchiveBytes) {
      throw const FormatException('Invalid backup file size.');
    }
    try {
      var entryCount = 0;
      var uncompressedBytes = 0;
      final seenNames = <String>{};
      final archive = ZipDecoder().decodeBytes(
        bytes,
        callback: (file) {
          entryCount++;
          uncompressedBytes += file.size;
          if (entryCount > 2 ||
              !seenNames.add(file.name) ||
              !file.isFile ||
              !{'manifest.json', 'payload.json'}.contains(file.name) ||
              uncompressedBytes > _maxPayloadBytes + 32 * 1024) {
            throw const FormatException('Backup archive contents are invalid.');
          }
        },
      );
      final files = <String, ArchiveFile>{};
      for (final file in archive.files) {
        if (!file.isFile || files.containsKey(file.name)) {
          throw const FormatException('Invalid backup contents.');
        }
        files[file.name] = file;
      }
      final manifestFile = files['manifest.json'];
      final payloadFile = files['payload.json'];
      if (manifestFile == null ||
          payloadFile == null ||
          files.length != 2 ||
          manifestFile.size > 32 * 1024 ||
          payloadFile.size > _maxPayloadBytes) {
        throw const FormatException('Backup is incomplete or unsupported.');
      }
      final manifest = _asStringMap(
        jsonDecode(utf8.decode(manifestFile.content)),
      );
      if (!_keysAreAllowed(manifest, {
            'format',
            'version',
            'createdAt',
            'payloadSha256',
          }) ||
          manifest['format'] != _format ||
          !_supportedFormatVersions.contains(_toInt(manifest['version']))) {
        throw const FormatException('Backup format is not supported.');
      }
      final createdAt = DateTime.tryParse(
        manifest['createdAt']?.toString() ?? '',
      );
      if (createdAt == null) {
        throw const FormatException('Backup date is invalid.');
      }
      final payloadBytes = payloadFile.content;
      final expectedDigest = manifest['payloadSha256']?.toString();
      if (expectedDigest == null ||
          sha256.convert(payloadBytes).toString() != expectedDigest) {
        throw const FormatException('Backup integrity check failed.');
      }
      final payload = _validatePayload(
        _asStringMap(jsonDecode(utf8.decode(payloadBytes))),
        version: _toInt(manifest['version'])!,
      );
      final database = _asStringMap(payload['database']);
      final preferences = _asStringMap(payload['preferences']);
      final hydrated = _asStringMap(payload['hydrated']);
      return UserBackupPreview(
        createdAt: createdAt.toLocal(),
        formatVersion: _toInt(manifest['version'])!,
        prayerRecords: _list(database['prayerRecords']).length,
        prayerGoals: _list(database['prayerGoals']).length,
        quranBookmarks: _list(database['quranBookmarks']).length,
        tasbihItems: _list(database['tasbihItems']).length,
        tasbihProgress: _list(database['tasbihProgress']).length,
        tasbihSessions: _list(database['tasbihSessions']).length,
        azkarRecords: _list(database['azkarCompletionRecords']).length,
        fastingRecords: _list(database['fastingRecords']).length,
        zakatCalculations: _list(database['zakatCalculations']).length,
        hasSalawatReminderSettings: _toInt(manifest['version'])! >= 5,
        salawatReminderEnabled:
            _asStringMap(payload['preferences'])['salawatReminderEnabled'] ==
            true,
        salawatReminderIntervalHours:
            _toInt(
              _asStringMap(
                payload['preferences'],
              )['salawatReminderIntervalHours'],
            ) ??
            3,
        favoriteDuas: _list(database['favoriteDuaIds']).length,
        favoriteHadiths: _list(preferences['hadithFavorites']).length,
        hydratedSettings: hydrated.length,
        payload: payload,
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Could not read or verify this backup file.');
    }
  }

  Future<void> restore(
    UserBackupPreview preview, {
    required BackupRestoreMode mode,
  }) async {
    final safetySnapshot = await _createDurableSafetySnapshot();
    try {
      await _applyPayload(
        preview._payload,
        mode: mode,
        formatVersion: preview.formatVersion,
      );
    } catch (_) {
      try {
        await _applyPayload(
          safetySnapshot._payload,
          mode: BackupRestoreMode.replace,
          formatVersion: safetySnapshot.formatVersion,
        );
      } catch (_) {
        throw StateError(
          'Restore failed, and the automatic safety rollback also failed. '
          'Keep the current app data unchanged and contact support before retrying.',
        );
      }
      throw StateError(
        'Restore failed. Your data was rolled back to its pre-restore state.',
      );
    }
  }

  Future<UserBackupPreview> _createDurableSafetySnapshot() async {
    try {
      final bytes = await createArchive();
      final backupDirectory = await _safetyBackupDirectory();
      await backupDirectory.create(recursive: true);
      final file = File(
        '${backupDirectory.path}${Platform.pathSeparator}'
        'safety-${DateTime.now().microsecondsSinceEpoch}.zip',
      );
      await file.writeAsBytes(bytes, flush: true);
      return inspectArchive(await file.readAsBytes());
    } catch (_) {
      throw StateError(
        'Restore was not started because a safety backup could not be created.',
      );
    }
  }

  Future<Directory> _safetyBackupDirectory() async {
    final override = _safetyBackupDirectoryOverride;
    if (override != null) return override;
    final directory = await getApplicationSupportDirectory();
    return Directory('${directory.path}${Platform.pathSeparator}user_backups');
  }

  Future<Map<String, dynamic>> _createPayload() async {
    final preferences = await SharedPreferences.getInstance();
    final notificationService = NotificationService();
    final salawatEnabled = await notificationService
        .getSalawatReminderEnabled();
    final salawatInterval = await notificationService
        .getSalawatReminderInterval();
    final hydrated = <String, Object?>{};
    for (final key in _hydratedKeys) {
      final value = HydratedBloc.storage.read(key);
      if (value is Map) {
        hydrated[key] = _jsonSafeMap(value);
      }
    }
    return {
      'database': {
        'prayerRecords': await _database.query(
          'salah_prayer_records',
          orderBy: 'local_date ASC, prayer_key ASC',
        ),
        'prayerGoals': await _database.query(
          'salah_prayer_goals',
          orderBy: 'id ASC',
        ),
        'prayerSettings': await _database.query('salah_tracking_settings'),
        'quranBookmarks': await _database.query(
          'quran_favourites',
          orderBy: 'ayat_id ASC',
        ),
        'tasbihItems': await _database.query('tasbih', orderBy: 'id ASC'),
        'tasbihProgress': await _database.query(
          'tasbih_progress',
          orderBy: 'tasbih_id ASC',
        ),
        'tasbihSessions': await _database.query(
          'tasbih_sessions',
          orderBy: 'started_at ASC',
        ),
        'azkarCompletionRecords': await _database.query(
          'azkar_completion_records',
          orderBy: 'local_date ASC, chapter_id ASC, item_id ASC',
        ),
        'fastingRecords': await _database.query(
          'fasting_records',
          orderBy: 'local_date ASC',
        ),
        'zakatCalculations': await _database.query(
          'zakat_calculations',
          orderBy: 'created_at ASC, id ASC',
        ),
        'favoriteDuaIds': await _database
            .query('dua', columns: ['id'], where: 'favorite = 1')
            .then((rows) => rows.map((row) => row['id']).toList()),
      },
      'preferences': {
        'hadithFavorites':
            preferences.getStringList(_hadithFavoritesKey) ?? const <String>[],
        'salawatReminderEnabled': salawatEnabled,
        'salawatReminderIntervalHours': salawatInterval,
      },
      'hydrated': hydrated,
    };
  }

  Map<String, dynamic> _validatePayload(
    Map<String, dynamic> payload, {
    required int version,
  }) {
    if (!_keysAreAllowed(payload, {'database', 'preferences', 'hydrated'})) {
      throw const FormatException('Backup contains unsupported data.');
    }
    final database = _asStringMap(payload['database']);
    final preferences = _asStringMap(payload['preferences']);
    final hydrated = _asStringMap(payload['hydrated']);
    if (!_keysAreAllowed(database, {
          'prayerRecords',
          'prayerGoals',
          'prayerSettings',
          'quranBookmarks',
          'tasbihItems',
          if (version >= 2) 'tasbihProgress',
          if (version >= 6) 'tasbihSessions',
          if (version >= 3) 'azkarCompletionRecords',
          if (version >= 4) 'fastingRecords',
          if (version >= 7) 'zakatCalculations',
          'favoriteDuaIds',
        }) ||
        !_keysAreAllowed(preferences, {
          'hadithFavorites',
          if (version >= 5) 'salawatReminderEnabled',
          if (version >= 5) 'salawatReminderIntervalHours',
        })) {
      throw const FormatException('Backup structure is invalid.');
    }

    final prayerRecords = _list(database['prayerRecords']);
    if (prayerRecords.length > 100000) {
      throw const FormatException('Backup contains too many prayer records.');
    }
    const validPrayers = {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};
    const validStatuses = {'on_time', 'late', 'missed', 'not_applicable'};
    final seenPrayerDays = <String>{};
    for (final value in prayerRecords) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {
        'id',
        'local_date',
        'prayer_key',
        'status',
        'prayer_time',
        'recorded_at',
      })) {
        throw const FormatException(
          'Backup contains an invalid prayer record.',
        );
      }
      final date = row['local_date']?.toString() ?? '';
      final recordKey = '$date:${row['prayer_key']}';
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
          DateTime.tryParse(date) == null ||
          !seenPrayerDays.add(recordKey) ||
          !validPrayers.contains(row['prayer_key']) ||
          !validStatuses.contains(row['status']) ||
          (row['prayer_time'] != null && row['prayer_time'] is! String) ||
          DateTime.tryParse(row['recorded_at']?.toString() ?? '') == null) {
        throw const FormatException(
          'Backup contains an invalid prayer record.',
        );
      }
    }

    final goals = _list(database['prayerGoals']);
    if (goals.length > 10000) {
      throw const FormatException('Backup contains too many prayer goals.');
    }
    for (final value in goals) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {
        'id',
        'title',
        'prayer_key',
        'target_days',
        'created_at',
        'active',
      })) {
        throw const FormatException('Backup contains an invalid prayer goal.');
      }
      final target = _toInt(row['target_days']);
      if (row['title'] == null ||
          row['title'].toString().length > 200 ||
          DateTime.tryParse(row['created_at']?.toString() ?? '') == null ||
          target == null ||
          target < 1 ||
          target > 7 ||
          (row['active'] != 0 && row['active'] != 1) ||
          (row['prayer_key'] != null &&
              !validPrayers.contains(row['prayer_key']))) {
        throw const FormatException('Backup contains an invalid prayer goal.');
      }
    }

    final prayerSettings = _list(database['prayerSettings']);
    if (prayerSettings.length > 1000) {
      throw const FormatException('Backup contains too many prayer settings.');
    }
    final settingKeys = <String>{};
    for (final value in prayerSettings) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {'setting_key', 'setting_value'}) ||
          row['setting_key'] == null ||
          row['setting_key'].toString().length > 100 ||
          !settingKeys.add(row['setting_key'].toString()) ||
          row['setting_value'] == null ||
          row['setting_value'].toString().length > 1000) {
        throw const FormatException('Backup contains invalid prayer settings.');
      }
    }

    final quranBookmarks = _list(database['quranBookmarks']);
    if (quranBookmarks.length > 6236) {
      throw const FormatException('Backup contains too many Quran bookmarks.');
    }
    final bookmarkedAyahs = <int>{};
    for (final value in quranBookmarks) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {'id', 'ayat_id', 'created_at'})) {
        throw const FormatException(
          'Backup contains an invalid Quran bookmark.',
        );
      }
      final ayahId = _toInt(row['ayat_id']);
      if (ayahId == null ||
          ayahId < 1 ||
          ayahId > 6236 ||
          !bookmarkedAyahs.add(ayahId) ||
          DateTime.tryParse(row['created_at']?.toString() ?? '') == null) {
        throw const FormatException(
          'Backup contains an invalid Quran bookmark.',
        );
      }
    }

    final tasbihItems = _list(database['tasbihItems']);
    if (tasbihItems.length > 1000) {
      throw const FormatException('Backup contains too many Tasbih entries.');
    }
    final tasbihIds = <int>{};
    for (final value in tasbihItems) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {'id', 'name', 'counter', 'favorite'})) {
        throw const FormatException('Backup contains an invalid Tasbih entry.');
      }
      final id = _toInt(row['id']);
      final counter = _toInt(row['counter']);
      final favorite = _toInt(row['favorite']);
      if (id == null ||
          id < 1 ||
          !tasbihIds.add(id) ||
          counter == null ||
          counter < 0 ||
          counter > 1000000000 ||
          favorite == null ||
          (favorite != 0 && favorite != 1) ||
          row['name'] == null ||
          (row['name']?.toString().length ?? 0) > 200) {
        throw const FormatException('Backup contains an invalid Tasbih entry.');
      }
    }

    final tasbihProgress = version >= 2
        ? _list(database['tasbihProgress'])
        : const <Object?>[];
    if (tasbihProgress.length > 1000) {
      throw const FormatException('Backup contains too many Tasbih sessions.');
    }
    final tasbihTargets = {
      for (final value in tasbihItems)
        _toInt(_asStringMap(value)['id'])!: _toInt(
          _asStringMap(value)['counter'],
        )!,
    };
    final savedTasbihIds = <int>{};
    for (final value in tasbihProgress) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {'tasbih_id', 'current_count', 'updated_at'})) {
        throw const FormatException('Backup contains invalid Tasbih progress.');
      }
      final id = _toInt(row['tasbih_id']);
      final count = _toInt(row['current_count']);
      if (id == null ||
          !savedTasbihIds.add(id) ||
          !tasbihTargets.containsKey(id) ||
          count == null ||
          count < 0 ||
          count > tasbihTargets[id]! ||
          DateTime.tryParse(row['updated_at']?.toString() ?? '') == null) {
        throw const FormatException('Backup contains invalid Tasbih progress.');
      }
    }

    final tasbihSessions = version >= 6
        ? _list(database['tasbihSessions'])
        : const <Object?>[];
    if (tasbihSessions.length > 100000) {
      throw const FormatException('Backup contains too many Tasbih sessions.');
    }
    const validTasbihSessionStatuses = {
      'in_progress',
      'partial',
      'completed',
      'reset',
      'interrupted',
    };
    final sessionIds = <String>{};
    for (final value in tasbihSessions) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {
        'session_id',
        'tasbih_id',
        'tasbih_name',
        'target_count',
        'count',
        'local_date',
        'started_at',
        'ended_at',
        'status',
      })) {
        throw const FormatException(
          'Backup contains an invalid Tasbih session.',
        );
      }
      final id = row['session_id'];
      final tasbihId = _toInt(row['tasbih_id']);
      final name = row['tasbih_name'];
      final target = _toInt(row['target_count']);
      final count = _toInt(row['count']);
      final date = row['local_date']?.toString() ?? '';
      final parsedDate = DateTime.tryParse(date);
      final startedAt = DateTime.tryParse(row['started_at']?.toString() ?? '');
      final endedAt = row['ended_at'];
      final status = row['status'];
      if (id is! String ||
          id.isEmpty ||
          id.length > 200 ||
          !sessionIds.add(id) ||
          tasbihId == null ||
          tasbihId < 1 ||
          name is! String ||
          name.isEmpty ||
          name.length > 200 ||
          target == null ||
          target < 1 ||
          target > 1000000000 ||
          count == null ||
          count < 0 ||
          count > target ||
          parsedDate == null ||
          '${parsedDate.year.toString().padLeft(4, '0')}-'
                  '${parsedDate.month.toString().padLeft(2, '0')}-'
                  '${parsedDate.day.toString().padLeft(2, '0')}' !=
              date ||
          startedAt == null ||
          (endedAt != null &&
              (endedAt is! String || DateTime.tryParse(endedAt) == null)) ||
          !validTasbihSessionStatuses.contains(status) ||
          (status == 'completed' && count != target)) {
        throw const FormatException(
          'Backup contains an invalid Tasbih session.',
        );
      }
    }

    final azkarRecords = version >= 3
        ? _list(database['azkarCompletionRecords'])
        : const <Object?>[];
    if (azkarRecords.length > 100000) {
      throw const FormatException('Backup contains too many Azkar records.');
    }
    final azkarRecordKeys = <String>{};
    for (final value in azkarRecords) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {
        'local_date',
        'chapter_id',
        'item_id',
        'completed_at',
      })) {
        throw const FormatException('Backup contains invalid Azkar records.');
      }
      final date = row['local_date']?.toString() ?? '';
      final chapterId = _toInt(row['chapter_id']);
      final itemId = _toInt(row['item_id']);
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
          DateTime.tryParse(date) == null ||
          chapterId == null ||
          chapterId < 1 ||
          itemId == null ||
          itemId < 1 ||
          !azkarRecordKeys.add('$date:$chapterId:$itemId') ||
          DateTime.tryParse(row['completed_at']?.toString() ?? '') == null) {
        throw const FormatException('Backup contains invalid Azkar records.');
      }
    }

    final fastingRecords = version >= 4
        ? _list(database['fastingRecords'])
        : const <Object?>[];
    if (fastingRecords.length > 100000) {
      throw const FormatException('Backup contains too many fasting records.');
    }
    const validFastingTypes = {
      'ramadan',
      'makeup',
      'voluntary',
      'vowed',
      'other',
    };
    final fastingDays = <String>{};
    for (final value in fastingRecords) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {
        'local_date',
        'fasting_type',
        'note',
        'recorded_at',
      })) {
        throw const FormatException(
          'Backup contains an invalid fasting record.',
        );
      }
      final date = row['local_date']?.toString() ?? '';
      final parsedDate = DateTime.tryParse(date);
      final note = row['note'];
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
          parsedDate == null ||
          '${parsedDate.year.toString().padLeft(4, '0')}-'
                  '${parsedDate.month.toString().padLeft(2, '0')}-'
                  '${parsedDate.day.toString().padLeft(2, '0')}' !=
              date ||
          !fastingDays.add(date) ||
          !validFastingTypes.contains(row['fasting_type']) ||
          note is! String ||
          note.length > 500 ||
          DateTime.tryParse(row['recorded_at']?.toString() ?? '') == null) {
        throw const FormatException(
          'Backup contains an invalid fasting record.',
        );
      }
    }

    final zakatCalculations = version >= 7
        ? _list(database['zakatCalculations'])
        : const <Object?>[];
    if (zakatCalculations.length > 10000) {
      throw const FormatException('Backup contains too many Zakat records.');
    }
    final zakatRecordKeys = <String>{};
    final zakatRecordIds = <int>{};
    for (final value in zakatCalculations) {
      final row = _asStringMap(value);
      if (!_keysAreAllowed(row, {
        'id',
        'created_at',
        'currency_code',
        'nisab_basis',
        'hawl_completed',
        'nisab_amount',
        'asset_total',
        'deductible_liabilities',
        'zakatable_amount',
        'zakat_due',
        'inputs_json',
      })) {
        throw const FormatException('Backup contains an invalid Zakat record.');
      }
      final id = _toInt(row['id']);
      final createdAt = row['created_at']?.toString() ?? '';
      final currency = row['currency_code'];
      final basis = row['nisab_basis'];
      final hawl = _toInt(row['hawl_completed']);
      final inputsJson = row['inputs_json'];
      if (id == null ||
          id < 1 ||
          !zakatRecordIds.add(id) ||
          DateTime.tryParse(createdAt) == null ||
          currency is! String ||
          !RegExp(r'^[A-Z]{3}$').hasMatch(currency) ||
          basis is! String ||
          !ZakatNisabBasis.values.any((value) => value.code == basis) ||
          (hawl != 0 && hawl != 1) ||
          inputsJson is! String ||
          inputsJson.length > 10000 ||
          !zakatRecordKeys.add('$createdAt:$inputsJson')) {
        throw const FormatException('Backup contains an invalid Zakat record.');
      }

      try {
        final decoded = jsonDecode(inputsJson);
        if (decoded is! Map ||
            !_keysAreAllowed(_asStringMap(decoded), {
              'currencyCode',
              'nisabBasis',
              'gold24PricePerGram',
              'silverPricePerGram',
              'cash',
              'savings',
              'goldGrams',
              'goldKarat',
              'silverGrams',
              'businessInventory',
              'collectibleReceivables',
              'investmentZakatablePortion',
              'deductibleLiabilities',
              'hawlCompleted',
            })) {
          throw const FormatException();
        }
        final inputs = ZakatInputs.fromJson(
          decoded.map(
            (key, value) => MapEntry(key.toString(), value as Object?),
          ),
        );
        final result = ZakatCalculator.calculate(inputs);
        if (inputs.currencyCode != currency ||
            inputs.nisabBasis.code != basis ||
            (inputs.hawlCompleted ? 1 : 0) != hawl ||
            !_sameAmount(row['nisab_amount'], result.nisabAmount) ||
            !_sameAmount(row['asset_total'], result.grossAssets) ||
            !_sameAmount(
              row['deductible_liabilities'],
              result.deductibleLiabilities,
            ) ||
            !_sameAmount(row['zakatable_amount'], result.netZakatableAssets) ||
            !_sameAmount(row['zakat_due'], result.zakatDue)) {
          throw const FormatException();
        }
      } catch (_) {
        throw const FormatException('Backup contains an invalid Zakat record.');
      }
    }

    final favoriteDuaIds = _list(database['favoriteDuaIds']);
    if (favoriteDuaIds.length > 10000) {
      throw const FormatException('Backup contains too many favorite duas.');
    }
    final duaIds = <int>{};
    for (final value in favoriteDuaIds) {
      final id = _toInt(value);
      if (id == null || id < 1 || !duaIds.add(id)) {
        throw const FormatException('Backup contains an invalid dua favorite.');
      }
    }

    final hadithFavorites = _list(preferences['hadithFavorites']);
    if (hadithFavorites.length > 10000) {
      throw const FormatException('Backup contains too many Hadith favorites.');
    }
    for (final raw in hadithFavorites) {
      if (raw is! String || raw.length > 100000) {
        throw const FormatException(
          'Backup contains an invalid Hadith favorite.',
        );
      }
      try {
        if (HadithEntry.fromFavoriteJson(jsonDecode(raw)) == null) {
          throw const FormatException(
            'Backup contains an invalid Hadith favorite.',
          );
        }
      } catch (_) {
        throw const FormatException(
          'Backup contains an invalid Hadith favorite.',
        );
      }
    }

    var salawatReminderEnabled = false;
    var salawatReminderIntervalHours = 3;
    if (version >= 5) {
      final rawEnabled = preferences['salawatReminderEnabled'];
      final rawInterval = _toInt(preferences['salawatReminderIntervalHours']);
      if (rawEnabled is! bool ||
          rawInterval == null ||
          !NotificationService.salawatReminderIntervals.contains(rawInterval)) {
        throw const FormatException(
          'Backup contains invalid Salawat reminder settings.',
        );
      }
      salawatReminderEnabled = rawEnabled;
      salawatReminderIntervalHours = rawInterval;
    }

    if (hydrated.keys.any((key) => !_hydratedKeys.contains(key))) {
      throw const FormatException('Backup contains unsupported user settings.');
    }
    for (final entry in hydrated.entries) {
      if (entry.value is! Map) {
        throw const FormatException('Backup contains invalid user settings.');
      }
      _jsonSafeMap(entry.value as Map);
    }

    return {
      'database': {
        'prayerRecords': prayerRecords
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'prayerGoals': goals
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'prayerSettings': prayerSettings
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'quranBookmarks': quranBookmarks
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'tasbihItems': tasbihItems
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'tasbihProgress': tasbihProgress
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'tasbihSessions': tasbihSessions
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'azkarCompletionRecords': azkarRecords
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'fastingRecords': fastingRecords
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'zakatCalculations': zakatCalculations
            .map((value) => _jsonSafeMap(value as Map))
            .toList(),
        'favoriteDuaIds': favoriteDuaIds.map(_toInt).toList(),
      },
      'preferences': {
        'hadithFavorites': hadithFavorites.cast<String>(),
        'salawatReminderEnabled': salawatReminderEnabled,
        'salawatReminderIntervalHours': salawatReminderIntervalHours,
      },
      'hydrated': {
        for (final entry in hydrated.entries)
          entry.key: _jsonSafeMap(entry.value as Map),
      },
    };
  }

  Future<void> _applyPayload(
    Map<String, dynamic> payload, {
    required BackupRestoreMode mode,
    required int formatVersion,
  }) async {
    final database = _asStringMap(payload['database']);
    final replace = mode == BackupRestoreMode.replace;
    await _database.transaction((transaction) async {
      if (replace) {
        await transaction.delete('salah_prayer_records');
        await transaction.delete('salah_prayer_goals');
        await transaction.delete('salah_tracking_settings');
        await transaction.delete('quran_favourites');
        if (formatVersion >= 2) {
          await transaction.delete('tasbih_progress');
          await transaction.delete('tasbih');
        }
        if (formatVersion >= 3) {
          await transaction.delete('azkar_completion_records');
        }
        if (formatVersion >= 4) await transaction.delete('fasting_records');
        if (formatVersion >= 6) await transaction.delete('tasbih_sessions');
        if (formatVersion >= 7) {
          await transaction.delete('zakat_calculations');
        }
        await transaction.update('dua', {'favorite': 0});
      }

      for (final value in _list(database['prayerRecords'])) {
        final row = Map<String, Object?>.from(_asStringMap(value));
        if (!replace) row.remove('id');
        if (row['prayer_time'] is! String) row['prayer_time'] = null;
        await transaction.insert(
          'salah_prayer_records',
          row,
          conflictAlgorithm: replace
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.ignore,
        );
      }

      for (final value in _list(database['prayerGoals'])) {
        final row = Map<String, Object?>.from(_asStringMap(value));
        final duplicate = await transaction.query(
          'salah_prayer_goals',
          where: 'title = ? AND created_at = ? AND prayer_key IS ?',
          whereArgs: [row['title'], row['created_at'], row['prayer_key']],
          limit: 1,
        );
        if (replace || duplicate.isEmpty) {
          if (!replace) row.remove('id');
          await transaction.insert(
            'salah_prayer_goals',
            row,
            conflictAlgorithm: replace
                ? ConflictAlgorithm.replace
                : ConflictAlgorithm.ignore,
          );
        }
      }

      for (final value in _list(database['prayerSettings'])) {
        await transaction.insert(
          'salah_tracking_settings',
          Map<String, Object?>.from(_asStringMap(value)),
          conflictAlgorithm: replace
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.ignore,
        );
      }

      for (final value in _list(database['quranBookmarks'])) {
        final row = Map<String, Object?>.from(_asStringMap(value));
        if (!replace) row.remove('id');
        await transaction.insert(
          'quran_favourites',
          row,
          conflictAlgorithm: replace
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.ignore,
        );
      }

      var nextTasbihId =
          Sqflite.firstIntValue(
            await transaction.rawQuery('SELECT MAX(id) FROM tasbih'),
          ) ??
          0;
      final tasbihIdMap = <int, int>{};
      for (final value in _list(database['tasbihItems'])) {
        final row = Map<String, Object?>.from(_asStringMap(value));
        final importedId = _toInt(row['id'])!;
        if (replace && formatVersion >= 2) {
          await transaction.insert(
            'tasbih',
            row,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          tasbihIdMap[importedId] = importedId;
          continue;
        }

        final matching = await transaction.query(
          'tasbih',
          columns: ['id'],
          where: 'name = ? AND counter = ?',
          whereArgs: [row['name'], row['counter']],
          limit: 1,
        );
        if (matching.isNotEmpty) {
          final existingId = _toInt(matching.first['id'])!;
          tasbihIdMap[importedId] = existingId;
          if (_toInt(row['favorite']) == 1) {
            await transaction.update(
              'tasbih',
              {'favorite': 1},
              where: 'id = ?',
              whereArgs: [existingId],
            );
          }
          continue;
        }
        final newId = ++nextTasbihId;
        row['id'] = newId;
        await transaction.insert('tasbih', row);
        tasbihIdMap[importedId] = newId;
      }

      for (final value in _list(database['tasbihProgress'])) {
        final row = Map<String, Object?>.from(_asStringMap(value));
        final importedId = _toInt(row['tasbih_id'])!;
        final targetId = tasbihIdMap[importedId];
        if (targetId == null) continue;
        final existingProgress = replace
            ? const <Map<String, Object?>>[]
            : await transaction.query(
                'tasbih_progress',
                columns: ['tasbih_id'],
                where: 'tasbih_id = ?',
                whereArgs: [targetId],
                limit: 1,
              );
        if (replace || existingProgress.isEmpty) {
          row['tasbih_id'] = targetId;
          await transaction.insert(
            'tasbih_progress',
            row,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      for (final value in _list(database['tasbihSessions'])) {
        final row = Map<String, Object?>.from(_asStringMap(value));
        final importedId = _toInt(row['tasbih_id'])!;
        row['tasbih_id'] = tasbihIdMap[importedId] ?? importedId;
        // A restored active session no longer has a live counter screen attached.
        if (row['status'] == 'in_progress') {
          row['status'] = 'interrupted';
          row['ended_at'] ??= DateTime.now().toIso8601String();
        }
        await transaction.insert(
          'tasbih_sessions',
          row,
          conflictAlgorithm: replace
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.ignore,
        );
      }

      for (final rawId in _list(database['favoriteDuaIds'])) {
        await transaction.update(
          'dua',
          {'favorite': 1},
          where: 'id = ?',
          whereArgs: [rawId],
        );
      }

      for (final value in _list(database['azkarCompletionRecords'])) {
        await transaction.insert(
          'azkar_completion_records',
          Map<String, Object?>.from(_asStringMap(value)),
          conflictAlgorithm: replace
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.ignore,
        );
      }

      for (final value in _list(database['fastingRecords'])) {
        await transaction.insert(
          'fasting_records',
          Map<String, Object?>.from(_asStringMap(value)),
          conflictAlgorithm: replace
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.ignore,
        );
      }

      for (final value in _list(database['zakatCalculations'])) {
        final row = Map<String, Object?>.from(_asStringMap(value));
        if (!replace) {
          final duplicate = await transaction.query(
            'zakat_calculations',
            columns: ['id'],
            where: 'created_at = ? AND inputs_json = ?',
            whereArgs: [row['created_at'], row['inputs_json']],
            limit: 1,
          );
          if (duplicate.isNotEmpty) continue;
          row.remove('id');
        }
        await transaction.insert(
          'zakat_calculations',
          row,
          conflictAlgorithm: replace
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.ignore,
        );
      }
    });

    final prefs = await SharedPreferences.getInstance();
    final restoredFavorites = List<String>.of(
      _list(
        _asStringMap(payload['preferences'])['hadithFavorites'],
      ).cast<String>(),
    );
    if (replace) {
      final saved = await prefs.setStringList(
        _hadithFavoritesKey,
        restoredFavorites,
      );
      if (!saved) {
        throw StateError('Could not persist restored Hadith favorites.');
      }
    } else {
      final existing = prefs.getStringList(_hadithFavoritesKey) ?? const [];
      final combined = <String>[];
      final seen = <String>{};
      for (final raw in [...existing, ...restoredFavorites]) {
        final id = _favoriteId(raw);
        if (id != null && seen.add(id)) combined.add(raw);
      }
      final saved = await prefs.setStringList(_hadithFavoritesKey, combined);
      if (!saved) {
        throw StateError('Could not merge restored Hadith favorites.');
      }
    }

    if (replace && formatVersion >= 5) {
      final savedSettings = _asStringMap(payload['preferences']);
      await NotificationService().updateSalawatReminder(
        enabled: savedSettings['salawatReminderEnabled'] as bool,
        intervalHours: _toInt(savedSettings['salawatReminderIntervalHours'])!,
      );
    }

    final hydrated = _asStringMap(payload['hydrated']);
    for (final key in _hydratedKeys) {
      final incoming = hydrated[key];
      if (replace) {
        if (incoming is Map) {
          await HydratedBloc.storage.write(key, _jsonSafeMap(incoming));
        } else {
          await HydratedBloc.storage.delete(key);
        }
      } else if (incoming is Map && HydratedBloc.storage.read(key) == null) {
        await HydratedBloc.storage.write(key, _jsonSafeMap(incoming));
      }
    }
  }
}

bool _keysAreAllowed(Map<String, dynamic> row, Set<String> allowed) =>
    row.keys.every(allowed.contains);

Map<String, dynamic> _asStringMap(Object? value) {
  if (value is! Map)
    throw const FormatException('Backup structure is invalid.');
  return value.map((key, value) => MapEntry(key.toString(), value));
}

Map<String, dynamic> _jsonSafeMap(Map value) =>
    (jsonDecode(jsonEncode(value)) as Map).map(
      (key, value) => MapEntry(key.toString(), value),
    );

List<Object?> _list(Object? value) {
  if (value is! List) throw const FormatException('Backup list is invalid.');
  return value.cast<Object?>();
}

int? _toInt(Object? value) => value is int ? value : int.tryParse('$value');

bool _sameAmount(Object? raw, double expected) {
  if (raw is! num || !raw.toDouble().isFinite) return false;
  final actual = raw.toDouble();
  final tolerance = 0.000001 * (expected.abs() + 1);
  return (actual - expected).abs() <= tolerance;
}

String? _favoriteId(String raw) {
  try {
    return HadithEntry.fromFavoriteJson(jsonDecode(raw))?.favoriteId;
  } catch (_) {
    return null;
  }
}
