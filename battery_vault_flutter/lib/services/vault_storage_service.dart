import 'dart:convert';
import '../models/models.dart';
import 'battery_calculator.dart';
import 'initial_data.dart';

class VaultBackupData {
  final String version;
  final String exportedAt;
  final List<BatteryDevice> devices;
  final List<CollectionKit> kits;

  const VaultBackupData({
    required this.version,
    required this.exportedAt,
    required this.devices,
    required this.kits,
  });

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'exportedAt': exportedAt,
      'devices': devices.map((d) => d.toJson()).toList(),
      'kits': kits.map((k) => k.toJson()).toList(),
    };
  }

  factory VaultBackupData.fromJson(Map<String, dynamic> json) {
    final devicesList = (json['devices'] as List<dynamic>?)
            ?.map((d) => BatteryDevice.fromJson(d as Map<String, dynamic>))
            .toList() ??
        const [];

    final kitsList = (json['kits'] as List<dynamic>?)
            ?.map((k) => CollectionKit.fromJson(k as Map<String, dynamic>))
            .toList() ??
        const [];

    return VaultBackupData(
      version: json['version'] as String? ?? '2.4.0-stable',
      exportedAt: json['exportedAt'] as String? ?? DateTime.now().toIso8601String(),
      devices: devicesList,
      kits: kitsList,
    );
  }
}

class VaultStorageService {
  List<BatteryDevice> _devices;
  List<CollectionKit> _kits;
  final List<UserProfile> _profiles;
  String _activeProfileId;

  VaultStorageService({
    List<BatteryDevice>? devices,
    List<CollectionKit>? kits,
    List<UserProfile>? profiles,
    String? activeProfileId,
  })  : _devices = devices != null ? List.from(devices) : List.from(InitialData.initialDevices),
        _kits = kits != null ? List.from(kits) : List.from(InitialData.initialKits),
        _profiles = profiles != null ? List.from(profiles) : List.from(InitialData.defaultProfiles),
        _activeProfileId = activeProfileId ?? (profiles?.firstOrNull?.id ?? 'prof-1');

  List<BatteryDevice> get devices => List.unmodifiable(_devices);
  List<CollectionKit> get kits => List.unmodifiable(_kits);
  List<UserProfile> get profiles => List.unmodifiable(_profiles);
  String get activeProfileId => _activeProfileId;

  UserProfile? get activeProfile =>
      _profiles.firstWhere((p) => p.id == _activeProfileId, orElse: () => _profiles.first);

  // ----------------------------------------------------------------------
  // Device CRUD & Maintenance Actions
  // ----------------------------------------------------------------------

