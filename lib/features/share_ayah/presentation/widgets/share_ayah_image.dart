import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:share_plus/share_plus.dart';

/// Shows a designed ayah card and shares it as a PNG image.
/// Uses Flutter's built-in RepaintBoundary capture — no extra package.
Future<void> showShareAyahImageSheet(
  BuildContext context, {
  required String ayahText,
  required String surahName,
  required int ayahNumber,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _ShareAyahImageSheet(
      ayahText: ayahText,
      surahName: surahName,
      ayahNumber: ayahNumber,
    ),
  );
}

class _ShareAyahImageSheet extends StatefulWidget {
  const _ShareAyahImageSheet({
    required this.ayahText,
    required this.surahName,
    required this.ayahNumber,
  });

  final String ayahText;
  final String surahName;
  final int ayahNumber;

  @override
  State<_ShareAyahImageSheet> createState() => _ShareAyahImageSheetState();
}

class _ShareAyahImageSheetState extends State<_ShareAyahImageSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _sharing = false;

  Future<void> _shareImage() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              name: 'ayah.png',
              mimeType: 'image/png',
            ),
          ],
          text:
              '﴿${widget.ayahText}﴾ — سورة ${widget.surahName}، الآية ${widget.ayahNumber} — من تطبيق قرآن كريم',
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    return Padding(
      padding: const EdgeInsets.all(MushafSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RepaintBoundary(
            key: _boundaryKey,
            child: Container(
              padding: const EdgeInsets.all(MushafSpacing.lg),
              decoration: BoxDecoration(
                borderRadius: MushafRadius.borderXl,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.emerald, colors.surface],
                ),
                border: Border.all(color: colors.gold),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book_rounded, color: colors.gold, size: 36),
                  const SizedBox(height: MushafSpacing.md),
                  Text(
                    '﴿${widget.ayahText}﴾',
                    textAlign: TextAlign.center,
                    style: MushafTypography.quran(
                      color: Colors.white,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: MushafSpacing.md),
                  Text(
                    'سورة ${widget.surahName} • الآية ${widget.ayahNumber}',
                    style: MushafTypography.caption(color: colors.gold),
                  ),
                  const SizedBox(height: MushafSpacing.sm),
                  Text(
                    'قرآن كريم',
                    style: MushafTypography.caption(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: MushafSpacing.md),
          GoldButton(
            label: _sharing ? 'جاري تجهيز الصورة...' : 'مشاركة كصورة',
            icon: Icons.image_rounded,
            expanded: true,
            onPressed: _sharing ? null : _shareImage,
          ),
        ],
      ),
    );
  }
}
