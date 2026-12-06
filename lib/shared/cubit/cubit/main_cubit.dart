part of './../../../core/helpers/export_manager/export_manager.dart';

class MainCubit extends Cubit<MainState> {
  MainCubit() : super(MainCubitInitial());
  static MainCubit get(BuildContext context) => BlocProvider.of(context);

  @override
  Future<void> close() async {
    await radioPlayer.dispose();
    await tafasirPlayer.dispose();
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

  AyatModel? ayatModel;
  Future<void> getQuran() async {
    // Already loaded (e.g. AyatScreen opens a new cubit for every surah):
    // reuse the cached Quran instead of downloading the whole text again.
    if (ayatModel?.data?.surah?.isNotEmpty == true) {
      emit(GetQuranSuccess());
      return;
    }
    emit(GetQuranLoading());
    try {
      final value = await DioHelper.getData(url: quranTextUrl);
      ayatModel = AyatModel.fromJson(value.data);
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
  final tafasirPlayer = AudioPlayer();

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
  final radioPlayer = AudioPlayer();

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
}
