part of './../../core/helpers/export_manager/export_manager.dart';

extension SnackBarExtension on BuildContext {
  void showSnackBar(String message, {Color? color}) {
    final colors = mushafColors;
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        backgroundColor: colors.surface,
        content: Text(
          message,
          style: MushafTypography.body(
            color: color ?? colors.emerald,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
