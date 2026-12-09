import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/features/ayah_of_the_day/data/ayah_of_the_day.dart';
import 'package:moshaf_app/shared/cubit/cubit/main_state.dart';
import 'package:home_widget/home_widget.dart';
import 'package:share_plus/share_plus.dart';

/// Home card with today's ayah, tap to open it, share as text.
class AyahOfTheDayCard extends StatelessWidget {
  const AyahOfTheDayCard({super.key, required this.onOpenAyah});

  final void Function(int surahIndex, int ayahNumber) onOpenAyah;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return BlocProvider(
      create: (_) => MainCubit()..getQuran(),
      child: BlocBuilder<MainCubit, MainState>(
        builder: (context, state) {
          final result =
              ayahOfTheDay(MainCubit.get(context).ayatModel, DateTime.now());
          if (result == null) return const SizedBox.shrink();
          // Keep the home-screen widget in sync with today's ayah.
          HomeWidget.saveWidgetData<String>(
            'ayah_text',
            result.ayah.text ?? '',
          );
          HomeWidget.saveWidgetData<String>(
            'ayah_ref',
            '${result.surahName} • الآية ${result.ayah.numberInSurah ?? ''}',
          );
          HomeWidget.updateWidget(
            androidName: 'AyahWidgetProvider',
            iOSName: 'AyahWidget',
          );
          return Material(
            color: colors.card,
            shape: RoundedRectangleBorder(
              borderRadius: MushafRadius.borderLg,
              side: BorderSide(color: colors.gold.withValues(alpha: 0.6)),
            ),
            child: InkWell(
              borderRadius: MushafRadius.borderLg,
              onTap: () => onOpenAyah(
                result.surahIndex,
                result.ayah.numberInSurah ?? 1,
              ),
              child: Padding(
                padding: const EdgeInsets.all(MushafSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wb_sunny_rounded, color: colors.gold),
                        const SizedBox(width: MushafSpacing.sm),
                        Text(
                          'آية اليوم',
                          style: MushafTypography.title(
                            color: colors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: Icon(
                            Icons.share_rounded,
                            color: colors.textMuted,
                          ),
                          tooltip: 'مشاركة آية اليوم',
                          onPressed: () {
                            SharePlus.instance.share(
                              ShareParams(
                                text:
                                    '﴿${result.ayah.text ?? ''}﴾ — ${result.surahName}، الآية ${result.ayah.numberInSurah ?? ''} — من تطبيق قرآن كريم',
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: MushafSpacing.sm),
                    Text(
                      result.ayah.text ?? '',
                      style: MushafTypography.quran(
                        color: colors.textPrimary,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: MushafSpacing.sm),
                    Text(
                      '${result.surahName} • الآية ${result.ayah.numberInSurah ?? ''}',
                      style: MushafTypography.caption(color: colors.gold),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
