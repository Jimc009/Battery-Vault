class DevicePreset {
  final String name;
  final String category;
  final String manufacturer;
  final String model;
  final String batteryType;
  final int capacity;
  final int maxStorageInterval;
  final String storageLocation;
  final String notes;
  final int confidence;

  const DevicePreset({
    required this.name,
    required this.category,
    required this.manufacturer,
    required this.model,
    required this.batteryType,
    required this.capacity,
    required this.maxStorageInterval,
    required this.storageLocation,
    required this.notes,
    required this.confidence,
  });

  factory DevicePreset.fromJson(Map<String, dynamic> json) {
    return DevicePreset(
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      manufacturer: json['manufacturer'] as String? ?? '',
      model: json['model'] as String? ?? '',
      batteryType: json['batteryType'] as String? ?? 'Li-ion',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      maxStorageInterval: (json['maxStorageInterval'] as num?)?.toInt() ?? 30,
      storageLocation: json['storageLocation'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toInt() ?? 90,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'manufacturer': manufacturer,
      'model': model,
      'batteryType': batteryType,
      'capacity': capacity,
      'maxStorageInterval': maxStorageInterval,
      'storageLocation': storageLocation,
      'notes': notes,
      'confidence': confidence,
    };
  }

  @override
  String toString() => 'DevicePreset($name, $manufacturer $model)';
}
