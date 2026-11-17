import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/screens/home_dashboard_screen.dart';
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

  testWidgets('Renders HomeDashboardScreen with greeting, summary grid, and device sections', (WidgetTester tester) async {
    final storage = VaultStorageService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HomeDashboardScreen(
          storageService: storage,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Greeting
    expect(find.text('Good morning, Alex'), findsOneWidget);

    // Verify Search
    expect(find.text('Search equipment...'), findsOneWidget);

    // Verify Summary Grid Bento Cards
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Attention'), findsOneWidget);
    expect(find.text('Healthy'), findsWidgets);
    expect(find.text('Overdue'), findsOneWidget);

    // Verify Section Headers
    expect(find.text('Charge Today'), findsOneWidget);
    expect(find.text('Charge Soon'), findsOneWidget);
    expect(find.text('Maintenance Due'), findsOneWidget);

    // Verify Device Cards
    expect(find.text('DJI Mini Controller'), findsOneWidget);
    expect(find.text('Makita Hammer Drill'), findsOneWidget);
    expect(find.text('AirPods Pro'), findsOneWidget);
    expect(find.text('Emergency Power Bank'), findsOneWidget);

    // Verify FAB
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // Verify Bottom Navigation Item
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Collections'), findsOneWidget);
  });
}
