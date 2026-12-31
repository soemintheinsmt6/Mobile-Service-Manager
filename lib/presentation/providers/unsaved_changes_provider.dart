import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';

/// Whether the open service details have edits that are not saved yet.
final unsavedChangesProvider = StateProvider<bool>((ref) => false);

/// Call before closing the service details. Returns false when the user
/// chooses to keep editing.
Future<bool> confirmDiscardChanges(BuildContext context, WidgetRef ref) async {
  final unsaved = ref.read(unsavedChangesProvider.notifier);
  if (!unsaved.state) return true;

  final t = AppLocalizations.of(context)!;
  final discard = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.discardTitle),
      content: Text(t.discardMessage),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.discard),
        ),
      ],
    ),
  );
  if (discard != true) return false;

  unsaved.state = false;
  return true;
}
