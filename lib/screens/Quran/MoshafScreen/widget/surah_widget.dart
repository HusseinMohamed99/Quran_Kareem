part of '../../../../core/helpers/export_manager/export_manager.dart';

class SurahWidget extends StatelessWidget {
  const SurahWidget({
    super.key,
    required this.surahModel,
    required this.number,
    required this.surahs,
    this.onTap,
  });

  final SurahModel surahModel;
  final int number;
  final AyatModel surahs;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final suwarList = surahModel.suwar;
    final surah = (suwarList != null && number < suwarList.length)
        ? suwarList[number]
        : null;
    final ayatSurahs = surahs.data?.surah;
    final ayatSurah = (ayatSurahs != null && number < ayatSurahs.length)
        ? ayatSurahs[number]
        : null;

    return SurahRow(
      number: surah?.id ?? (number + 1),
      arabicName: ayatSurah?.name ?? surah?.name ?? '',
      englishName: surah?.name ?? ayatSurah?.englishName ?? '',
      revelationType: surah?.makkia?.toString() == '0' ? 'Medinian' : 'Meccan',
      ayahCount: ayatSurah?.ayahs?.length,
      onTap: onTap,
    );
  }
}
