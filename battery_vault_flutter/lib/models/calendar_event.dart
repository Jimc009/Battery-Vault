enum CalendarEventType {
  charge('charge'),
  test('test'),
  warranty('warranty'),
  maintenance('maintenance');

  const CalendarEventType(this.value);

  final String value;

  static CalendarEventType fromValue(String value) {
    for (final type in CalendarEventType.values) {
      if (type.value.toLowerCase() == value.trim().toLowerCase()) {
        return type;
      }
    }
    return CalendarEventType.charge;
  }
}

class CalendarEvent {
  final String id;
  final String title;
  final String date;
  final CalendarEventType type;
  final String deviceId;
  final String deviceName;
  final bool completed;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.type,
    required this.deviceId,
    required this.deviceName,
    this.completed = false,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      type: CalendarEventType.fromValue(json['type'] as String? ?? 'charge'),
      deviceId: json['deviceId'] as String? ?? '',
      deviceName: json['deviceName'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'type': type.value,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'completed': completed,
    };
  }

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? date,
    CalendarEventType? type,
    String? deviceId,
    String? deviceName,
    bool? completed,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      type: type ?? this.type,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      completed: completed ?? this.completed,
    );
  }

  @override
  String toString() => 'CalendarEvent(id: $id, title: $title, date: $date, completed: $completed)';
}
