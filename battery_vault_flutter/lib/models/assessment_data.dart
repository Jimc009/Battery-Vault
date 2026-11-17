class AssessmentData {
  final String approximateAge;
  final String previousHabits;
  final String currentCondition;
  final String storageLocation;
  final String batteryReplaced;
  final int confidenceScore;
  final int riskScore;
  final int suggestedInterval;

  const AssessmentData({
    required this.approximateAge,
    required this.previousHabits,
    required this.currentCondition,
    required this.storageLocation,
    required this.batteryReplaced,
    required this.confidenceScore,
    required this.riskScore,
    required this.suggestedInterval,
  });

  factory AssessmentData.fromJson(Map<String, dynamic> json) {
    return AssessmentData(
      approximateAge: json['approximateAge'] as String? ?? '',
      previousHabits: json['previousHabits'] as String? ?? '',
      currentCondition: json['currentCondition'] as String? ?? '',
      storageLocation: json['storageLocation'] as String? ?? '',
      batteryReplaced: json['batteryReplaced'] as String? ?? 'No',
      confidenceScore: (json['confidenceScore'] as num?)?.toInt() ?? 80,
      riskScore: (json['riskScore'] as num?)?.toInt() ?? 20,
      suggestedInterval: (json['suggestedInterval'] as num?)?.toInt() ?? 45,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'approximateAge': approximateAge,
      'previousHabits': previousHabits,
      'currentCondition': currentCondition,
      'storageLocation': storageLocation,
      'batteryReplaced': batteryReplaced,
      'confidenceScore': confidenceScore,
      'riskScore': riskScore,
      'suggestedInterval': suggestedInterval,
    };
  }

  AssessmentData copyWith({
    String? approximateAge,
    String? previousHabits,
    String? currentCondition,
    String? storageLocation,
    String? batteryReplaced,
    int? confidenceScore,
    int? riskScore,
    int? suggestedInterval,
  }) {
    return AssessmentData(
      approximateAge: approximateAge ?? this.approximateAge,
      previousHabits: previousHabits ?? this.previousHabits,
      currentCondition: currentCondition ?? this.currentCondition,
      storageLocation: storageLocation ?? this.storageLocation,
      batteryReplaced: batteryReplaced ?? this.batteryReplaced,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      riskScore: riskScore ?? this.riskScore,
      suggestedInterval: suggestedInterval ?? this.suggestedInterval,
    );
  }

  @override
  String toString() =>
      'AssessmentData(age: $approximateAge, habits: $previousHabits, condition: $currentCondition, confidence: $confidenceScore, risk: $riskScore, interval: $suggestedInterval)';
}
