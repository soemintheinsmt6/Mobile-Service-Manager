import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/presentation/providers/trash_service_item_provider.dart';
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

  @override
  void dispose() {
    _verticalController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    final notifier = ref.read(trashServiceItemProvider.notifier);
    notifier.loadTrashItems(page: page, pageSize: notifier.pageSize);
    if (_verticalController.hasClients) _verticalController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final trashItems = ref.watch(trashServiceItemProvider);
    final notifier = ref.read(trashServiceItemProvider.notifier);

    return Scaffold(
      body: Column(
        children: [
          PageHeader(title: t.deletedServiceList),
          Expanded(
            child: ServiceTable(
              items: trashItems,
              showAllColumns: true,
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
