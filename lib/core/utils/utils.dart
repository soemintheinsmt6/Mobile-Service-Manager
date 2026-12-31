import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_colors.dart';

class AlwaysDisabledFocusNode extends FocusNode {
  @override
  bool get hasFocus => false;
}

final serviceStatus = ['In Progress', 'Done', 'Return', 'Free'];
final deliveryStatus = ['In Store', 'Delivered'];

Color setColor(String status) {
  switch (status) {
    case 'in_progress':
    case 'In Progress':
      return AppColors.warning;

    case 'in_store':
    case 'In Store':
      return AppColors.info;

    case 'return':
      return AppColors.danger;

    case 'done':
    case 'delivered':
      return AppColors.success;
  }
  return AppColors.neutral;
}

/// The label for a stored status or its English name, in the app's language.
String localizedStatus(AppLocalizations t, String status) =>
    switch (store(status)) {
      'in_progress' => t.inProgress,
      'done' => t.done,
      'return' => t.returnStatus,
      'free' => t.free,
      'in_store' => t.inStore,
      'delivered' => t.delivered,
      _ => status,
    };

String translate(String status) {
  switch (status) {
    case 'in_progress':
      return 'In Progress';

    case 'in_store':
      return 'In Store';

    case 'delivered':
      return 'Delivered';

    case 'done':
      return 'Done';

    case 'return':
      return 'Return';

    case 'free':
      return 'Free';
  }
  return status;
}

String store(String status) {
  switch (status) {
    case 'In Progress':
      return 'in_progress';

    case 'In Store':
      return 'in_store';

    case 'Delivered':
      return 'delivered';

    case 'Done':
      return 'done';

    case 'Return':
      return 'return';

    case 'Free':
      return 'free';
  }
  return status;
}

enum Date { specific, from, to }

Future<void> tempDeleteObjectBoxDatabase() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final isDeleted = prefs.getBool('isServiceItemsDeleted');

  if (isDeleted == null || isDeleted == false) {
    final docsDir = await getApplicationDocumentsDirectory();
    final objectBoxDir = Directory(p.join(docsDir.path, "objectbox-db"));

    if (await objectBoxDir.exists()) {
      await objectBoxDir.delete(recursive: true);
    }
    prefs.setBool('isServiceItemsDeleted', true);
  }
}

Future<void> openUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    debugPrint('Could not launch $url');
  }
}
