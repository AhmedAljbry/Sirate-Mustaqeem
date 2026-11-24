import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HadithBook {
  const HadithBook({
    required this.id,
    required this.arabicName,
    required this.englishName,
  });

  final String id;
  final String arabicName;
  final String englishName;

  String get arabicEdition => 'ara-$id';
  String get englishEdition => 'eng-$id';

  static const books = [
    HadithBook(
      id: 'bukhari',
      arabicName: 'صحيح البخاري',
      englishName: 'Sahih al-Bukhari',
    ),
    HadithBook(
      id: 'muslim',
      arabicName: 'صحيح مسلم',
      englishName: 'Sahih Muslim',
    ),
    HadithBook(
      id: 'abudawud',
      arabicName: 'سنن أبي داود',
      englishName: 'Sunan Abi Dawud',
    ),
    HadithBook(
      id: 'tirmidhi',
      arabicName: 'جامع الترمذي',
      englishName: 'Jami at-Tirmidhi',
    ),
    HadithBook(
      id: 'nasai',
      arabicName: 'سنن النسائي',
      englishName: "Sunan an-Nasa'i",
    ),
    HadithBook(
      id: 'ibnmajah',
      arabicName: 'سنن ابن ماجه',
      englishName: 'Sunan Ibn Majah',
    ),
  ];
}

class HadithEntry {
  const HadithEntry({
    required this.book,
    required this.number,
    required this.arabicText,
    required this.englishText,
    required this.grades,
  });

  final HadithBook book;
  final int number;
  final String arabicText;
  final String englishText;
  final List<String> grades;

  String get favoriteId => '${book.id}:$number';

  factory HadithEntry.fromJson({
    required HadithBook book,
    required Map<String, dynamic> arabicHadith,
    Map<String, dynamic>? englishHadith,
  }) {
    final number = _asInt(arabicHadith['hadithnumber']);
    final rawGrades = arabicHadith['grades'];
    final grades = rawGrades is List
        ? rawGrades
              .whereType<Map>()
              .map((grade) => grade['grade']?.toString().trim() ?? '')
              .where((grade) => grade.isNotEmpty)
              .toSet()
              .toList(growable: false)
        : const <String>[];

    return HadithEntry(
      book: book,
      number: number,
      arabicText: arabicHadith['text']?.toString().trim() ?? '',
      englishText: englishHadith?['text']?.toString().trim() ?? '',
      grades: grades,
    );
  }

  Map<String, dynamic> toFavoriteJson() => {
    'bookId': book.id,
    'number': number,
    'arabicText': arabicText,
    'englishText': englishText,
    'grades': grades,
  };

  static HadithEntry? fromFavoriteJson(Object? value) {
    final data = _asStringMap(value);
    if (data == null) return null;
    final bookId = data['bookId']?.toString();
    HadithBook? book;
    for (final candidate in HadithBook.books) {
      if (candidate.id == bookId) book = candidate;
    }
    final number = _asInt(data['number']);
    final arabicText = data['arabicText']?.toString() ?? '';
    if (book == null || number < 1 || arabicText.isEmpty) return null;
    final grades = data['grades'];
    return HadithEntry(
      book: book,
      number: number,
      arabicText: arabicText,
      englishText: data['englishText']?.toString() ?? '',
      grades: grades is List
          ? grades.map((grade) => grade.toString()).toList(growable: false)
          : const <String>[],
    );
  }
}

class HadithSection {
  const HadithSection({
    required this.book,
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.firstHadithNumber,
    required this.lastHadithNumber,
    required this.entries,
  });

  final HadithBook book;
  final int number;
  final String arabicName;
  final String englishName;
  final int firstHadithNumber;
  final int lastHadithNumber;
  final List<HadithEntry> entries;
}

