import 'package:dio/dio.dart';

class QuranAudioEdition {
  const QuranAudioEdition({
    required this.id,
    required this.name,
    required this.englishName,
    required this.language,
    required this.type,
  });

  final String id;
  final String name;
  final String englishName;
  final String language;
  final String type;

  factory QuranAudioEdition.fromJson(Map<String, dynamic> json) {
    return QuranAudioEdition(
      id: json['identifier']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      englishName: json['englishName']?.toString() ?? '',
      language: json['language']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
    );
  }
}

class QuranCloudAyah {
  const QuranCloudAyah({
    required this.number,
    required this.numberInSurah,
    required this.surahNumber,
    required this.surahName,
    required this.text,
    required this.page,
    this.juz = 0,
    this.audioUrl,
  });

  final int number;
  final int numberInSurah;
  final int surahNumber;
  final String surahName;
  final String text;
  final int page;
  final int juz;
  final String? audioUrl;

  factory QuranCloudAyah.fromJson(Map<String, dynamic> json) {
    final surah = _asJsonMap(json['surah']);

    return QuranCloudAyah(
      number: _asInt(json['number']),
      numberInSurah: _asInt(json['numberInSurah']),
      surahNumber: _asInt(surah['number']),
      surahName: surah['name']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      page: _asInt(json['page']),
      juz: _asInt(json['juz']),
      audioUrl: json['audio']?.toString(),
    );
  }
}

