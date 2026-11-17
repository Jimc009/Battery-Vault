import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/screens/qr_nfc_manager_screen.dart';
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

  testWidgets('Renders QrNfcManagerScreen with bento stats, sections, and nav', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QrNfcManagerScreen(storageService: VaultStorageService()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Battery Vault'), findsOneWidget);
    expect(find.text('Active QR Labels'), findsOneWidget);
    expect(find.text('Assigned NFC Tags'), findsOneWidget);
    expect(find.text('Fleet Tagging Progress'), findsOneWidget);
    expect(find.text('Generate Labels'), findsOneWidget);
    expect(find.text('Individual Sticker'), findsOneWidget);
    expect(find.text('Batch Printing'), findsOneWidget);
    expect(find.text('How to assign NFC Tags'), findsOneWidget);
    expect(find.text('Recent Assignments'), findsOneWidget);
    expect(find.text('Collections'), findsOneWidget);
  });

  testWidgets('Derives stats from VaultStorageService device data', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = VaultStorageService();
    final total = storage.devices.length;
    final nfcCount = storage.devices.where((d) => (d.nfcTag ?? '').isNotEmpty).length;
    final expectedPct = (nfcCount / total * 100).round();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QrNfcManagerScreen(storageService: storage),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('$total'), findsOneWidget);
    expect(find.text('$nfcCount'), findsOneWidget);
    expect(find.text('$expectedPct% active'), findsOneWidget);
    expect(find.text('$expectedPct%'), findsOneWidget);
  });

  testWidgets('Scan FAB assigns an NFC tag to the first untagged device', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = VaultStorageService();
    final nfcCountBefore =
        storage.devices.where((d) => (d.nfcTag ?? '').isNotEmpty).length;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QrNfcManagerScreen(storageService: storage),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Tap the FAB (the NFC icon button at bottom-right)
    final nfcIcons = find.byIcon(Icons.nfc);
    await tester.tap(nfcIcons.last);
    await tester.pump();

    final nfcCountAfter =
        storage.devices.where((d) => (d.nfcTag ?? '').isNotEmpty).length;
    expect(nfcCountAfter, nfcCountBefore + 1);
    expect(find.textContaining('NFC tag assigned to'), findsOneWidget);
  });
}
