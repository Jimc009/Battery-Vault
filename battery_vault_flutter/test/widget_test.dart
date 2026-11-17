import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/main.dart';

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

  testWidgets('Renders CollectionsScreen with kits and analytics', (WidgetTester tester) async {
    await tester.pumpWidget(const BatteryVaultApp(initialIndex: 1));
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Collections header and kit cards
    expect(find.text('Collections'), findsWidgets);
    expect(find.text('Manage your power distribution by project kits.'), findsOneWidget);
    expect(find.text('New Kit'), findsOneWidget);

    // Verify Kit Cards
    expect(find.text('Drone Kit'), findsOneWidget);
    expect(find.text('Camping Kit'), findsOneWidget);
    expect(find.text('Photography Kit'), findsOneWidget);
    expect(find.text('Emergency Kit'), findsOneWidget);

    // Verify Charging Velocity section
    expect(find.text('Charging Velocity'), findsOneWidget);
    expect(find.text('2.4 kW'), findsOneWidget);
    expect(find.text('98.2%'), findsOneWidget);

    // Verify Storage Optimization
    expect(find.text('Storage Optimization'), findsOneWidget);
    expect(find.text('Store at 18°C'), findsOneWidget);
    expect(find.text('Cycle to 50%'), findsOneWidget);
  });
}
