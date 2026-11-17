import 'dart:math' as math;
import '../models/models.dart';

class AssessmentResult {
  final int confidenceScore;
  final int riskScore;
  final int suggestedInterval;
  final BatteryRisk risk;
  final AssessmentData assessmentData;
  final BatteryDevice updatedDevice;

  const AssessmentResult({
    required this.confidenceScore,
    required this.riskScore,
    required this.suggestedInterval,
    required this.risk,
    required this.assessmentData,
    required this.updatedDevice,
  });
}

class AssessmentService {
  AssessmentService._();

  /// Calculates health indices and evaluates calibrated safe recharge intervals.
  /// Translates the assessment algorithm from AssessmentWizard.tsx.
  static AssessmentResult evaluateAssessment({
    required BatteryDevice device,
    required String approximateAge,
    required String previousHabits,
    required String currentCondition,
    required String storageLocation,
    required String batteryReplaced,
    DateTime? timestamp,
  }) {
    int confidenceScore = 80;
    int riskScore = 20;
    int suggestedInterval = 45; // Default in days

    // 1. Age factors
    if (approximateAge == '5+ years') {
      confidenceScore -= 30;
      riskScore += 40;
      suggestedInterval = 21;
    } else if (approximateAge == '2-5 years') {
      confidenceScore -= 15;
      riskScore += 25;
      suggestedInterval = 30;
    } else if (approximateAge == 'Less than 3 months') {
      confidenceScore += 15;
      suggestedInterval = 60;
    }

    // 2. Operational habits
    if (previousHabits == 'Stored for long periods' || previousHabits == 'Rare') {
      confidenceScore -= 20;
      riskScore += 30;
      suggestedInterval -= 14;
    } else if (previousHabits == 'Regular') {
      confidenceScore += 10;
    }

    // 3. Condition
    if (currentCondition == 'Poor') {
      confidenceScore -= 30;
      riskScore += 50;
      suggestedInterval = 14;
    } else if (currentCondition == 'Excellent') {
      confidenceScore += 10;
      suggestedInterval += 15;
    }

    // 4. Storage location
    const unstableLocations = {'Garage', 'Vehicle', 'Shed', 'Loft'};
    if (unstableLocations.contains(storageLocation)) {
      riskScore += 15; // Unstable temperatures accelerate self-discharge
      suggestedInterval -= 10;
    }

    // 5. Battery Replaced
    if (batteryReplaced == 'Yes') {
      confidenceScore = math.min(confidenceScore + 20, 100);
      riskScore = math.max(riskScore - 15, 10);
    }

    // Clamp results
    confidenceScore = math.max(10, math.min(confidenceScore, 100));
    riskScore = math.max(5, math.min(riskScore, 100));
    suggestedInterval = math.max(suggestedInterval, 7);

    final BatteryRisk riskLevel = riskScore > 60
        ? BatteryRisk.critical
        : riskScore > 40
            ? BatteryRisk.high
            : riskScore > 20
                ? BatteryRisk.medium
                : BatteryRisk.low;

    final assessmentData = AssessmentData(
      approximateAge: approximateAge,
      previousHabits: previousHabits,
      currentCondition: currentCondition,
      storageLocation: storageLocation,
      batteryReplaced: batteryReplaced,
      confidenceScore: confidenceScore,
      riskScore: riskScore,
      suggestedInterval: suggestedInterval,
    );

    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    final maintenanceEvent = ChargeEvent(
      id: 'assess-evt-${now.millisecondsSinceEpoch}',
      date: today,
      action: ChargeEventAction.maintenanceCheck,
      notes: 'Calculated health indices via Assessment Wizard: Suggested recharge interval $suggestedInterval days.',
    );

    final updatedDevice = device.copyWith(
      confidence: confidenceScore,
      risk: riskLevel,
      maxStorageInterval: suggestedInterval,
      assessment: assessmentData,
      chargeHistory: [
        maintenanceEvent,
        ...device.chargeHistory,
      ],
    );

    return AssessmentResult(
      confidenceScore: confidenceScore,
      riskScore: riskScore,
      suggestedInterval: suggestedInterval,
      risk: riskLevel,
      assessmentData: assessmentData,
      updatedDevice: updatedDevice,
    );
  }
}
