import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:objectbox/objectbox.dart';

import '../database/object_box.dart';
import '../models/brand.dart';
import '../models/fault.dart';
import '../models/item.dart';
import '../models/service_item.dart';
import '../models/technician.dart';

class BackupRestoreService {
  final ObjectBox _box;

  BackupRestoreService(this._box);

  /// Saves all data to a file the user picks. Returns its path, or null if
  /// the user cancels.
  Future<String?> createBackup() async {
    final json = await compute(_encode, exportData());

    final time = DateFormat('yyyy_MMM_dd_h_mm_a').format(DateTime.now());
    var path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Backup File',
      fileName: 'mobile_service_manager_backup_$time.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (path == null) return null;

    if (!path.toLowerCase().endsWith('.json')) path = '$path.json';
    await File(path).writeAsString(json);
    return path;
  }

  /// Restores a file the user picks. Returns false if the user cancels.
  ///
  /// See [restoreData] for what happens to the existing data.
  Future<bool> restoreFromBackup({
    bool clearExisting = true,
    void Function(String)? onProgress,
  }) async {
    onProgress?.call('Selecting backup file...');
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      dialogTitle: 'Select Backup File',
    );
    final path = result?.files.single.path;
    if (path == null) return false;

    onProgress?.call('Reading backup file...');
    final backup = await compute(jsonDecode, await File(path).readAsString());

    onProgress?.call('Restoring data...');
    // Let the message appear: saving blocks the app until it is done.
    await Future.delayed(const Duration(milliseconds: 50));
    restoreData(backup, clearExisting: clearExisting);
    return true;
  }

  /// All data in the backup format, including the services in the bin.
  Map<String, dynamic> exportData() => {
        'version': '1.0',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'brands': [for (final e in _box.getAllBrands()) e.toJson()],
          'technicians': [for (final e in _box.getAllTechnicians()) e.toJson()],
          'faults': [for (final e in _box.getAllFaults()) e.toJson()],
          'serviceItems': [
            for (final e in _box.serviceItemBox.getAll()) e.toJson()
          ],
        },
      };

  /// Replaces the existing data with [backup], or adds what is missing if
  /// [clearExisting] is false. Merging never changes an existing record.
  ///
  /// Restores everything or nothing: throws a [FormatException] before
  /// changing any data if the backup is damaged, and undoes all changes if
  /// saving fails.
  void restoreData(Object? backup, {required bool clearExisting}) {
    final data = _BackupData.parse(backup);

    _box.runInTransaction(() {
      if (clearExisting) {
        _box.serviceItemBox.removeAll();
        _box.brandBox.removeAll();
        _box.technicianBox.removeAll();
        _box.faultBox.removeAll();
      }

      final brands = _saveNamed(_box.brandBox, data.brands);
      final technicians = _saveNamed(_box.technicianBox, data.technicians);
      final faults = _saveNamed(_box.faultBox, data.faults);

      final existing = _box.serviceItemBox.getAll();
      final allKeys = existing.map(_duplicateKey).toSet();
      final activeKeys =
          existing.where((e) => !e.isTrash).map(_duplicateKey).toSet();

      for (final (:item, :brandId, :technicianId, :faultIds)
          in data.services) {
        item.brand.target = brands[brandId];
        item.technician.target = technicians[technicianId];
        item.setFaults([
          for (final id in faultIds)
            if (faults[id] case final fault?) fault
        ]);

        // A service that is only in the bin here comes back if the backup
        // has it outside the bin.
        final keys = item.isTrash ? allKeys : activeKeys;
        if (!keys.contains(_duplicateKey(item))) _box.insertServiceItem(item);
      }
    });
  }

  /// Saves the [records] whose name is new. Returns the saved record for each
  /// ID in the backup, as IDs differ between databases.
  Map<int, T> _saveNamed<T extends Item>(Box<T> box, List<T> records) {
    final existing = <String, T>{};
    for (final record in box.getAll()) {
      existing.putIfAbsent(record.name.toLowerCase(), () => record);
    }

    final saved = <int, T>{};
    for (final record in records) {
      final backupId = record.id;
      var match = existing[record.name.toLowerCase()];
      if (match == null) {
        record.id = 0; // ObjectBox assigns a new ID.
        box.put(record);
        match = record;
      }
      saved[backupId] = match;
    }
    return saved;
  }

  /// Services with equal keys are the same service.
  static Object _duplicateKey(ServiceItem item) {
    String normalize(String text) => text.toLowerCase().trim();

    final faults = item.faults.map((e) => normalize(e.name)).toSet().toList()
      ..sort();
    final brand = item.brand.target;

    return (
      item.invoiceId,
      normalize(item.customerName),
      normalize(item.model),
      item.issueDate,
      brand == null ? null : normalize(brand.name),
      faults.join('\n'),
    );
  }

  static String _encode(Map<String, dynamic> backup) =>
      const JsonEncoder.withIndent('  ').convert(backup);
}

/// A service from a backup, with the IDs its relations have there.
typedef _BackupService = ({
  ServiceItem item,
  int? brandId,
  int? technicianId,
  List<int> faultIds,
});

/// The checked contents of a backup file.
class _BackupData {
  _BackupData._(this.brands, this.technicians, this.faults, this.services);

  factory _BackupData.parse(Object? backup) {
    if (backup case {'data': final Map<String, dynamic> data}) {
      return _BackupData._(
        _parseList(data, 'brands', Brand.fromJson),
        _parseList(data, 'technicians', Technician.fromJson),
        _parseList(data, 'faults', Fault.fromJson),
        _parseList(data, 'serviceItems', _parseService),
      );
    }
    throw const FormatException('This is not a backup file.');
  }

  final List<Brand> brands;
  final List<Technician> technicians;
  final List<Fault> faults;
  final List<_BackupService> services;

  static List<T> _parseList<T>(Map<String, dynamic> data, String key,
      T Function(Map<String, dynamic>) parse) {
    final records = data[key];
    if (records is! List) {
      throw FormatException('The backup file has no "$key".');
    }

    return [
      for (final (index, record) in records.indexed)
        _parseRecord(record, parse, '"$key" record ${index + 1}'),
    ];
  }

  static T _parseRecord<T>(
      Object? record, T Function(Map<String, dynamic>) parse, String name) {
    try {
      return parse(record as Map<String, dynamic>);
    } on TypeError {
      // A value is missing or has the wrong type.
      throw FormatException('The backup file is damaged at $name.');
    }
  }

  static _BackupService _parseService(Map<String, dynamic> json) => (
        // Without the ID from the backup: here it may belong to another
        // service, which saving would overwrite.
        item: ServiceItem(
          invoiceId: json['invoiceId'] as int,
          customerName: json['customerName'] as String,
          phoneNumber: json['phoneNumber'] as String,
          model: json['model'] as String,
          imei: json['imei'] as String,
          issueDate: json['issueDate'] as String,
          deliveryDate: json['deliveryDate'] as String?,
          expense: json['expense'] as int?,
          servicePrice: json['servicePrice'] as int?,
          simIncluded: json['simIncluded'] as bool? ?? false,
          sdIncluded: json['sdIncluded'] as bool? ?? false,
          remark: json['remark'] as String?,
          status: json['status'] as String? ?? 'in_progress',
          location: json['location'] as String? ?? 'in_store',
          isTrash: json['isTrash'] as bool? ?? false,
        ),
        brandId: json['brandId'] as int?,
        technicianId: json['technicianId'] as int?,
        faultIds: [
          for (final id in json['faultIds'] as List? ?? const []) id as int
        ],
      );
}
