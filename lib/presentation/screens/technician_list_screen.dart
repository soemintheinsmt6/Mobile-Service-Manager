import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/data/models/technician.dart';
import 'package:mobile_service_manager/presentation/providers/technician_provider.dart';
import 'package:mobile_service_manager/core/utils/alert.dart';
import 'package:mobile_service_manager/presentation/widgets/add_new_item.dart';
import 'package:mobile_service_manager/presentation/widgets/update_item.dart';
import '../../core/utils/dialog.dart';
import '../widgets/buttons/right_elevated_button.dart';
import '../widgets/item_card.dart';

class TechnicianListScreen extends ConsumerWidget {
  const TechnicianListScreen({super.key});

  void _addNewTechnician(BuildContext context, WidgetRef ref) async {
    final result = await showCustomDialog(context,
        child: AddNewItem(name: AppLocalizations.of(context)!.technician));

    if (result != null) {
      final technician = result as String;

      if (technician.isNotEmpty) {
        ref
            .read(techniciansProvider.notifier)
            .addTechnician(Technician(name: technician));
      }
    }
  }

  void _updateTechnician(
      BuildContext context, WidgetRef ref, Technician technician) async {
    final result = await showCustomDialog(context,
        width: 300, height: 220, child: UpdateItem(name: technician.name));

    if (result != null) {
      final updatedName = result as String;

      if (updatedName.isNotEmpty) {
        technician.name = updatedName;
        ref.read(techniciansProvider.notifier).updateTechnician(technician);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final technicians = ref.watch(techniciansProvider);
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.technician, style: kHeaderTextStyle),
        centerTitle: false,
        actions: [
          RightElevatedButton(
            title: t.addTechnician,
            onPressed: () => _addNewTechnician(context, ref),
          ),
        ],
      ),
      body: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: technicians.length,
          itemBuilder: (context, index) {
            final technician = technicians[index];
            return ItemCard(
              item: technician,
              onTap: () {},
              onEdit: () {
                _updateTechnician(context, ref, technician);
              },
              onDelete: () async {
                final result = await showDeleteAlert(context);
                if (result == true) {
                  ref
                      .read(techniciansProvider.notifier)
                      .deleteTechnician(technician.id);
                }
              },
            );
          },
        ),
      ),
    );
  }
}
