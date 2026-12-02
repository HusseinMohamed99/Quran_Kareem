part of '../../../../core/helpers/export_manager/export_manager.dart';

class AyatListView extends StatelessWidget {
  const AyatListView({
    super.key,
    required this.mainCubit,
    required this.number,
    this.query = '',
  });

  final MainCubit mainCubit;
  final int number;
  final String query;

  @override
  Widget build(BuildContext context) {
    final allAyahs = mainCubit.ayatModel?.data?.surah?[number].ayahs;
    final filteredAyahs = searchAyahs(allAyahs, query);
    // AyahWidget indexes into the FULL ayahs list, so map back to the
    // original indices instead of the filtered positions.
    final indices = filteredAyahs
        .map((ayah) => allAyahs?.indexOf(ayah) ?? -1)
        .where((index) => index >= 0)
        .toList();
    if (query.trim().isNotEmpty && indices.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد آية مطابقة لبحثك',
          style: TextStyle(color: ColorsManager.kWhiteColor),
        ),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.vertical,
      itemBuilder: (context, index) {
        return AyahWidget(
          surahs: mainCubit.ayatModel ?? AyatModel(),
          index: indices[index],
          number: number,
        );
      },
      itemCount: indices.length,
      separatorBuilder: (BuildContext context, int index) {
        return SizedBox(
          height: 10.h,
        );
      },
    );
  }
}
