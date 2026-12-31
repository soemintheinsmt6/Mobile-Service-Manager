import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/data/repositories/service_item_repository.dart';
import 'package:mobile_service_manager/presentation/providers/service_item_provider.dart';

import '../helpers/test_object_box.dart';

void main() {
  group('Searching a real database', () {
    late ServiceItemRepository repository;

    setUp(() async {
      final box = await openTestObjectBox();
      repository = ServiceItemRepository(box);

      void add(int invoiceId, String customer, String phone, String issueDate,
              {bool isTrash = false}) =>
          box.insertServiceItem(ServiceItem(
            invoiceId: invoiceId,
            customerName: customer,
            phoneNumber: phone,
            model: 'S24',
            imei: '',
            issueDate: issueDate,
            isTrash: isTrash,
          ));

      add(30, 'Aung Kyaw', '0911', '2026-03-01 10:00:00');
      add(20, 'Thida', '0920', '2026-01-01 10:00:00');
      add(12, 'Aung Aung', '0912', '2026-02-01 08:00:00.000');
      add(11, 'aung min', '0913', '2026-02-01 08:00:00.000');
      add(10, 'Aung Hla', '0914', '2026-02-01');
      add(99, 'Aung in the bin', '0999', '2026-01-01', isTrash: true);
    });

    test('sorts by date and time, then by invoice ID', () {
      expect(repository.searchServiceItems().map((e) => e.invoiceId),
          [20, 10, 11, 12, 30]);
    });

    test('quick search finds names in any case, but not in the bin', () {
      final notifier = ServiceItemsNotifier(repository)..quickSearch('AUNG');
      expect(notifier.state.map((e) => e.invoiceId), [10, 11, 12, 30]);
    });

    test('quick search finds a number once as an invoice ID or phone', () {
      // 20 is both the invoice ID and part of the phone number of Thida.
      final notifier = ServiceItemsNotifier(repository)..quickSearch('20');
      expect(notifier.state.map((e) => e.customerName), ['Thida']);

      notifier.quickSearch('12');
      expect(notifier.state.map((e) => e.customerName), ['Aung Aung']);
    });
  }, skip: objectBoxSkipReason);
}
