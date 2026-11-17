import '../models/models.dart';

class CalendarService {
  CalendarService._();

  /// Computes deterministic reminder day of the month (1-28) from device name hash.
  static int getReminderDay(String deviceName) {
    if (deviceName.isEmpty) return 1;
    final firstChar = deviceName.codeUnitAt(0);
    final lastChar = deviceName.codeUnitAt(deviceName.length - 1);
    final hash = firstChar + lastChar;
    return (hash % 28) + 1;
  }

  /// Formats date string YYYY-MM-DD.
  static String formatDate(int year, int month, int day) {
    final m = month < 10 ? '0$month' : '$month';
    final d = day < 10 ? '0$day' : '$day';
    return '$year-$m-$d';
  }

  /// Generates maintenance tasks for a specific day.
  static List<CalendarEvent> getTasksForDay({
    required List<BatteryDevice> devices,
    required int year,
    required int month,
    required int day,
    DateTime? referenceDate,
  }) {
    final tasks = <CalendarEvent>[];
    final dateString = formatDate(year, month, day);
    final today = referenceDate ?? DateTime.now();

    for (int idx = 0; idx < devices.length; idx++) {
      final d = devices[idx];
      final reminderDay = getReminderDay(d.name);

      if (reminderDay == day) {
        final targetDate = DateTime(year, month, day);
        final isPast = targetDate.isBefore(DateTime(today.year, today.month, today.day));

        tasks.pushOrAdd(
          CalendarEvent(
            id: 'task-${d.id}-$year-$month-$day',
            title: 'Recharge Maintenance: ${d.name}',
            date: dateString,
            type: CalendarEventType.charge,
            deviceId: d.id,
            deviceName: d.name,
            completed: isPast,
          ),
        );
      }

      // Check warranty expiration
      if (d.warrantyExpiry != null && d.warrantyExpiry!.isNotEmpty) {
        final parts = d.warrantyExpiry!.split('-');
        if (parts.length >= 3) {
          final warrantyDay = int.tryParse(parts[2]) ?? 15;
          if (warrantyDay == day && (idx % 3 == 0)) {
            tasks.pushOrAdd(
              CalendarEvent(
                id: 'warranty-${d.id}-$year-$month-$day',
                title: 'Warranty Expiration Check: ${d.name}',
                date: dateString,
                type: CalendarEventType.warranty,
                deviceId: d.id,
                deviceName: d.name,
                completed: false,
              ),
            );
          }
        }
      }
    }

    return tasks;
  }

  /// Generates tasks mapped by day for an entire month.
  static Map<int, List<CalendarEvent>> getMonthlyTasks({
    required List<BatteryDevice> devices,
    required int year,
    required int month,
    DateTime? referenceDate,
  }) {
    final monthlyTasks = <int, List<CalendarEvent>>{};
    final daysInMonth = DateTime(year, month + 1, 0).day;

    for (int day = 1; day <= daysInMonth; day++) {
      final dayTasks = getTasksForDay(
        devices: devices,
        year: year,
        month: month,
        day: day,
        referenceDate: referenceDate,
      );
      if (dayTasks.isNotEmpty) {
        monthlyTasks[day] = dayTasks;
      }
    }

    return monthlyTasks;
  }
}

extension on List<CalendarEvent> {
  void pushOrAdd(CalendarEvent event) => add(event);
}
