import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_service_manager/data/database/object_box.dart';

const _library = 'macos/Pods/ObjectBox/ObjectBox.xcframework/'
    'macos-arm64_x86_64/ObjectBox.framework/ObjectBox';

/// Why tests with a real database can't run here, or null if they can.
final String? objectBoxSkipReason = Platform.isMacOS &&
        File(_library).existsSync()
    ? null
    : 'Needs the ObjectBox library: run "flutter build macos" on a Mac first.';

/// Opens an empty database in a temporary folder, deleted after the test.
Future<ObjectBox> openTestObjectBox() async {
  // ObjectBox uses the library if the process has already loaded it.
  DynamicLibrary.open(File(_library).absolute.path);

  final directory = Directory.systemTemp.createTempSync('objectbox_test');
  final box = await ObjectBox.create(directory: directory.path);
  addTearDown(() {
    box.closeStore();
    directory.deleteSync(recursive: true);
  });
  return box;
}
