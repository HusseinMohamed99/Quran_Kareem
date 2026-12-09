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
    final meta = mainCubit.metaFor(surahNumber, ayahNumber);
    const bookmarkColors = <Color>[
      Color(0xFFD4A94E),
      Color(0xFF1E7A5A),
      Color(0xFF3B82F6),
      Color(0xFFEF4444),
      Color(0xFF8B5CF6),
    ];
    final isPlaying = mainCubit.isAyahPlaying(surahNumber, ayahNumber);

    return AyahCard(
      ayahNumber: ayahNumber,
      text: ayah?.text ?? '',
      fontSize: widget.quranTextSize,
      hideText: widget.hideText && !_revealed,
      accentColor: isBookmarked && meta != null
          ? bookmarkColors[meta.colorIndex % bookmarkColors.length]
          : null,
      note: meta?.note,
      onTextTap: () => setState(() => _revealed = !_revealed),
      isPlaying: isPlaying,
      onPlayTap: () {
        widget.onBeforePlay?.call();
        unawaited(ReadingStore.saveLastRead(surahNumber, ayahNumber));
        unawaited(
          mainCubit.toggleAyahAudio(
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            audioUrl: mainCubit.ayahAudioUrlFor(ayah?.audio ?? ''),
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
        IconButton(
          onPressed: () {
            unawaited(
              showShareAyahImageSheet(
                context,
                ayahText: ayah?.text ?? '',
                surahName: surahName,
                ayahNumber: ayahNumber,
              ),
            );
          },
          icon: Icon(Icons.image_rounded, color: colors.textMuted),
          tooltip: 'مشاركة الآية كصورة',
        ),
        IconButton(
          onPressed: () {
            unawaited(
              showModalBottomSheet<void>(
                context: context,
                builder: (sheetContext) {
                  final controller =
                      TextEditingController(text: meta?.note ?? '');
                  var selected = meta?.colorIndex ?? 0;
                  return StatefulBuilder(
                    builder: (context, setSheetState) => Padding(
                      padding: const EdgeInsets.all(MushafSpacing.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'لون العلامة وملاحظة',
                            style: MushafTypography.title(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: MushafSpacing.md),
                          Row(
                            children: [
                              for (var i = 0;
                                  i < bookmarkColors.length;
                                  i++)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: MushafSpacing.sm,
                                  ),
                                  child: InkWell(
                                    onTap: () =>
                                        setSheetState(() => selected = i),
                                    child: CircleAvatar(
                                      backgroundColor: bookmarkColors[i],
                                      child: selected == i
                                          ? const Icon(
                                              Icons.check_rounded,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: MushafSpacing.md),
                          TextField(
                            controller: controller,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'ملاحظتي على الآية',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: MushafSpacing.md),
                          GoldButton(
                            label: 'حفظ',
                            expanded: true,
                            onPressed: () {
                              if (!isBookmarked) {
                                unawaited(
                                  mainCubit.toggleBookmark(
                                    surahNumber,
                                    ayahNumber,
                                  ),
                                );
                              }
                              unawaited(
                                mainCubit.setBookmarkMeta(
                                  surahNumber,
                                  ayahNumber,
                                  BookmarkMeta(
                                    colorIndex: selected,
                                    note: controller.text.trim(),
                                  ),
                                ),
                              );
                              Navigator.of(sheetContext).pop();
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
          icon: Icon(Icons.palette_rounded, color: colors.textMuted),
          tooltip: 'لون العلامة وملاحظة',
        ),
      ],
    );
  }
}
