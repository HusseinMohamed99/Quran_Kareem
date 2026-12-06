import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';

/// Standard top app bar for Mushaf Noor screens.
class QuranAppBar extends StatelessWidget implements PreferredSizeWidget {
  const QuranAppBar({
    super.key,
    required this.title,
    this.showBack,
    this.onBack,
    this.actions,
  });

  final String title;
  final bool? showBack;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final canPop = showBack ?? Navigator.of(context).canPop();

    return AppBar(
      backgroundColor: colors.surface,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      shape: Border(
        bottom: BorderSide(color: colors.border),
      ),
      leading: canPop
          ? IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: colors.gold,
                size: 20,
              ),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: MushafTypography.title(color: colors.textPrimary),
      ),
      actions: actions,
    );
  }
}
