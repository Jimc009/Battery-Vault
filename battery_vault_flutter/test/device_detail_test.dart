import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/screens/device_detail_screen.dart';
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

  testWidgets('Renders DeviceDetailScreen with DJI Mini Controller specs & timeline', (WidgetTester tester) async {
    final device = InitialData.initialDevices.first; // DJI Mini Controller
    final storage = VaultStorageService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: DeviceDetailScreen(
          device: device,
          storageService: storage,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Title & Hero
    expect(find.text('DJI'), findsOneWidget);
    expect(find.text('DJI Mini Controller'), findsOneWidget);

    // Verify Critical Charge card
    expect(find.text('Critical Charge'), findsOneWidget);
    expect(find.textContaining('Maintenance required'), findsOneWidget);

    // Verify Confidence Meter
    expect(find.text('Confidence Meter'), findsOneWidget);
    expect(find.text('95% Confidence'), findsOneWidget);
    expect(find.textContaining('recorded charge cycles'), findsOneWidget);

    // Verify Model and Serial Number
    expect(find.text('DEVICE MODEL'), findsOneWidget);
    expect(find.text('RC-N1'), findsOneWidget);
    expect(find.text('SERIAL NUMBER'), findsOneWidget);
    expect(find.text('DJI-RCN1-8422-9X'), findsOneWidget);

    // Verify Tech Specs
    expect(find.text('Battery Type'), findsOneWidget);
    expect(find.text('LiPo'), findsOneWidget);
    expect(find.text('Capacity'), findsOneWidget);
    expect(find.text('5200mAh'), findsOneWidget);
    expect(find.text('Storage Rec.'), findsOneWidget);
    expect(find.text('50-60%'), findsOneWidget);
    expect(find.text('Interval'), findsOneWidget);
    expect(find.text('30 Days'), findsOneWidget);

    // Verify Asset Management
    expect(find.text('Asset Management'), findsOneWidget);
    expect(find.text('PURCHASE DATE'), findsOneWidget);
    expect(find.text('WARRANTY EXPIRY'), findsOneWidget);

    // Verify Timeline
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('View All Logs'), findsOneWidget);

    // Verify Action Buttons
    expect(find.text('Mark Charged'), findsOneWidget);
    expect(find.text('Mark Used'), findsOneWidget);

    // Scroll down and tap Mark Charged
    await tester.ensureVisible(find.text('Mark Charged'));
    await tester.tap(find.text('Mark Charged'));
    await tester.pump();
  });
}
