import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/shared/settings/settings_cubit.dart';
import 'package:moshaf_app/shared/settings/settings_store.dart';
import 'package:moshaf_app/shared/share/share_texts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.cubit,
    this.packageInfo,
    this.onShareApp,
  });

  /// Optional cubit override for widget tests.
  final SettingsCubit? cubit;

  /// Optional PackageInfo override for widget tests.
  final PackageInfo? packageInfo;

  /// Optional share callback override for widget tests.
  final Future<void> Function(String text)? onShareApp;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  PackageInfo? _packageInfo;
  SettingsCubit? _ownedCubit;

  @override
  void initState() {
    super.initState();
    if (widget.packageInfo != null) {
      _packageInfo = widget.packageInfo;
    } else {
      unawaited(_loadPackageInfo());
    }
  }

  @override
  void dispose() {
    unawaited(_ownedCubit?.close());
    super.dispose();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _packageInfo = info);
    } catch (_) {
      // Headless tests without PackageInfo plugin channel use fallback text.
    }
  }

  SettingsCubit _resolveCubit(BuildContext context) {
    if (widget.cubit != null) return widget.cubit!;
    try {
      return BlocProvider.of<SettingsCubit>(context);
    } catch (_) {
      return _ownedCubit ??= SettingsCubit()..load();
    }
  }

  Future<void> _shareApp() async {
    final packageName = _packageInfo?.packageName ?? 'com.hsmsoftware.qurankareem';
    final text = ShareTexts.formatApp(packageName);
    if (widget.onShareApp != null) {
      await widget.onShareApp!(text);
      return;
    }
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _resolveCubit(context);

    return BlocBuilder<SettingsCubit, SettingsState>(
      bloc: cubit,
      builder: (context, state) {
        final colors = context.mushafColors;
        final appName = _packageInfo?.appName.isNotEmpty == true
            ? _packageInfo!.appName
            : 'Quran Kareem';
        final versionLabel = _packageInfo != null
            ? '${_packageInfo!.version} (${_packageInfo!.buildNumber})'
            : '2.0.1';

        return Scaffold(
          backgroundColor: colors.background,
          appBar: const QuranAppBar(
            title: 'الإعدادات',
            showBack: true,
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(MushafSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionCard(
                    title: 'المظهر',
                    subtitle: 'اختر وضع العرض المفضل',
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_rounded),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_rounded),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto_rounded),
                        ),
                      ],
                      selected: {state.themeMode},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          unawaited(cubit.setThemeMode(selection.first));
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: MushafSpacing.md),
                  _SectionCard(
                    title: 'حجم خط القرآن',
                    subtitle: 'التحكم في حجم نص الآيات',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MushafSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.gold.withValues(alpha: 0.16),
                        borderRadius: MushafRadius.borderSm,
                      ),
                      child: Text(
                        '${state.quranTextSize.round()} sp',
                        style: MushafTypography.caption(color: colors.gold),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Slider(
                          min: SettingsStore.minQuranTextSize,
                          max: SettingsStore.maxQuranTextSize,
                          divisions: 18,
                          value: state.quranTextSize,
                          activeColor: colors.gold,
                          inactiveColor: colors.border,
                          onChanged: (value) =>
                              unawaited(cubit.setQuranTextSize(value)),
                        ),
                        const SizedBox(height: MushafSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(MushafSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: MushafRadius.borderMd,
                            border: Border.all(color: colors.border),
                          ),
                          child: Text(
                            'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: MushafTypography.quran(
                              color: colors.textPrimary,
                              fontSize: state.quranTextSize,
                              height: 1.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: MushafSpacing.md),
                  _SectionCard(
                    title: 'حول التطبيق',
                    subtitle: 'Quran Kareem — مصحف نور',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'اسم التطبيق',
                              style: MushafTypography.body(
                                color: colors.textMuted,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: MushafSpacing.sm),
                            Flexible(
                              child: Text(
                                appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: MushafTypography.body(
                                  color: colors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: MushafSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'الإصدار',
                              style: MushafTypography.body(
                                color: colors.textMuted,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: MushafSpacing.sm),
                            Flexible(
                              child: Text(
                                versionLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: MushafTypography.body(
                                  color: colors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: MushafSpacing.md),
                        GoldButton(
                          label: 'مشاركة التطبيق',
                          icon: Icons.share_rounded,
                          expanded: true,
                          onPressed: () => unawaited(_shareApp()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;

    return Container(
      padding: const EdgeInsets.all(MushafSpacing.md),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: MushafRadius.borderLg,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: MushafTypography.title(color: colors.textPrimary),
                    ),
                    Text(
                      subtitle,
                      style: MushafTypography.caption(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: MushafSpacing.md),
          child,
        ],
      ),
    );
  }
}
