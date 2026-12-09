part of '../../../core/helpers/export_manager/export_manager.dart';

class AyatScreen extends StatefulWidget {
  const AyatScreen({
    super.key,
    required this.surahs,
    required this.number,
    this.initialAyahNumber,
    this.cubit,
  });

  final AyatModel surahs;
  final int number;
  final int? initialAyahNumber;

  /// Optional cubit override for widget tests.
  final MainCubit? cubit;

  @override
  State<AyatScreen> createState() => _AyatScreenState();
}

class _AyatScreenState extends State<AyatScreen> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<_SurahNameWidgetState> _headerKey =
      GlobalKey<_SurahNameWidgetState>();
  String _query = '';
  bool _hifzMode = false;
  bool _nightMode = false;
  double _nightDim = 0.45;

  @override
  void initState() {
    super.initState();
    unawaited(
      ReadingStore.saveLastRead(
        widget.number + 1,
        widget.initialAyahNumber ?? 1,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  double _resolveQuranTextSize(BuildContext context) {
    try {
      return context.watch<SettingsCubit>().state.quranTextSize;
    } catch (_) {
      return SettingsStore.defaultQuranTextSize;
    }
  }

  Widget _buildScaffold(BuildContext context, MainState state) {
    final mainCubit = MainCubit.get(context);
    final colors = context.mushafColors;
    final quranTextSize =
        _resolveQuranTextSize(context) + (_nightMode ? 4 : 0);
    final hasLoadedQuran = mainCubit.ayatModel?.data?.surah?.isNotEmpty == true;
    final effectiveSurahs =
        hasLoadedQuran ? mainCubit.ayatModel! : widget.surahs;
    final hasSurahList = effectiveSurahs.data?.surah?.isNotEmpty == true;
    final surahTitle = hasSurahList &&
            widget.number >= 0 &&
            widget.number < effectiveSurahs.data!.surah!.length
        ? (effectiveSurahs.data!.surah![widget.number].name ?? 'الآيات')
        : ReadingStore.surahName(widget.number + 1);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: QuranAppBar(
          title: surahTitle,
          showBack: true,
          actions: [
            IconButton(
              icon: Icon(
                _nightMode
                    ? Icons.nightlight_round
                    : Icons.nightlight_outlined,
                color: colors.gold,
              ),
              tooltip: 'القراءة الليلية',
              onPressed: () => setState(() => _nightMode = !_nightMode),
            ),
            IconButton(
              icon: Icon(Icons.share_rounded, color: colors.gold),
              tooltip: 'مشاركة السورة',
              onPressed: () async {
                await SharePlus.instance.share(
                  ShareParams(text: ShareTexts.formatSurah(surahTitle)),
                );
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            Padding(
          padding: const EdgeInsets.symmetric(horizontal: MushafSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: MushafSpacing.md),
              if (state is GetQuranLoading && !hasSurahList)
                const Expanded(child: LoadingIndicator())
              else if (state is GetQuranError && !hasSurahList)
                Expanded(
                  child: ErrorState(
                    title: 'تعذّر تحميل السورة',
                    message: state.error,
                    onRetry: () => unawaited(mainCubit.getQuran()),
                  ),
                )
              else ...[
                SurahNameWidget(
                  key: _headerKey,
                  surahs: effectiveSurahs,
                  number: widget.number,
                  mainCubit: mainCubit,
                ),
                const SizedBox(height: MushafSpacing.md),
                SearchField(
                  controller: _searchController,
                  hintText: 'ابحث في آيات السورة أو اكتب رقم آية',
                  onChanged: (value) => setState(() => _query = value),
                  onClear: () => setState(() => _query = ''),
                ),
                const SizedBox(height: MushafSpacing.md),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      FilterChip(
                        label: const Text('وضع الحفظ: إخفاء النص'),
                        selected: _hifzMode,
                        onSelected: (value) =>
                            setState(() => _hifzMode = value),
                      ),
                      FilterChip(
                        label: const Text('تلاوة متصلة مع التظليل'),
                        selected: mainCubit.isContinuousRecitation,
                        onSelected: (value) {
                          if (!value) {
                            unawaited(mainCubit.stopAyahAudio());
                            return;
                          }
                          final surah = effectiveSurahs.data?.surah?[
                              widget.number];
                          final queue = <({int surah, int ayah, String url})>[
                            for (final ayah in surah?.ayahs ?? const [])
                              (
                                surah: surah?.number ?? widget.number + 1,
                                ayah: ayah.numberInSurah ?? 1,
                                url: mainCubit
                                    .ayahAudioUrlFor(ayah.audio ?? ''),
                              ),
                          ];
                          unawaited(
                            mainCubit.startContinuousRecitation(queue),
                          );
                        },
                      ),
                      for (final count in const [1, 3, 5, 10])
                        ChoiceChip(
                          label: Text('تكرار ×$count'),
                          selected: mainCubit.ayahRepeatCount == count,
                          onSelected: (_) =>
                              mainCubit.setAyahRepeatCount(count),
                        ),
                      for (final speed in const [0.75, 1.0, 1.25, 1.5])
                        ChoiceChip(
                          label: Text('سرعة ×$speed'),
                          selected: mainCubit.playbackSpeed == speed,
                          onSelected: (_) =>
                              unawaited(mainCubit.setPlaybackSpeed(speed)),
                        ),
                      for (final entry in MainCubit.textEditions.entries)
                        ChoiceChip(
                          label: Text('النص: ${entry.value}'),
                          selected: MainCubit.textEdition == entry.key,
                          onSelected: (_) =>
                              unawaited(mainCubit.setTextEdition(entry.key)),
                        ),
                      for (final entry in MainCubit.ayahReciters.entries)
                        ChoiceChip(
                          label: Text('القارئ: ${entry.value}'),
                          selected:
                              mainCubit.ayahReciterEdition == entry.key,
                          onSelected: (_) =>
                              unawaited(mainCubit.setAyahReciter(entry.key)),
                        ),
                      for (final minutes in const [0, 15, 30, 60])
                        ChoiceChip(
                          label: Text(
                            minutes == 0
                                ? 'مؤقت النوم: إيقاف'
                                : 'نوم بعد $minutes دقيقة',
                          ),
                          selected: mainCubit.sleepTimerMinutes == minutes,
                          onSelected: (_) =>
                              mainCubit.setSleepTimer(minutes),
                        ),
                    ]
                        .expand(
                          (chip) => [chip, const SizedBox(width: 8)],
                        )
                        .toList(),
                  ),
                ),
                if (_nightMode) ...[
                  const SizedBox(height: MushafSpacing.sm),
                  Row(
                    children: [
                      const Icon(Icons.brightness_low_rounded),
                      Expanded(
                        child: Slider(
                          value: _nightDim,
                          min: 0.1,
                          max: 0.8,
                          divisions: 7,
                          label: 'تعتيم الشاشة',
                          onChanged: (value) =>
                              setState(() => _nightDim = value),
                        ),
                      ),
                      const Icon(Icons.brightness_high_rounded),
                    ],
                  ),
                ],
                const SizedBox(height: MushafSpacing.md),
                Expanded(
                  child: AyatListView(
                    mainCubit: mainCubit,
                    surahs: effectiveSurahs,
                    number: widget.number,
                    query: _query,
                    quranTextSize: quranTextSize,
                    initialAyahNumber: widget.initialAyahNumber,
                    hideText: _hifzMode,
                    onBeforeAyahPlay: () {
                      unawaited(_headerKey.currentState?.stopPlayback());
                    },
                  ),
                ),
              ],
            ],
          ),
            ),
            if (_nightMode)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: _nightDim),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final consumer = BlocBuilder<MainCubit, MainState>(
      builder: _buildScaffold,
    );

    if (widget.cubit != null) {
      return BlocProvider<MainCubit>.value(
        value: widget.cubit!,
        child: consumer,
      );
    }

    return BlocProvider(
      create: (context) => MainCubit()
        ..getQuran()
        ..loadBookmarks()
        ..loadAyahReciter(),
      child: consumer,
    );
  }
}
