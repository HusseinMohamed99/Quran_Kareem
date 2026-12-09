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
    final quranTextSize = _resolveQuranTextSize(context);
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
        body: Padding(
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
                Expanded(
                  child: AyatListView(
                    mainCubit: mainCubit,
                    surahs: effectiveSurahs,
                    number: widget.number,
                    query: _query,
                    quranTextSize: quranTextSize,
                    initialAyahNumber: widget.initialAyahNumber,
                    onBeforeAyahPlay: () {
                      unawaited(_headerKey.currentState?.stopPlayback());
                    },
                  ),
                ),
              ],
            ],
          ),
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
        ..loadBookmarks(),
      child: consumer,
    );
  }
}
