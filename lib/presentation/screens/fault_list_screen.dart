import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/fault.dart';
import '../providers/fault_provider.dart';
import '../widgets/catalog_view.dart';

class FaultListScreen extends ConsumerWidget {
  const FaultListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final notifier = ref.read(faultsProvider.notifier);

    return CatalogView<Fault>(
      title: t.error,
      addLabel: t.addError,
      icon: CupertinoIcons.exclamationmark_triangle_fill,
      items: ref.watch(faultsProvider),
      onAdd: (name) => notifier.addFault(Fault(name: name)),
      onRename: (fault, name) => notifier.updateFault(fault..name = name),
    );
  }
}
