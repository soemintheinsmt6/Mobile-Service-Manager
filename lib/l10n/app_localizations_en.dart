// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get add => 'Add';

  @override
  String get backupDescription =>
      'Create a backup of all your data including brands, technicians, faults, and service items.';

  @override
  String get backupError => 'Error creating backup:';

  @override
  String get backupSuccess => 'Backup created successfully at:';

  @override
  String get bin => 'Trash';

  @override
  String get brand => 'Brand';

  @override
  String get brandEmpty => 'Brand is empty';

  @override
  String get burmese => 'မြန်မာ';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmRestore => 'Confirm Restore';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get customerName => 'Customer Name';

  @override
  String get customerNameEmpty => 'Customer Name is empty';

  @override
  String get date => 'Date';

  @override
  String get dateType => 'Date Type';

  @override
  String get delivery => 'Delivery';

  @override
  String get deliveryDate => 'Delivery Date';

  @override
  String get deliveryStatus => 'Delivery Status';

  @override
  String get english => 'English';

  @override
  String get error => 'Error';

  @override
  String get errorFieldEmpty => 'Error field is empty';

  @override
  String get expense => 'Expense';

  @override
  String get fromDate => 'From Date';

  @override
  String get fromDateRequired => 'From Date is needed to fill';

  @override
  String get imei => 'IMEI';

  @override
  String get invoiceId => 'Invoice ID';

  @override
  String get invoiceIdInvalid => 'Invoice ID is invalid';

  @override
  String get issueDate => 'Issue Date';

  @override
  String itemsPerPage(Object count) {
    return '$count items per page |';
  }

  @override
  String get language => 'Language';

  @override
  String get mergeData => 'Merge Data';

  @override
  String get mergeWarning =>
      'This will merge the backup data with existing data. Are you sure?';

  @override
  String get model => 'Model';

  @override
  String get modelEmpty => 'Model is empty';

  @override
  String get no => 'No.';

  @override
  String get noDateSelected => 'No Date Selected';

  @override
  String get ofLabel => 'of';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get phoneNo => 'Phone No.';

  @override
  String get pleaseAddSpecificDate => 'Please add Specific date';

  @override
  String get price => 'Price';

  @override
  String get remark => 'Remark';

  @override
  String get replaceAllData => 'Replace All Data';

  @override
  String get replaceWarning =>
      'This will replace all current data with the backup data. Are you sure?';

  @override
  String get reset => 'Reset';

  @override
  String get restore => 'Restore';

  @override
  String get restoreData => 'Restore Data';

  @override
  String get restoreDescription =>
      'Restore data from a backup file. This will replace/merge your current data.';

  @override
  String get restoreError => 'Error restoring backup:';

  @override
  String get restoreSuccess => 'Data restored successfully';

  @override
  String get results => 'results';

  @override
  String get revenue => 'Revenue';

  @override
  String get search => 'Search';

  @override
  String get list => 'List';

  @override
  String get serviceList => 'Service List';

  @override
  String get serviceStatus => 'Service Status';

  @override
  String get setting => 'Setting';

  @override
  String get settings => 'Backup & Restore';

  @override
  String get specificDate => 'Specific Date';

  @override
  String get status => 'Status';

  @override
  String get technician => 'Technician';

  @override
  String get toDate => 'To Date';

  @override
  String get toDateRequired => 'To Date is needed to fill';

  @override
  String get addBrand => 'Add Brand';

  @override
  String get addError => 'Add Error';

  @override
  String get addTechnician => 'Add Technician';

  @override
  String get save => 'Save';

  @override
  String get profit => 'Profit';

  @override
  String get revenueReport => 'Revenue Report';

  @override
  String get submit => 'Submit';

  @override
  String get noDataAvailable => 'No data available for selected date(s)';

  @override
  String get selectDate => 'Select Date';

  @override
  String get fromDateToDate => 'From Date - To Date';

  @override
  String get fromLabel => 'From';

  @override
  String get toLabel => 'To';

  @override
  String get deletedServiceList => 'Deleted Service List';

  @override
  String get rowsPerPage => 'Rows per page';

  @override
  String get deliveryDateRequired => 'Delivery Date is needed to fill';

  @override
  String get byLabel => 'by';

  @override
  String get done => 'Done';

  @override
  String get inProgress => 'In Progress';

  @override
  String get returnStatus => 'Return';

  @override
  String get free => 'Free';

  @override
  String get inStore => 'In Store';

  @override
  String get delivered => 'Delivered';

  @override
  String get financialSummary => 'Financial Summary';

  @override
  String get totalIncome => 'Total Income';

  @override
  String get totalExpense => 'Total Expense';

  @override
  String get netProfit => 'Net Profit';

  @override
  String get totalItems => 'Total Items';

  @override
  String get profitMargin => 'Profit Margin';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get update => 'Update';

  @override
  String get close => 'Close';

  @override
  String get about => 'About';

  @override
  String get export => 'Export';

  @override
  String get exportFailed => 'Export failed';

  @override
  String get deleteTitle => 'Delete?';

  @override
  String get deleteMessage => 'Are you sure you want to delete this?';

  @override
  String get newService => 'New Service';

  @override
  String get editService => 'Edit Service';

  @override
  String get customer => 'Customer';

  @override
  String get device => 'Device';

  @override
  String get repair => 'Repair';

  @override
  String get accessories => 'Accessories';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get emptyServices => 'No services today';

  @override
  String get emptyServicesHint => 'New services you add will appear here.';

  @override
  String get emptySearch => 'No matching services';

  @override
  String get emptySearchHint => 'Try changing or resetting the search.';

  @override
  String get emptyBin => 'The trash is empty';

  @override
  String get emptyBinHint => 'Deleted services will appear here.';

  @override
  String serviceRestored(Object invoiceId) {
    return 'Invoice $invoiceId was restored';
  }

  @override
  String servicesRestored(Object count) {
    return '$count services were restored';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get emptyCatalog => 'Nothing here yet';

  @override
  String get contactMe => 'Contact';

  @override
  String get workshop => 'Workshop';

  @override
  String get catalogue => 'Catalogue';

  @override
  String get records => 'Records';

  @override
  String get searchHint => 'Invoice, name, phone';

  @override
  String get moreFilters => 'More filters';

  @override
  String get none => 'None';

  @override
  String get required => 'Required';

  @override
  String get optional => 'Optional';

  @override
  String get payment => 'Payment';

  @override
  String get discard => 'Discard';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardMessage => 'This service has changes that are not saved.';
}
