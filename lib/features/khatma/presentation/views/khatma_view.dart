import 'dart:async';

import 'package:flutter/material.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/features/khatma/data/khatma_store.dart';

/// Khatma plan screen: pick a duration, track ajzaa, streak and progress.
class KhatmaView extends StatefulWidget {
  const KhatmaView({super.key});

  @override
  State<KhatmaView> createState() => _KhatmaViewState();
}

class _KhatmaViewState extends State<KhatmaView> {
  KhatmaPlan? _plan;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final plan = await KhatmaStore.load();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _loading = false;
    });
  }

  Future<void> _toggleJuz(int juz) async {
    final plan = _plan;
    if (plan == null) return;
    final completed = Set<int>.from(plan.completedJuz);
    final days = Set<String>.from(plan.readingDays);
    if (completed.contains(juz)) {
      completed.remove(juz);
    } else {
      completed.add(juz);
      days.add(KhatmaPlan.dayKey(DateTime.now()));
    }
    final updated = plan.copyWith(completedJuz: completed, readingDays: days);
    setState(() => _plan = updated);
    await KhatmaStore.save(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const QuranAppBar(title: 'ختمة القرآن'),
      body: SafeArea(
        child: _loading
            ? const LoadingIndicator(message: 'جاري تحميل الختمة...')
            : _plan == null
                ? _buildStart(context)
                : _buildPlan(context, _plan!),
      ),
    );
  }

  Widget _buildStart(BuildContext context) {
    final colors = context.mushafColors;
    return Padding(
      padding: const EdgeInsets.all(MushafSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'اختر مدة الختمة',
            style: MushafTypography.title(color: colors.textPrimary),
          ),
          const SizedBox(height: MushafSpacing.sm),
          Text(
            'هنقسم الأجزاء الثلاثين على المدة اللي تختارها ونتابع تقدمك يوم بيوم.',
            style: MushafTypography.body(color: colors.textMuted),
          ),
          const SizedBox(height: MushafSpacing.lg),
          for (final days in const [7, 14, 30, 60]) ...[
            GoldButton(
              label: 'ختمة في $days يوم',
              onPressed: () async {
                final plan = await KhatmaStore.start(days);
                if (!mounted) return;
                setState(() => _plan = plan);
              },
            ),
            const SizedBox(height: MushafSpacing.sm),
          ],
        ],
      ),
    );
  }

  Widget _buildPlan(BuildContext context, KhatmaPlan plan) {
    final colors = context.mushafColors;
    final percent = (plan.progress * 100).round();
    return ListView(
      padding: const EdgeInsets.all(MushafSpacing.md),
      children: [
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: plan.progress,
                  strokeWidth: 10,
                  color: colors.gold,
                  backgroundColor: colors.border,
                ),
              ),
              Text(
                '$percent%',
                style: MushafTypography.title(color: colors.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: MushafSpacing.md),
        Text(
          plan.isComplete
              ? 'أتممت الختمة، تقبل الله منك'
              : 'الجزء التالي: ${plan.nextJuz} • ورد اليوم: ${plan.juzPerDay} جزء',
          textAlign: TextAlign.center,
          style: MushafTypography.body(color: colors.textPrimary),
        ),
        const SizedBox(height: MushafSpacing.sm),
        Text(
          'أنجزت ${plan.completedJuz.length} من 30 جزء • سلسلة القراءة: ${plan.streak(DateTime.now())} يوم',
          textAlign: TextAlign.center,
          style: MushafTypography.caption(color: colors.textMuted),
        ),
        const SizedBox(height: MushafSpacing.lg),
        Wrap(
          spacing: MushafSpacing.sm,
          runSpacing: MushafSpacing.sm,
          children: [
            for (var juz = 1; juz <= KhatmaPlan.totalJuz; juz++)
              ChoiceChip(
                label: Text('جزء $juz'),
                selected: plan.completedJuz.contains(juz),
                onSelected: (_) => unawaited(_toggleJuz(juz)),
              ),
          ],
        ),
        const SizedBox(height: MushafSpacing.lg),
        TextButton(
          onPressed: () async {
            await KhatmaStore.clear();
            if (!mounted) return;
            setState(() => _plan = null);
          },
          child: const Text('بدء ختمة جديدة'),
        ),
      ],
    );
  }
}
