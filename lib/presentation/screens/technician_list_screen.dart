import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/technician.dart';
import '../providers/technician_provider.dart';
import '../widgets/catalog_view.dart';

class TechnicianListScreen extends ConsumerWidget {
  const TechnicianListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final notifier = ref.read(techniciansProvider.notifier);

    return CatalogView<Technician>(
      title: t.technician,
      addLabel: t.addTechnician,
      icon: CupertinoIcons.person_fill,
      items: ref.watch(techniciansProvider),
      onAdd: (name) => notifier.addTechnician(Technician(name: name)),
      onRename: (technician, name) =>
          notifier.updateTechnician(technician..name = name),
      onDelete: (technician) => notifier.deleteTechnician(technician.id),
    );
  }
}
