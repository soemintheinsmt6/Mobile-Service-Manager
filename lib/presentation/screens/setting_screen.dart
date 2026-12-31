import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/core/constants/app_colors.dart';
import 'package:mobile_service_manager/core/constants/constants.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/data/services/backup_restore_service.dart';
import 'package:mobile_service_manager/presentation/providers/brand_provider.dart';
import 'package:mobile_service_manager/presentation/providers/fault_provider.dart';
import 'package:mobile_service_manager/presentation/providers/locale_provider.dart';
import 'package:mobile_service_manager/presentation/providers/object_box_provider.dart';
import 'package:mobile_service_manager/presentation/providers/service_item_provider.dart';
import 'package:mobile_service_manager/presentation/providers/technician_provider.dart';
import 'package:mobile_service_manager/presentation/providers/trash_service_item_provider.dart';
import 'package:mobile_service_manager/core/utils/dialog.dart';
import 'package:mobile_service_manager/presentation/widgets/icon_tile.dart';
import 'package:mobile_service_manager/presentation/widgets/info_card.dart';
import 'package:mobile_service_manager/presentation/widgets/loading_overlay.dart';
import 'package:mobile_service_manager/presentation/widgets/page_header.dart';
import 'package:mobile_service_manager/presentation/widgets/segmented_control.dart';

class SettingScreen extends ConsumerStatefulWidget {
  const SettingScreen({super.key});

  @override
  ConsumerState<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends ConsumerState<SettingScreen> {
  late BackupRestoreService _backupRestoreService;
  bool _isLoading = false;
  String? _progress;

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  Future<void> _createBackup() async {
    final t = AppLocalizations.of(context)!;

    setState(() {
      _isLoading = true;
    });

    try {
      final filePath = await _backupRestoreService.createBackup();
      if (filePath != null && mounted) {
        _showMessage('${t.backupSuccess} $filePath');
      }
    } catch (e) {
      if (mounted) _showMessage('${t.backupError} $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _restoreBackup({bool clearExisting = true}) async {
    final t = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.confirmRestore),
        content: Text(clearExisting ? t.replaceWarning : t.mergeWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
                backgroundColor: clearExisting ? AppColors.danger : null),
            child: Text(t.restore),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _backupRestoreService.restoreFromBackup(
        clearExisting: clearExisting,
        onProgress: (progress) {
          if (mounted) {
            debugPrint('Restore progress: $progress');
            setState(() {
              _progress = progress;
            });
          }
        },
      );

      if (success && mounted) {
        _loadItems();
        _showMessage(t.restoreSuccess);
      }
    } catch (e) {
      if (mounted) _showMessage('${t.restoreError} $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _progress = null;
        });
      }
    }
  }

  void _loadItems() {
    ref.read(brandsProvider.notifier).loadBrands();
    ref.read(faultsProvider.notifier).loadFaults();
    ref.read(techniciansProvider.notifier).loadTechnicians();
    ref.read(serviceItemsProvider.notifier).loadServiceItems();
    ref.read(trashServiceItemProvider.notifier).loadTrashItems();
  }

  @override
  void initState() {
    super.initState();

    final objectBox = ProviderScope.containerOf(context, listen: false)
        .read(objectBoxProvider);
    _backupRestoreService = BackupRestoreService(objectBox);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              PageHeader(
                title: t.setting,
                actions: [
                  OutlinedButton.icon(
                    onPressed: () => showCustomDialog(context,
                        width: 340, child: const InfoCard()),
                    icon: const Icon(CupertinoIcons.info_circle, size: 18),
                    label: Text(t.about),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(kPagePadding),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [
                          _languageCard(t),
                          _card(
                            icon: CupertinoIcons.cloud_upload_fill,
                            color: AppColors.primary,
                            title: t.createBackup,
                            description: t.backupDescription,
                            actions: [
                              FilledButton(
                                onPressed: _createBackup,
                                child: Text(t.createBackup),
                              ),
                            ],
                          ),
                          _card(
                            icon: CupertinoIcons.arrow_counterclockwise,
                            color: AppColors.orange,
                            title: t.restoreData,
                            description: t.restoreDescription,
                            actions: [
                              OutlinedButton(
                                onPressed: () =>
                                    _restoreBackup(clearExisting: false),
                                child: Text(t.mergeData),
                              ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                ),
                                onPressed: () =>
                                    _restoreBackup(clearExisting: true),
                                child: Text(t.replaceAllData),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading) LoadingOverlay(message: _progress),
        ],
      ),
    );
  }

  Widget _languageCard(AppLocalizations t) {
    return _card(
      icon: CupertinoIcons.globe,
      color: AppColors.indigo,
      title: t.language,
      actions: [
        SegmentedControl(
          segments: {'en': t.english, 'my': t.burmese},
          selected: ref.watch(localeProvider).languageCode,
          onChanged: (code) =>
              ref.read(localeProvider.notifier).setLocale(Locale(code)),
        ),
      ],
    );
  }

  Widget _card({
    required IconData icon,
    required Color color,
    required String title,
    String? description,
    required List<Widget> actions,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            IconTile(icon: icon, color: color, size: 32),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: kSectionTextStyle),
                  if (description != null) ...[
                    const SizedBox(height: 2),
                    Text(description, style: kMutedTextStyle),
                  ],
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, children: actions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
