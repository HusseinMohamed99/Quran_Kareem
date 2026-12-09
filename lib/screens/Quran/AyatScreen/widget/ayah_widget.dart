part of '../../../../core/helpers/export_manager/export_manager.dart';

class AyahWidget extends StatefulWidget {
  const AyahWidget({
    super.key,
    required this.mainCubit,
    required this.surahs,
    required this.index,
    required this.number,
    this.quranTextSize = SettingsStore.defaultQuranTextSize,
    this.onBeforePlay,
    this.hideText = false,
  });

  final MainCubit mainCubit;
  final AyatModel surahs;
  final int index;
  final int number;
  final double quranTextSize;
  final VoidCallback? onBeforePlay;
  final bool hideText;

  @override
  State<AyahWidget> createState() => _AyahWidgetState();
}

class _AyahWidgetState extends State<AyahWidget> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final mainCubit = widget.mainCubit;
    final surah = widget.surahs.data?.surah?[widget.number];
    final ayah = surah?.ayahs?[widget.index];
    final surahNumber = surah?.number ?? (widget.number + 1);
    final ayahNumber = ayah?.numberInSurah ?? (widget.index + 1);
    final surahName = surah?.name ?? '';
    final isBookmarked = mainCubit.isBookmarked(surahNumber, ayahNumber);
    final isPlaying = mainCubit.isAyahPlaying(surahNumber, ayahNumber);

    return AyahCard(
      ayahNumber: ayahNumber,
      text: ayah?.text ?? '',
      fontSize: widget.quranTextSize,
      hideText: widget.hideText && !_revealed,
      onTextTap: () => setState(() => _revealed = !_revealed),
      isPlaying: isPlaying,
      onPlayTap: () {
        widget.onBeforePlay?.call();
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
            unawaited(
              showTafsirSheet(
                context,
                surahNumber: surahNumber,
                ayahNumber: ayahNumber,
                surahName: surahName,
                ayahText: ayah?.text ?? '',
              ),
            );
          },
          icon: Icon(Icons.menu_book_rounded, color: colors.textMuted),
          tooltip: 'التفسير',
        ),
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
          tooltip: isBookmarked ? 'إزالة العلامة' : 'حفظ علامة',
        ),
      ],
    );
  }
}
