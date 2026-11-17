import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/models/models.dart';
import 'package:battery_vault_flutter/services/services.dart';

void main() {
  group('BatteryCalculator Tests', () {
    test('calculateDaysSinceCharge & calculateDaysUntilRecharge', () {
      final now = DateTime(2026, 7, 21);
      final daysSince = BatteryCalculator.calculateDaysSinceCharge('2026-06-19', now);
      expect(daysSince, 32);

      final daysUntil = BatteryCalculator.calculateDaysUntilRecharge(30, '2026-06-19', now);
      expect(daysUntil, -2);
    });

    test('calculateEffectiveRisk logic', () {
      final now = DateTime(2026, 7, 21);
      final deviceOverdue = BatteryDevice(
        id: 'd1',
        name: 'Overdue Unit',
        category: 'Drone',
        manufacturer: 'DJI',
        model: 'RC',
        serialNumber: 'SN1',
        batteryType: 'Li-ion',
        capacity: 5000,
        storageLocation: 'Shelf',
        purchaseDate: '2024-01-01',
        notes: '',
        maxStorageInterval: 30,
        lastChargedDate: '2026-06-19', // 32 days ago -> overdue
        lastUsedDate: '2026-06-19',
        confidence: 90,
        risk: BatteryRisk.low,
        qrCode: 'QR1',
        photoUrl: '',
      );

      expect(BatteryCalculator.calculateEffectiveRisk(deviceOverdue, now), BatteryRisk.critical);
      expect(BatteryCalculator.isDeviceOverdue(deviceOverdue, now), isTrue);

      // Unit due in 4 days -> High
      final deviceNearDue = deviceOverdue.copyWith(
        lastChargedDate: '2026-06-25', // 26 days ago, max 30 -> 4 days left
      );
      expect(BatteryCalculator.calculateEffectiveRisk(deviceNearDue, now), BatteryRisk.high);

      // Unit due in 20 days -> Low
      final deviceHealthy = deviceOverdue.copyWith(
        lastChargedDate: '2026-07-11', // 10 days ago, max 30 -> 20 days left
      );
      expect(BatteryCalculator.calculateEffectiveRisk(deviceHealthy, now), BatteryRisk.low);
    });

    test('calculateFleetStats', () {
      final now = DateTime(2026, 7, 21);
      final stats = BatteryCalculator.calculateFleetStats(InitialData.initialDevices, now);
      expect(stats.totalCount, InitialData.initialDevices.length);
      expect(stats.healthyPercent, inInclusiveRange(0, 100));
    });
  });

  group('AssessmentService Tests', () {
    test('Calculates confidence, risk, and interval adjustment', () {
      final device = InitialData.initialDevices.first;
      final result = AssessmentService.evaluateAssessment(
        device: device,
        approximateAge: '5+ years',
        previousHabits: 'Stored for long periods',
        currentCondition: 'Poor',
        storageLocation: 'Garage',
        batteryReplaced: 'No',
        timestamp: DateTime(2026, 7, 21),
      );

      // Critical risk expected due to high penalty
      expect(result.risk, BatteryRisk.critical);
      expect(result.suggestedInterval, greaterThanOrEqualTo(7));
      expect(result.updatedDevice.assessment, isNotNull);
      expect(result.updatedDevice.chargeHistory.first.action, ChargeEventAction.maintenanceCheck);
    });

    test('Fresh battery with excellent condition has low risk', () {
      final device = InitialData.initialDevices.first;
      final result = AssessmentService.evaluateAssessment(
        device: device,
        approximateAge: 'Less than 3 months',
        previousHabits: 'Regular',
        currentCondition: 'Excellent',
        storageLocation: 'Indoors',
        batteryReplaced: 'Yes',
        timestamp: DateTime(2026, 7, 21),
      );

      expect(result.risk, BatteryRisk.low);
      expect(result.confidenceScore, 100);
      expect(result.suggestedInterval, greaterThanOrEqualTo(60));
    });
  });

  group('CharacterisationTestService Tests', () {
    test('Starts and finishes test with 65% recommended interval margin', () {
      final device = InitialData.initialDevices.first;
      final runningDevice = CharacterisationTestService.startTest(device, DateTime(2026, 6, 1));

      expect(runningDevice.testStatus, TestStatus.running);
      expect(runningDevice.testStartTime, isNotNull);
      expect(runningDevice.chargeHistory.first.action, ChargeEventAction.testStart);

      final completedDevice = CharacterisationTestService.finishTest(
        runningDevice,
        daysSurvived: 30,
        timestamp: DateTime(2026, 7, 1),
      );

      expect(completedDevice.testStatus, TestStatus.completed);
      expect(completedDevice.testStartTime, isNull);
      expect(completedDevice.maxStorageInterval, 20); // 30 * 0.65 = 19.5 -> rounded 20
      expect(completedDevice.testHistory.first.estimatedSelfDischarge, 3.3);
      expect(completedDevice.chargeHistory.first.action, ChargeEventAction.testFinish);
    });
  });

  group('CalendarService Tests', () {
    test('Deterministic reminder hash is within 1-28', () {
      for (final device in InitialData.initialDevices) {
        final reminderDay = CalendarService.getReminderDay(device.name);
        expect(reminderDay, inInclusiveRange(1, 28));
      }
    });

    test('Generates tasks for day', () {
      final tasks = CalendarService.getTasksForDay(
        devices: InitialData.initialDevices,
        year: 2026,
        month: 7,
        day: 21,
      );
      expect(tasks, isA<List<CalendarEvent>>());
    });
  });

  group('KitService Tests', () {
    test('Calculates kit readiness statistics', () {
      final kit = InitialData.initialKits.first;
      final stats = KitService.getKitStats(kit, InitialData.initialDevices);
      expect(stats.total, 2);
      expect(stats.readyPercent, inInclusiveRange(0, 100));
    });

    test('Bulk charges all devices in kit', () {
      final kit = InitialData.initialKits.first;
      final chargedDevices = KitService.bulkChargeKit(
        kitId: kit.id,
        devices: InitialData.initialDevices,
        timestamp: DateTime(2026, 7, 21),
      );

      final updatedKitDevices = chargedDevices.where((d) => d.kitId == kit.id);
      for (final d in updatedKitDevices) {
        expect(d.lastChargedDate, '2026-07-21');
        expect(d.risk, BatteryRisk.low);
        expect(d.chargeHistory.first.action, ChargeEventAction.charge);
      }
    });
  });

  group('VaultStorageService Tests', () {
    test('Quick charge, mark used, and replace battery actions', () {
      final storage = VaultStorageService();
      final deviceId = InitialData.initialDevices.first.id;

      final charged = storage.quickCharge(deviceId, DateTime(2026, 7, 21));
      expect(charged?.lastChargedDate, '2026-07-21');
      expect(charged?.risk, BatteryRisk.low);

      final used = storage.markUsed(deviceId, DateTime(2026, 7, 21));
      expect(used?.lastUsedDate, '2026-07-21');

      final replaced = storage.replaceBattery(deviceId, DateTime(2026, 7, 21));
      expect(replaced?.confidence, 100);
      expect(replaced?.risk, BatteryRisk.low);
    });

    test('Export and import backup data', () {
      final storage = VaultStorageService();
      final jsonStr = storage.exportBackupJson();
      expect(jsonStr, contains('2.4.0-stable'));
      expect(jsonStr, contains('DJI Mini Controller'));

      final freshStorage = VaultStorageService(devices: [], kits: []);
      expect(freshStorage.devices.isEmpty, isTrue);

      final success = freshStorage.importBackupJson(jsonStr);
      expect(success, isTrue);
      expect(freshStorage.devices.length, InitialData.initialDevices.length);
    });

    test('Filter devices with search and risk level', () {
      final storage = VaultStorageService();
      final overdueList = storage.filterDevices(
        filterStatus: 'overdue',
        referenceDate: DateTime(2026, 7, 21),
      );
      expect(overdueList.isNotEmpty, isTrue);

      final searchList = storage.filterDevices(query: 'Makita');
      expect(searchList.every((d) => d.name.contains('Makita') || d.manufacturer.contains('Makita')), isTrue);
    });
  });
}
