class CategoryItem {
  final String value;
  final String label;
  final String icon;

  const CategoryItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      value: json['value'] as String? ?? '',
      label: json['label'] as String? ?? '',
      icon: json['icon'] as String? ?? 'Settings',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'label': label,
      'icon': icon,
    };
  }

  @override
  String toString() => 'CategoryItem($value)';
}
