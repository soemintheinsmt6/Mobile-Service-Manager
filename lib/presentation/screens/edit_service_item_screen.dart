import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/alert.dart';
import '../../data/models/service_item.dart';
import '../providers/service_item_provider.dart';
import '../providers/unsaved_changes_provider.dart';
import '../widgets/service_draft.dart';
import '../widgets/service_fields.dart';

/// The details panel beside the service list. Give it a key per service, so
/// another service starts with fresh fields.
class EditServiceItemScreen extends ConsumerStatefulWidget {
  const EditServiceItemScreen({
    super.key,
    required this.serviceItem,
    required this.onClose,
  });

  final ServiceItem serviceItem;

  /// Runs after deleting, and after the user agrees to drop unsaved changes.
  final VoidCallback onClose;

  @override
  ConsumerState<EditServiceItemScreen> createState() => _EditServiceItemState();
}

class _EditServiceItemState extends ConsumerState<EditServiceItemScreen> {
  late final _draft = ServiceDraft.from(widget.serviceItem);

  @override
  void initState() {
    super.initState();
    _draft.addListener(_updateUnsaved);
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _updateUnsaved() =>
      ref.read(unsavedChangesProvider.notifier).state = _draft.hasChanges;

  void _save() {
    final error = _draft.validate(AppLocalizations.of(context)!);
    if (error != null) {
      showErrorMessage(context, error);
      return;
    }

    _draft.applyTo(widget.serviceItem);
    ref
        .read(serviceItemsProvider.notifier)
        .updateServiceItem(widget.serviceItem);
    _updateUnsaved();
  }

  Future<void> _delete() async {
    if (await showDeleteAlert(context) != true || !mounted) return;

    ref.read(unsavedChangesProvider.notifier).state = false;
    ref
        .read(serviceItemsProvider.notifier)
        .moveToTrash(widget.serviceItem.id, ref);
    widget.onClose();
  }

  Future<void> _close() async {
    if (await confirmDiscardChanges(context, ref) && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final hasChanges = ref.watch(unsavedChangesProvider);

    return Material(
      color: AppColors.background,
      shape: const Border(left: BorderSide(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(t),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ServiceFields(draft: _draft),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger),
                  onPressed: _delete,
                  child: Text(t.delete),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: hasChanges ? _save : null,
                  child: Text(t.save),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(AppLocalizations t) {
    final item = widget.serviceItem;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            margin: const EdgeInsets.only(right: 11),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(CupertinoIcons.device_phone_portrait,
                size: 23, color: AppColors.primary),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item.brand.target?.name ?? ''} ${item.model}'.trim(),
                    style: kHeaderTextStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text('${t.invoiceId} ${item.invoiceId}',
                    style: kMutedTextStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
            tooltip: t.close,
            color: AppColors.textMuted,
            onPressed: _close,
            icon: const Icon(CupertinoIcons.xmark, size: 15),
          ),
        ],
      ),
    );
  }
}
