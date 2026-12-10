import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/shared/cubit/cubit/main_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mushaf page mode: swipe through the 604 Madani mushaf pages,
/// continuous ayah text with page and juz headers.
class MushafPagesView extends StatefulWidget {
  const MushafPagesView({super.key, this.initialPage = 1});

  final int initialPage;

  @override
  State<MushafPagesView> createState() => _MushafPagesViewState();
}

class _MushafPagesViewState extends State<MushafPagesView> {
  late final PageController _controller;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, 604);
    _controller = PageController(initialPage: _currentPage - 1);
    _restoreLastPage();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _restoreLastPage() async {
    if (widget.initialPage != 1) return;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt('mushaf_last_page');
    if (saved != null && saved > 1 && saved <= 604 && mounted) {
      _controller.jumpToPage(saved - 1);
    }
  }

  Future<void> _saveLastPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mushaf_last_page', page);
  }

  Map<int, List<(String, Ayahs)>> _groupByPage(AyatModel model) {
    final pages = <int, List<(String, Ayahs)>>{};
    for (final surah in model.data?.surah ?? const <Surahs>[]) {
      for (final ayah in surah.ayahs ?? const <Ayahs>[]) {
        final page = ayah.page ?? 1;
        pages.putIfAbsent(page, () => []).add((surah.name ?? '', ayah));
      }
    }
    return pages;
  }

  Future<void> _goToPage() async {
    final controller = TextEditingController();
    final page = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('اذهب إلى صفحة'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'رقم الصفحة من ١ إلى ٦٠٤',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext)
                .pop(int.tryParse(controller.text.trim())),
            child: const Text('اذهب'),
          ),
        ],
      ),
    );
    if (page != null && page >= 1 && page <= 604) {
      await _controller.animateToPage(
        page - 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: QuranAppBar(
        title: 'المصحف • صفحة $_currentPage',
        showBack: true,
        actions: [
          IconButton(
            icon: Icon(Icons.find_in_page_rounded, color: colors.gold),
            tooltip: 'اذهب إلى صفحة',
            onPressed: _goToPage,
          ),
        ],
      ),
      body: BlocProvider(
        create: (_) => MainCubit()..getQuran(),
        child: BlocBuilder<MainCubit, MainState>(
          builder: (context, state) {
            final model = MainCubit.get(context).ayatModel;
            if (model?.data?.surah?.isNotEmpty != true) {
              if (state is GetQuranError) {
                return ErrorState(
                  title: 'تعذّر تحميل المصحف',
                  message: state.error,
                  onRetry: () => MainCubit.get(context).getQuran(),
                );
              }
              return const LoadingIndicator();
            }
            final pages = _groupByPage(model!);
            return PageView.builder(
              controller: _controller,
              reverse: true,
              itemCount: 604,
              onPageChanged: (index) {
                setState(() => _currentPage = index + 1);
                _saveLastPage(index + 1);
              },
              itemBuilder: (context, index) {
                final pageNumber = index + 1;
                final ayahs = pages[pageNumber] ?? const [];
                final juz = ayahs.isEmpty ? null : ayahs.first.$2.juz;
                return Container(
                  margin: const EdgeInsets.all(MushafSpacing.md),
                  padding: const EdgeInsets.all(MushafSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: MushafRadius.borderXl,
                    border: Border.all(
                      color: colors.gold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            juz == null ? '' : 'الجزء $juz',
                            style:
                                MushafTypography.caption(color: colors.gold),
                          ),
                          Text(
                            ayahs.isEmpty ? '' : ayahs.first.$1,
                            style:
                                MushafTypography.caption(color: colors.gold),
                          ),
                        ],
                      ),
                      const Divider(),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                for (final entry in ayahs) ...[
                                  TextSpan(text: '${entry.$2.text ?? ''} '),
                                  TextSpan(
                                    text: '﴿${entry.$2.numberInSurah}﴾ ',
                                    style: TextStyle(color: colors.gold),
                                  ),
                                ],
                              ],
                            ),
                            textAlign: TextAlign.justify,
                            style: MushafTypography.quran(
                              color: colors.textPrimary,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                      const Divider(),
                      Text(
                        '$pageNumber',
                        style: MushafTypography.caption(color: colors.gold),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
