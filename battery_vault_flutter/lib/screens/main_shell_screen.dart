import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import 'add_device_screen.dart';
import 'collections_screen.dart';
import 'device_detail_screen.dart';
import 'home_dashboard_screen.dart';
import 'maintenance_calendar_screen.dart';
import 'manual_entry_screen.dart';
import 'qr_nfc_manager_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

class MainShellScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final int initialIndex;
  final BatteryDevice? initialDevice;

  const MainShellScreen({
    super.key,
    this.storageService,
    this.initialIndex = 0, // Default to Home Dashboard
    this.initialDevice,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late final VaultStorageService _storageService;
  late int _currentIndex;
  BatteryDevice? _selectedDevice;
  bool _isAddingDevice = false;
  bool _isManualEntry = false;
  bool _isQrNfcManager = false;
  bool _isMaintenanceCalendar = false;

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
    _currentIndex = widget.initialIndex;
    _selectedDevice = widget.initialDevice;
  }

  @override
  Widget build(BuildContext context) {
    if (_isManualEntry) {
      return ManualEntryScreen(
        storageService: _storageService,
        onBack: () => setState(() => _isManualEntry = false),
        onDeviceAdded: (d) => setState(() {
          _isManualEntry = false;
          _isAddingDevice = false;
          _selectedDevice = d;
        }),
      );
    }

    if (_isQrNfcManager) {
      return QrNfcManagerScreen(
        storageService: _storageService,
        onBack: () => setState(() => _isQrNfcManager = false),
        onNavIndexChanged: (index) => setState(() {
          _isQrNfcManager = false;
          _currentIndex = index;
        }),
      );
    }

    if (_isMaintenanceCalendar) {
      return MaintenanceCalendarScreen(
        storageService: _storageService,
        onNavIndexChanged: (index) => setState(() {
          _isMaintenanceCalendar = false;
          _currentIndex = index;
        }),
      );
    }

    if (_isAddingDevice) {
      return AddDeviceScreen(
        storageService: _storageService,
        onBack: () => setState(() {
          _isAddingDevice = false;
          _isManualEntry = false;
        }),
        onDeviceAdded: (d) => setState(() {
          _isAddingDevice = false;
          _selectedDevice = d;
        }),
        onManualEntry: () => setState(() => _isManualEntry = true),
      );
    }

    if (_selectedDevice != null) {
      return DeviceDetailScreen(
        device: _selectedDevice!,
        storageService: _storageService,
        onBack: () => setState(() => _selectedDevice = null),
        onDeviceUpdated: (d) => setState(() => _selectedDevice = d),
        onDeviceDeleted: () => setState(() => _selectedDevice = null),
      );
    }

    switch (_currentIndex) {
      case 1:
        return CollectionsScreen(
          storageService: _storageService,
          onAddDevice: () => setState(() => _isAddingDevice = true),
          onOpenCalendar: () => setState(() => _isMaintenanceCalendar = true),
          onKitSelected: (kit) {
            final kitDevice = _storageService.devices.firstWhere(
              (d) => d.kitId == kit.id,
              orElse: () => _storageService.devices.first,
            );
            setState(() => _selectedDevice = kitDevice);
          },
          onNavIndexChanged: (index) {
            setState(() => _currentIndex = index);
          },
        );
      case 2:
        return StatisticsScreen(
          storageService: _storageService,
          onDeviceSelected: (d) => setState(() => _selectedDevice = d),
          onNavIndexChanged: (index) {
            setState(() => _currentIndex = index);
          },
        );
      case 3:
        return SettingsScreen(
          storageService: _storageService,
          onNavIndexChanged: (index) {
            setState(() => _currentIndex = index);
          },
        );
      case 0:
      default:
        return HomeDashboardScreen(
          storageService: _storageService,
          onDeviceSelected: (d) => setState(() => _selectedDevice = d),
          onAddDevice: () => setState(() => _isAddingDevice = true),
          onMenuTapped: () => setState(() => _isQrNfcManager = true),
          onNavIndexChanged: (index) {
            setState(() => _currentIndex = index);
          },
        );
    }
  }
}
