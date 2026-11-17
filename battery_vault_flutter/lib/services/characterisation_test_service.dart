import '../models/models.dart';

class CharacterisationTestService {
  CharacterisationTestService._();

  /// Starts a characterisation test for the device.
  static BatteryDevice startTest(BatteryDevice device, [DateTime? timestamp]) {
    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    final startEvent = ChargeEvent(
      id: 'test-start-${now.millisecondsSinceEpoch}',
      date: today,
      action: ChargeEventAction.testStart,
      notes: 'Started Battery Characterisation Test. Device placed in long-term storage state.',
    );

    return device.copyWith(
      testStatus: TestStatus.running,
      testStartTime: now.toIso8601String(),
      chargeHistory: [
        startEvent,
        ...device.chargeHistory,
      ],
    );
  }

  /// Concludes a characterisation test and updates recommendations.
  /// Translates logic from CharacterisationTest.tsx:
  /// - estSelfDischarge = (100 / daysSurvived) rounded to 1 decimal place.
  /// - recommendationInterval = daysSurvived * 0.65 (60-70% safety margin).
  static BatteryDevice finishTest(
    BatteryDevice device, {
    required int daysSurvived,
    DateTime? timestamp,
  }) {
    if (device.testStartTime == null && device.testStatus != TestStatus.running) {
      return device;
    }

    final now = timestamp ?? DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    final startDateStr = device.testStartTime != null
        ? device.testStartTime!.split('T')[0]
        : today;

    final safeDays = daysSurvived <= 0 ? 1 : daysSurvived;
    final estSelfDischarge = ((100.0 / safeDays) * 10).round() / 10.0;
    final recommendationInterval = (safeDays * 0.65).round();

    final testRecord = TestHistoryRecord(
      startDate: startDateStr,
      endDate: today,
      daysSurvived: safeDays,
      estimatedSelfDischarge: estSelfDischarge,
      confidence: 90,
    );

    final finishEvent = ChargeEvent(
      id: 'test-finish-${now.millisecondsSinceEpoch}',
      date: today,
      action: ChargeEventAction.testFinish,
      notes:
          'Completed Characterisation Test. Survived $safeDays days unused. Recommended safe recharge interval adjusted to $recommendationInterval days.',
    );

    return device.copyWith(
      testStatus: TestStatus.completed,
      clearTestStartTime: true,
      maxStorageInterval: recommendationInterval,
      testHistory: [
        testRecord,
        ...device.testHistory,
      ],
      chargeHistory: [
        finishEvent,
        ...device.chargeHistory,
      ],
    );
  }
}
