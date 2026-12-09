part of './../../../core/helpers/export_manager/export_manager.dart';

class MainCubit extends Cubit<MainState> {
  MainCubit({
    AudioPlayer? ayahPlayer,
    AudioPlayer? radioPlayer,
    AudioPlayer? tafasirPlayer,
    AudioPlayer? reciterPlayer,
    QuranAudioHandler? audioHandler,
  })  : _ayahPlayer = ayahPlayer,
        _radioPlayer = radioPlayer,
        _tafasirPlayer = tafasirPlayer,
        _reciterPlayer = reciterPlayer,
        _audioHandler = audioHandler,
        super(MainCubitInitial());

  static MainCubit get(BuildContext context) => BlocProvider.of(context);

  /// Screens own their cubit, so async work can finish after the screen —
  /// and this cubit — is closed. Dropping late emits here prevents the
  /// production "Cannot emit new states after calling close" crash.
  @override
  void emit(MainState state) {
    if (isClosed) return;
    super.emit(state);
  }

  final QuranAudioHandler? _audioHandler;
  QuranAudioHandler? get _handler => _audioHandler ?? QuranAudioHandler.instance;

  @override
  Future<void> close() async {
    await _ayahCompleteSub?.cancel();
    await _reciterCompleteSub?.cancel();
    await _ayahPlayer?.dispose();
    await _reciterPlayer?.dispose();
    await _radioPlayer?.dispose();
    await _tafasirPlayer?.dispose();
    return super.close();
  }

  SurahModel? surahModel;
  Future<void> getSurahEN() async {
    emit(GetSurahLoading());
    try {
      final value = await DioHelper.getData(
        url: '$surah?language=eng',
      );
      surahModel = SurahModel.fromJson(value.data);
      filteredSurahIndices =
          List<int>.generate(surahModel?.suwar?.length ?? 0, (i) => i);
      emit(GetSurahSuccess());
    } catch (error) {
      emit(GetSurahError(error.toString()));
    }
  }

  // In-memory Quran cache shared across MainCubit instances (keyed by edition URL).
  static final Map<String, AyatModel> _quranCache = <String, AyatModel>{};

  @visibleForTesting
  static void clearQuranCache() => _quranCache.clear();

  @visibleForTesting
  static AyatModel? cachedQuranFor(String url) => _quranCache[url];

  /// Quran text edition (riwaya/script). Warsh/Qalun text is not offered
  /// by the verified source, so only real editions are listed.
  static const Map<String, String> textEditions = {
    'ar.alafasy': 'حفص عن عاصم',
    'quran-uthmani': 'الرسم العثماني',
    'quran-simple': 'رسم إملائي مبسط',
  };

  static String textEdition = 'ar.alafasy';

