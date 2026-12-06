import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';

/// Reusable search input with a clear button when text is non-empty.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    this.controller,
    required this.hintText,
    this.onChanged,
    this.onClear,
    this.textInputAction = TextInputAction.search,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final TextInputAction textInputAction;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late TextEditingController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_onTextChanged);
      if (_ownsController) {
        _controller.dispose();
      }
      _ownsController = widget.controller == null;
      _controller = widget.controller ?? TextEditingController();
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleClear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.mushafColors;
    final hasText = _controller.text.isNotEmpty;

    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      textInputAction: widget.textInputAction,
      style: MushafTypography.body(color: colors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: MushafTypography.body(color: colors.textMuted, fontSize: 13),
        filled: true,
        fillColor: colors.surface,
        prefixIcon: Icon(Icons.search_rounded, color: colors.gold),
        suffixIcon: hasText
            ? IconButton(
                onPressed: _handleClear,
                icon: Icon(Icons.close_rounded, color: colors.textMuted),
                tooltip: 'Clear',
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: MushafRadius.borderMd,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: MushafRadius.borderMd,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: MushafRadius.borderMd,
          borderSide: BorderSide(color: colors.gold, width: 1.5),
        ),
      ),
    );
  }
}
