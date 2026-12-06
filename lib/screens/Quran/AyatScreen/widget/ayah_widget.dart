part of '../../../../core/helpers/export_manager/export_manager.dart';

class AyahWidget extends StatelessWidget {
  const AyahWidget({
    super.key,
    required this.mainCubit,
    required this.surahs,
    required this.index,
    required this.number,
    this.quranTextSize = SettingsStore.defaultQuranTextSize,
    this.onBeforePlay,
  });

  final MainCubit mainCubit;
  final AyatModel surahs;
  final int index;
  final int number;
  final double quranTextSize;
  final VoidCallback? onBeforePlay;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final surah = surahs.data?.surah?[number];
    final ayah = surah?.ayahs?[index];
    final surahNumber = surah?.number ?? (number + 1);
    final ayahNumber = ayah?.numberInSurah ?? (index + 1);
    final surahName = surah?.name ?? '';
    final isBookmarked = mainCubit.isBookmarked(surahNumber, ayahNumber);
    final isPlaying = mainCubit.isAyahPlaying(surahNumber, ayahNumber);

    return AyahCard(
      ayahNumber: ayahNumber,
      text: ayah?.text ?? '',
      fontSize: quranTextSize,
      isPlaying: isPlaying,
      onPlayTap: () {
        onBeforePlay?.call();
        unawaited(ReadingStore.saveLastRead(surahNumber, ayahNumber));
        unawaited(
          mainCubit.toggleAyahAudio(
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            audioUrl: ayah?.audio ?? '',
          ),
        );
      },
      onShareTap: () async {
        await SharePlus.instance.share(
          ShareParams(
            text:
                '﴿${ayah?.text ?? ''}﴾ — سورة $surahName، الآية ${ayah?.numberInSurah ?? ''} — من تطبيق قرآن كريم',
          ),
        );
      },
      extraActions: [
        IconButton(
          onPressed: () {
            unawaited(ReadingStore.saveLastRead(surahNumber, ayahNumber));
            unawaited(mainCubit.toggleBookmark(surahNumber, ayahNumber));
          },
          icon: Icon(
            isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            color: isBookmarked ? colors.gold : colors.textMuted,
          ),
          tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
        ),
      ],
    );
  }
}
