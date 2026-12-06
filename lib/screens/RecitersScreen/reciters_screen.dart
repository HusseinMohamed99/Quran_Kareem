part of './../../core/helpers/export_manager/export_manager.dart';

class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key, this.cubit});

  /// Optional cubit override for widget tests.
  final MainCubit? cubit;

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  bool _favoritesOnly = false;

  Widget _buildBody(BuildContext context, MainState state) {
    final mainCubit = MainCubit.get(context);
    final colors = context.mushafColors;
    final allReciters = mainCubit.recitersModel?.reciters ?? const <Reciters>[];
    final displayedList =
        _favoritesOnly ? mainCubit.favoriteReciters : allReciters;
    final displayedModel = RecitersModel(reciters: displayedList);
    final isLoading = state is GetRecitersLoading && allReciters.isEmpty;
    final isError = state is GetRecitersError && allReciters.isEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: const QuranAppBar(
          title: 'القراء',
          showBack: true,
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MushafSpacing.md,
                  vertical: MushafSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MushafSpacing.md,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: MushafRadius.borderMd,
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.star_rounded, color: colors.gold, size: 20),
                      const SizedBox(width: MushafSpacing.sm),
                      Text(
                        'المفضلة فقط',
                        style: MushafTypography.body(
                          color: colors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        value: _favoritesOnly,
                        activeThumbColor: colors.gold,
                        onChanged: (value) {
                          setState(() => _favoritesOnly = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (isLoading)
                const Expanded(child: LoadingIndicator())
              else if (isError)
                Expanded(
                  child: ErrorState(
                    title: 'تعذّر تحميل القراء',
                    message: state.error,
                    onRetry: () => unawaited(mainCubit.getReciters()),
                  ),
                )
              else if (_favoritesOnly && displayedList.isEmpty)
                const Expanded(
                  child: EmptyState(
                    title: 'لا توجد مقرئين في المفضلة بعد',
                    subtitle: 'اضغط على النجمة بجانب أي قارئ لإضافته للمفضلة',
                    icon: Icons.star_border_rounded,
                  ),
                )
              else if (displayedList.isEmpty)
                const Expanded(
                  child: EmptyState(
                    title: 'لا يوجد قراء متاحون حالياً',
                    icon: Icons.record_voice_over_rounded,
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      MushafSpacing.md,
                      MushafSpacing.sm,
                      MushafSpacing.md,
                      MushafSpacing.lg,
                    ),
                    itemBuilder: (context, index) {
                      return RecitersWidget(
                        recitersModel: displayedModel,
                        index: index,
                        mainCubit: mainCubit,
                      );
                    },
                    itemCount: displayedList.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: MushafSpacing.sm),
                  ),
                ),
              if (mainCubit.currentMoshaf != null &&
                  mainCubit.currentReciterSurahId != null)
                Padding(
                  padding: const EdgeInsets.all(MushafSpacing.md),
                  child: MiniPlayerBar(
                    title: ReadingStore.surahName(
                      mainCubit.currentReciterSurahId!,
                    ),
                    subtitle: mainCubit.currentReciter?.name ??
                        mainCubit.currentMoshaf?.name,
                    isPlaying: mainCubit.isReciterPlay,
                    onPlayPause: () =>
                        unawaited(mainCubit.toggleReciterPlayPause()),
                    onClose: () => unawaited(mainCubit.clearReciterAudio()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final builder = BlocBuilder<MainCubit, MainState>(builder: _buildBody);

    if (widget.cubit != null) {
      return BlocProvider<MainCubit>.value(
        value: widget.cubit!,
        child: builder,
      );
    }

    return BlocProvider(
      create: (context) => MainCubit()
        ..getReciters()
        ..loadFavoriteReciters(),
      child: builder,
    );
  }
}
