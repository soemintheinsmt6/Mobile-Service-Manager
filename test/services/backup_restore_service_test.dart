import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_service_manager/data/database/object_box.dart';
import 'package:mobile_service_manager/data/models/brand.dart';
import 'package:mobile_service_manager/data/models/fault.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/data/models/technician.dart';
import 'package:mobile_service_manager/data/services/backup_restore_service.dart';

import '../helpers/test_object_box.dart';

/// Picks [path] for every dialog. Null cancels it.
class _FakeFilePicker extends FilePicker {
  _FakeFilePicker(this.path);

  final String? path;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      path == null
          ? null
          : FilePickerResult(
              [PlatformFile(name: 'backup.json', size: 1, path: path)]);

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async =>
      path;
}

void main() {
  group('BackupRestoreService', () {
    late ObjectBox box;
    late BackupRestoreService service;

    setUp(() async {
      box = await openTestObjectBox();
      service = BackupRestoreService(box);
    });

    ServiceItem addService(
      ObjectBox box,
      int invoiceId,
      String customer, {
      Brand? brand,
      Technician? technician,
      List<Fault> faults = const [],
      bool isTrash = false,
    }) {
      final item = ServiceItem(
        invoiceId: invoiceId,
        customerName: customer,
        phoneNumber: '09123',
        model: 'S24',
        imei: '',
        issueDate: '2026-01-02 10:00:00',
        servicePrice: 45000,
        isTrash: isTrash,
      );
      item.brand.target = brand;
      item.technician.target = technician;
      item.setFaults(faults);
      box.insertServiceItem(item);
      return item;
    }

    /// A service as an old backup has it, without relations.
    Map<String, dynamic> serviceJson(int id, int invoiceId, String customer) =>
        {
          'id': id,
          'invoiceId': invoiceId,
          'customerName': customer,
          'phoneNumber': '09123',
          'model': 'S24',
          'imei': '',
          'issueDate': '2026-01-02 10:00:00',
        };

    Map<String, dynamic> backupOf({
      List<Object?> brands = const [],
      List<Object?> services = const [],
    }) =>
        {
          'version': '1.0',
          'data': <String, dynamic>{
            'brands': brands,
            'technicians': <Object?>[],
            'faults': <Object?>[],
            'serviceItems': services,
          },
        };

    /// What the file contains after writing and reading it.
    Object? throughJson(Object? backup) => jsonDecode(jsonEncode(backup));

    List<String> customers(ObjectBox box) =>
        [for (final e in box.serviceItemBox.getAll()) e.customerName];

    /// A database with records of every kind, as on another computer.
    Future<Object?> otherBackup() async {
      final other = await openTestObjectBox();
      // Makes the IDs differ from those in [box].
      other.deleteBrand(other.insertBrand(Brand(name: 'Unused')));

      final brand = Brand(name: 'Samsung');
      final technician = Technician(name: 'Aung');
      final faults = [Fault(name: 'Screen'), Fault(name: 'Battery')];
      other.insertBrand(brand);
      other.insertTechnician(technician);
      faults.forEach(other.insertFault);

      addService(other, 1, 'Thida',
          brand: brand, technician: technician, faults: faults);
      addService(other, 2, 'In the bin', brand: brand, isTrash: true);
      return throughJson(BackupRestoreService(other).exportData());
    }

    void expectOtherData() {
      final items = box.serviceItemBox.getAll();
      expect(items.map((e) => e.customerName), ['Thida', 'In the bin']);
      expect(items.map((e) => e.isTrash), [false, true]);

      final item = items.first;
      expect(item.invoiceId, 1);
      expect(item.servicePrice, 45000);
      expect(item.issueDate, '2026-01-02 10:00:00');
      expect(item.brand.target?.name, 'Samsung');
      expect(item.technician.target?.name, 'Aung');
      expect(
          item.faults.map((e) => e.name), unorderedEquals(['Screen', 'Battery']));
    }

    test('replace restores everything, including the bin', () async {
      box.insertBrand(Brand(name: 'Old'));
      addService(box, 9, 'Old');
      addService(box, 8, 'Old in the bin', isTrash: true);

      service.restoreData(await otherBackup(), clearExisting: true);

      expectOtherData();
      expect(box.getAllBrands().map((e) => e.name), ['Samsung']);
    });

    test('merge into an empty database restores everything', () async {
      service.restoreData(await otherBackup(), clearExisting: false);
      expectOtherData();
    });

    test('merge never overwrites a service with the same ID', () {
      final local = addService(box, 1, 'Local');

      service.restoreData(
          backupOf(services: [serviceJson(local.id, 900, 'Backup')]),
          clearExisting: false);

      expect(customers(box), ['Local', 'Backup']);
      expect(box.serviceItemBox.get(local.id)?.customerName, 'Local');
    });

    test('merge accepts an ID above those in the database', () {
      service.restoreData(backupOf(services: [serviceJson(50, 900, 'Backup')]),
          clearExisting: false);
      expect(customers(box), ['Backup']);
    });

    test('merging the same backup twice adds nothing', () async {
      final backup = await otherBackup();
      service.restoreData(backup, clearExisting: false);
      service.restoreData(backup, clearExisting: false);

      expectOtherData();
      expect(box.getAllBrands(), hasLength(1));
      expect(box.getAllTechnicians(), hasLength(1));
      expect(box.getAllFaults(), hasLength(2));
    });

    test('merge uses the existing brand, whatever its case', () {
      final brand = Brand(name: 'samsung');
      box.insertBrand(brand);

      service.restoreData(
          backupOf(brands: [
            {'id': 7, 'name': 'Samsung'}
          ], services: [
            {...serviceJson(1, 900, 'Backup'), 'brandId': 7}
          ]),
          clearExisting: false);

      expect(box.getAllBrands().map((e) => e.name), ['samsung']);
      expect(box.serviceItemBox.getAll().single.brand.targetId, brand.id);
    });

    test('merge keeps services that differ only in their faults', () {
      final fault = Fault(name: 'Screen');
      box.insertFault(fault);
      addService(box, 1, 'Thida', faults: [fault]);

      service.restoreData(backupOf(services: [serviceJson(1, 1, 'Thida')]),
          clearExisting: false);
      expect(customers(box), ['Thida', 'Thida']);
    });

    test('merge brings back a service that is only in the bin', () {
      addService(box, 1, 'Thida', isTrash: true);

      service.restoreData(backupOf(services: [serviceJson(1, 1, 'Thida')]),
          clearExisting: false);
      expect(box.getAllServiceItems(), hasLength(1));
    });

    group('a damaged backup changes nothing', () {
      final damaged = <String, Object? Function()>{
        'missing value': () => backupOf(services: [
              serviceJson(1, 900, 'Good'),
              serviceJson(2, 901, 'Bad')..remove('imei'),
            ]),
        'wrong type': () => backupOf(brands: [
              {'id': 1, 'name': 5}
            ]),
        'record that is not an object': () => backupOf(services: ['text']),
        'missing list': () => {
              'data': <String, dynamic>{'brands': <Object?>[]}
            },
        'other JSON file': () => <String, dynamic>{'name': 'something else'},
        'not an object': () => <Object?>[],
      };

      for (final MapEntry(key: name, value: backup) in damaged.entries) {
        for (final clearExisting in [true, false]) {
          test('$name, ${clearExisting ? 'replace' : 'merge'}', () {
            box.insertBrand(Brand(name: 'Local brand'));
            addService(box, 1, 'Local');

            expect(
                () =>
                    service.restoreData(backup(), clearExisting: clearExisting),
                throwsFormatException);

            expect(customers(box), ['Local']);
            expect(box.getAllBrands().map((e) => e.name), ['Local brand']);
          });
        }
      }
    });

    test('a failed transaction undoes its changes', () {
      addService(box, 1, 'Local');

      expect(
          () => box.runInTransaction(() {
                box.serviceItemBox.removeAll();
                throw StateError('disk full');
              }),
          throwsStateError);
      expect(customers(box), ['Local']);
    });

    test('a saved file restores the same data', () async {
      final folder = Directory.systemTemp.createTempSync('backup_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      addService(box, 1, 'မောင်မောင်');

      // Without the extension, which is added.
      FilePicker.platform = _FakeFilePicker('${folder.path}/backup');
      final path = await service.createBackup();
      expect(path, '${folder.path}/backup.json');

      addService(box, 2, 'Added later');
      FilePicker.platform = _FakeFilePicker(path);
      final progress = <String>[];
      expect(await service.restoreFromBackup(onProgress: progress.add), isTrue);
      expect(customers(box), ['မောင်မောင်']);
      expect(progress, isNotEmpty);
    });

    test('cancelling the file dialog changes nothing', () async {
      addService(box, 1, 'Local');
      FilePicker.platform = _FakeFilePicker(null);

      expect(await service.createBackup(), isNull);
      expect(await service.restoreFromBackup(), isFalse);
      expect(customers(box), ['Local']);
    });
  }, skip: objectBoxSkipReason);
}
