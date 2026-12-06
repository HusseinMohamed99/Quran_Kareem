part of './../../../core/helpers/export_manager/export_manager.dart';

class MainCubit extends Cubit<MainState> {
  MainCubit({
    AudioPlayer? ayahPlayer,
    AudioPlayer? radioPlayer,
    AudioPlayer? tafasirPlayer,
  })  : _ayahPlayer = ayahPlayer,
        _radioPlayer = radioPlayer,
        _tafasirPlayer = tafasirPlayer,
        super(MainCubitInitial());
  static MainCubit get(BuildContext context) => BlocProvider.of(context);

  @override
  Future<void> close() async {
    await _ayahCompleteSub?.cancel();
    await _ayahPlayer?.dispose();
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
      if (model.data?.surah?.isNotEmpty == true) {
        _quranCache[url] = model;
      }
      ayatModel = model;
      emit(GetQuranSuccess());
    } catch (error) {
      emit(GetQuranError(error.toString()));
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

  void previousTafasir() {
    if (soar == null || soar!.isEmpty) return;
    if (currentIndexTafasir == 0) return;
    tafasirPlayer.stop();
    isTafasirPlay = false;
    currentIndexTafasir--;
    currentTafasir = soar![currentIndexTafasir];
    emit(GetTafasirSuccess());
  }

  void nextTafasir() {
    if (soar == null || soar!.isEmpty) return;
    if (currentIndexTafasir == soar!.length - 1) return;
    tafasirPlayer.stop();
    isTafasirPlay = false;
    currentIndexTafasir++;
    currentTafasir = soar![currentIndexTafasir];
    emit(GetTafasirSuccess());
  }

  Future<void> clickOnTafasirPlay() async {
    // Stop radio playback if it’s playing before starting Tafasir
    if (radioPlayer.state == PlayerState.playing) {
      try {
        await radioPlayer.stop();
        isRadioPlay = false;
      } catch (e) {
        emit(GetRadioError('Failed to stop Radio player'));
        return;
      }
    }

    final url = currentTafasir?.url;
    if (url == null || url.isEmpty) {
      emit(GetTafasirError('No Tafasir audio available'));
      return;
    }

    try {
      // Control Tafasir playback based on current state
      if (tafasirPlayer.state == PlayerState.playing) {
        isTafasirPlay = false;
        await tafasirPlayer.pause();
      } else if (tafasirPlayer.state == PlayerState.paused) {
        isTafasirPlay = true;
        await tafasirPlayer.resume();
      } else {
        isTafasirPlay = true;
        await tafasirPlayer.play(UrlSource(url));
      }
    } catch (e) {
      emit(GetTafasirError('Failed to play Tafasir audio: $e'));
      return;
    }

    emit(GetTafasirSuccess());
  }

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
      var data = TafasirModel.fromJson(value.data);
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
      var data = RadioModel.fromJson(value.data);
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

  void previousRadio() {
    if (radios == null || radios!.isEmpty) return;
    if (currentIndex == 0) return;
    radioPlayer.stop();
    isRadioPlay = false;
    currentIndex--;
    currentRadio = radios![currentIndex];
    emit(GetRadioSuccess());
  }

  void nextRadio() {
    if (radios == null || radios!.isEmpty) return;
    if (currentIndex == radios!.length - 1) return;
    radioPlayer.stop();
    isRadioPlay = false;
    currentIndex++;
    currentRadio = radios![currentIndex];
    emit(GetRadioSuccess());
  }

  Future<void> clickOnPlay() async {
    // Ensure Tafasir is fully stopped before playing radio
    if (tafasirPlayer.state == PlayerState.playing) {
      try {
        await tafasirPlayer.stop();
        isTafasirPlay = false;
      } catch (e) {
        emit(GetTafasirError('Failed to stop Tafasir'));
      }
    }

    final url = currentRadio?.url;
    if (url == null || url.isEmpty) {
      emit(GetRadioError('No radio audio available'));
      return;
    }

    try {
      // Radio player actions
      if (radioPlayer.state == PlayerState.playing) {
        isRadioPlay = false;
        await radioPlayer.pause();
      } else if (radioPlayer.state == PlayerState.paused) {
        isRadioPlay = true;
        await radioPlayer.resume();
      } else {
        isRadioPlay = true;
        await radioPlayer.play(UrlSource(url));
      }
    } catch (e) {
      emit(GetRadioError('Failed to play radio audio'));
      return;
    }

    emit(GetRadioSuccess());
  }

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

  Future<void> loadBookmarks() async {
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

  AudioPlayer _ensureAyahPlayer() {
    if (_ayahPlayer != null) {
      _ayahCompleteSub ??= _ayahPlayer!.onPlayerComplete.listen((_) {
        if (isClosed) return;
        playingSurahNumber = null;
        playingAyahNumber = null;
        emit(AyahAudioUpdated());
      });
      return _ayahPlayer!;
    }
    final player = AudioPlayer();
    _ayahPlayer = player;
    _ayahCompleteSub = player.onPlayerComplete.listen((_) {
      if (isClosed) return;
      playingSurahNumber = null;
      playingAyahNumber = null;
      emit(AyahAudioUpdated());
    });
    return player;
  }

  bool isAyahPlaying(int surahNumber, int ayahNumber) =>
      playingSurahNumber == surahNumber && playingAyahNumber == ayahNumber;

  Future<void> stopAyahAudio() async {
    if (playingAyahNumber == null && playingSurahNumber == null) return;
    playingSurahNumber = null;
    playingAyahNumber = null;
    await _ayahPlayer?.stop();
    if (!isClosed) emit(AyahAudioUpdated());
  }

  Future<void> toggleAyahAudio({
    required int surahNumber,
    required int ayahNumber,
    required String audioUrl,
  }) async {
    final wasSame =
        playingSurahNumber == surahNumber && playingAyahNumber == ayahNumber;
    final player = _ensureAyahPlayer();
    await player.stop();

    if (wasSame || audioUrl.isEmpty) {
      playingSurahNumber = null;
      playingAyahNumber = null;
      if (!isClosed) emit(AyahAudioUpdated());
      return;
    }

    playingSurahNumber = surahNumber;
    playingAyahNumber = ayahNumber;
    if (!isClosed) emit(AyahAudioUpdated());
    await player.play(UrlSource(audioUrl));
  }
}
