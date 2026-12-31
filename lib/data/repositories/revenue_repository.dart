import '../database/object_box.dart';
import '../models/revenue.dart';
import '../models/service_item.dart';

class RevenueRepository {
  final ObjectBox _objectBox;

  RevenueRepository(this._objectBox);

  Revenue getDailyRevenue(DateTime date,
          {int? brandId,
          int? faultId,
          int? technicianId,
          required bool isIssueDate}) =>
      getRevenueForDateRange(date, date,
          brandId: brandId,
          faultId: faultId,
          technicianId: technicianId,
          isIssueDate: isIssueDate);

  /// The totals from [fromDate] up to and including [toDate]. Only their days
  /// count, not their times.
  ///
  /// Reads the services once, however long the range is.
  Revenue getRevenueForDateRange(DateTime fromDate, DateTime toDate,
      {int? brandId,
      int? faultId,
      int? technicianId,
      required bool isIssueDate}) {
    final from = _day(fromDate.toString());
    final to = _day(toDate.toString());

    bool matches(ServiceItem item) {
      final date = isIssueDate ? item.issueDate : item.deliveryDate;
      if (date == null) return false;

      // Days are written year first, so they sort as text.
      final day = _day(date);
      return day.compareTo(from) >= 0 &&
          day.compareTo(to) <= 0 &&
          (brandId == null || item.brand.targetId == brandId) &&
          (technicianId == null || item.technician.targetId == technicianId) &&
          // Last, as it reads the faults from the database.
          (faultId == null || item.faults.any((e) => e.id == faultId));
    }

    final items = _objectBox.getAllServiceItems().where(matches).toList();

    int countStatus(String status) =>
        items.where((e) => e.status == status).length;
    int countLocation(String location) =>
        items.where((e) => e.location == location).length;

    final priceTotal = items.fold(0, (sum, e) => sum + (e.servicePrice ?? 0));
    final expenseTotal = items.fold(0, (sum, e) => sum + (e.expense ?? 0));

    return Revenue(
      date: fromDate,
      totalServiceItemCount: items.length,
      doneCount: countStatus('done'),
      inProgressCount: countStatus('in_progress'),
      returnCount: countStatus('return'),
      freeCount: countStatus('free'),
      inStoreCount: countLocation('in_store'),
      deliveredCount: countLocation('delivered'),
      priceTotal: priceTotal,
      expenseTotal: expenseTotal,
      profit: priceTotal - expenseTotal,
    );
  }

  /// The day in a stored date, such as `2026-01-31 10:15:00.000`.
  static String _day(String date) => date.split(' ').first;
}
