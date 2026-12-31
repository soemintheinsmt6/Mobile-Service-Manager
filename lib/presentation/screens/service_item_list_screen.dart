import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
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
import '../providers/unsaved_changes_provider.dart';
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
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchTimer;

  String? _searchString;
  bool _isLoading = false;

  /// The page of the search results. The notifier pages the normal list.
  int _searchPage = 0;

  /// The service in the details panel. It stays open while the list changes.
  ServiceItem? _selected;

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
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

  Future<void> _select(ServiceItem item) async {
    if (item.id == _selected?.id) return;
    if (await confirmDiscardChanges(context, ref) && mounted) {
      setState(() => _selected = item);
    }
  }

  Future<void> _addService() async {
    final added = await showCustomDialog<ServiceItem>(context,
        width: 640, child: const ServiceItemForm());

    // Show the new service, unless that would drop unsaved changes.
    if (!mounted || added == null || ref.read(unsavedChangesProvider)) return;
    setState(() => _selected = added);
  }

  void _onSearchChanged(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 250), () {
      final query = text.trim();
      if (query.isEmpty) {
        _resetSearch();
        return;
      }

      ref.read(serviceItemsProvider.notifier).quickSearch(query);
      _showResults(query);
    });
  }

  Future<void> _openFilters() async {
    final searchString = await showCustomDialog<String>(context,
        width: 640, child: const SearchServiceItemsScreen());

    // Closing the dialog without searching keeps the current results.
    if (!mounted || searchString == null) return;

    _searchTimer?.cancel();
    _searchController.clear();
    _showResults(searchString);
  }

  void _showResults(String searchString) {
    setState(() {
      _searchString = searchString;
      _searchPage = 0;
    });
    _scrollToTop();
  }

  void _resetSearch() {
    _searchTimer?.cancel();
    _searchController.clear();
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
    final selected = _selected;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isBeside = constraints.maxWidth >= kDetailsBreakpoint;

          return Stack(
            children: [
              Positioned.fill(
                right: selected != null && isBeside ? kDetailsWidth : 0,
                child: _list(),
              ),
              if (selected != null)
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: kDetailsWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        if (!isBeside)
                          const BoxShadow(
                              color: Color(0x33000000), blurRadius: 24),
                      ],
                    ),
                    child: EditServiceItemScreen(
                      key: ValueKey(selected.id),
                      serviceItem: selected,
                      onClose: () => setState(() => _selected = null),
                    ),
                  ),
                ),
              if (_isLoading) const LoadingOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _list() {
    final t = AppLocalizations.of(context)!;
    final serviceItems = ref.watch(serviceItemsProvider);
    final notifier = ref.read(serviceItemsProvider.notifier);
    final isSearchActive = notifier.isSearchActive;
    final totalItems = notifier.totalCount;

    // Search results arrive all at once, so they are paged here.
    final lastPage = totalItems == 0 ? 0 : (totalItems - 1) ~/ _itemsPerPage;
    final page =
        isSearchActive ? _searchPage.clamp(0, lastPage) : notifier.currentPage;
    final items = isSearchActive
        ? serviceItems.skip(page * _itemsPerPage).take(_itemsPerPage).toList()
        : serviceItems;

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => PageHeader(
            title: t.serviceList,
            subtitle: isSearchActive
                ? [
                    '${totalItems.formatted()} ${t.results}',
                    if (_searchString?.isNotEmpty ?? false) _searchString!,
                  ].join(' · ')
                : DateTime.now().toString().formattedDate,
            actions: _actions(
              t,
              results: isSearchActive ? serviceItems : null,
              isCompact: constraints.maxWidth < 760,
            ),
          ),
        ),
        Expanded(
          child: ServiceTable(
            items: items,
            selectedId: _selected?.id,
            verticalController: _verticalController,
            onTap: _select,
            emptyState: isSearchActive
                ? EmptyState(
                    icon: CupertinoIcons.search,
                    title: t.emptySearch,
                    message: t.emptySearchHint,
                  )
                : EmptyState(
                    icon: CupertinoIcons.doc_text_fill,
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

  /// [results] is null when no search is active.
  List<Widget> _actions(
    AppLocalizations t, {
    required List<ServiceItem>? results,
    required bool isCompact,
  }) {
    return [
      if (results != null) ...[
        TextButton(onPressed: _resetSearch, child: Text(t.reset)),
        _exportMenu(t, results, isCompact: isCompact),
      ],
      SizedBox(
        width: isCompact ? 150 : 210,
        height: kControlHeight,
        child: TextField(
          controller: _searchController,
          style: kDefaultTextStyle,
          textAlignVertical: TextAlignVertical.center,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: t.searchHint,
            hintStyle: kDefaultTextStyle.copyWith(color: AppColors.hintColor),
            isDense: true,
            filled: true,
            fillColor: AppColors.hover,
            hoverColor: Colors.transparent,
            prefixIcon: const Icon(CupertinoIcons.search,
                size: 16, color: AppColors.textMuted),
            // As tall as the field, which otherwise shrinks to its text.
            prefixIconConstraints: const BoxConstraints.tightFor(
                width: 28, height: kControlHeight),
            contentPadding: const EdgeInsets.only(right: 8),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(kRadius),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
              borderRadius: BorderRadius.circular(kRadius),
            ),
          ),
        ),
      ),
      IconButton(
        tooltip: t.moreFilters,
        onPressed: _openFilters,
        icon: const Icon(CupertinoIcons.slider_horizontal_3),
      ),
      if (isCompact)
        IconButton.filled(
          tooltip: t.newService,
          color: Colors.white,
          onPressed: _addService,
          icon: const Icon(CupertinoIcons.add),
        )
      else
        FilledButton.icon(
          onPressed: _addService,
          icon: const Icon(CupertinoIcons.add, size: 16),
          label: Text(t.newService),
        ),
    ];
  }

  Widget _exportMenu(AppLocalizations t, List<ServiceItem> items,
      {required bool isCompact}) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _export(items, _ExportType.excel),
          leadingIcon: const Icon(CupertinoIcons.table, size: 18),
          child: const Text('Excel'),
        ),
        MenuItemButton(
          onPressed: () => _export(items, _ExportType.pdf),
          leadingIcon: const Icon(CupertinoIcons.doc_richtext, size: 18),
          child: const Text('PDF'),
        ),
      ],
      builder: (context, controller, _) {
        final onPressed = items.isEmpty
            ? null
            : () => controller.isOpen ? controller.close() : controller.open();
        const icon = Icon(CupertinoIcons.square_arrow_down, size: 18);

        return isCompact
            ? IconButton(tooltip: t.export, onPressed: onPressed, icon: icon)
            : OutlinedButton.icon(
                onPressed: onPressed, icon: icon, label: Text(t.export));
      },
    );
  }
}
