import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/decoration.dart';
import '../../core/utils/extension.dart';
import '../../data/models/item.dart';
import 'form_section.dart';

/// Shows a value and an icon, and runs [onPressed] when clicked. Fits inside a
/// FormRow, or draws its own box when [isBoxed].
class ValueButton extends StatelessWidget {
  const ValueButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
    this.leading,
    this.placeholder = '',
    this.isBoxed = false,
  });

  final Widget? leading;
  final String text;
  final String placeholder;
  final IconData icon;
  final bool isBoxed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(isBoxed ? kRadius : 5);

    return Material(
      color: isBoxed ? AppColors.surface : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: isBoxed
            ? const BorderSide(color: AppColors.inputBorder)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: radius,
        focusColor: AppColors.primarySoft,
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: kControlHeight),
          padding: EdgeInsets.only(left: isBoxed ? 9 : 4, right: 4),
          child: Row(
            spacing: 4,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (leading != null) leading!,
              Flexible(
                fit: isBoxed ? FlexFit.tight : FlexFit.loose,
                child: Text(
                  text.isEmpty ? placeholder : text,
                  textAlign: isBoxed ? TextAlign.start : TextAlign.end,
                  style: kDefaultTextStyle.copyWith(
                      color: text.isEmpty ? AppColors.hintColor : null),
                  maxLines: isBoxed ? 1 : 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // With the padding and spacing, this fills FormRow.iconSpace.
              SizedBox(
                width: FormRow.iconSpace - 8,
                child: Icon(icon, size: 15, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.date,
    required this.onPressed,
    this.isBoxed = false,
  });

  final DateTime? date;
  final VoidCallback onPressed;
  final bool isBoxed;

  @override
  Widget build(BuildContext context) => ValueButton(
        text: date?.toString().formattedDate ?? '',
        placeholder: AppLocalizations.of(context)!.selectDate,
        icon: CupertinoIcons.calendar,
        isBoxed: isBoxed,
        onPressed: onPressed,
      );
}

/// Picks one of [options] from a menu.
class PickerField<T extends Object> extends StatelessWidget {
  const PickerField({
    super.key,
    required this.options,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    this.leadingOf,
    this.placeholder,
    this.isClearable = false,
    this.isBoxed = false,
  });

  final List<T> options;
  final T? value;
  final String Function(T option) labelOf;
  final Widget Function(T option)? leadingOf;

  /// Receives null only when [isClearable].
  final ValueChanged<T?> onChanged;
  final String? placeholder;
  final bool isClearable;
  final bool isBoxed;

  @override
  Widget build(BuildContext context) {
    final value = this.value;

    return ValueButton(
      text: value == null ? '' : labelOf(value),
      leading: value == null ? null : leadingOf?.call(value),
      placeholder: placeholder ?? AppLocalizations.of(context)!.none,
      icon: CupertinoIcons.chevron_up_chevron_down,
      isBoxed: isBoxed,
      onPressed: () => _showMenu<T>(
        context,
        options: options,
        leadingOf: leadingOf,
        selected: [if (value != null) value],
        labelOf: labelOf,
        clearLabel: isClearable ? AppLocalizations.of(context)!.none : null,
        onPicked: (option) {
          Navigator.pop(context);
          onChanged(option);
        },
      ),
    );
  }
}

/// Picks any number of [options]. The menu stays open between clicks.
class MultiPickerField<T extends Object> extends StatelessWidget {
  const MultiPickerField({
    super.key,
    required this.options,
    required this.values,
    required this.labelOf,
    required this.onChanged,
    this.placeholder = '',
  });

  final List<T> options;
  final List<T> values;
  final String Function(T option) labelOf;
  final ValueChanged<List<T>> onChanged;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return ValueButton(
      text: values.map(labelOf).join(', '),
      placeholder: placeholder,
      icon: CupertinoIcons.chevron_up_chevron_down,
      onPressed: () {
        // The menu outlives rebuilds of this widget, so it keeps its own copy.
        final selected = [...values];
        _showMenu<T>(
          context,
          options: options,
          selected: selected,
          labelOf: labelOf,
          onPicked: (option) {
            final index = selected.indexWhere((e) => _isSame(e, option!));
            if (index < 0) {
              selected.add(option!);
            } else {
              selected.removeAt(index);
            }
            onChanged([...selected]);
          },
        );
      },
    );
  }
}

/// The database may return one record as several objects.
bool _isSame(Object a, Object b) =>
    a is Item && b is Item ? a.id == b.id : a == b;

Future<void> _showMenu<T extends Object>(
  BuildContext context, {
  required List<T> options,
  required List<T> selected,
  required String Function(T option) labelOf,
  required ValueChanged<T?> onPicked,
  Widget Function(T option)? leadingOf,
  String? clearLabel,
}) {
  final box = context.findRenderObject()! as RenderBox;
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final anchor = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;

  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context)!.close,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 80),
    pageBuilder: (context, _, __) => CustomSingleChildLayout(
      delegate: _MenuLayout(anchor),
      child: _Menu<T>(
        options: options,
        leadingOf: leadingOf,
        selected: selected,
        labelOf: labelOf,
        onPicked: onPicked,
        clearLabel: clearLabel,
      ),
    ),
  );
}

