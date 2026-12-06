part of '../../../core/helpers/export_manager/export_manager.dart';

class RecitersDetailsScreen extends StatelessWidget {
  const RecitersDetailsScreen({
    super.key,
    required this.number,
    required this.recitersModel,
    required this.mainCubit,
  });

  final int number;
  final RecitersModel recitersModel;
  final MainCubit mainCubit;

  @override
  Widget build(BuildContext context) {
    final recitersList = recitersModel.reciters;
    final reciter = (recitersList != null &&
            number >= 0 &&
            number < recitersList.length)
        ? recitersList[number]
        : null;
    final moshafList = reciter?.moshaf ?? const <Moshaf>[];

    return BlocProvider<MainCubit>.value(
      value: mainCubit,
      child: BlocBuilder<MainCubit, MainState>(
        builder: (context, state) {
          final colors = context.mushafColors;
          final activeMoshaf = mainCubit.currentMoshaf;
          final hasActivePlayback = activeMoshaf != null &&
              mainCubit.currentReciterSurahId != null;

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
            ),
            child: Scaffold(
              backgroundColor: colors.background,
              appBar: QuranAppBar(
                title: reciter?.name ?? 'تفاصيل القارئ',
                showBack: true,
                actions: [
                  if (reciter != null)
                    IconButton(
                      icon: Icon(Icons.share_rounded, color: colors.gold),
                      tooltip: 'Share reciter',
                      onPressed: () async {
                        await SharePlus.instance.share(
                          ShareParams(
                            text: ShareTexts.formatReciter(reciter.name ?? ''),
                          ),
                        );
                      },
                    ),
                ],
              ),
              body: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(MushafSpacing.md),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(MushafSpacing.md),
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: MushafRadius.borderLg,
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              Assets.imagesGroup,
                              height: 76,
                            ),
                            const SizedBox(height: MushafSpacing.sm),
                            Text(
                              reciter?.name ?? '',
                              textAlign: TextAlign.center,
                              style: MushafTypography.title(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'اختر المصحف لبدء التلاوة',
                              style: MushafTypography.caption(
                                color: colors.textMuted,
                              ),
                            ),
                            if (hasActivePlayback) ...[
                              const SizedBox(height: MushafSpacing.md),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: mainCubit
                                                .currentReciterSurahIndex >
                                            0
                                        ? () => unawaited(
                                              mainCubit.previousReciterSurah(),
                                            )
                                        : null,
                                    icon: Icon(
                                      Icons.skip_previous_rounded,
                                      color: colors.gold,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: MushafSpacing.sm),
                                  IconButton(
                                    onPressed: () => unawaited(
                                      mainCubit.toggleReciterPlayPause(),
                                    ),
                                    style: IconButton.styleFrom(
                                      backgroundColor: colors.gold,
                                      foregroundColor: colors.onGold,
                                    ),
                                    icon: Icon(
                                      mainCubit.isReciterPlay
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                    ),
                                  ),
                                  const SizedBox(width: MushafSpacing.sm),
                                  IconButton(
                                    onPressed:
                                        mainCubit.currentReciterSurahIndex <
                                                mainCubit
                                                        .currentReciterSurahIds
                                                        .length -
                                                    1
                                            ? () => unawaited(
                                                  mainCubit.nextReciterSurah(),
                                                )
                                            : null,
                                    icon: Icon(
                                      Icons.skip_next_rounded,
                                      color: colors.gold,
                                      size: 28,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (moshafList.isEmpty)
                      const Expanded(
                        child: EmptyState(
                          title: 'لا توجد مصاحف متاحة لهذا القارئ',
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            MushafSpacing.md,
                            0,
                            MushafSpacing.md,
                            MushafSpacing.md,
                          ),
                          itemBuilder: (context, index) {
                            final moshaf = moshafList[index];
                            final isSelected = activeMoshaf?.id == moshaf.id &&
                                mainCubit.currentReciter?.id == reciter?.id;
                            return RecitersDetailsWidget(
                              recitersModel: recitersModel,
                              index: index,
                              number: number,
                              isSelected: isSelected,
                              isPlaying: isSelected && mainCubit.isReciterPlay,
                              onTap: reciter == null
                                  ? null
                                  : () {
                                      unawaited(
                                        mainCubit.playMoshaf(
                                          reciter: reciter,
                                          moshaf: moshaf,
                                        ),
                                      );
                                    },
                            );
                          },
                          itemCount: moshafList.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: MushafSpacing.sm),
                        ),
                      ),
                    if (hasActivePlayback)
                      Padding(
                        padding: const EdgeInsets.all(MushafSpacing.md),
                        child: MiniPlayerBar(
                          title: ReadingStore.surahName(
                            mainCubit.currentReciterSurahId!,
                          ),
                          subtitle:
                              '${mainCubit.currentReciter?.name ?? ''} • ${activeMoshaf.name ?? ''}',
                          isPlaying: mainCubit.isReciterPlay,
                          onPlayPause: () =>
                              unawaited(mainCubit.toggleReciterPlayPause()),
                          onClose: () =>
                              unawaited(mainCubit.clearReciterAudio()),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
