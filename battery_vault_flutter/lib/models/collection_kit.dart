class CollectionKit {
  final String id;
  final String name;
  final String description;
  final String icon; // Icon name e.g. Plane, Tent, Camera, ShieldAlert, Folder
  final List<String> deviceIds;

  const CollectionKit({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.deviceIds = const [],
  });

  factory CollectionKit.fromJson(Map<String, dynamic> json) {
    return CollectionKit(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? 'Folder',
      deviceIds: (json['deviceIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'deviceIds': deviceIds,
    };
  }

  CollectionKit copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    List<String>? deviceIds,
  }) {
    return CollectionKit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      deviceIds: deviceIds ?? this.deviceIds,
    );
  }

  @override
  String toString() => 'CollectionKit(id: $id, name: $name, devices: ${deviceIds.length})';
}