  BatteryDevice? findDeviceById(String id) {
    try {
      return _devices.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  void addDevice(BatteryDevice device) {
    _devices.insert(0, device);
  }

  void updateDevice(BatteryDevice updatedDevice) {
    final index = _devices.indexWhere((d) => d.id == updatedDevice.id);
    if (index != -1) {
      _devices[index] = updatedDevice;
    }
  }

  void deleteDevice(String deviceId) {
    _devices.removeWhere((d) => d.id == deviceId);
  }

  /// Registers device as charged today, resets effective risk to Low.
  BatteryDevice? quickCharge(String deviceId, [DateTime? timestamp]) {
    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    final index = _devices.indexWhere((d) => d.id == deviceId);
    if (index == -1) return null;

    final device = _devices[index];
    final chargeEvent = ChargeEvent(
      id: 'charge-${now.millisecondsSinceEpoch}',
      date: today,
      action: ChargeEventAction.charge,
      notes: 'Quick charge cycle recorded via device dashboard.',
    );

    final updated = device.copyWith(
      lastChargedDate: today,
      risk: BatteryRisk.low,
      chargeHistory: [
        chargeEvent,
        ...device.chargeHistory,
      ],
    );

    _devices[index] = updated;
    return updated;
  }

  /// Marks device as used today.
  BatteryDevice? markUsed(String deviceId, [DateTime? timestamp]) {
    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    final index = _devices.indexWhere((d) => d.id == deviceId);
    if (index == -1) return null;

    final device = _devices[index];
    final useEvent = ChargeEvent(
      id: 'use-${now.millisecondsSinceEpoch}',
      date: today,
      action: ChargeEventAction.use,
      notes: 'Device marked as used today.',
    );

    final updated = device.copyWith(
      lastUsedDate: today,
      chargeHistory: [
        useEvent,
        ...device.chargeHistory,
      ],
    );

    _devices[index] = updated;
    return updated;
  }

  /// Replaces internal cells, restoring 100% confidence and Low risk.
  BatteryDevice? replaceBattery(String deviceId, [DateTime? timestamp]) {
    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    final index = _devices.indexWhere((d) => d.id == deviceId);
    if (index == -1) return null;

    final device = _devices[index];
    final replaceEvent = ChargeEvent(
      id: 'replace-${now.millisecondsSinceEpoch}',
      date: today,
      action: ChargeEventAction.replace,
      notes: 'Replaced complete internal rechargeable cells. Restored baseline health.',
    );

    final updated = device.copyWith(
      confidence: 100,
      risk: BatteryRisk.low,
      chargeHistory: [
        replaceEvent,
        ...device.chargeHistory,
      ],
    );

    _devices[index] = updated;
    return updated;
  }

  /// Assigns an NFC tag string to a device.
  BatteryDevice? assignNfcTag(String deviceId, String nfcTag) {
    final index = _devices.indexWhere((d) => d.id == deviceId);
    if (index == -1) return null;

    final updated = _devices[index].copyWith(nfcTag: nfcTag);
    _devices[index] = updated;
    return updated;
  }

  /// Simulates scanning an NFC tag. If matched, logs a quick-tap charge event.
  BatteryDevice? scanNfcTag(String nfcTag, [DateTime? timestamp]) {
    final index = _devices.indexWhere((d) => d.nfcTag == nfcTag);
    if (index == -1) return null;

    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];
    final device = _devices[index];

    final scanEvent = ChargeEvent(
      id: 'nfc-evt-${now.millisecondsSinceEpoch}',
      date: today,
      action: ChargeEventAction.charge,
      notes: 'Charged via NFC Quick-Tap scan ($nfcTag).',
    );

    final updated = device.copyWith(
      lastChargedDate: today,
      risk: BatteryRisk.low,
      chargeHistory: [
        scanEvent,
        ...device.chargeHistory,
      ],
    );

    _devices[index] = updated;
    return updated;
  }

  // ----------------------------------------------------------------------
  // Filter & Search Logic
  // ----------------------------------------------------------------------

  /// Filters devices by search query and risk status ('all', 'healthy', 'attention', 'overdue').
  List<BatteryDevice> filterDevices({
    String query = '',
    String filterStatus = 'all',
    DateTime? referenceDate,
  }) {
    final trimmedQuery = query.trim().toLowerCase();

    return _devices.where((d) {
      final matchesSearch = trimmedQuery.isEmpty ||
          d.name.toLowerCase().contains(trimmedQuery) ||
          d.manufacturer.toLowerCase().contains(trimmedQuery) ||
          d.model.toLowerCase().contains(trimmedQuery) ||
          d.category.toLowerCase().contains(trimmedQuery);

      if (!matchesSearch) return false;

      final effRisk = BatteryCalculator.calculateEffectiveRisk(d, referenceDate);

      switch (filterStatus.toLowerCase()) {
        case 'healthy':
          return effRisk == BatteryRisk.low || effRisk == BatteryRisk.medium;
        case 'attention':
          return effRisk == BatteryRisk.high;
        case 'overdue':
          return effRisk == BatteryRisk.critical;
        case 'all':
        default:
          return true;
      }
    }).toList();
  }

  // ----------------------------------------------------------------------
  // Kit Operations
  // ----------------------------------------------------------------------

  void addKit(CollectionKit kit) {
    _kits.add(kit);
  }

  void updateKit(String kitId, {required String name, required String description}) {
    final index = _kits.indexWhere((k) => k.id == kitId);
    if (index != -1) {
      _kits[index] = _kits[index].copyWith(name: name, description: description);
    }
  }

  void deleteKit(String kitId) {
    _kits.removeWhere((k) => k.id == kitId);
    _devices = _devices.map((d) => d.kitId == kitId ? d.copyWith(clearKitId: true) : d).toList();
  }

  void bulkChargeKit(String kitId, [DateTime? timestamp]) {
    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    _devices = _devices.map((d) {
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

  // ----------------------------------------------------------------------
  // Profile Management
  // ----------------------------------------------------------------------

  void switchProfile(String profileId) {
    if (_profiles.any((p) => p.id == profileId)) {
      _activeProfileId = profileId;
    }
  }

  void saveProfile(UserProfile profile) {
    final index = _profiles.indexWhere((p) => p.id == profile.id);
    if (index != -1) {
      _profiles[index] = profile;
    } else {
      _profiles.add(profile);
      _activeProfileId = profile.id;
    }
  }

  bool deleteProfile(String profileId) {
    if (_profiles.length <= 1) return false;

    _profiles.removeWhere((p) => p.id == profileId);
    if (_activeProfileId == profileId) {
      _activeProfileId = _profiles.first.id;
    }
    return true;
  }

  // ----------------------------------------------------------------------
  // Export & Import (Offline Backup Simulation)
  // ----------------------------------------------------------------------

  /// Exports current devices and kits state as formatted JSON.
  String exportBackupJson({String version = '2.4.0-stable'}) {
    final backup = VaultBackupData(
      version: version,
      exportedAt: DateTime.now().toIso8601String(),
      devices: _devices,
      kits: _kits,
    );
    return const JsonEncoder.withIndent('  ').convert(backup.toJson());
  }

  /// Restores database state from a backup JSON string.
  bool importBackupJson(String jsonString) {
    try {
      final Map<String, dynamic> parsed = jsonDecode(jsonString) as Map<String, dynamic>;
      final backup = VaultBackupData.fromJson(parsed);

      if (backup.devices.isNotEmpty || backup.kits.isNotEmpty) {
        _devices = List.from(backup.devices);
        _kits = List.from(backup.kits);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
