part of './../../../../core/helpers/export_manager/export_manager.dart';

class QuranListView extends StatelessWidget {
  const QuranListView({
    super.key,
    required this.state,
    required this.mainCubit,
  });

  final MainState state;
  final MainCubit mainCubit;

  @override
  Widget build(BuildContext context) {
    final suwar = mainCubit.surahModel?.suwar;
    final hasSuwar = suwar != null && suwar.isNotEmpty;

    if ((state is GetQuranLoading || state is GetSurahLoading) && !hasSuwar) {
      return const Expanded(child: LoadingIndicator());
    }

    if ((state is GetSurahError || state is GetQuranError) && !hasSuwar) {
      final errorMessage = state is GetSurahError
          ? (state as GetSurahError).error
          : (state as GetQuranError).error;
      return Expanded(
        child: ErrorState(
          title: 'تعذّر تحميل السور',
          message: errorMessage,
          onRetry: () {
            unawaited(mainCubit.getSurahEN());
            unawaited(mainCubit.getQuran());
          },
        ),
      );
    }

    final hasQuery = mainCubit.surahQuery.trim().isNotEmpty;
    final indices = hasQuery
        ? mainCubit.filteredSurahIndices
        : List<int>.generate(suwar?.length ?? 0, (index) => index);

    if (hasQuery && indices.isEmpty) {
      return const Expanded(
        child: EmptyState(
          title: 'لا توجد سورة مطابقة لبحثك',
          subtitle: 'جرّب البحث باسم السورة أو رقمها',
        ),
      );
    }

    return Expanded(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          MushafSpacing.md,
          MushafSpacing.sm,
          MushafSpacing.md,
          MushafSpacing.lg,
        ),
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final number = indices[index];
          return SurahWidget(
            surahModel: mainCubit.surahModel ?? SurahModel(),
            number: number,
            surahs: mainCubit.ayatModel ?? AyatModel(),
            onTap: () {
              navigateTo(
                context,
                AyatScreen(
                  surahs: mainCubit.ayatModel ?? AyatModel(),
                  number: number,
                ),
              );
            },
          );
        },
        separatorBuilder: (context, index) =>
            const SizedBox(height: MushafSpacing.sm),
        itemCount: indices.length,
      ),
    );
  }
}
