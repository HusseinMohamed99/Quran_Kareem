part of './../../core/helpers/export_manager/export_manager.dart';

class TafasirScreen extends StatelessWidget {
  const TafasirScreen({super.key, this.cubit});

  /// Optional cubit override for widget tests.
  final MainCubit? cubit;

  Widget _buildBody(BuildContext context, MainState state) {
    final mainCubit = MainCubit.get(context);
    final colors = context.mushafColors;
    final items = mainCubit.soar ?? const <Soar>[];
    final current = mainCubit.currentTafasir;
    final isLoading = state is GetTafasirLoading && items.isEmpty;
    final isError = state is GetTafasirError && items.isEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: const QuranAppBar(
          title: 'التفسير',
          showBack: true,
        ),
        body: SafeArea(
          top: false,
          child: isLoading
              ? const LoadingIndicator()
              : isError
                  ? ErrorState(
                      title: 'تعذّر تحميل التفسير',
                      message: state.error,
                      onRetry: () => unawaited(mainCubit.getTafasir()),
                    )
                  : (items.isEmpty || current == null)
                      ? const EmptyState(
                          title: 'لا توجد ملفات تفسير متاحة حالياً',
                          icon: Icons.headphones_rounded,
                        )
                      : Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(MushafSpacing.md),
                              child: TafasirWidget(
                                tafasirModel: current,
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
                                itemCount: items.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: MushafSpacing.sm),
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  final isSelected =
                                      index == mainCubit.currentIndexTafasir;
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
                                        mainCubit.selectTafasir(index),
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
                                                      mainCubit.isTafasirPlay
                                                  ? Icons.graphic_eq_rounded
                                                  : Icons.headphones_rounded,
                                              color: isSelected
                                                  ? colors.gold
                                                  : colors.textMuted,
                                            ),
                                            const SizedBox(
                                              width: MushafSpacing.md,
                                            ),
                                            Expanded(
                                              child: Text(
                                                item.name ?? '',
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
                                                      mainCubit.isTafasirPlay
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
                                subtitle: 'التفسير الصوتي',
                                isPlaying: mainCubit.isTafasirPlay,
                                onPlayPause: () => unawaited(
                                  mainCubit.clickOnTafasirPlay(),
                                ),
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
