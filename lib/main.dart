import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/providers/locale_provider.dart';
import 'package:mobile_service_manager/presentation/providers/object_box_provider.dart';
import 'package:mobile_service_manager/presentation/screens/brand_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/fault_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/revenue_screen.dart';
import 'package:mobile_service_manager/presentation/screens/service_item_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/setting_screen.dart';
import 'package:mobile_service_manager/presentation/screens/technician_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/trash_list_screen.dart';
import 'package:mobile_service_manager/presentation/widgets/legacy_packages.dart';
import 'package:window_size/window_size.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/constants.dart';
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

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    _onTabSelectedToLog(index);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final navLabels = [
      t?.list ?? 'List',
      t?.brand ?? 'Brand',
      t?.technician ?? 'Technician',
      t?.error ?? 'Error',
      t?.bin ?? 'Bin',
      t?.revenue ?? 'Revenue',
      t?.setting ?? 'Setting',
    ];

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onItemTapped,
            labelType: NavigationRailLabelType.all,
            scrollable: true,
            minWidth: 92,
            backgroundColor: AppColors.navigationBackground,
            indicatorColor: AppColors.navigationIndicator,
            selectedLabelTextStyle: kDefaultTextStyle.copyWith(
              color: AppColors.navigationSelected,
              fontWeight: FontWeight.w500,
            ),
            unselectedLabelTextStyle: kDefaultTextStyle.copyWith(
              color: AppColors.navigationUnselected,
            ),
            destinations: [
              _navigationItem(
                  icon: Icons.assignment_outlined, text: navLabels[0]),
              _navigationItem(
                  icon: Icons.phone_android_rounded, text: navLabels[1]),
              _navigationItem(
                  icon: Icons.engineering_outlined, text: navLabels[2]),
              _navigationItem(
                  icon: Icons.error_outline_rounded, text: navLabels[3]),
              _navigationItem(icon: Icons.delete_outline, text: navLabels[4]),
              _navigationItem(
                  icon: Icons.bar_chart_rounded, text: navLabels[5]),
              _navigationItem(
                  icon: Icons.settings_outlined, text: navLabels[6]),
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

  NavigationRailDestination _navigationItem(
      {required IconData icon, required String text}) {
    return NavigationRailDestination(
      icon: Icon(icon, color: AppColors.navigationUnselected),
      selectedIcon: Icon(icon, color: AppColors.navigationSelected),
      label: Text(text),
    );
  }
}
