import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/models/models.dart';
import 'package:battery_vault_flutter/screens/manual_entry_screen.dart';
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

  Future<void> pumpScreen(WidgetTester tester, VaultStorageService storage) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ManualEntryScreen(storageService: storage),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Renders ManualEntryScreen with photo tile, sections, and save bar', (WidgetTester tester) async {
    await pumpScreen(tester, VaultStorageService());

    expect(find.text('Manual Entry'), findsOneWidget);
    expect(find.text('Add Device Photo'), findsOneWidget);
    expect(find.text('Basic Info'), findsOneWidget);
    expect(find.text('Battery Specs'), findsOneWidget);
    expect(find.text('Asset Management'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Save Device'), findsOneWidget);
  });

  testWidgets('Shows validation errors when saving an empty form', (WidgetTester tester) async {
    final storage = VaultStorageService();
    final deviceCountBefore = storage.devices.length;

    await pumpScreen(tester, storage);

    await tester.tap(find.text('Save Device'));
    await tester.pump();

    expect(find.text('Manufacturer is required'), findsOneWidget);
    expect(find.text('Model is required'), findsOneWidget);
    expect(find.text('Category is required'), findsOneWidget);
    expect(storage.devices.length, deviceCountBefore);
  });

  testWidgets('Saves a valid device into VaultStorageService', (WidgetTester tester) async {
    // Tall viewport so the full form is on-screen for interactions.
    tester.view.physicalSize = const Size(800, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = VaultStorageService();
    final deviceCountBefore = storage.devices.length;

    await pumpScreen(tester, storage);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g., DJI, Makita, Bose').first,
      'Bose',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g., Mavic 3 Pro, BL1850B').first,
      'SoundLink Flex',
    );

    // Select category from dropdown
    await tester.tap(find.text('Select Category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Audio').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Device'));
    await tester.pump();

    expect(storage.devices.length, deviceCountBefore + 1);

    final added = storage.devices.first;
    expect(added.name, 'Bose SoundLink Flex');
    expect(added.category, 'Audio');
    expect(added.batteryType, 'Li-ion');
    expect(added.capacity, 5000);
    expect(added.maxStorageInterval, 30);
    expect(added.risk, BatteryRisk.low);
    expect(added.warrantyExpiry, isNotNull);
  });
}
