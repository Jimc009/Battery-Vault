enum TestStatus {
  none('none'),
  running('running'),
  completed('completed');

  const TestStatus(this.value);

  final String value;

  static TestStatus fromValue(String value) {
    for (final status in TestStatus.values) {
      if (status.value.toLowerCase() == value.trim().toLowerCase()) {
        return status;
      }
    }
    return TestStatus.none;
  }
}
