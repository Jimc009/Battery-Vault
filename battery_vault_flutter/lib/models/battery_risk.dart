enum BatteryRisk {
  low('Low'),
  medium('Medium'),
  high('High'),
  critical('Critical');

  const BatteryRisk(this.value);

  final String value;

  static BatteryRisk fromValue(String value) {
    for (final risk in BatteryRisk.values) {
      if (risk.value.toLowerCase() == value.trim().toLowerCase()) {
        return risk;
      }
    }
    return BatteryRisk.low;
  }
}
