part of './../../../../core/helpers/export_manager/export_manager.dart';

class QuranListView extends StatelessWidget {
  const QuranListView(
      {super.key, required this.state, required this.mainCubit});
  final MainState state;
  final MainCubit mainCubit;
  @override
  Widget build(BuildContext context) {
    if (state is GetQuranLoading || state is GetSurahLoading) {
      return const AdaptiveIndicator();
    } else {
      final hasQuery = mainCubit.surahQuery.trim().isNotEmpty;
      final indices = hasQuery
          ? mainCubit.filteredSurahIndices
          : List<int>.generate(
              mainCubit.surahModel?.suwar?.length ?? 0,
              (index) => index,
            );
      if (hasQuery && indices.isEmpty) {
        return const Expanded(
          child: Center(
            child: Text(
              'لا توجد سورة مطابقة لبحثك',
              style: TextStyle(color: ColorsManager.kWhiteColor),
            ),
          ),
        );
      }
      return Expanded(
        child: ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            final number = indices[index];
            return GestureDetector(
              onTap: () {
                navigateTo(
                  context,
                  AyatScreen(
                    surahs: mainCubit.ayatModel ?? AyatModel(),
                    number: number,
                  ),
                );
              },
              child: SurahWidget(
                surahModel: mainCubit.surahModel ?? SurahModel(),
                number: number,
                surahs: mainCubit.ayatModel ?? AyatModel(),
              ),
            );
          },
          separatorBuilder: (context, index) =>
              const Divider(color: ColorsManager.kWhiteColor),
          itemCount: indices.length,
        ),
      );
    }
  }
}
