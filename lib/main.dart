import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/providers/locale_provider.dart';
import 'package:mobile_service_manager/presentation/providers/object_box_provider.dart';
import 'package:mobile_service_manager/presentation/providers/unsaved_changes_provider.dart';
import 'package:mobile_service_manager/presentation/screens/brand_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/fault_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/revenue_screen.dart';
import 'package:mobile_service_manager/presentation/screens/service_item_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/setting_screen.dart';
import 'package:mobile_service_manager/presentation/screens/technician_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/trash_list_screen.dart';
import 'package:mobile_service_manager/presentation/widgets/app_sidebar.dart';
import 'package:mobile_service_manager/presentation/widgets/legacy_packages.dart';
import 'package:window_size/window_size.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/database/object_box.dart';
import 'firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isMacOS) {
    setWindowMinSize(const Size(800, 600));
    setWindowTitle('Mobile Service Manager');
  }

  final objectBox = await ObjectBox.create();

  try {
    await _initializeFirebase();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        objectBoxProvider.overrideWithValue(objectBox),
      ],
      child: const MyApp(),
    ),
  );
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void _onTabSelectedToLog(int index) {
  FirebaseAnalytics.instance.logEvent(
    name: _screenNameList[index],
    parameters: {'tab_index': index, 'tab_name': _screenNameList[index]},
  );
}

List<String> _screenNameList = [
  'Service',
  'Brand',
  'Technician',
  'Error',
  'Bin',
  'Revenue',
  'Setting'
];

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Mobile Service Manager',
      builder: (_, child) => LegacyPackageBridge(child: child!),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildAppTheme(),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    ServiceItemListScreen(),
    BrandListScreen(),
    TechnicianListScreen(),
    FaultListScreen(),
    TrashListScreen(),
    RevenueScreen(),
    SettingScreen()
  ];

  Future<void> _onItemTapped(int index) async {
    if (index == _selectedIndex) return;
    if (!await confirmDiscardChanges(context, ref) || !mounted) return;

    setState(() {
      _selectedIndex = index;
    });

    _onTabSelectedToLog(index);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selectedIndex: _selectedIndex,
            onSelected: _onItemTapped,
            // In the order of _screens.
            groups: [
              (
                title: t.workshop,
                items: [
                  (
                    icon: CupertinoIcons.doc_text,
                    color: AppColors.primary,
                    label: t.serviceList,
                  ),
                ],
              ),
              (
                title: t.catalogue,
                items: [
                  (
                    icon: CupertinoIcons.tag,
                    color: AppColors.indigo,
                    label: t.brand,
                  ),
                  (
                    icon: CupertinoIcons.person,
                    color: AppColors.orange,
                    label: t.technician,
                  ),
                  (
                    icon: CupertinoIcons.exclamationmark_triangle,
                    color: AppColors.red,
                    label: t.error,
                  ),
                ],
              ),
              (
                title: t.records,
                items: [
                  (
                    icon: CupertinoIcons.trash,
                    color: AppColors.grey,
                    label: t.bin,
                  ),
                  (
                    icon: CupertinoIcons.chart_bar,
                    color: AppColors.green,
                    label: t.revenue,
                  ),
                  (
                    icon: CupertinoIcons.gear_alt,
                    color: AppColors.grey,
                    label: t.setting,
                  ),
                ],
              ),
            ],
          ),

          // Main Content Area
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
