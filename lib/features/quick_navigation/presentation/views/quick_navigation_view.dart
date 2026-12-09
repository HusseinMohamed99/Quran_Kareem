import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/features/quick_navigation/data/juz_starts.dart';
import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/shared/reading/reading_store.dart';

/// Jump straight to a juz, or to a surah + ayah by number.
class QuickNavigationView extends StatefulWidget {
  const QuickNavigationView({super.key});

  @override
  State<QuickNavigationView> createState() => _QuickNavigationViewState();
}

class _QuickNavigationViewState extends State<QuickNavigationView> {
  final TextEditingController _surahController = TextEditingController();
  final TextEditingController _ayahController = TextEditingController();

  @override
  void dispose() {
    _surahController.dispose();
    _ayahController.dispose();
    super.dispose();
  }

  void _open(int surahNumber, int ayahNumber) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AyatScreen(
          surahs: AyatModel(),
          number: surahNumber - 1,
          initialAyahNumber: ayahNumber,
        ),
      ),
    );
  }

  void _goToSurahAyah() {
    final surah = int.tryParse(_surahController.text.trim());
    final ayah = int.tryParse(_ayahController.text.trim()) ?? 1;
    if (surah == null || surah < 1 || surah > 114 || ayah < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل رقم سورة من ١ إلى ١١٤ ورقم آية صحيح')),
      );
      return;
    }
    _open(surah, ayah);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const QuranAppBar(title: 'التنقل السريع', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(MushafSpacing.md),
        children: [
          Text(
            'اذهب إلى سورة وآية',
            style: MushafTypography.title(color: colors.textPrimary),
          ),
          const SizedBox(height: MushafSpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _surahController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'رقم السورة',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: MushafSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _ayahController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'رقم الآية',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: MushafSpacing.sm),
              GoldButton(label: 'اذهب', onPressed: _goToSurahAyah),
            ],
          ),
          const SizedBox(height: MushafSpacing.lg),
          Text(
            'الأجزاء',
            style: MushafTypography.title(color: colors.textPrimary),
          ),
          const SizedBox(height: MushafSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: MushafSpacing.sm,
              mainAxisSpacing: MushafSpacing.sm,
              childAspectRatio: 1.4,
            ),
            itemCount: juzStarts.length,
            itemBuilder: (context, index) {
              final start = juzStarts[index];
              return Material(
                color: colors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: MushafRadius.borderMd,
                  side: BorderSide(
                    color: colors.gold.withValues(alpha: 0.35),
                  ),
                ),
                child: InkWell(
                  borderRadius: MushafRadius.borderMd,
                  onTap: () => _open(start.surah, start.ayah),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'الجزء ${start.juz}',
                        style: MushafTypography.title(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        '${ReadingStore.surahName(start.surah)} • ${start.ayah}',
                        style: MushafTypography.caption(color: colors.gold),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
