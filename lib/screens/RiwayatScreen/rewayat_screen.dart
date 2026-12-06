part of './../../core/helpers/export_manager/export_manager.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key, this.cubit});

  /// Optional cubit override for widget tests.
  final MainCubit? cubit;

  void _showRiwayaDetails(BuildContext context, Riwayat riwaya) {
    final colors = context.mushafColors;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(MushafRadius.xl),
          ),
        ),
        builder: (sheetContext) {
          final sheetColors = sheetContext.mushafColors;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(MushafSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: sheetColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: MushafSpacing.md),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: sheetColors.emerald.withValues(alpha: 0.14),
                          borderRadius: MushafRadius.borderSm,
                          border: Border.all(color: sheetColors.gold),
                        ),
                        child: Text(
                          (riwaya.id ?? '-').toString(),
                          style: MushafTypography.body(
                            color: sheetColors.gold,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: MushafSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'معرّف الرواية: ${riwaya.id ?? '-'}',
                              style: MushafTypography.caption(
                                color: sheetColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              riwaya.name ?? '',
                              style: MushafTypography.title(
                                color: sheetColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MushafSpacing.md),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, MainState state) {
    final mainCubit = MainCubit.get(context);
    final colors = context.mushafColors;
    final items = mainCubit.riwayatModel?.riwayat ?? const <Riwayat>[];
    final isLoading = state is GetRiwayatLoading && items.isEmpty;
    final isError = state is GetRiwayatError && items.isEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: const QuranAppBar(
          title: 'الروايات',
          showBack: true,
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MushafSpacing.md,
                  MushafSpacing.md,
                  MushafSpacing.md,
                  MushafSpacing.sm,
                ),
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
                        height: 84,
                      ),
                      const SizedBox(height: MushafSpacing.sm),
                      Text(
                        'اضغط على أي رواية لعرض تفاصيلها',
                        style: MushafTypography.caption(
                          color: colors.textMuted,
                        ),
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
                    title: 'تعذّر تحميل الروايات',
                    message: state.error,
                    onRetry: () => unawaited(mainCubit.getRiwayat()),
                  ),
                )
              else if (items.isEmpty)
                const Expanded(
                  child: EmptyState(
                    title: 'لا توجد روايات متاحة حالياً',
                    icon: Icons.auto_stories_rounded,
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
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final riwaya = items[index];
                      return RiwayatWidget(
                        riwayatModel: mainCubit.riwayatModel!,
                        index: index,
                        onTap: () => _showRiwayaDetails(context, riwaya),
                      );
                    },
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: MushafSpacing.sm),
                    itemCount: items.length,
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

    if (cubit != null) {
      return BlocProvider<MainCubit>.value(
        value: cubit!,
        child: builder,
      );
    }

    MainCubit? existingCubit;
    try {
      existingCubit = BlocProvider.of<MainCubit>(context);
    } catch (_) {
      existingCubit = null;
    }
    if (existingCubit != null) {
      return builder;
    }

    return BlocProvider(
      create: (context) => MainCubit()..getRiwayat(),
      child: builder,
    );
  }
}