class AlQuranCloudRepository {
  AlQuranCloudRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.alquran.cloud/v1',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 25),
              headers: const {'Accept': 'application/json'},
            ),
          );

  static final AlQuranCloudRepository instance = AlQuranCloudRepository();

  final Dio _dio;
  Future<List<QuranAudioEdition>>? _audioEditionsFuture;
  final Map<String, Future<List<QuranCloudAyah>>> _pageFutures = {};
  final Map<String, Future<List<QuranCloudAyah>>> _surahAudioFutures = {};
  final Map<String, Future<List<QuranCloudAyah>>> _contentFutures = {};
  final Map<String, Future<List<QuranCloudAyah>>> _searchFutures = {};

  Future<List<QuranAudioEdition>> getArabicReciters({bool refresh = false}) {
    if (refresh || _audioEditionsFuture == null) {
      final future =
          _requestList(
            '/edition',
            queryParameters: const {
              'format': 'audio',
              'language': 'ar',
              'type': 'versebyverse',
            },
          ).then((rows) {
            final editions = rows
                .map(QuranAudioEdition.fromJson)
                .where((edition) => edition.id.isNotEmpty)
                .toList(growable: false);
            if (editions.isEmpty) {
              throw const FormatException('No Arabic reciters were returned.');
            }
            return editions;
          });
      _audioEditionsFuture = future;
      return future.catchError((Object error) {
        if (identical(_audioEditionsFuture, future)) {
          _audioEditionsFuture = null;
        }
        throw error;
      });
    }
    return _audioEditionsFuture!;
  }

  Future<List<QuranCloudAyah>> getPage(int page) {
    if (page < 1 || page > 604) {
      return Future.error(RangeError.range(page, 1, 604, 'page'));
    }
    final key = 'text:$page';
    return _cachedAyahs(
      key,
      () => _requestData('/page/$page/quran-uthmani').then(_ayahsFromData),
    );
  }

  Future<List<QuranCloudAyah>> getPageAudio(int page, String edition) {
    if (page < 1 || page > 604) {
      return Future.error(RangeError.range(page, 1, 604, 'page'));
    }
    final key = 'audio:$page:$edition';
    return _cachedAyahs(
      key,
      () => _requestData('/page/$page/$edition').then(_ayahsFromData),
    );
  }

  Future<List<QuranCloudAyah>> getSurahText(int surahNumber) {
    if (surahNumber < 1 || surahNumber > 114) {
      return Future.error(RangeError.range(surahNumber, 1, 114, 'surahNumber'));
    }
    final key = 'surah:$surahNumber';
    return _cachedContent(
      key,
      () => _requestData(
        '/surah/$surahNumber/quran-uthmani',
      ).then(_ayahsFromData),
    );
  }

  Future<List<QuranCloudAyah>> getJuzText(int juzNumber) {
    if (juzNumber < 1 || juzNumber > 30) {
      return Future.error(RangeError.range(juzNumber, 1, 30, 'juzNumber'));
    }
    final key = 'juz:$juzNumber';
    return _cachedContent(
      key,
      () => _requestData('/juz/$juzNumber/quran-uthmani').then(_ayahsFromData),
    );
  }

  Future<List<QuranCloudAyah>> searchAyahs(String query) {
    final keyword = query.trim();
    if (keyword.isEmpty) return Future.value(const []);

    final key = keyword.toLowerCase();
    final cached = _searchFutures[key];
    if (cached != null) return cached;

    final reference = RegExp(r'^(\d{1,3})[:/](\d{1,3})$').firstMatch(keyword);
    final Future<List<QuranCloudAyah>> future;
    if (reference != null) {
      final surah = reference.group(1);
      final ayah = reference.group(2);
      future = _requestData(
        '/ayah/$surah:$ayah/quran-uthmani',
      ).then((data) => [QuranCloudAyah.fromJson(data)]);
    } else {
      final encodedKeyword = Uri.encodeComponent(keyword);
      future = _requestData('/search/$encodedKeyword/all/quran-uthmani').then((
        data,
      ) {
        final matches = data['matches'];
        if (matches is! List) return const <QuranCloudAyah>[];
        return matches
            .whereType<Map>()
            .map(
              (ayah) =>
                  QuranCloudAyah.fromJson(Map<String, dynamic>.from(ayah)),
            )
            .where((ayah) => ayah.number > 0)
            .toList(growable: false);
      });
    }

    _searchFutures[key] = future;
    return future.catchError((Object error) {
      if (identical(_searchFutures[key], future)) _searchFutures.remove(key);
      throw error;
    });
  }

  void clearPageCache(int page) {
    _pageFutures.remove('text:$page');
    clearPageAudioCache(page);
  }

  void clearPageAudioCache(int page) {
    _pageFutures.removeWhere((key, _) => key.startsWith('audio:$page:'));
  }

  Future<String?> getAyahAudioUrl({
    required int ayahNumber,
    required String edition,
  }) async {
    final data = await _requestData('/ayah/$ayahNumber/$edition');
    final audio = data['audio']?.toString();
    return audio != null && audio.startsWith('https://') ? audio : null;
  }

  Future<List<QuranCloudAyah>> getSurahAudio({
    required int surahNumber,
    required String edition,
  }) {
    if (surahNumber < 1 || surahNumber > 114) {
      return Future.error(RangeError.range(surahNumber, 1, 114, 'surahNumber'));
    }
    final key = '$surahNumber:$edition';
    final cached = _surahAudioFutures[key];
    if (cached != null) return cached;
    final future = _requestData(
      '/surah/$surahNumber/$edition',
    ).then(_ayahsFromData);
    _surahAudioFutures[key] = future;
    return future.catchError((Object error) {
      if (identical(_surahAudioFutures[key], future)) {
        _surahAudioFutures.remove(key);
      }
      throw error;
    });
  }

  Future<List<QuranCloudAyah>> getJuzAudio({
    required int juzNumber,
    required String edition,
  }) {
    if (juzNumber < 1 || juzNumber > 30) {
      return Future.error(RangeError.range(juzNumber, 1, 30, 'juzNumber'));
    }
    final key = 'juz:$juzNumber:$edition';
    return _cachedContent(
      key,
      () => _requestData('/juz/$juzNumber/$edition').then(_ayahsFromData),
    );
  }

  Future<List<QuranCloudAyah>> _cachedAyahs(
    String key,
    Future<List<QuranCloudAyah>> Function() load,
  ) {
    final cached = _pageFutures[key];
    if (cached != null) return cached;
    final future = load();
    _pageFutures[key] = future;
    return future.catchError((Object error) {
      if (identical(_pageFutures[key], future)) _pageFutures.remove(key);
      throw error;
    });
  }

  Future<List<QuranCloudAyah>> _cachedContent(
    String key,
    Future<List<QuranCloudAyah>> Function() load,
  ) {
    final cached = _contentFutures[key];
    if (cached != null) return cached;
    final future = load();
    _contentFutures[key] = future;
    return future.catchError((Object error) {
      if (identical(_contentFutures[key], future)) _contentFutures.remove(key);
      throw error;
    });
  }

  Future<Map<String, dynamic>> _requestData(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
    );
    final body = _asJsonMap(response.data);
    if (_asInt(body['code']) != 200) {
      throw FormatException(
        body['status']?.toString() ?? 'AlQuran Cloud request failed.',
      );
    }
    return _asJsonMap(body['data']);
  }

  Future<List<Map<String, dynamic>>> _requestList(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
    );
    final body = _asJsonMap(response.data);
    if (_asInt(body['code']) != 200 || body['data'] is! List) {
      throw FormatException(
        body['status']?.toString() ?? 'AlQuran Cloud request failed.',
      );
    }
    return (body['data'] as List)
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList(growable: false);
  }

  List<QuranCloudAyah> _ayahsFromData(Map<String, dynamic> data) {
    final ayahs = data['ayahs'];
    if (ayahs is! List) {
      throw const FormatException('The Quran API response has no ayahs.');
    }
    return ayahs
        .whereType<Map>()
        .map((ayah) => QuranCloudAyah.fromJson(Map<String, dynamic>.from(ayah)))
        .where((ayah) => ayah.number > 0)
        .toList(growable: false);
  }
}

Map<String, dynamic> _asJsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

int _asInt(Object? value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
