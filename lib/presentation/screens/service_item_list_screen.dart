import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/core/constants/app_colors.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/core/utils/alert.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/presentation/screens/search_service_items_screen.dart';
import 'package:mobile_service_manager/presentation/screens/service_item_form.dart';
import 'package:mobile_service_manager/data/services/service_list_excel_exporter.dart';
import 'package:mobile_service_manager/data/services/service_list_pdf_printer.dart';
import 'package:mobile_service_manager/core/utils/dialog.dart';
import 'package:mobile_service_manager/presentation/screens/edit_service_item_screen.dart';
import 'package:mobile_service_manager/core/utils/extension.dart';
import '../providers/service_item_provider.dart';
import '../providers/object_box_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/page_header.dart';
import '../widgets/pagination_bar.dart';
import '../widgets/service_table.dart';

enum _ExportType { excel, pdf }

class ServiceItemListScreen extends ConsumerStatefulWidget {
  const ServiceItemListScreen({super.key});

  @override
  ConsumerState<ServiceItemListScreen> createState() =>
      _ServiceItemListScreenState();
}

class _ServiceItemListScreenState extends ConsumerState<ServiceItemListScreen> {
  static const _itemsPerPage = 50;

  final ScrollController _verticalController = ScrollController();

  String? _searchString;
  bool _isLoading = false;

  /// The page of the search results. The notifier pages the normal list.
  int _searchPage = 0;

  @override
  void dispose() {
    _verticalController.dispose();
    super.dispose();
  }

  Future<void> _export(List<ServiceItem> list, _ExportType type) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);

    // Let the loading indicator appear before the work starts.
    await Future.delayed(const Duration(milliseconds: 100));

    try {
      switch (type) {
        case _ExportType.excel:
          await ServiceListExcelExporter.exportToExcel(
            list,
            filterNames: _searchString,
          );
        case _ExportType.pdf:
          await ServiceListPdfPrinter.savePdfToFile(
            list.map((e) => e.id).toList(),
            ref.read(objectBoxProvider).reference,
            filterNames: _searchString,
          );
      }
    } catch (e) {
      debugPrint('Export error: $e');
      if (mounted) showErrorMessage(context, t.exportFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _search() async {
    final searchString = await showCustomDialog<String>(context,
        width: 600, child: const SearchServiceItemsScreen());

    // Closing the dialog without searching keeps the current results.
    if (!mounted || searchString == null) return;

    setState(() {
      _searchString = searchString;
      _searchPage = 0;
    });
    _scrollToTop();
  }

  void _resetSearch() {
    setState(() {
      _searchString = null;
      _searchPage = 0;
    });
    _scrollToTop();
    ref.read(serviceItemsProvider.notifier).resetSearch();
  }

  void _goToPage(int page) {
    final notifier = ref.read(serviceItemsProvider.notifier);
    if (notifier.isSearchActive) {
      setState(() => _searchPage = page);
    } else {
      notifier.loadServiceItems(page: page, pageSize: _itemsPerPage);
    }
    _scrollToTop();
  }

  void _scrollToTop() {
    if (_verticalController.hasClients) _verticalController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final hasSidePanel = constraints.maxWidth >= kSidePanelBreakpoint;

          return Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _list(hasSidePanel: hasSidePanel)),
                  if (hasSidePanel)
                    Container(
                      width: kSidePanelWidth,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        border:
                            Border(left: BorderSide(color: AppColors.border)),
                      ),
                      child: const ServiceItemForm(),
                    ),
                ],
              ),
              if (_isLoading) const LoadingOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _list({required bool hasSidePanel}) {
    final t = AppLocalizations.of(context)!;
    final serviceItems = ref.watch(serviceItemsProvider);
    final notifier = ref.read(serviceItemsProvider.notifier);
    final isSearchActive = notifier.isSearchActive;
    final totalItems = notifier.totalCount;

    // Search results arrive all at once, so they are paged here.
    final lastPage = totalItems == 0 ? 0 : (totalItems - 1) ~/ _itemsPerPage;
    final page = isSearchActive
        ? _searchPage.clamp(0, lastPage)
        : notifier.currentPage;
    final startIndex = page * _itemsPerPage;
    final items = isSearchActive
        ? serviceItems.skip(startIndex).take(_itemsPerPage).toList()
        : serviceItems;

    return Column(
      children: [
        PageHeader(
          title: t.serviceList,
          subtitle: isSearchActive
              ? [
                  '${totalItems.formatted()} ${t.results}',
                  if (_searchString?.isNotEmpty ?? false) _searchString!,
                ].join(' · ')
              : DateTime.now().toString().formattedDate,
          actions: [
            if (isSearchActive) ...[
              TextButton(onPressed: _resetSearch, child: Text(t.reset)),
              _exportMenu(t, serviceItems),
            ],
            OutlinedButton.icon(
              onPressed: _search,
              icon: const Icon(Icons.search, size: 18),
              label: Text(t.search),
            ),
            if (!hasSidePanel)
              FilledButton.icon(
                onPressed: () => showCustomDialog(context,
                    width: 420, child: const ServiceItemForm(isDialog: true)),
                icon: const Icon(Icons.add, size: 18),
                label: Text(t.newService),
              ),
          ],
        ),
        Expanded(
          child: ServiceTable(
            items: items,
            startIndex: startIndex,
            verticalController: _verticalController,
            onTap: (item) => showCustomDialog(context,
                width: 720, child: EditServiceItemScreen(serviceItem: item)),
            emptyState: isSearchActive
                ? EmptyState(
                    icon: Icons.search_off,
                    title: t.emptySearch,
                    message: t.emptySearchHint,
                  )
                : EmptyState(
                    icon: Icons.assignment_outlined,
                    title: t.emptyServices,
                    message: t.emptyServicesHint,
                  ),
          ),
        ),
        PaginationBar(
          page: page,
          pageSize: _itemsPerPage,
          itemCount: items.length,
          totalItems: totalItems,
          onPageChanged: _goToPage,
        ),
      ],
    );
  }

  Widget _exportMenu(AppLocalizations t, List<ServiceItem> items) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _export(items, _ExportType.excel),
          leadingIcon: const Icon(Icons.table_chart_outlined, size: 18),
          child: const Text('Excel'),
        ),
        MenuItemButton(
          onPressed: () => _export(items, _ExportType.pdf),
          leadingIcon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          child: const Text('PDF'),
        ),
      ],
      builder: (context, controller, _) => OutlinedButton.icon(
        onPressed: items.isEmpty
            ? null
            : () => controller.isOpen ? controller.close() : controller.open(),
        icon: const Icon(Icons.file_download_outlined, size: 18),
        label: Text(t.export),
      ),
    );
  }
}