/// Places the menu under [anchor], or above it when there is more room.
class _MenuLayout extends SingleChildLayoutDelegate {
  _MenuLayout(this.anchor);

  static const _margin = 8.0;
  static const _gap = 4.0;

  final Rect anchor;

  double _below(Size window) => window.height - anchor.bottom - _gap - _margin;

  double get _above => anchor.top - _gap - _margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = math.max(_below(constraints.biggest), _above);
    return BoxConstraints(
      minWidth: anchor.width.clamp(200, 300),
      maxWidth: anchor.width.clamp(200, 300),
      maxHeight: room.clamp(100, 320),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final fitsBelow = childSize.height <= _below(size);
    return Offset(
      (anchor.right - childSize.width)
          .clamp(_margin, size.width - childSize.width - _margin),
      fitsBelow || _below(size) >= _above
          ? anchor.bottom + _gap
          : anchor.top - _gap - childSize.height,
    );
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) => anchor != oldDelegate.anchor;
}

class _Menu<T extends Object> extends StatefulWidget {
  const _Menu({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onPicked,
    this.leadingOf,
    this.clearLabel,
  });

  final List<T> options;
  final List<T> selected;
  final String Function(T option) labelOf;
  final Widget Function(T option)? leadingOf;
  final ValueChanged<T?> onPicked;
  final String? clearLabel;

  @override
  State<_Menu<T>> createState() => _MenuState<T>();
}

class _MenuState<T extends Object> extends State<_Menu<T>> {
  /// Shorter lists are quicker to scan than to search.
  static const _searchThreshold = 8;

  String _query = '';

  void _pick(T? option) {
    widget.onPicked(option);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isSearchable = widget.options.length >= _searchThreshold;
    final options = [
      if (widget.clearLabel != null && _query.isEmpty) null,
      ...widget.options.where(
          (option) => widget.labelOf(option).toLowerCase().contains(_query)),
    ];

    return Material(
      elevation: 8,
      shadowColor: Colors.black45,
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSearchable)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
              child: TextField(
                autofocus: true,
                style: kDefaultTextStyle,
                decoration: kTextFieldDecoration(hintText: t.search),
                onChanged: (text) =>
                    setState(() => _query = text.trim().toLowerCase()),
                onSubmitted: (_) {
                  if (_query.isNotEmpty && options.isNotEmpty) {
                    _pick(options.first);
                  }
                },
              ),
            ),
          Flexible(
            child: options.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(t.emptyCatalog, style: kMutedTextStyle),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(5),
                    itemCount: options.length,
                    itemBuilder: (context, index) => _option(
                      options[index],
                      autofocus: !isSearchable && index == 0,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _option(T? option, {required bool autofocus}) {
    final isSelected = option == null
        ? widget.selected.isEmpty
        : widget.selected.any((e) => _isSame(e, option));

    return Semantics(
      selected: isSelected,
      child: InkWell(
        autofocus: autofocus,
        borderRadius: BorderRadius.circular(5),
        hoverColor: AppColors.primarySoft,
        focusColor: AppColors.primarySoft,
        onTap: () => _pick(option),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          child: Row(
            spacing: 6,
            children: [
              SizedBox(
                width: 15,
                child: isSelected
                    ? const Icon(CupertinoIcons.checkmark,
                        size: 15, color: AppColors.primary)
                    : null,
              ),
              if (option != null && widget.leadingOf != null)
                widget.leadingOf!(option),
              Expanded(
                child: Text(
                  option == null ? widget.clearLabel! : widget.labelOf(option),
                  style: kDefaultTextStyle.copyWith(
                      color: option == null ? AppColors.textMuted : null),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
