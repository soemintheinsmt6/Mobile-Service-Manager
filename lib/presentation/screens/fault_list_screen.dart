import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/dialog.dart';
import '../../data/models/fault.dart';
import '../providers/fault_provider.dart';
import '../widgets/add_new_item.dart';
import '../widgets/buttons/right_elevated_button.dart';
import '../widgets/update_item.dart';

class FaultListScreen extends ConsumerWidget {
  const FaultListScreen({super.key});

  void _addNewFault(BuildContext context, WidgetRef ref) async {
    final result =
        await showCustomDialog(context, child: AddNewItem(name: AppLocalizations.of(context)!.error));

    if (result != null) {
      final fault = result as String;

      if (fault.isNotEmpty) {
        ref.read(faultsProvider.notifier).addFault(Fault(name: fault));
      }
    }
  }

  void _updateFault(BuildContext context, WidgetRef ref, Fault fault) async {
    final result = await showCustomDialog(context,
        width: 300, height: 220, child: UpdateItem(name: fault.name));

    if (result != null) {
      final updatedName = result as String;

      if (updatedName.isNotEmpty) {
        fault.name = updatedName;
        ref.read(faultsProvider.notifier).updateFault(fault);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faults = ref.watch(faultsProvider);
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.error, style: kHeaderTextStyle),
        centerTitle: false,
        actions: [
          RightElevatedButton(
            title: t.addError,
            onPressed: () => _addNewFault(context, ref),
          ),
        ],
      ),
      body: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: ListView.separated(
          padding: const EdgeInsets.all(16.0),
          itemCount: faults.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final fault = faults[index];
            final name = '${index + 1}. ${fault.name}';

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(name, style: kDefaultTextStyle),
                  ),
                  GestureDetector(
                    onTap: () {
                      _updateFault(context, ref, fault);
                    },
                    child: const Icon(
                      CupertinoIcons.pen,
                      color: Color(0xFF898989),
                      size: 22,
                    ),
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
