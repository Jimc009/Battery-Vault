import '../models/models.dart';

class KitStats {
  final int total;
  final int healthy;
  final int chargeNeeded;
  final int readyPercent;
  final List<BatteryDevice> kitDevices;

  const KitStats({
    required this.total,
    required this.healthy,
    required this.chargeNeeded,
    required this.readyPercent,
    required this.kitDevices,
  });

  @override
  String toString() =>
      'KitStats(total: $total, healthy: $healthy, chargeNeeded: $chargeNeeded, ready%: $readyPercent%)';
}

class KitService {
  KitService._();

  /// Computes readiness metrics for a collection kit.
  static KitStats getKitStats(CollectionKit kit, List<BatteryDevice> allDevices) {
    final kitDevices = allDevices.where((d) => d.kitId == kit.id).toList();
    final total = kitDevices.length;
    final healthy = kitDevices.where((d) => d.risk == BatteryRisk.low || d.risk == BatteryRisk.medium).length;
    final chargeNeeded = kitDevices.where((d) => d.risk == BatteryRisk.high || d.risk == BatteryRisk.critical).length;
    final readyPercent = total > 0 ? ((healthy / total) * 100).round() : 100;

    return KitStats(
      total: total,
      healthy: healthy,
      chargeNeeded: chargeNeeded,
      readyPercent: readyPercent,
      kitDevices: kitDevices,
    );
  }

  /// Bulk charges all devices belonging to a kit.
  static List<BatteryDevice> bulkChargeKit({
    required String kitId,
    required List<BatteryDevice> devices,
    DateTime? timestamp,
  }) {
    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    return devices.map((d) {
      if (d.kitId == kitId) {
        final bulkEvent = ChargeEvent(
          id: 'bulk-${now.millisecondsSinceEpoch}-${d.id}',
          date: today,
          action: ChargeEventAction.charge,
          notes: 'Bulk charge complete via Collection Kit care plan.',
        );

        return d.copyWith(
          lastChargedDate: today,
          risk: BatteryRisk.low,
          chargeHistory: [
            bulkEvent,
            ...d.chargeHistory,
          ],
        );
      }
      return d;
    }).toList();
  }

  /// Creates a new kit.
  static CollectionKit createKit({
    required String name,
    required String description,
    String icon = 'Folder',
    List<String> deviceIds = const [],
    String? id,
  }) {
    return CollectionKit(
      id: id ?? 'kit-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      icon: icon,
      deviceIds: deviceIds,
    );
  }

  /// Removes a kit and disassociates its devices (sets their kitId to null).
  static ({List<CollectionKit> kits, List<BatteryDevice> devices}) deleteKit({
    required String kitId,
    required List<CollectionKit> kits,
    required List<BatteryDevice> devices,
  }) {
    final updatedKits = kits.where((k) => k.id != kitId).toList();
    final updatedDevices = devices.map((d) => d.kitId == kitId ? d.copyWith(clearKitId: true) : d).toList();
    return (kits: updatedKits, devices: updatedDevices);
  }
}
