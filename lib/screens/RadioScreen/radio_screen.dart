part of './../../core/helpers/export_manager/export_manager.dart';

class RadioScreen extends StatelessWidget {
  const RadioScreen({super.key, this.cubit});

  /// Optional cubit override for widget tests.
  final MainCubit? cubit;

  Widget _buildBody(BuildContext context, MainState state) {
    final mainCubit = MainCubit.get(context);
    final colors = context.mushafColors;
    final stations = mainCubit.radios ?? const <Radios>[];
    final current = mainCubit.currentRadio;
    final isLoading = state is GetRadioLoading && stations.isEmpty;
    final isError = state is GetRadioError && stations.isEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: QuranAppBar(
          title: 'الإذاعة القرآنية',
          showBack: true,
          actions: [
            if (current != null)
              IconButton(
                icon: Icon(Icons.share_rounded, color: colors.gold),
                tooltip: 'Share station',
                onPressed: () async {
                  await SharePlus.instance.share(
                    ShareParams(
                      text: ShareTexts.formatRadio(current.name ?? ''),
                    ),
                  );
                },
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: isLoading
              ? const LoadingIndicator()
              : isError
                  ? ErrorState(
                      title: 'تعذّر تحميل الإذاعات',
                      message: state.error,
                      onRetry: () => unawaited(mainCubit.getRadio()),
                    )
                  : (stations.isEmpty || current == null)
                      ? const EmptyState(
                          title: 'لا توجد إذاعات متاحة حالياً',
                          icon: Icons.radio_rounded,
                        )
                      : Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(MushafSpacing.md),
                              child: RadioWidget(
                                radioModel: current,
                                mainCubit: mainCubit,
                              ),
                            ),
                            Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  MushafSpacing.md,
                                  0,
                                  MushafSpacing.md,
                                  MushafSpacing.md,
                                ),
                                itemCount: stations.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: MushafSpacing.sm),
                                itemBuilder: (context, index) {
                                  final station = stations[index];
                                  final isSelected =
                                      index == mainCubit.currentIndex;
                                  return Material(
                                    color: colors.card,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: MushafRadius.borderMd,
                                      side: BorderSide(
                                        color: isSelected
                                            ? colors.gold
                                            : colors.border,
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: InkWell(
                                      borderRadius: MushafRadius.borderMd,
                                      onTap: () => unawaited(
                                        mainCubit.selectRadio(index),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: MushafSpacing.md,
                                          vertical: MushafSpacing.sm + 4,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              isSelected &&
                                                      mainCubit.isRadioPlay
                                                  ? Icons.graphic_eq_rounded
                                                  : Icons.radio_rounded,
                                              color: isSelected
                                                  ? colors.gold
                                                  : colors.textMuted,
                                            ),
                                            const SizedBox(
                                              width: MushafSpacing.md,
                                            ),
                                            Expanded(
                                              child: Text(
                                                station.name ?? '',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: MushafTypography.body(
                                                  color: colors.textPrimary,
                                                  fontSize: 14,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w400,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              isSelected &&
                                                      mainCubit.isRadioPlay
                                                  ? Icons.pause_rounded
                                                  : Icons.play_arrow_rounded,
                                              color: colors.gold,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(MushafSpacing.md),
                              child: MiniPlayerBar(
                                title: current.name ?? '',
                                subtitle: 'الإذاعة القرآنية',
                                isPlaying: mainCubit.isRadioPlay,
                                onPlayPause: () =>
                                    unawaited(mainCubit.clickOnPlay()),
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
    final consumer = BlocBuilder<MainCubit, MainState>(builder: _buildBody);

    if (cubit != null) {
      return BlocProvider<MainCubit>.value(
        value: cubit!,
        child: consumer,
      );
    }
    return consumer;
  }
}
