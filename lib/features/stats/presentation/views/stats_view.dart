import 'package:flutter/material.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/features/backup/data/backup_service.dart';
import 'package:moshaf_app/features/khatma/data/khatma_store.dart';
import 'package:share_plus/share_plus.dart';
import 'package:moshaf_app/features/offline/data/offline_audio_service.dart';
import 'package:moshaf_app/shared/reading/reading_store.dart';

/// Reading stats from data the app already stores locally.
class StatsView extends StatelessWidget {
  const StatsView({super.key});

  Future<_Stats> _load() async {
    final bookmarks = await ReadingStore.loadBookmarks();
    final lastRead = await ReadingStore.loadLastRead();
    final khatma = await KhatmaStore.load();
    final downloadedBytes = await OfflineAudioService.totalDownloadedBytes();
    return _Stats(
      bookmarks: bookmarks.length,
      lastRead: lastRead,
      khatma: khatma,
      downloadedBytes: downloadedBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const QuranAppBar(title: 'إحصائياتي', showBack: true),
      body: FutureBuilder<_Stats>(
        future: _load(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingIndicator();
          final stats = snapshot.data!;
          final khatma = stats.khatma;
          return ListView(
            padding: const EdgeInsets.all(MushafSpacing.md),
            children: [
              _StatCard(
                icon: Icons.bookmark_rounded,
                title: 'آيات محفوظة',
                value: '${stats.bookmarks}',
              ),
              _StatCard(
                icon: Icons.menu_book_rounded,
                title: 'آخر موضع قراءة',
                value: stats.lastRead == null
                    ? 'لا يوجد بعد'
                    : '${stats.lastRead!.surahName} • الآية ${stats.lastRead!.ayah}',
              ),
              _StatCard(
                icon: Icons.track_changes_rounded,
                title: 'تقدم الختمة',
                value: khatma == null
                    ? 'لا توجد ختمة نشطة'
                    : '${(khatma.progress * 100).round()}٪ • ${khatma.completedJuz.length} من ٣٠ جزءًا',
              ),
              _StatCard(
                icon: Icons.local_fire_department_rounded,
                title: 'سلسلة أيام القراءة',
                value: khatma == null ? '٠ يوم' : '${khatma.streak} يوم',
              ),
              GoldButton(
                label: 'نسخ احتياطي: تصدير بياناتي',
                icon: Icons.upload_rounded,
                expanded: true,
                onPressed: () async {
                  final backup = await BackupService.exportBackup();
                  await SharePlus.instance.share(
                    ShareParams(text: backup),
                  );
                },
              ),
              const SizedBox(height: MushafSpacing.md),
              GoldButton(
                label: 'استعادة نسخة احتياطية',
                icon: Icons.download_rounded,
                expanded: true,
                onPressed: () {
                  final controller = TextEditingController();
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('الصق النسخة الاحتياطية'),
                      content: TextField(
                        controller: controller,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('إلغاء'),
                        ),
                        TextButton(
                          onPressed: () async {
                            final ok = await BackupService.importBackup(
                              controller.text.trim(),
                            );
                            if (!dialogContext.mounted) return;
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'تمت الاستعادة، أعد تشغيل التطبيق'
                                      : 'نسخة غير صالحة',
                                ),
                              ),
                            );
                          },
                          child: const Text('استعادة'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: MushafSpacing.md),
              _StatCard(
                icon: Icons.download_done_rounded,
                title: 'صوت محمل للاستماع دون إنترنت',
                value: OfflineAudioService.formatBytes(stats.downloadedBytes),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stats {
  const _Stats({
    required this.bookmarks,
    required this.lastRead,
    required this.khatma,
    required this.downloadedBytes,
  });

  final int bookmarks;
  final ReadingPosition? lastRead;
  final KhatmaPlan? khatma;
  final int downloadedBytes;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return Container(
      margin: const EdgeInsets.only(bottom: MushafSpacing.md),
      padding: const EdgeInsets.all(MushafSpacing.md),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: MushafRadius.borderLg,
        border: Border.all(color: colors.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.gold, size: 28),
          const SizedBox(width: MushafSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: MushafTypography.caption(color: colors.textMuted),
                ),
                Text(
                  value,
                  style: MushafTypography.title(color: colors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
