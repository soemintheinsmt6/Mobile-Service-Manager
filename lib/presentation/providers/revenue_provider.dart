import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_manager/presentation/providers/repository_providers.dart';
import '../../data/models/revenue.dart';
import '../../data/repositories/revenue_repository.dart';

final revenueNotifierProvider =
    StateNotifierProvider<RevenueNotifier, Revenue?>((ref) {
  final repo = ref.watch(revenueRepositoryProvider);
  return RevenueNotifier(repo);
});

// Provider for selected date in revenue screen
final selectedRevenueDateProvider =
    StateProvider<DateTime>((ref) => DateTime.now());

// Provider for total revenue data (single summary)
final totalRevenueProvider = StateProvider<Revenue?>((ref) => null);

// Notifier for managing revenue screen state - now returns single DailyRevenue
class RevenueNotifier extends StateNotifier<Revenue?> {
  final RevenueRepository repository;

  RevenueNotifier(this.repository) : super(null);

  void loadDailyRevenue(DateTime date,
      {int? brandId,
      int? faultId,
      int? technicianId,
      bool isIssueDate = true}) {
    final dailyRevenue = repository.getDailyRevenue(date,
        brandId: brandId,
        faultId: faultId,
        technicianId: technicianId,
        isIssueDate: isIssueDate);
    state = dailyRevenue;
  }

  void loadRevenueForDateRange(DateTime fromDate, DateTime toDate,
      {int? brandId,
      int? faultId,
      int? technicianId,
      bool isIssueDate = true}) {
    state = repository.getRevenueForDateRange(fromDate, toDate,
        brandId: brandId,
        faultId: faultId,
        technicianId: technicianId,
        isIssueDate: isIssueDate);
  }
}
