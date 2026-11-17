class TestHistoryRecord {
  final String startDate;
  final String endDate;
  final int daysSurvived;
  final double estimatedSelfDischarge;
  final int confidence;

  const TestHistoryRecord({
    required this.startDate,
    required this.endDate,
    required this.daysSurvived,
    required this.estimatedSelfDischarge,
    required this.confidence,
  });

  factory TestHistoryRecord.fromJson(Map<String, dynamic> json) {
    return TestHistoryRecord(
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      daysSurvived: (json['daysSurvived'] as num?)?.toInt() ?? 0,
      estimatedSelfDischarge: (json['estimatedSelfDischarge'] as num?)?.toDouble() ?? 0.0,
      confidence: (json['confidence'] as num?)?.toInt() ?? 90,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate,
      'endDate': endDate,
      'daysSurvived': daysSurvived,
      'estimatedSelfDischarge': estimatedSelfDischarge,
      'confidence': confidence,
    };
  }

  TestHistoryRecord copyWith({
    String? startDate,
    String? endDate,
    int? daysSurvived,
    double? estimatedSelfDischarge,
    int? confidence,
  }) {
    return TestHistoryRecord(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      daysSurvived: daysSurvived ?? this.daysSurvived,
      estimatedSelfDischarge: estimatedSelfDischarge ?? this.estimatedSelfDischarge,
      confidence: confidence ?? this.confidence,
    );
  }

  @override
  String toString() =>
      'TestHistoryRecord(startDate: $startDate, endDate: $endDate, daysSurvived: $daysSurvived, selfDischarge: $estimatedSelfDischarge%)';
}
