import 'package:flutter/material.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/features/tafsir/data/tafsir_service.dart';

/// Bottom sheet showing the written tafsir (التفسير الميسر) of one ayah.
Future<void> showTafsirSheet(
  BuildContext context, {
  required int surahNumber,
  required int ayahNumber,
  required String surahName,
  required String ayahText,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      final colors = context.mushafColors;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MushafSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تفسير $surahName • الآية $ayahNumber',
                style: MushafTypography.title(color: colors.textPrimary),
              ),
              const SizedBox(height: MushafSpacing.sm),
              Text(
                ayahText,
                style: MushafTypography.quran(color: colors.gold, fontSize: 20),
              ),
              const SizedBox(height: MushafSpacing.md),
              FutureBuilder<String?>(
                future: TafsirService.fetchTafsir(surahNumber, ayahNumber),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingIndicator(message: 'جاري تحميل التفسير...');
                  }
                  final text = snapshot.data;
                  if (text == null) {
                    return const EmptyState(
                      title: 'تعذّر تحميل التفسير',
                      subtitle: 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى',
                    );
                  }
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        text,
                        style: MushafTypography.body(
                          color: colors.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: MushafSpacing.md),
              Text(
                'المصدر: التفسير الميسر',
                style: MushafTypography.caption(color: colors.textMuted),
              ),
            ],
          ),
        ),
      );
    },
  );
}
