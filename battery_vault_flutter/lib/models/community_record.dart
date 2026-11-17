class CommunityRecord {
  final String manufacturer;
  final String model;
  final String batteryType;
  final int capacity;
  final int safeStorageDays;
  final int recIntervalDays;
  final int contributedCount;

  const CommunityRecord({
    required this.manufacturer,
    required this.model,
    required this.batteryType,
    required this.capacity,
    required this.safeStorageDays,
    required this.recIntervalDays,
    required this.contributedCount,
  });

  factory CommunityRecord.fromJson(Map<String, dynamic> json) {
    return CommunityRecord(
      manufacturer: json['manufacturer'] as String? ?? '',
      model: json['model'] as String? ?? '',
      batteryType: json['batteryType'] as String? ?? 'Li-ion',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      safeStorageDays: (json['safeStorageDays'] as num?)?.toInt() ?? 30,
      recIntervalDays: (json['recIntervalDays'] as num?)?.toInt() ?? 30,
      contributedCount: (json['contributedCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'manufacturer': manufacturer,
      'model': model,
      'batteryType': batteryType,
      'capacity': capacity,
      'safeStorageDays': safeStorageDays,
      'recIntervalDays': recIntervalDays,
      'contributedCount': contributedCount,
    };
  }

  CommunityRecord copyWith({
    String? manufacturer,
    String? model,
    String? batteryType,
    int? capacity,
    int? safeStorageDays,
    int? recIntervalDays,
    int? contributedCount,
  }) {
    return CommunityRecord(
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      batteryType: batteryType ?? this.batteryType,
      capacity: capacity ?? this.capacity,
      safeStorageDays: safeStorageDays ?? this.safeStorageDays,
      recIntervalDays: recIntervalDays ?? this.recIntervalDays,
      contributedCount: contributedCount ?? this.contributedCount,
    );
  }

  @override
  String toString() => 'CommunityRecord($manufacturer $model, interval: ${recIntervalDays}d)';
}
