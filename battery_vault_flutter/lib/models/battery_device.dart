import 'assessment_data.dart';
import 'battery_risk.dart';
import 'charge_event.dart';
import 'test_history_record.dart';
import 'test_status.dart';

class BatteryDevice {
  final String id;
  final String name;
  final String category;
  final String manufacturer;
  final String model;
  final String serialNumber;
  final String batteryType;
  final int capacity; // in mAh
  final String storageLocation;
  final String purchaseDate;
  final double? purchasePrice;
  final String? warrantyExpiry;
  final String notes;
  final int maxStorageInterval; // in days, recommended charging interval
  final String lastChargedDate;
  final String lastUsedDate;
  final int confidence; // 0 - 100
  final BatteryRisk risk;
  final String qrCode;
  final String? nfcTag;
  final String? kitId;
  final String photoUrl;

  // Characterisation Test
  final TestStatus testStatus;
  final String? testStartTime;
  final List<TestHistoryRecord> testHistory;

  // Assessment Wizard
  final AssessmentData? assessment;

  // Charge / Maintenance History
  final List<ChargeEvent> chargeHistory;

  const BatteryDevice({
    required this.id,
    required this.name,
    required this.category,
    required this.manufacturer,
    required this.model,
    required this.serialNumber,
    required this.batteryType,
    required this.capacity,
    required this.storageLocation,
    required this.purchaseDate,
    this.purchasePrice,
    this.warrantyExpiry,
    required this.notes,
    required this.maxStorageInterval,
    required this.lastChargedDate,
    required this.lastUsedDate,
    required this.confidence,
    required this.risk,
    required this.qrCode,
    this.nfcTag,
    this.kitId,
    required this.photoUrl,
    this.testStatus = TestStatus.none,
    this.testStartTime,
    this.testHistory = const [],
    this.assessment,
    this.chargeHistory = const [],
  });

  factory BatteryDevice.fromJson(Map<String, dynamic> json) {
    return BatteryDevice(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      manufacturer: json['manufacturer'] as String? ?? '',
      model: json['model'] as String? ?? '',
      serialNumber: json['serialNumber'] as String? ?? '',
      batteryType: json['batteryType'] as String? ?? 'Li-ion',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      storageLocation: json['storageLocation'] as String? ?? '',
      purchaseDate: json['purchaseDate'] as String? ?? '',
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
      warrantyExpiry: json['warrantyExpiry'] as String?,
      notes: json['notes'] as String? ?? '',
      maxStorageInterval: (json['maxStorageInterval'] as num?)?.toInt() ?? 30,
      lastChargedDate: json['lastChargedDate'] as String? ?? '',
      lastUsedDate: json['lastUsedDate'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toInt() ?? 80,
      risk: BatteryRisk.fromValue(json['risk'] as String? ?? 'Low'),
      qrCode: json['qrCode'] as String? ?? '',
      nfcTag: json['nfcTag'] as String?,
      kitId: json['kitId'] as String?,
      photoUrl: json['photoUrl'] as String? ?? '',
      testStatus: TestStatus.fromValue(json['testStatus'] as String? ?? 'none'),
      testStartTime: json['testStartTime'] as String?,
      testHistory: (json['testHistory'] as List<dynamic>?)
              ?.map((e) => TestHistoryRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      assessment: json['assessment'] != null
          ? AssessmentData.fromJson(json['assessment'] as Map<String, dynamic>)
          : null,
      chargeHistory: (json['chargeHistory'] as List<dynamic>?)
              ?.map((e) => ChargeEvent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'manufacturer': manufacturer,
      'model': model,
      'serialNumber': serialNumber,
      'batteryType': batteryType,
      'capacity': capacity,
      'storageLocation': storageLocation,
      'purchaseDate': purchaseDate,
      if (purchasePrice != null) 'purchasePrice': purchasePrice,
      if (warrantyExpiry != null) 'warrantyExpiry': warrantyExpiry,
      'notes': notes,
      'maxStorageInterval': maxStorageInterval,
      'lastChargedDate': lastChargedDate,
      'lastUsedDate': lastUsedDate,
      'confidence': confidence,
      'risk': risk.value,
      'qrCode': qrCode,
      if (nfcTag != null) 'nfcTag': nfcTag,
      'kitId': kitId,
      'photoUrl': photoUrl,
      'testStatus': testStatus.value,
      if (testStartTime != null) 'testStartTime': testStartTime,
      'testHistory': testHistory.map((e) => e.toJson()).toList(),
      if (assessment != null) 'assessment': assessment!.toJson(),
      'chargeHistory': chargeHistory.map((e) => e.toJson()).toList(),
    };
  }

  BatteryDevice copyWith({
    String? id,
    String? name,
    String? category,
    String? manufacturer,
    String? model,
    String? serialNumber,
    String? batteryType,
    int? capacity,
    String? storageLocation,
    String? purchaseDate,
    double? purchasePrice,
    bool clearPurchasePrice = false,
    String? warrantyExpiry,
    bool clearWarrantyExpiry = false,
    String? notes,
    int? maxStorageInterval,
    String? lastChargedDate,
    String? lastUsedDate,
    int? confidence,
    BatteryRisk? risk,
    String? qrCode,
    String? nfcTag,
    bool clearNfcTag = false,
    String? kitId,
    bool clearKitId = false,
    String? photoUrl,
    TestStatus? testStatus,
    String? testStartTime,
    bool clearTestStartTime = false,
    List<TestHistoryRecord>? testHistory,
    AssessmentData? assessment,
    bool clearAssessment = false,
    List<ChargeEvent>? chargeHistory,
  }) {
    return BatteryDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      batteryType: batteryType ?? this.batteryType,
      capacity: capacity ?? this.capacity,
      storageLocation: storageLocation ?? this.storageLocation,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: clearPurchasePrice ? null : (purchasePrice ?? this.purchasePrice),
      warrantyExpiry: clearWarrantyExpiry ? null : (warrantyExpiry ?? this.warrantyExpiry),
      notes: notes ?? this.notes,
      maxStorageInterval: maxStorageInterval ?? this.maxStorageInterval,
      lastChargedDate: lastChargedDate ?? this.lastChargedDate,
      lastUsedDate: lastUsedDate ?? this.lastUsedDate,
      confidence: confidence ?? this.confidence,
      risk: risk ?? this.risk,
      qrCode: qrCode ?? this.qrCode,
      nfcTag: clearNfcTag ? null : (nfcTag ?? this.nfcTag),
      kitId: clearKitId ? null : (kitId ?? this.kitId),
      photoUrl: photoUrl ?? this.photoUrl,
      testStatus: testStatus ?? this.testStatus,
      testStartTime: clearTestStartTime ? null : (testStartTime ?? this.testStartTime),
      testHistory: testHistory ?? this.testHistory,
      assessment: clearAssessment ? null : (assessment ?? this.assessment),
      chargeHistory: chargeHistory ?? this.chargeHistory,
    );
  }

  @override
  String toString() => 'BatteryDevice(id: $id, name: $name, category: $category, risk: ${risk.value})';
}