  static Future<void> loadTextEdition() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('quran_text_edition');
    if (saved != null && textEditions.containsKey(saved)) {
      textEdition = saved;
    }
  }

  Future<void> setTextEdition(String edition) async {
    if (!textEditions.containsKey(edition)) return;
    textEdition = edition;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quran_text_edition', edition);
    ayatModel = null;
    await getQuran();
  }

  AyatModel? ayatModel;
  Future<void> getQuran({
    String url = quranTextUrl,
    Future<AyatModel> Function(String url)? fetcher,
  }) async {
    final cached = _quranCache[url];
    if (cached != null && cached.data?.surah?.isNotEmpty == true) {
      ayatModel = cached;
      emit(GetQuranSuccess());
      return;
    }
    if (ayatModel?.data?.surah?.isNotEmpty == true && url == quranTextUrl) {
      _quranCache[url] = ayatModel!;
      emit(GetQuranSuccess());
      return;
    }
    emit(GetQuranLoading());
    try {
      final model = fetcher != null
          ? await fetcher(url)
          : AyatModel.fromJson((await DioHelper.getData(url: url)).data);
      if (textEdition != 'ar.alafasy' && fetcher == null) {
        try {
          final editionUrl =
              'https://api.alquran.cloud/v1/quran/$textEdition';
          var editionModel = _quranCache[editionUrl];
          if (editionModel == null) {
            editionModel = AyatModel.fromJson(
              (await DioHelper.getData(url: editionUrl)).data,
            );
            _quranCache[editionUrl] = editionModel;
          }
          _overlayText(model, editionModel);
        } catch (_) {
          // Keep the default text if the edition fetch fails.
        }
      }
      if (model.data?.surah?.isNotEmpty == true) {
        _quranCache[url] = model;
      }
      ayatModel = model;
      emit(GetQuranSuccess());
    } catch (error) {
      emit(GetQuranError(error.toString()));
    }
  }

  static void _overlayText(AyatModel base, AyatModel edition) {
    final baseSurahs = base.data?.surah ?? const [];
    final editionSurahs = edition.data?.surah ?? const [];
    for (var i = 0; i < baseSurahs.length && i < editionSurahs.length; i++) {
      final baseAyahs = baseSurahs[i].ayahs ?? const [];
      final editionAyahs = editionSurahs[i].ayahs ?? const [];
      for (var j = 0; j < baseAyahs.length && j < editionAyahs.length; j++) {
        final text = editionAyahs[j].text;
        if (text != null && text.isNotEmpty) {
          baseAyahs[j].text = text;
        }
      }
    }
  }

  RiwayatModel? riwayatModel;
  Future<void> getRiwayat() async {
    emit(GetRiwayatLoading());
    try {
      final value = await DioHelper.getData(
        url: rewayah,
      );
      riwayatModel = RiwayatModel.fromJson(value.data);
      emit(GetRiwayatSuccess());
    } catch (error) {
      emit(GetRiwayatError(error.toString()));
    }
  }

  // --- Tafasir audio ---
  List<Soar>? soar = [];
  Soar? currentTafasir;
  int currentIndexTafasir = 0;
  bool isTafasirPlay = false;
  AudioPlayer? _tafasirPlayer;
  AudioPlayer get tafasirPlayer => _tafasirPlayer ??= AudioPlayer();

  Future<void> getTafasir() async {
    emit(GetTafasirLoading());
    try {
      final value = await DioHelper.getData(
        url: tafasir,
      );
      final data = TafasirModel.fromJson(value.data);
      soar = data.tafasir?.soar;
      if (soar == null || soar!.isEmpty) {
        emit(GetTafasirError('No Tafasir available'));
        return;
      }
      if (currentIndexTafasir >= soar!.length) currentIndexTafasir = 0;
      currentTafasir = soar![currentIndexTafasir];
      emit(GetTafasirSuccess());
    } catch (error) {
      emit(GetTafasirError(error.toString()));
    }
  }

  Future<void> stopTafasirAudio() async {
    if (!isTafasirPlay && _tafasirPlayer == null) return;
    isTafasirPlay = false;
    await _tafasirPlayer?.stop();
  }

  Future<void> previousTafasir() async {
    if (soar == null || soar!.isEmpty) return;
    if (currentIndexTafasir == 0) return;
    final wasPlaying = isTafasirPlay;
    await _tafasirPlayer?.stop();
    isTafasirPlay = false;
    currentIndexTafasir--;
    currentTafasir = soar![currentIndexTafasir];
    emit(GetTafasirSuccess());
    if (wasPlaying) {
      await clickOnTafasirPlay();
    }
  }

  Future<void> nextTafasir() async {
    if (soar == null || soar!.isEmpty) return;
    if (currentIndexTafasir >= soar!.length - 1) return;
    final wasPlaying = isTafasirPlay;
    await _tafasirPlayer?.stop();
    isTafasirPlay = false;
    currentIndexTafasir++;
    currentTafasir = soar![currentIndexTafasir];
    emit(GetTafasirSuccess());
    if (wasPlaying) {
      await clickOnTafasirPlay();
    }
  }

  Future<void> selectTafasir(int index) async {
    if (soar == null || index < 0 || index >= soar!.length) return;
    await _tafasirPlayer?.stop();
    isTafasirPlay = false;
    currentIndexTafasir = index;
    currentTafasir = soar![index];
    await clickOnTafasirPlay();
  }

  Future<void> clickOnTafasirPlay() async {
    await stopRadioAudio();
    await stopAyahAudio();
    await stopReciterAudio();

    final url = currentTafasir?.url;
    if (url == null || url.isEmpty) {
      emit(GetTafasirError('No Tafasir audio available'));
      return;
    }

    try {
      final player = tafasirPlayer;
      if (player.state == PlayerState.playing || isTafasirPlay) {
        isTafasirPlay = false;
        await player.pause();
      } else if (player.state == PlayerState.paused) {
        isTafasirPlay = true;
        await player.resume();
      } else {
        isTafasirPlay = true;
        await player.play(UrlSource(url));
      }
      _bindTafasirSession();
    } catch (e) {
      isTafasirPlay = false;
      emit(GetTafasirError('Failed to play Tafasir audio: $e'));
      return;
    }

    emit(GetTafasirSuccess());
  }

  void _bindTafasirSession() {
    final item = currentTafasir;
    if (item == null) return;
    _handler?.updateSession(
      item: MediaItem(
        id: item.url ?? 'tafasir-${item.id ?? currentIndexTafasir}',
        album: 'التفسير الصوتي',
        title: item.name ?? 'التفسير',
        artist: 'القرآن الكريم',
      ),
      playing: isTafasirPlay,
      allowSkip: true,
      onPlay: clickOnTafasirPlay,
      onPause: clickOnTafasirPlay,
      onStop: () async {
        await stopTafasirAudio();
        if (!isClosed) emit(GetTafasirSuccess());
      },
      onNext: nextTafasir,
      onPrevious: previousTafasir,
    );
  }

  // --- Radio audio ---
  List<Radios>? radios = [];
  Radios? currentRadio;
  int currentIndex = 0;
  bool isRadioPlay = false;
  AudioPlayer? _radioPlayer;
  AudioPlayer get radioPlayer => _radioPlayer ??= AudioPlayer();

  Future<void> getRadio() async {
    emit(GetRadioLoading());
    try {
      final value = await DioHelper.getData(
        url: radio,
      );
      final data = RadioModel.fromJson(value.data);
      radios = data.radios;
      if (radios == null || radios!.isEmpty) {
        emit(GetRadioError('No radios available'));
        return;
      }
      if (currentIndex >= radios!.length) currentIndex = 0;
      currentRadio = radios![currentIndex];
      emit(GetRadioSuccess());
    } catch (error) {
      emit(GetRadioError(error.toString()));
    }
  }

  Future<void> stopRadioAudio() async {
    if (!isRadioPlay && _radioPlayer == null) return;
    isRadioPlay = false;
    await _radioPlayer?.stop();
  }

  Future<void> previousRadio() async {
    if (radios == null || radios!.isEmpty) return;
    if (currentIndex == 0) return;
    final wasPlaying = isRadioPlay;
    await _radioPlayer?.stop();
    isRadioPlay = false;
    currentIndex--;
    currentRadio = radios![currentIndex];
    emit(GetRadioSuccess());
    if (wasPlaying) {
      await clickOnPlay();
    }
  }

  Future<void> nextRadio() async {
    if (radios == null || radios!.isEmpty) return;
    if (currentIndex >= radios!.length - 1) return;
    final wasPlaying = isRadioPlay;
    await _radioPlayer?.stop();
    isRadioPlay = false;
    currentIndex++;
    currentRadio = radios![currentIndex];
    emit(GetRadioSuccess());
    if (wasPlaying) {
      await clickOnPlay();
    }
  }

  Future<void> selectRadio(int index) async {
    if (radios == null || index < 0 || index >= radios!.length) return;
    await _radioPlayer?.stop();
    isRadioPlay = false;
    currentIndex = index;
    currentRadio = radios![index];
    await clickOnPlay();
  }

  Future<void> clickOnPlay() async {
    await stopTafasirAudio();
    await stopAyahAudio();
    await stopReciterAudio();

    final url = currentRadio?.url;
    if (url == null || url.isEmpty) {
      emit(GetRadioError('No radio audio available'));
      return;
    }

    try {
      final player = radioPlayer;
      if (player.state == PlayerState.playing || isRadioPlay) {
        isRadioPlay = false;
        await player.pause();
      } else if (player.state == PlayerState.paused) {
        isRadioPlay = true;
        await player.resume();
      } else {
        isRadioPlay = true;
        await player.play(UrlSource(url));
      }
      _bindRadioSession();
    } catch (e) {
      isRadioPlay = false;
      emit(GetRadioError('Failed to play radio audio'));
      return;
    }

    emit(GetRadioSuccess());
  }

  void _bindRadioSession() {
    final station = currentRadio;
    if (station == null) return;
    _handler?.updateSession(
      item: MediaItem(
        id: station.url ?? 'radio-${station.id ?? currentIndex}',
        album: 'الإذاعة القرآنية',
        title: station.name ?? 'الإذاعة',
        artist: 'بث مباشر',
      ),
      playing: isRadioPlay,
      allowSkip: true,
      onPlay: clickOnPlay,
      onPause: clickOnPlay,
      onStop: () async {
        await stopRadioAudio();
        if (!isClosed) emit(GetRadioSuccess());
      },
      onNext: nextRadio,
      onPrevious: previousRadio,
    );
  }

  // --- Videos ---
  VideosModel? videosModel;
  Future<void> getVideo() async {
    emit(GetVideosLoading());
    try {
      final value = await DioHelper.getData(
        url: videos,
      );
      videosModel = VideosModel.fromJson(value.data);
      emit(GetVideosSuccess());
    } catch (error) {
      emit(GetVideosError(error.toString()));
    }
  }

  // --- Reciters & Moshaf playback ---
  RecitersModel? recitersModel;
  Future<void> getReciters() async {
    emit(GetRecitersLoading());
    try {
      final value = await DioHelper.getData(url: recitersUrl);
      recitersModel = RecitersModel.fromJson(value.data);
      emit(GetRecitersSuccess());
    } catch (error) {
      emit(GetRecitersError(error.toString()));
    }
  }

  AudioPlayer? _reciterPlayer;
  StreamSubscription<void>? _reciterCompleteSub;
  Reciters? currentReciter;
  Moshaf? currentMoshaf;
  List<int> currentReciterSurahIds = const <int>[];
  int currentReciterSurahIndex = 0;
  bool isReciterPlay = false;

  int? get currentReciterSurahId =>
      (currentReciterSurahIndex >= 0 &&
              currentReciterSurahIndex < currentReciterSurahIds.length)
          ? currentReciterSurahIds[currentReciterSurahIndex]
          : null;

  AudioPlayer _ensureReciterPlayer() {
    if (_reciterPlayer != null) {
      _reciterCompleteSub ??= _reciterPlayer!.onPlayerComplete.listen((_) {
        if (isClosed) return;
        if (currentReciterSurahIndex < currentReciterSurahIds.length - 1) {
          unawaited(nextReciterSurah());
        } else {
          isReciterPlay = false;
          _bindReciterSession();
          emit(ReciterAudioUpdated());
        }
      });
      return _reciterPlayer!;
    }
    final player = AudioPlayer();
    _reciterPlayer = player;
    _reciterCompleteSub = player.onPlayerComplete.listen((_) {
      if (isClosed) return;
      if (currentReciterSurahIndex < currentReciterSurahIds.length - 1) {
        unawaited(nextReciterSurah());
      } else {
        isReciterPlay = false;
        _bindReciterSession();
        emit(ReciterAudioUpdated());
      }
    });
    return player;
  }

  Future<void> stopReciterAudio() async {
    if (!isReciterPlay && currentMoshaf == null && _reciterPlayer == null) {
      return;
    }
    isReciterPlay = false;
    await _reciterPlayer?.stop();
    if (!isClosed) emit(ReciterAudioUpdated());
  }

  Future<void> clearReciterAudio() async {
    isReciterPlay = false;
    currentReciter = null;
    currentMoshaf = null;
    currentReciterSurahIds = const <int>[];
    currentReciterSurahIndex = 0;
    await _reciterPlayer?.stop();
    _handler?.clearSession();
    if (!isClosed) emit(ReciterAudioUpdated());
  }

  Future<void> playMoshaf({
    required Reciters reciter,
    required Moshaf moshaf,
    int startIndex = 0,
  }) async {
    await stopRadioAudio();
    await stopTafasirAudio();
    await stopAyahAudio();

    final surahIds = parseMoshafSurahIds(moshaf);
    final server = moshaf.server ?? '';
    if (surahIds.isEmpty || server.trim().isEmpty) {
      emit(GetRecitersError('No recitation audio available'));
      return;
    }

    final safeIndex = startIndex.clamp(0, surahIds.length - 1);
    final url = buildMoshafSurahUrl(server, surahIds[safeIndex]);
    if (url.isEmpty) {
      emit(GetRecitersError('Invalid recitation server URL'));
      return;
    }

    currentReciter = reciter;
    currentMoshaf = moshaf;
    currentReciterSurahIds = surahIds;
    currentReciterSurahIndex = safeIndex;
    isReciterPlay = true;

    final player = _ensureReciterPlayer();
    await player.stop();
    await player.play(UrlSource(url));
    _bindReciterSession();
    if (!isClosed) emit(ReciterAudioUpdated());
  }

  Future<void> toggleReciterPlayPause() async {
    final moshaf = currentMoshaf;
    final reciter = currentReciter;
    final surahId = currentReciterSurahId;
    if (moshaf == null || reciter == null || surahId == null) return;

    final player = _ensureReciterPlayer();
    if (isReciterPlay) {
      isReciterPlay = false;
      await player.pause();
    } else if (player.state == PlayerState.paused) {
      isReciterPlay = true;
      await player.resume();
    } else {
      await stopRadioAudio();
      await stopTafasirAudio();
      await stopAyahAudio();
      final url = buildMoshafSurahUrl(moshaf.server ?? '', surahId);
      if (url.isEmpty) return;
      isReciterPlay = true;
      await player.play(UrlSource(url));
    }
    _bindReciterSession();
    if (!isClosed) emit(ReciterAudioUpdated());
  }

  Future<void> nextReciterSurah() async {
    if (currentReciter == null || currentMoshaf == null) return;
    if (currentReciterSurahIndex >= currentReciterSurahIds.length - 1) return;
    await playMoshaf(
      reciter: currentReciter!,
      moshaf: currentMoshaf!,
      startIndex: currentReciterSurahIndex + 1,
    );
  }

  Future<void> previousReciterSurah() async {
    if (currentReciter == null || currentMoshaf == null) return;
    if (currentReciterSurahIndex <= 0) return;
    await playMoshaf(
      reciter: currentReciter!,
      moshaf: currentMoshaf!,
      startIndex: currentReciterSurahIndex - 1,
    );
  }

  void _bindReciterSession() {
    final reciter = currentReciter;
    final moshaf = currentMoshaf;
    final surahId = currentReciterSurahId;
    if (reciter == null || moshaf == null || surahId == null) return;
    _handler?.updateSession(
      item: MediaItem(
        id: buildMoshafSurahUrl(moshaf.server ?? '', surahId),
        album: moshaf.name ?? 'القراء',
        title: ReadingStore.surahName(surahId),
        artist: reciter.name ?? '',
      ),
      playing: isReciterPlay,
      allowSkip: true,
      onPlay: toggleReciterPlayPause,
      onPause: toggleReciterPlayPause,
      onStop: clearReciterAudio,
      onNext: nextReciterSurah,
      onPrevious: previousReciterSurah,
    );
  }

  // --- Surah search (C3) ---
  String surahQuery = '';
  List<int> filteredSurahIndices = [];

  void setSurahQuery(String query) {
    surahQuery = query;
    filteredSurahIndices = filterSurahIndices(surahModel?.suwar, query);
    emit(SurahSearchUpdated());
  }

  void clearSurahQuery() {
    surahQuery = '';
    filteredSurahIndices = filterSurahIndices(surahModel?.suwar, '');
    emit(SurahSearchUpdated());
  }

  // --- Reciter favorites, persisted with shared_preferences (C5) ---
  final Set<int> favoriteReciterIds = {};

  Future<void> loadFavoriteReciters() async {
    final ids = await FavoritesStore.loadFavoriteReciterIds();
    favoriteReciterIds
      ..clear()
      ..addAll(ids);
    emit(ReciterFavoriteUpdated());
  }

  bool isFavoriteReciter(int? id) =>
      id != null && favoriteReciterIds.contains(id);

  Future<void> toggleFavoriteReciter(int? id) async {
    if (id == null) return;
    if (favoriteReciterIds.contains(id)) {
      favoriteReciterIds.remove(id);
    } else {
      favoriteReciterIds.add(id);
    }
    emit(ReciterFavoriteUpdated());
    await FavoritesStore.saveFavoriteReciterIds(favoriteReciterIds);
  }

  List<Reciters> get favoriteReciters =>
      recitersModel?.reciters
          ?.where((reciter) => isFavoriteReciter(reciter.id))
          .toList() ??
      [];

  // --- Ayah bookmarks, persisted with shared_preferences ---
  final Set<String> bookmarkedAyahKeys = <String>{};

  Map<String, BookmarkMeta> bookmarkMeta = {};

  BookmarkMeta? metaFor(int surahNumber, int ayahNumber) =>
      bookmarkMeta[ReadingStore.formatKey(surahNumber, ayahNumber)];

  Future<void> setBookmarkMeta(
    int surahNumber,
    int ayahNumber,
    BookmarkMeta meta,
  ) async {
    bookmarkMeta[ReadingStore.formatKey(surahNumber, ayahNumber)] = meta;
    emit(AyahBookmarkUpdated());
    await BookmarkMetaStore.save(bookmarkMeta);
  }

  Future<void> loadBookmarks() async {
    bookmarkMeta = await BookmarkMetaStore.load();
    final keys = await ReadingStore.loadBookmarks();
    if (isClosed) return;
    bookmarkedAyahKeys
      ..clear()
      ..addAll(keys);
    emit(AyahBookmarkUpdated());
  }

  bool isBookmarked(int surahNumber, int ayahNumber) =>
      bookmarkedAyahKeys.contains(ReadingStore.formatKey(surahNumber, ayahNumber));

  Future<void> toggleBookmark(int surahNumber, int ayahNumber) async {
    final key = ReadingStore.formatKey(surahNumber, ayahNumber);
    if (bookmarkedAyahKeys.contains(key)) {
      bookmarkedAyahKeys.remove(key);
    } else {
      bookmarkedAyahKeys.add(key);
    }
    emit(AyahBookmarkUpdated());
    await ReadingStore.saveBookmarks(bookmarkedAyahKeys);
  }

  // --- Single active ayah audio player ---
  AudioPlayer? _ayahPlayer;
  StreamSubscription<void>? _ayahCompleteSub;
  int? playingSurahNumber;
  int? playingAyahNumber;
  String? _playingAyahUrl;

  /// Hifz mode: how many times a single ayah repeats before stopping.
  int ayahRepeatCount = 1;
  int _ayahRepeatsLeft = 0;

  void setAyahRepeatCount(int count) {
    ayahRepeatCount = count.clamp(1, 20);
    emit(AyahAudioUpdated());
  }

  /// Ayah audio reciter edition (alquran.cloud identifiers, verified live).
  static const Map<String, String> ayahReciters = {
    'ar.alafasy': 'مشاري العفاسي',
    'ar.husary': 'محمود خليل الحصري',
    'ar.minshawi': 'محمد صديق المنشاوي',
    'ar.abdulbasitmurattal': 'عبد الباسط عبد الصمد',
    'ar.ahmedajamy': 'أحمد بن علي العجمي',
    'ar.mahermuaiqly': 'ماهر المعيقلي',
  };

  String ayahReciterEdition = 'ar.alafasy';

  Future<void> loadAyahReciter() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('ayah_reciter_edition');
    if (saved != null && ayahReciters.containsKey(saved)) {
      ayahReciterEdition = saved;
    }
  }

  Future<void> setAyahReciter(String edition) async {
    if (!ayahReciters.containsKey(edition)) return;
    ayahReciterEdition = edition;
    emit(AyahAudioUpdated());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ayah_reciter_edition', edition);
  }

  /// Rewrites the default Alafasy ayah audio URL to the chosen reciter.
  String ayahAudioUrlFor(String defaultUrl) {
    if (ayahReciterEdition == 'ar.alafasy' || defaultUrl.isEmpty) {
      return defaultUrl;
    }
    final bitrate = ayahReciterEdition == 'ar.abdulbasitmurattal' ? 192 : 128;
    return defaultUrl.replaceFirst(
      RegExp(r'/audio/\d+/ar\.alafasy/'),
      '/audio/$bitrate/$ayahReciterEdition/',
    );
  }

  /// Continuous recitation queue: ayah by ayah with highlight + auto-next.
  List<({int surah, int ayah, String url})> _recitationQueue = const [];
  int _recitationIndex = -1;
  bool get isContinuousRecitation => _recitationIndex >= 0;

  Future<void> startContinuousRecitation(
    List<({int surah, int ayah, String url})> queue, {
    int startIndex = 0,
  }) async {
    if (queue.isEmpty) return;
    _recitationQueue = queue;
    _recitationIndex = startIndex.clamp(0, queue.length - 1);
    final item = _recitationQueue[_recitationIndex];
    await toggleAyahAudio(
      surahNumber: item.surah,
      ayahNumber: item.ayah,
      audioUrl: item.url,
    );
  }

  void _advanceRecitation() {
    if (_recitationIndex < 0) return;
    _recitationIndex++;
    if (_recitationIndex >= _recitationQueue.length) {
      _recitationIndex = -1;
      _recitationQueue = const [];
      return;
    }
    final item = _recitationQueue[_recitationIndex];
    unawaited(
      toggleAyahAudio(
        surahNumber: item.surah,
        ayahNumber: item.ayah,
        audioUrl: item.url,
      ),
    );
  }

  /// Listening speed for ayah audio (0.75x - 1.5x).
  double playbackSpeed = 1;

  Future<void> setPlaybackSpeed(double speed) async {
    playbackSpeed = speed.clamp(0.5, 2);
    await _ayahPlayer?.setPlaybackRate(playbackSpeed);
    emit(AyahAudioUpdated());
  }

  /// Sleep timer: stops all audio after the chosen minutes (0 = off).
  int sleepTimerMinutes = 0;
  Timer? _sleepTimer;

  void setSleepTimer(int minutes) {
    sleepTimerMinutes = minutes;
    _sleepTimer?.cancel();
    if (minutes > 0) {
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        sleepTimerMinutes = 0;
        unawaited(stopAyahAudio());
        unawaited(stopRadioAudio());
        unawaited(stopTafasirAudio());
        unawaited(stopReciterAudio());
        if (!isClosed) emit(AyahAudioUpdated());
      });
    }
    emit(AyahAudioUpdated());
  }

  AudioPlayer _ensureAyahPlayer() {
    if (_ayahPlayer != null) {
      _ayahCompleteSub ??= _ayahPlayer!.onPlayerComplete.listen((_) {
        if (isClosed) return;
        if (_ayahRepeatsLeft > 1 && _playingAyahUrl != null) {
          _ayahRepeatsLeft--;
          unawaited(_ayahPlayer!.play(UrlSource(_playingAyahUrl!)));
          return;
        }
        playingSurahNumber = null;
        playingAyahNumber = null;
        _playingAyahUrl = null;
        _handler?.clearSession();
        emit(AyahAudioUpdated());
        _advanceRecitation();
      });
      return _ayahPlayer!;
    }
    final player = AudioPlayer();
    _ayahPlayer = player;
    _ayahCompleteSub = player.onPlayerComplete.listen((_) {
      if (isClosed) return;
      if (_ayahRepeatsLeft > 1 && _playingAyahUrl != null) {
        _ayahRepeatsLeft--;
        unawaited(player.play(UrlSource(_playingAyahUrl!)));
        return;
      }
      playingSurahNumber = null;
      playingAyahNumber = null;
      _playingAyahUrl = null;
      _handler?.clearSession();
      emit(AyahAudioUpdated());
      _advanceRecitation();
    });
    return player;
  }

  bool isAyahPlaying(int surahNumber, int ayahNumber) =>
      playingSurahNumber == surahNumber && playingAyahNumber == ayahNumber;

  Future<void> stopAyahAudio() async {
    _recitationIndex = -1;
    _recitationQueue = const [];
    if (playingAyahNumber == null && playingSurahNumber == null) return;
    playingSurahNumber = null;
    playingAyahNumber = null;
    _playingAyahUrl = null;
    await _ayahPlayer?.stop();
    _handler?.clearSession();
    if (!isClosed) emit(AyahAudioUpdated());
  }

  Future<void> toggleAyahAudio({
    required int surahNumber,
    required int ayahNumber,
    required String audioUrl,
  }) async {
    await stopRadioAudio();
    await stopTafasirAudio();
    await stopReciterAudio();

    final wasSame =
        playingSurahNumber == surahNumber && playingAyahNumber == ayahNumber;
    final player = _ensureAyahPlayer();
    await player.stop();

    if (wasSame || audioUrl.isEmpty) {
      playingSurahNumber = null;
      playingAyahNumber = null;
      _playingAyahUrl = null;
      _handler?.clearSession();
      if (!isClosed) emit(AyahAudioUpdated());
      return;
    }

    playingSurahNumber = surahNumber;
    playingAyahNumber = ayahNumber;
    _playingAyahUrl = audioUrl;
    _ayahRepeatsLeft = ayahRepeatCount;
    if (!isClosed) emit(AyahAudioUpdated());
    await player.play(UrlSource(audioUrl));
    await player.setPlaybackRate(playbackSpeed);
    _handler?.updateSession(
      item: MediaItem(
        id: audioUrl,
        album: ReadingStore.surahName(surahNumber),
        title: 'الآية $ayahNumber',
        artist: 'القرآن الكريم',
      ),
      playing: true,
      allowSkip: false,
      onPlay: () async {
        final url = _playingAyahUrl;
        if (url != null) {
          await player.resume();
        }
      },
      onPause: () async {
        await player.pause();
        _handler?.updateSession(
          item: MediaItem(
            id: audioUrl,
            album: ReadingStore.surahName(surahNumber),
            title: 'الآية $ayahNumber',
            artist: 'القرآن الكريم',
          ),
          playing: false,
          allowSkip: false,
          onPlay: () async => player.resume(),
          onPause: () async => player.pause(),
          onStop: stopAyahAudio,
        );
      },
      onStop: stopAyahAudio,
    );
  }
}
