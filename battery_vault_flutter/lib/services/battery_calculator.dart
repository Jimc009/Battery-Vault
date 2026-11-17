import 'dart:math' as math;
import '../models/models.dart';

class FleetStats {
  final int totalCount;
  final int healthyCount;
  final int attentionCount;
  final int overdueCount;
  final int healthyPercent;

  const FleetStats({
    required this.totalCount,
    required this.healthyCount,
    required this.attentionCount,
    required this.overdueCount,
    required this.healthyPercent,
  });

  @override
  String toString() =>
      'FleetStats(total: $totalCount, healthy: $healthyCount, attention: $attentionCount, overdue: $overdueCount, healthy%: $healthyPercent%)';
}

class BatteryCalculator {
  BatteryCalculator._();

  /// Parses date string safely. If invalid, falls back to [fallback] or DateTime.now().
  static DateTime parseDate(String dateString, [DateTime? fallback]) {
    try {
      return DateTime.parse(dateString);
    } catch (_) {
      return fallback ?? DateTime.now();
    }
  }

  /// Calculates elapsed days since the last charged date.
  static int calculateDaysSinceCharge(String lastChargedDate, [DateTime? now]) {
    final currentDate = now ?? DateTime.now();
    final chargedDate = parseDate(lastChargedDate, currentDate);
    final diffMs = currentDate.millisecondsSinceEpoch - chargedDate.millisecondsSinceEpoch;
    final days = (diffMs / (1000 * 60 * 60 * 24)).floor();
    return math.max(0, days);
  }

  /// Calculates remaining safe days before the device should be recharged.
  static int calculateDaysUntilRecharge(int maxStorageInterval, String lastChargedDate, [DateTime? now]) {
    final daysSinceCharge = calculateDaysSinceCharge(lastChargedDate, now);
    return maxStorageInterval - daysSinceCharge;
  }

  /// Evaluates effective runtime risk dynamically based on cell interval state.
  /// Matches Dashboard.tsx getEffectiveRisk:
  /// - If daysUntilRecharge <= 0: Critical
  /// - If daysUntilRecharge <= 5: High
  /// - Inherent Critical: Critical
  /// - Inherent High: High
  /// - Inherent Medium: Medium
  /// - Default: Low
  static BatteryRisk calculateEffectiveRisk(BatteryDevice device, [DateTime? now]) {
    final daysUntilRecharge = calculateDaysUntilRecharge(device.maxStorageInterval, device.lastChargedDate, now);

    if (daysUntilRecharge <= 0) return BatteryRisk.critical;
    if (daysUntilRecharge <= 5) return BatteryRisk.high;
    if (device.risk == BatteryRisk.critical) return BatteryRisk.critical;
    if (device.risk == BatteryRisk.high) return BatteryRisk.high;
    if (device.risk == BatteryRisk.medium) return BatteryRisk.medium;
    return BatteryRisk.low;
  }

  /// Calculates progress bar percentage of storage interval elapsed. Clamped between 5% and 100%.
  static double calculateStorageProgressPercent(int maxStorageInterval, String lastChargedDate, [DateTime? now]) {
    if (maxStorageInterval <= 0) return 100.0;
    final daysSinceCharge = calculateDaysSinceCharge(lastChargedDate, now);
    final ratio = (daysSinceCharge / maxStorageInterval) * 100.0;
    return math.max(5.0, math.min(ratio, 100.0));
  }

  /// Checks if device is overdue for recharge.
  static bool isDeviceOverdue(BatteryDevice device, [DateTime? now]) {
    return calculateDaysUntilRecharge(device.maxStorageInterval, device.lastChargedDate, now) <= 0;
  }

  /// Computes fleet health status metrics.
  static FleetStats calculateFleetStats(List<BatteryDevice> devices, [DateTime? now]) {
    final totalCount = devices.length;
    if (totalCount == 0) {
      return const FleetStats(
        totalCount: 0,
        healthyCount: 0,
        attentionCount: 0,
        overdueCount: 0,
        healthyPercent: 100,
      );
    }

    int healthyCount = 0;
    int attentionCount = 0;
    int overdueCount = 0;

    for (final device in devices) {
      final risk = calculateEffectiveRisk(device, now);
      if (risk == BatteryRisk.critical) {
        overdueCount++;
      } else if (risk == BatteryRisk.high) {
        attentionCount++;
      } else {
        healthyCount++;
      }
    }

    final healthyPercent = ((healthyCount / totalCount) * 100).round();

    return FleetStats(
      totalCount: totalCount,
      healthyCount: healthyCount,
      attentionCount: attentionCount,
      overdueCount: overdueCount,
      healthyPercent: healthyPercent,
    );
  }

  /// Returns devices with the most charge events recorded.
  static List<BatteryDevice> getMostActiveDevices(List<BatteryDevice> devices, {int limit = 3}) {
    final list = List<BatteryDevice>.from(devices);
    list.sort((a, b) => b.chargeHistory.length.compareTo(a.chargeHistory.length));
    return list.take(limit).toList();
  }

  /// Returns devices with the longest inactive period since last charged.
  static List<BatteryDevice> getInactiveRisks(List<BatteryDevice> devices, {int limit = 3}) {
    final list = List<BatteryDevice>.from(devices);
    list.sort((a, b) {
      final dateA = parseDate(a.lastChargedDate).millisecondsSinceEpoch;
      final dateB = parseDate(b.lastChargedDate).millisecondsSinceEpoch;
      return dateA.compareTo(dateB);
    });
    return list.take(limit).toList();
  }

  /// Returns devices with registered warranty expiration, sorted by expiry.
  static List<BatteryDevice> getUpcomingWarranties(List<BatteryDevice> devices, {int limit = 3}) {
    final list = devices.where((d) => d.warrantyExpiry != null && d.warrantyExpiry!.trim().isNotEmpty).toList();
    list.sort((a, b) {
      final dateA = parseDate(a.warrantyExpiry!).millisecondsSinceEpoch;
      final dateB = parseDate(b.warrantyExpiry!).millisecondsSinceEpoch;
      return dateA.compareTo(dateB);
    });
    return list.take(limit).toList();
  }

  /// Calculates remaining warranty days. Returns negative if expired.
  static int calculateRemainingWarrantyDays(String warrantyExpiry, [DateTime? now]) {
    final currentDate = now ?? DateTime.now();
    final expiryDate = parseDate(warrantyExpiry, currentDate);
    final diffMs = expiryDate.millisecondsSinceEpoch - currentDate.millisecondsSinceEpoch;
    return (diffMs / (1000 * 60 * 60 * 24)).ceil();
  }
}
