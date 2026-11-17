enum ChargeEventAction {
  charge('charge'),
  use('use'),
  testStart('test_start'),
  testFinish('test_finish'),
  replace('replace'),
  warrantyCheck('warranty_check'),
  maintenanceCheck('maintenance_check');

  const ChargeEventAction(this.value);

  final String value;

  static ChargeEventAction fromValue(String value) {
    for (final action in ChargeEventAction.values) {
      if (action.value.toLowerCase() == value.trim().toLowerCase()) {
        return action;
      }
    }
    return ChargeEventAction.charge;
  }
}

class ChargeEvent {
  final String id;
  final String date;
  final ChargeEventAction action;
  final String notes;
  final int? batteryLevel;

  const ChargeEvent({
    required this.id,
    required this.date,
    required this.action,
    required this.notes,
    this.batteryLevel,
  });

  factory ChargeEvent.fromJson(Map<String, dynamic> json) {
    return ChargeEvent(
      id: json['id'] as String? ?? '',
      date: json['date'] as String? ?? '',
      action: ChargeEventAction.fromValue(json['action'] as String? ?? 'charge'),
      notes: json['notes'] as String? ?? '',
      batteryLevel: (json['batteryLevel'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'action': action.value,
      'notes': notes,
      if (batteryLevel != null) 'batteryLevel': batteryLevel,
    };
  }

  ChargeEvent copyWith({
    String? id,
    String? date,
    ChargeEventAction? action,
    String? notes,
    int? batteryLevel,
  }) {
    return ChargeEvent(
      id: id ?? this.id,
      date: date ?? this.date,
      action: action ?? this.action,
      notes: notes ?? this.notes,
      batteryLevel: batteryLevel ?? this.batteryLevel,
    );
  }

  @override
  String toString() => 'ChargeEvent(id: $id, date: $date, action: ${action.value}, notes: $notes)';
}
