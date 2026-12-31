// Integration tests: Revenue calculation
//
// These tests exercise RevenueRepository end-to-end: injecting a controlled
// set of ServiceItems via MockObjectBox and verifying the Revenue object
// returned by getDailyRevenue / getRevenueForDateRange contains correct
// counts and financial totals.

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mobile_service_manager/data/models/revenue.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/data/repositories/revenue_repository.dart';

import '../repositories/service_item_repository_test.mocks.dart';

// ---------------------------------------------------------------------------
// Factory helpers
// ---------------------------------------------------------------------------

ServiceItem _item({
  required String issueDate,
  String? deliveryDate,
  String status = 'done',
  String location = 'delivered',
  int? servicePrice,
  int? expense,
  bool isTrash = false,
}) {
  return ServiceItem(
    invoiceId: 1,
    customerName: 'Test',
    phoneNumber: '09000000000',
    model: 'Model X',
    imei: '123456789012345',
    issueDate: issueDate,
    deliveryDate: deliveryDate,
    status: status,
    location: location,
    servicePrice: servicePrice,
    expense: expense,
    isTrash: isTrash,
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  late MockObjectBox mockObjectBox;
  late RevenueRepository repository;

  setUp(() {
    mockObjectBox = MockObjectBox();
    repository = RevenueRepository(mockObjectBox);
  });

  // ── 1. getDailyRevenue ────────────────────────────────────────────────────

  group('getDailyRevenue — by issueDate', () {
    test('returns zeroed Revenue when no items exist', () {
      when(mockObjectBox.getAllServiceItems()).thenReturn([]);

      final revenue = repository.getDailyRevenue(
        DateTime(2024, 6, 15),
        isIssueDate: true,
      );

      expect(revenue.totalServiceItemCount, 0);
      expect(revenue.doneCount, 0);
      expect(revenue.priceTotal, 0);
      expect(revenue.profit, 0);
    });

    test('counts items correctly for a specific date', () {
      // 3 items on 2024-06-15, 1 on a different date
      final items = [
        _item(
            issueDate: '2024-06-15',
            status: 'done',
            location: 'delivered',
            servicePrice: 50000,
            expense: 20000),
        _item(
            issueDate: '2024-06-15',
            status: 'in_progress',
            location: 'in_store',
            servicePrice: 30000,
            expense: 10000),
        _item(
            issueDate: '2024-06-15',
            status: 'return',
            location: 'in_store',
            servicePrice: 0,
            expense: 5000),
        _item(
            issueDate: '2024-06-16',
            status: 'done',
            location: 'delivered',
            servicePrice: 99000,
            expense: 1000),
      ];
      when(mockObjectBox.getAllServiceItems()).thenReturn(items);

      final revenue = repository.getDailyRevenue(
        DateTime(2024, 6, 15),
        isIssueDate: true,
      );

      expect(revenue.totalServiceItemCount, 3);
      expect(revenue.doneCount, 1);
      expect(revenue.inProgressCount, 1);
      expect(revenue.returnCount, 1);
      expect(revenue.freeCount, 0);
      expect(revenue.deliveredCount, 1);
      expect(revenue.inStoreCount, 2);
      expect(revenue.priceTotal, 80000); // 50000 + 30000 + 0
      expect(revenue.expenseTotal, 35000); // 20000 + 10000 + 5000
      expect(revenue.profit, 45000); // 80000 – 35000
    });

    test('counts all status types: done, in_progress, return, free', () {
      final items = [
        _item(issueDate: '2024-07-01', status: 'done'),
        _item(issueDate: '2024-07-01', status: 'in_progress'),
        _item(issueDate: '2024-07-01', status: 'return'),
        _item(issueDate: '2024-07-01', status: 'free'),
      ];
      when(mockObjectBox.getAllServiceItems()).thenReturn(items);

      final revenue = repository.getDailyRevenue(
        DateTime(2024, 7, 1),
        isIssueDate: true,
      );

      expect(revenue.doneCount, 1);
      expect(revenue.inProgressCount, 1);
      expect(revenue.returnCount, 1);
      expect(revenue.freeCount, 1);
      expect(revenue.totalServiceItemCount, 4);
    });

    test('handles null servicePrice and expense gracefully (treats as 0)', () {
      final items = [
        _item(
            issueDate: '2024-06-20',
            servicePrice: null,
            expense: null,
            status: 'in_progress'),
      ];
      when(mockObjectBox.getAllServiceItems()).thenReturn(items);

      final revenue = repository.getDailyRevenue(
        DateTime(2024, 6, 20),
        isIssueDate: true,
      );

      expect(revenue.priceTotal, 0);
      expect(revenue.expenseTotal, 0);
      expect(revenue.profit, 0);
    });
  });

  // ── 2. getDailyRevenue — by deliveryDate ──────────────────────────────────

  group('getDailyRevenue — by deliveryDate', () {
    test('matches on deliveryDate when isIssueDate is false', () {
      final items = [
        _item(
          issueDate: '2024-06-01',
          deliveryDate: '2024-06-15',
          status: 'done',
          location: 'delivered',
          servicePrice: 40000,
          expense: 15000,
        ),
        _item(
          issueDate: '2024-06-10',
          deliveryDate: null, // not delivered yet
          status: 'in_progress',
          location: 'in_store',
        ),
      ];
      when(mockObjectBox.getAllServiceItems()).thenReturn(items);

      final revenue = repository.getDailyRevenue(
        DateTime(2024, 6, 15),
        isIssueDate: false,
      );

      expect(revenue.totalServiceItemCount, 1);
      expect(revenue.doneCount, 1);
      expect(revenue.priceTotal, 40000);
    });

    test('returns zero counts when no item has a matching deliveryDate', () {
      final items = [
        _item(
            issueDate: '2024-06-01',
            deliveryDate: '2024-06-10',
            status: 'done'),
      ];
      when(mockObjectBox.getAllServiceItems()).thenReturn(items);

      final revenue = repository.getDailyRevenue(
        DateTime(2024, 6, 20),
        isIssueDate: false,
      );

      expect(revenue.totalServiceItemCount, 0);
    });
  });

  // ── 3. getRevenueForDateRange ─────────────────────────────────────────────

  group('getRevenueForDateRange', () {
    Revenue rangeOf(DateTime from, DateTime to, {bool isIssueDate = true}) =>
        repository.getRevenueForDateRange(from, to, isIssueDate: isIssueDate);

    test('adds up all days, including the first and the last', () {
      when(mockObjectBox.getAllServiceItems()).thenReturn([
        _item(issueDate: '2024-05-31 23:59:59', servicePrice: 1),
        _item(issueDate: '2024-06-01', servicePrice: 10000, expense: 4000),
        _item(
            issueDate: '2024-06-02 09:30:00',
            status: 'return',
            location: 'in_store',
            servicePrice: 20000,
            expense: 6000),
        _item(issueDate: '2024-06-03 23:59:59', servicePrice: 5000),
        _item(issueDate: '2024-06-04', servicePrice: 1),
      ]);

      final revenue = rangeOf(DateTime(2024, 6, 1), DateTime(2024, 6, 3));

      expect(revenue.totalServiceItemCount, 3);
      expect(revenue.doneCount, 2);
      expect(revenue.returnCount, 1);
      expect(revenue.deliveredCount, 2);
      expect(revenue.inStoreCount, 1);
      expect(revenue.priceTotal, 35000);
      expect(revenue.expenseTotal, 10000);
      expect(revenue.profit, 25000);
    });

    test('ignores the times of the chosen dates', () {
      when(mockObjectBox.getAllServiceItems()).thenReturn([
        _item(issueDate: '2024-06-01 08:00:00'),
        _item(issueDate: '2024-06-02 20:00:00'),
        _item(issueDate: '2024-06-03 08:00:00'),
      ]);

      final revenue =
          rangeOf(DateTime(2024, 6, 1, 12, 0), DateTime(2024, 6, 2, 12, 1));
      expect(revenue.totalServiceItemCount, 2);
    });

    test('by delivery date, skips services not delivered yet', () {
      when(mockObjectBox.getAllServiceItems()).thenReturn([
        _item(issueDate: '2024-06-01', deliveryDate: '2024-07-01'),
        _item(issueDate: '2024-07-01'),
      ]);

      final revenue = rangeOf(DateTime(2024, 7), DateTime(2024, 7, 31),
          isIssueDate: false);
      expect(revenue.totalServiceItemCount, 1);
    });

    test('reads the services once, however long the range is', () {
      when(mockObjectBox.getAllServiceItems()).thenReturn([]);

      rangeOf(DateTime(2020), DateTime(2024, 12, 31));
      verify(mockObjectBox.getAllServiceItems()).called(1);
    });
  });
}
