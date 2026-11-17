import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/models/models.dart';
import 'package:battery_vault_flutter/screens/statistics_screen.dart';
import 'package:battery_vault_flutter/services/services.dart';
import 'package:battery_vault_flutter/theme/theme.dart';

final List<int> _transparentImage = [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
];

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();
}

class _MockHttpClientRequest extends Fake implements HttpClientRequest {
  @override
  HttpHeaders get headers => _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();
}

class _MockHttpHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _MockHttpClientResponse extends Fake implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentImage.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? onDoneError,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_transparentImage).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _MockHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  testWidgets('Renders StatisticsScreen with charts and list sections', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: StatisticsScreen(storageService: VaultStorageService()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Battery Vault'), findsOneWidget);
    expect(find.text('Statistics & Trends'), findsOneWidget);
    expect(find.text('Average Battery Health Trend'), findsOneWidget);
    expect(find.text('Fleet Health Status'), findsOneWidget);
    expect(find.text('Healthy'), findsNWidgets(2)); // donut center + legend
    expect(find.text('Daily Charge Cycles'), findsOneWidget);
    expect(find.text('High Utility'), findsOneWidget);
    expect(find.text('Inactive Risk'), findsOneWidget);
    expect(find.text('Warranties'), findsOneWidget);
    expect(find.text('Last 30 Days'), findsOneWidget);
    expect(find.text('Export PDF'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
  });

  testWidgets('Derives fleet health and cycles from VaultStorageService data', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = VaultStorageService();
    final stats = BatteryCalculator.calculateFleetStats(storage.devices);
    // The screen counts charge events from the last 30 days only.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final totalCycles = storage.devices.fold<int>(0, (sum, d) {
      return sum + d.chargeHistory.where((e) {
        final date = BatteryCalculator.parseDate(e.date);
        final dayDiff =
            today.difference(DateTime(date.year, date.month, date.day)).inDays;
        return dayDiff >= 0 && dayDiff < 30;
      }).length;
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: StatisticsScreen(storageService: storage),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('${stats.healthyPercent}%'), findsOneWidget);
    expect(find.text('${stats.healthyCount} units'), findsOneWidget);
    expect(find.text('${stats.overdueCount} units'), findsOneWidget);
    expect(find.text('$totalCycles'), findsOneWidget);
  });

  testWidgets('Tapping an Inactive Risk row triggers device selection', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = VaultStorageService();
    BatteryDevice? selected;
    final inactive = BatteryCalculator.getInactiveRisks(storage.devices, limit: 3);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: StatisticsScreen(
          storageService: storage,
          onDeviceSelected: (d) => selected = d,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Tap the first row of the Inactive Risk list.
    final idleText = find.textContaining('Idle for');
    expect(idleText, findsWidgets);
    await tester.tap(idleText.first);
    await tester.pump();

    expect(selected?.id, inactive.first.id);
  });
}
