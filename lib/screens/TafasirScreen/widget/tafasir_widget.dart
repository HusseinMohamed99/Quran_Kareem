part of './../../../core/helpers/export_manager/export_manager.dart';

class TafasirWidget extends StatelessWidget {
  const TafasirWidget({
    super.key,
    required this.tafasirModel,
    required this.mainCubit,
  });

  final Soar tafasirModel;
  final MainCubit mainCubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final hasPrev = mainCubit.currentIndexTafasir > 0;
    final hasNext =
        mainCubit.currentIndexTafasir < (mainCubit.soar?.length ?? 1) - 1;

    return SizedBox(
      width: context.screenWidth,
      child: Container(
        padding: const EdgeInsets.all(MushafSpacing.md),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: MushafRadius.borderLg,
          border: Border.all(color: colors.border),
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              Assets.imagesAlQuran,
              height: 76,
              colorFilter: ColorFilter.mode(colors.gold, BlendMode.srcIn),
            ),
            const SizedBox(height: MushafSpacing.sm),
            Text(
              tafasirModel.name ?? '',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: MushafTypography.title(color: colors.textPrimary),
            ),
            const SizedBox(height: MushafSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: hasPrev
                      ? () => unawaited(mainCubit.previousTafasir())
                      : null,
                  icon: Icon(
                    Icons.skip_previous_rounded,
                    color: hasPrev ? colors.gold : colors.textMuted,
                    size: 30,
                  ),
                  tooltip: 'التفسير السابق',
                ),
                const SizedBox(width: MushafSpacing.md),
                IconButton(
                  onPressed: () => unawaited(mainCubit.clickOnTafasirPlay()),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.gold,
                    foregroundColor: colors.onGold,
                    padding: const EdgeInsets.all(12),
                  ),
                  icon: Icon(
                    mainCubit.isTafasirPlay
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 28,
                  ),
                  tooltip: mainCubit.isTafasirPlay ? 'Pause' : 'Play',
                ),
                const SizedBox(width: MushafSpacing.md),
                IconButton(
                  onPressed: hasNext
                      ? () => unawaited(mainCubit.nextTafasir())
                      : null,
                  icon: Icon(
                    Icons.skip_next_rounded,
                    color: hasNext ? colors.gold : colors.textMuted,
                    size: 30,
                  ),
                  tooltip: 'التفسير التالي',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
