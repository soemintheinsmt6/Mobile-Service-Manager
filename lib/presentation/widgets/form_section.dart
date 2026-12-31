import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';

/// A titled card of [FormRow]s.
class FormSection extends StatelessWidget {
  const FormSection({super.key, this.title, required this.rows});

  final String? title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 5),
              child: Text(title!, style: kCaptionTextStyle),
            ),
          Card(
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0) const Divider(indent: 12),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two columns of sections. Tab goes down one column, then the other.
class FormColumns extends StatelessWidget {
  const FormColumns({super.key, required this.left, required this.right});

  final List<Widget> left;
  final List<Widget> right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 18,
      children: [
        for (final sections in [left, right])
          Expanded(
            child: FocusTraversalGroup(child: Column(children: sections)),
          ),
      ],
    );
  }
}

/// A label on the left and its control on the right. The label takes the
/// accent colour while the control has focus.
class FormRow extends StatefulWidget {
  const FormRow({
    super.key,
    required this.label,
    required this.child,
    this.onTap,
  });

  final String label;
  final Widget child;

  /// Runs when the user clicks beside the control.
  final VoidCallback? onTap;

  @override
  State<FormRow> createState() => _FormRowState();
}

class _FormRowState extends State<FormRow> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: kFormRowHeight),
          padding: const EdgeInsets.only(left: 12, right: 10),
          child: Row(
            spacing: 10,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 124),
                child: Text(
                  widget.label,
                  style: kDefaultTextStyle.copyWith(
                    color: _hasFocus ? AppColors.primary : AppColors.textMuted,
                    fontWeight: _hasFocus ? FontWeight.w500 : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(child: widget.child),
            ],
          ),
        ),
      ),
    );
  }
}

class FormTextRow extends StatefulWidget {
  const FormTextRow({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.isMultiline = false,
    this.autofocus = false,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final bool isMultiline;
  final bool autofocus;

  /// Runs on Enter, which otherwise moves to the next field.
  final VoidCallback? onSubmitted;

  @override
  State<FormTextRow> createState() => _FormTextRowState();
}

class _FormTextRowState extends State<FormTextRow> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onSubmitted = widget.onSubmitted;

    return FormRow(
      label: widget.label,
      onTap: _focusNode.requestFocus,
      child: Semantics(
        label: widget.label,
        child: TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          maxLines: widget.isMultiline ? null : 1,
          textAlign: TextAlign.end,
          style: kDefaultTextStyle,
          textInputAction: widget.isMultiline
              ? TextInputAction.newline
              : onSubmitted == null
                  ? TextInputAction.next
                  : TextInputAction.done,
          onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
          decoration: InputDecoration.collapsed(
            hintText: widget.hintText,
            hintStyle: kDefaultTextStyle.copyWith(color: AppColors.hintColor),
          ).copyWith(
            contentPadding: const EdgeInsets.symmetric(vertical: 7),
          ),
        ),
      ),
    );
  }
}
