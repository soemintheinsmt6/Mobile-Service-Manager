import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/alert.dart';
import '../../core/utils/dialog.dart';
import '../../data/models/item.dart';
import 'empty_state.dart';
import 'page_header.dart';
import 'text_fields/custom_text_form_field.dart';
import 'titled_panel.dart';

/// A screen that lists named items and lets the user add, rename and,
/// when [onDelete] is set, delete them.
class CatalogView<T extends Item> extends StatelessWidget {
  const CatalogView({
    super.key,
    required this.title,
    required this.addLabel,
    required this.icon,
    required this.items,
    required this.onAdd,
    required this.onRename,
    this.onDelete,
  });

  final String title;
  final String addLabel;
  final IconData icon;
  final List<T> items;
  final ValueChanged<String> onAdd;
  final void Function(T item, String name) onRename;
  final ValueChanged<T>? onDelete;

  Future<void> _add(BuildContext context) async {
    final name = await showCustomDialog<String>(context,
        child: _NameDialog(
          title: addLabel,
          label: title,
          action: AppLocalizations.of(context)!.add,
        ));

    if (name != null && name.isNotEmpty) onAdd(name);
  }

  Future<void> _rename(BuildContext context, T item) async {
    final t = AppLocalizations.of(context)!;
    final name = await showCustomDialog<String>(context,
        child: _NameDialog(
          title: t.edit,
          label: title,
          action: t.update,
          initialName: item.name,
        ));

    if (name != null && name.isNotEmpty) onRename(item, name);
  }

  Future<void> _delete(BuildContext context, T item) async {
    if (await showDeleteAlert(context) == true) onDelete!(item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: title,
            actions: [
              FilledButton.icon(
                onPressed: () => _add(context),
                icon: const Icon(CupertinoIcons.add, size: 16),
                label: Text(addLabel),
              ),
            ],
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: icon,
                    title: AppLocalizations.of(context)!.emptyCatalog,
                  )
                : _list(context),
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(kPagePadding),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Card(
            child: Column(
              children: [
                for (final (index, item) in items.indexed) ...[
                  if (index > 0) const Divider(),
                  _row(context, index, item),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, int index, T item) {
    final t = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 5, 8, 5),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text('${index + 1}', style: kMutedTextStyle),
          ),
          Expanded(
            child: Text(item.name,
                style: kDefaultTextStyle.copyWith(fontWeight: FontWeight.w500)),
          ),
          IconButton(
            tooltip: t.edit,
            iconSize: 16,
            color: AppColors.textMuted,
            icon: const Icon(CupertinoIcons.square_pencil),
            onPressed: () => _rename(context, item),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: t.delete,
              iconSize: 16,
              color: AppColors.danger,
              icon: const Icon(CupertinoIcons.trash),
              onPressed: () => _delete(context, item),
            ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.label,
    required this.action,
    this.initialName = '',
  });

  final String title;
  final String label;
  final String action;
  final String initialName;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    return TitledPanel(
      title: widget.title,
      action: FilledButton(onPressed: _submit, child: Text(widget.action)),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: CustomTextFormField(
          title: widget.label,
          controller: _controller,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
    );
  }
}