class HadithRepository {
  HadithRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 25),
              headers: const {'Accept': 'application/json'},
            ),
          );

  static final instance = HadithRepository();

  static const _baseUrl =
      'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions';
  static const _favoritesKey = 'hadith_favorites_v1';

  final Dio _dio;
  final Map<String, Future<HadithEntry?>> _entryCache = {};
  final Map<String, Future<HadithSection?>> _sectionCache = {};

  Future<Set<String>> getFavoriteIds() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList(_favoritesKey) ?? const [];
    return stored
        .map((value) {
          try {
            return HadithEntry.fromFavoriteJson(jsonDecode(value))?.favoriteId;
          } catch (_) {
            return null;
          }
        })
        .whereType<String>()
        .toSet();
  }

  Future<List<HadithEntry>> getFavoriteEntries() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList(_favoritesKey) ?? const [];
    final entries = <HadithEntry>[];
    for (final value in stored) {
      try {
        final entry = HadithEntry.fromFavoriteJson(jsonDecode(value));
        if (entry != null) entries.add(entry);
      } catch (_) {
        // Skip damaged preference data and keep the remaining saved entries.
      }
    }
    return entries.reversed.toList(growable: false);
  }

  Future<bool> toggleFavorite(HadithEntry entry) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = List<String>.of(
      preferences.getStringList(_favoritesKey) ?? const <String>[],
    );
    final matches = stored
        .where((value) {
          try {
            return HadithEntry.fromFavoriteJson(
                  jsonDecode(value),
                )?.favoriteId ==
                entry.favoriteId;
          } catch (_) {
            return false;
          }
        })
        .toList(growable: false);
    if (matches.isNotEmpty) {
      stored.removeWhere(matches.contains);
      await preferences.setStringList(_favoritesKey, stored);
      return false;
    }
    stored.add(jsonEncode(entry.toFavoriteJson()));
    await preferences.setStringList(_favoritesKey, stored);
    return true;
  }

  Future<List<HadithSection>> getSections({
    required HadithBook book,
    required int startNumber,
    int count = 10,
    bool includeEnglish = false,
  }) async {
    final sections = <HadithSection>[];
    const batchSize = 4;
    for (var offset = 0; offset < count; offset += batchSize) {
      final remaining = count - offset;
      final batchCount = remaining < batchSize ? remaining : batchSize;
      final batch = await Future.wait(
        List.generate(
          batchCount,
          (index) => getSection(
            book: book,
            number: startNumber + offset + index,
            includeEnglish: includeEnglish,
          ),
        ),
      );
      sections.addAll(batch.whereType<HadithSection>());
      if (batch.any((section) => section == null)) break;
    }
    return sections;
  }

  Future<HadithSection?> getSection({
    required HadithBook book,
    required int number,
    bool includeEnglish = false,
  }) {
    if (number < 1) return Future.value(null);
    final cacheKey = '${book.id}:section:$number:$includeEnglish';
    final cached = _sectionCache[cacheKey];
    if (cached != null) return cached;
    final future = _loadSection(
      book: book,
      number: number,
      includeEnglish: includeEnglish,
    );
    _sectionCache[cacheKey] = future;
    return future.catchError((Object error) {
      if (identical(_sectionCache[cacheKey], future)) {
        _sectionCache.remove(cacheKey);
      }
      throw error;
    });
  }

  Future<HadithSection?> _loadSection({
    required HadithBook book,
    required int number,
    required bool includeEnglish,
  }) async {
    final arabicFuture = _tryFetchSection(book.arabicEdition, number);
    final englishFuture = includeEnglish
        ? _tryFetchSection(book.englishEdition, number)
        : Future<Map<String, dynamic>?>.value(null);
    final responses = await Future.wait([arabicFuture, englishFuture]);
    final arabic = responses[0];
    if (arabic == null) return null;
    final english = responses[1];
    final metadata = _asStringMap(arabic['metadata']) ?? const {};
    final arabicTitle = _sectionTitle(metadata['section'], number);
    final englishMetadata = english == null
        ? const <String, dynamic>{}
        : _asStringMap(english['metadata']) ?? const {};
    final englishTitle = _sectionTitle(englishMetadata['section'], number);
    final details = _asStringMap(metadata['section_detail']) ?? const {};
    final sectionDetail = _asStringMap(details['$number']) ?? const {};
    final arabicRows = arabic['hadiths'];
    if (arabicRows is! List || arabicRows.isEmpty) return null;
    final englishRows = english?['hadiths'];
    final englishByNumber = <int, Map<String, dynamic>>{};
    if (englishRows is List) {
      for (final row in englishRows) {
        final mapped = _asStringMap(row);
        if (mapped == null) continue;
        englishByNumber[_asInt(mapped['hadithnumber'])] = mapped;
      }
    }
    final entries = <HadithEntry>[];
    for (final row in arabicRows) {
      final mapped = _asStringMap(row);
      if (mapped == null) continue;
      final entry = HadithEntry.fromJson(
        book: book,
        arabicHadith: mapped,
        englishHadith: englishByNumber[_asInt(mapped['hadithnumber'])],
      );
      if (entry.arabicText.isNotEmpty) entries.add(entry);
    }
    if (entries.isEmpty) return null;
    return HadithSection(
      book: book,
      number: number,
      arabicName: arabicTitle,
      englishName: englishTitle,
      firstHadithNumber: _asInt(sectionDetail['hadithnumber_first']),
      lastHadithNumber: _asInt(sectionDetail['hadithnumber_last']),
      entries: entries,
    );
  }

  Future<Map<String, dynamic>?> _tryFetchSection(
    String edition,
    int number,
  ) async {
    Object? lastError;
    for (final suffix in ['.min.json', '.json']) {
      try {
        final response = await _dio.get<Object?>(
          '$_baseUrl/$edition/sections/$number$suffix',
          options: Options(responseType: ResponseType.json),
        );
        final decoded = response.data is String
            ? jsonDecode(response.data! as String)
            : response.data;
        final result = _asStringMap(decoded);
        if (result != null) return result;
        lastError = const FormatException('Invalid Hadith section response.');
      } catch (error) {
        lastError = error;
        if (error is DioException && error.response?.statusCode == 404) {
          continue;
        }
      }
    }
    if (lastError is DioException && lastError.response?.statusCode == 404) {
      return null;
    }
    if (lastError != null) throw lastError;
    return null;
  }

  Future<HadithEntry?> getHadith({
    required HadithBook book,
    required int number,
    bool includeEnglish = false,
  }) {
    if (number < 1) return Future.value(null);
    final cacheKey = '${book.id}:$number:$includeEnglish';
    final cached = _entryCache[cacheKey];
    if (cached != null) return cached;

    final future = _loadHadith(
      book: book,
      number: number,
      includeEnglish: includeEnglish,
    );
    _entryCache[cacheKey] = future;
    return future.catchError((Object error) {
      if (identical(_entryCache[cacheKey], future)) {
        _entryCache.remove(cacheKey);
      }
      throw error;
    });
  }

  Future<HadithEntry?> _loadHadith({
    required HadithBook book,
    required int number,
    required bool includeEnglish,
  }) async {
    try {
      final results = await Future.wait<Object?>([
        _fetchHadith(book.arabicEdition, number),
        if (includeEnglish) _tryFetchHadith(book.englishEdition, number),
      ]);
      final arabic = results.first as Map<String, dynamic>;
      final english = includeEnglish
          ? results[1] as Map<String, dynamic>?
          : null;
      final arabicRows = arabic['hadiths'];
      if (arabicRows is! List || arabicRows.isEmpty) return null;
      final englishRows = english?['hadiths'];
      final arabicHadith = _asStringMap(arabicRows.first);
      if (arabicHadith == null) return null;
      final englishHadith = englishRows is List && englishRows.isNotEmpty
          ? _asStringMap(englishRows.first)
          : null;
      final entry = HadithEntry.fromJson(
        book: book,
        arabicHadith: arabicHadith,
        englishHadith: englishHadith,
      );
      return entry.arabicText.isEmpty ? null : entry;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<List<HadithEntry>> getHadithWindow({
    required HadithBook book,
    required int startNumber,
    int count = 10,
    bool includeEnglish = false,
  }) async {
    final entries = await Future.wait(
      List.generate(
        count,
        (index) => getHadith(
          book: book,
          number: startNumber + index,
          includeEnglish: includeEnglish,
        ),
      ),
    );
    return entries.whereType<HadithEntry>().toList(growable: false);
  }

  Future<HadithEntry?> getHadithOfTheDay({bool includeEnglish = false}) async {
    final today = DateTime.now();
    final dayNumber = today.difference(DateTime(2025)).inDays;
    final number = dayNumber % 1000 + 1;
    final book = HadithBook.books.first;
    return await getHadith(
          book: book,
          number: number,
          includeEnglish: includeEnglish,
        ) ??
        await getHadith(book: book, number: 1, includeEnglish: includeEnglish);
  }

  Future<Map<String, dynamic>> _fetchHadith(String edition, int number) async {
    Object? lastError;
    for (final suffix in ['.min.json', '.json']) {
      try {
        final response = await _dio.get<Object?>(
          '$_baseUrl/$edition/$number$suffix',
          options: Options(responseType: ResponseType.json),
        );
        final data = response.data;
        final decoded = data is String ? jsonDecode(data) : data;
        final result = _asStringMap(decoded);
        if (result != null) return result;
        lastError = const FormatException('Invalid Hadith API response.');
      } catch (error) {
        lastError = error;
      }
    }
    if (lastError is DioException) throw lastError;
    throw FormatException('Could not load Hadith $number: $lastError');
  }

  Future<Map<String, dynamic>?> _tryFetchHadith(
    String edition,
    int number,
  ) async {
    try {
      return await _fetchHadith(edition, number);
    } catch (_) {
      return null;
    }
  }
}

String _sectionTitle(Object? value, int number) {
  final sections = _asStringMap(value);
  final titles = sections?.values;
  final title = titles == null || titles.isEmpty
      ? null
      : titles.first.toString().trim();
  return title == null || title.isEmpty ? 'Section $number' : title;
}

int _asInt(Object? value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

Map<String, dynamic>? _asStringMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}
