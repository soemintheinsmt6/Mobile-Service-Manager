import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/utils/alert.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../providers/service_item_provider.dart';
import '../widgets/service_draft.dart';
import '../widgets/service_fields.dart';
import '../widgets/titled_panel.dart';

/// The New Service dialog. Pops the added service.
class ServiceItemForm extends ConsumerStatefulWidget {
  const ServiceItemForm({super.key});

  @override
  ConsumerState<ServiceItemForm> createState() => _ServiceItemFormState();
}

class _ServiceItemFormState extends ConsumerState<ServiceItemForm> {
  final _draft = ServiceDraft.empty();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _add() {
    final error = _draft.validate(AppLocalizations.of(context)!);
    if (error != null) {
      showErrorMessage(context, error);
      return;
    }

    final item = _draft.createItem();
    ref.read(serviceItemsProvider.notifier).addServiceItem(item);
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return TitledPanel(
      title: t.newService,
      action: FilledButton(onPressed: _add, child: Text(t.add)),
      child: ServiceFields(draft: _draft, isNew: true),
    );
  }
}
