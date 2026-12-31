import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/presentation/providers/service_item_provider.dart';
import 'package:mobile_service_manager/presentation/providers/trash_service_item_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/service_item.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/pagination_bar.dart';
import '../widgets/service_table.dart';

class TrashListScreen extends ConsumerStatefulWidget {
  const TrashListScreen({super.key});

  @override
  ConsumerState<TrashListScreen> createState() => _TrashListScreenState();
}

class _TrashListScreenState extends ConsumerState<TrashListScreen> {
  final ScrollController _verticalController = ScrollController();

  /// Services on the current page.
  Set<int> _checkedIds = {};

  @override
  void dispose() {
    _verticalController.dispose();
    super.dispose();
  }

  void _toggle(ServiceItem item) => setState(() {
        if (!_checkedIds.remove(item.id)) _checkedIds.add(item.id);
      });

  void _goToPage(int page) {
    setState(() => _checkedIds = {});
    final notifier = ref.read(trashServiceItemProvider.notifier);
    notifier.loadTrashItems(page: page, pageSize: notifier.pageSize);
    if (_verticalController.hasClients) _verticalController.jumpTo(0);
  }

  void _restore(List<ServiceItem> items) {
    final t = AppLocalizations.of(context)!;
    final notifier = ref.read(trashServiceItemProvider.notifier);
    notifier.restoreServiceItems({for (final item in items) item.id}, ref);
    setState(() => _checkedIds = {});

    // Fills the page up again, or goes back when it was the last one on it.
    final lastPage = math.max(0, notifier.totalCount - 1) ~/ notifier.pageSize;
    notifier.loadTrashItems(page: math.min(notifier.currentPage, lastPage));

    // Loading the services would end a search.
    final services = ref.read(serviceItemsProvider.notifier);
    if (!services.isSearchActive) {
      services.loadServiceItems(page: services.currentPage);
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(items.length == 1
          ? t.serviceRestored(items.single.invoiceId)
          : t.servicesRestored(items.length)),
      backgroundColor: AppColors.success,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final trashItems = ref.watch(trashServiceItemProvider);
    final notifier = ref.read(trashServiceItemProvider.notifier);
    final checked =
        trashItems.where((item) => _checkedIds.contains(item.id)).toList();

    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: t.deletedServiceList,
            actions: [
              FilledButton.icon(
                onPressed: checked.isEmpty ? null : () => _restore(checked),
                icon: const Icon(CupertinoIcons.arrow_uturn_left, size: 16),
                label: Text(checked.length > 1
                    ? '${t.restore} (${checked.length})'
                    : t.restore),
              ),
            ],
          ),
          Expanded(
            child: ServiceTable(
              items: trashItems,
              showAllColumns: true,
              checkedIds: _checkedIds,
              onTap: _toggle,
              onCheckAll: (isChecked) => setState(() => _checkedIds = {
                    if (isChecked)
                      for (final item in trashItems) item.id,
                  }),
              verticalController: _verticalController,
              emptyState: EmptyState(
                icon: CupertinoIcons.trash,
                title: t.emptyBin,
                message: t.emptyBinHint,
              ),
            ),
          ),
          PaginationBar(
            page: notifier.currentPage,
            pageSize: notifier.pageSize,
            itemCount: trashItems.length,
            totalItems: notifier.totalCount,
            onPageChanged: _goToPage,
          ),
        ],
      ),
    );
  }
}
