part of './../../../core/helpers/export_manager/export_manager.dart';

class RadioWidget extends StatelessWidget {
  const RadioWidget({
    super.key,
    required this.radioModel,
    required this.mainCubit,
  });

  final Radios radioModel;
  final MainCubit mainCubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final hasPrev = mainCubit.currentIndex > 0;
    final hasNext =
        mainCubit.currentIndex < (mainCubit.radios?.length ?? 1) - 1;

    return Container(
      width: context.screenWidth,
      padding: const EdgeInsets.all(MushafSpacing.md),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: MushafRadius.borderLg,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: MushafRadius.borderMd,
            child: Image.asset(
              Assets.imagesRadio,
              height: 88,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: MushafSpacing.sm),
          Text(
            radioModel.name ?? '',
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
                    ? () => unawaited(mainCubit.previousRadio())
                    : null,
                icon: Icon(
                  Icons.skip_previous_rounded,
                  color: hasPrev ? colors.gold : colors.textMuted,
                  size: 30,
                ),
                tooltip: 'المحطة السابقة',
              ),
              const SizedBox(width: MushafSpacing.md),
              IconButton(
                onPressed: () => unawaited(mainCubit.clickOnPlay()),
                style: IconButton.styleFrom(
                  backgroundColor: colors.gold,
                  foregroundColor: colors.onGold,
                  padding: const EdgeInsets.all(12),
                ),
                icon: Icon(
                  mainCubit.isRadioPlay
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 28,
                ),
                tooltip: mainCubit.isRadioPlay ? 'Pause' : 'Play',
              ),
              const SizedBox(width: MushafSpacing.md),
              IconButton(
                onPressed:
                    hasNext ? () => unawaited(mainCubit.nextRadio()) : null,
                icon: Icon(
                  Icons.skip_next_rounded,
                  color: hasNext ? colors.gold : colors.textMuted,
                  size: 30,
                ),
                tooltip: 'المحطة التالية',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
