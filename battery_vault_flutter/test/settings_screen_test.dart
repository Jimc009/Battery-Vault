import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:battery_vault_flutter/screens/settings_screen.dart';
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

  // Widget tests have no real platform channel, so mock the clipboard.
  String? clipboardText;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          clipboardText = (call.arguments as Map<Object?, Object?>?)?['text'] as String?;
          return null;
        case 'Clipboard.getData':
          return {'text': clipboardText};
        default:
          return null;
      }
    });
  });

  tearDown(() {
    clipboardText = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> pumpScreen(WidgetTester tester, VaultStorageService storage) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SettingsScreen(storageService: storage),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Renders SettingsScreen with profile card and all sections', (WidgetTester tester) async {
    await pumpScreen(tester, VaultStorageService());

    // "Settings" appears in both the app bar title and the active nav pill.
    expect(find.text('Settings'), findsNWidgets(2));
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('APP PREFERENCES'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Reminder Frequency'), findsOneWidget);
    expect(find.text('Notification Sounds'), findsOneWidget);
    expect(find.text('DATA MANAGEMENT'), findsOneWidget);
    expect(find.text('Cloud Backup'), findsOneWidget);
    expect(find.text('Export Database'), findsOneWidget);
    expect(find.text('Import Database'), findsOneWidget);
    expect(find.text('HARDWARE & LABELS'), findsOneWidget);
    expect(find.text('QR Label Printing Setup'), findsOneWidget);
    expect(find.text('Default NFC Encryption'), findsOneWidget);
    expect(find.text('ABOUT'), findsOneWidget);
    expect(find.text('Version'), findsOneWidget);
    expect(find.text('2.4.0-stable'), findsOneWidget);
    expect(find.text('Privacy Policy & Terms'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });

  testWidgets('Export Database copies backup JSON to clipboard', (WidgetTester tester) async {
    final storage = VaultStorageService();
    await pumpScreen(tester, storage);

    await tester.tap(find.text('Export Database'));
    await tester.pump();

    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text ?? '';
    expect(text, contains('"devices"'));
    expect(text, contains('"kits"'));
    expect(find.textContaining('Database exported to clipboard'), findsOneWidget);
  });

  testWidgets('Import Database restores vault contents from pasted JSON', (WidgetTester tester) async {
    final storage = VaultStorageService();
    await pumpScreen(tester, storage);

    await tester.tap(find.text('Import Database'));
    await tester.pumpAndSettle();

    // Paste a minimal valid backup with one device.
    await tester.enterText(
      find.byType(TextField),
      '{"version": "2.4.0-stable", "devices": [{"id": "dev-test", "name": "Imported Unit", '
      '"category": "Drone", "manufacturer": "Test", "model": "X1", "serialNumber": "SN-1", '
      '"batteryType": "Li-ion", "capacity": 5000, "storageLocation": "A1", "purchaseDate": "2026-01-01", '
      '"notes": "", "maxStorageInterval": 30, "lastChargedDate": "2026-01-01", "lastUsedDate": "2026-01-01", '
      '"confidence": 80, "risk": "Low", "qrCode": "BV-QR-T1", "photoUrl": ""}], "kits": []}',
    );

    await tester.tap(find.text('Import'));
    await tester.pump();

    expect(
      storage.devices.any((d) => d.name == 'Imported Unit'),
      isTrue,
    );
    expect(find.textContaining('Database restored'), findsOneWidget);
  });

  testWidgets('Edit Profile saves changes through VaultStorageService', (WidgetTester tester) async {
    final storage = VaultStorageService();
    await pumpScreen(tester, storage);

    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    // Find the name field (first TextField in the dialog) and change it.
    final nameField = find.widgetWithText(TextField, 'Name');
    await tester.enterText(nameField, 'Alex Turner');

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(storage.activeProfile?.username, 'Alex Turner');
    expect(find.textContaining('Profile updated'), findsOneWidget);
  });
}
