import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/shared/cubit/cubit/main_state.dart';
import 'package:moshaf_app/shared/quran_search.dart';

/// Full-Quran ayah text search. Tapping a result opens that surah at the ayah
/// through [onOpenAyah] (surah index + ayah number), supplied by Home so this
/// feature stays decoupled from the reading screen.
class QuranSearchView extends StatefulWidget {
  const QuranSearchView({super.key, required this.onOpenAyah});

  final void Function(int surahIndex, int ayahNumber) onOpenAyah;

  @override
  State<QuranSearchView> createState() => _QuranSearchViewState();
}

class _QuranSearchViewState extends State<QuranSearchView> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return BlocProvider(
      create: (_) => MainCubit()..getQuran(),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: const QuranAppBar(title: 'البحث في القرآن'),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(MushafSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SearchField(
                  controller: _controller,
                  hintText: 'ابحث عن كلمة أو جزء من آية',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: MushafSpacing.md),
                Expanded(child: _buildResults(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final colors = context.mushafColors;
    return BlocBuilder<MainCubit, MainState>(
      builder: (context, state) {
        final cubit = MainCubit.get(context);
        final loaded = cubit.ayatModel?.data?.surah?.isNotEmpty == true;
        if (!loaded) {
          if (state is GetQuranError) {
            return ErrorState(
              message: 'تعذّر تحميل المصحف للبحث',
              onRetry: () => unawaited(cubit.getQuran()),
            );
          }
          return const LoadingIndicator(subtitle: 'جاري تجهيز البحث...');
        }
        if (_query.trim().length < 2) {
          return const EmptyState(
            title: 'ابحث في آيات القرآن كله',
            subtitle: 'اكتب كلمتين أو أكثر من الآية وستظهر النتائج هنا',
          );
        }
        final results = searchWholeQuran(cubit.ayatModel, _query);
        if (results.isEmpty) {
          return const EmptyState(
            title: 'لا توجد نتائج',
            subtitle: 'جرّب كلمة أخرى أو جزءًا أقصر من الآية',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'عدد النتائج: ${results.length}',
              style: MushafTypography.caption(color: colors.textMuted),
            ),
            const SizedBox(height: MushafSpacing.sm),
            Expanded(
              child: ListView.separated(
                itemCount: results.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: MushafSpacing.sm),
                itemBuilder: (context, index) {
                  final result = results[index];
                  return Material(
                    color: colors.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: MushafRadius.borderMd,
                      side: BorderSide(color: colors.border),
                    ),
                    child: InkWell(
                      borderRadius: MushafRadius.borderMd,
                      onTap: () => widget.onOpenAyah(
                        result.surahIndex,
                        result.ayah.numberInSurah ?? 1,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(MushafSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${result.surahName} • الآية ${result.ayah.numberInSurah ?? ''}',
                              style:
                                  MushafTypography.caption(color: colors.gold),
                            ),
                            const SizedBox(height: MushafSpacing.sm),
                            Text(
                              result.ayah.text ?? '',
                              style: MushafTypography.quran(
                                color: colors.textPrimary,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
