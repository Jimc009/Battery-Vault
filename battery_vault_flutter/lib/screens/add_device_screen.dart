import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

class AddDeviceScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final VoidCallback? onBack;
  final ValueChanged<BatteryDevice>? onDeviceAdded;
  final VoidCallback? onManualEntry;

  const AddDeviceScreen({
    super.key,
    this.storageService,
    this.onBack,
    this.onDeviceAdded,
    this.onManualEntry,
  });

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _scannerController;
  late final Animation<double> _scannerAnimation;
  late final VaultStorageService _storageService;

  final TextEditingController _searchController = TextEditingController();
  List<DevicePreset> _filteredPresets = [];
  DevicePreset? _selectedPreset;
  int _selectedNavIndex = 1; // Collections tab is active in design

  // Preset thumbnails
  final Map<String, String> _presetImages = {
    'DJI Mini 4 Pro Controller':
        'https://lh3.googleusercontent.com/aida-public/AB6AXuACjgxnFx8GP14T_lvLL8W_EzSpchyg_0gTvXnqe8rZP8qYaBtWd5veLitjXpROsI781xGF4VqukMsxiY2s_GGvYYa7s2eRTTN1wswV-axu_V4vDhRXRMUdVqTnAXgCFlY1TgpbQL7o18NpUmWNvkD4iJvmGtC-F28iEBOa1xEn7qhwlJCK0ebEvLeStN9E0P_Nsn0yk62pk24euLkIvN5r-3Gs0Yn1K4lSgS6VwMxlwHFU3b0h_eBZwth0JkH1b0QbhrCsHz6iyg',
    'AirPods Pro 2':
        'https://images.unsplash.com/photo-1588449668338-d13417f16ecb?auto=format&fit=crop&q=80&w=600',
    'Makita BL1850B':
        'https://images.unsplash.com/photo-1504148455328-c376907d081c?auto=format&fit=crop&q=80&w=600',
    'Sony NP-FZ100':
        'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&fit=crop&q=80&w=600',
  };

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
    _filteredPresets = List.from(InitialData.sharedDatabasePresets);
    _selectedPreset = _filteredPresets.firstOrNull;

    // Viewfinder scanner laser animation
    _scannerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scannerAnimation = CurvedAnimation(
      parent: _scannerController,
      curve: Curves.easeInOut,
    );

    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredPresets = List.from(InitialData.sharedDatabasePresets);
      } else {
        _filteredPresets = InitialData.sharedDatabasePresets.where((p) {
          return p.name.toLowerCase().contains(query) ||
              p.category.toLowerCase().contains(query) ||
              p.manufacturer.toLowerCase().contains(query) ||
              p.model.toLowerCase().contains(query) ||
              p.batteryType.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _applyProfileAndAdd() {
    final preset = _selectedPreset;
    if (preset == null) return;

    final now = DateTime.now();
    final today = now.toIso8601String().split('T')[0];

    final newDevice = BatteryDevice(
      id: 'dev-${now.millisecondsSinceEpoch}',
      name: preset.name,
      category: preset.category,
      manufacturer: preset.manufacturer,
      model: preset.model,
      serialNumber: 'SN-${now.millisecondsSinceEpoch % 90000 + 10000}',
      batteryType: preset.batteryType,
      capacity: preset.capacity,
      storageLocation: preset.storageLocation.isNotEmpty ? preset.storageLocation : 'Vault Box',
      purchaseDate: today,
      notes: preset.notes,
      maxStorageInterval: preset.maxStorageInterval,
      lastChargedDate: today,
      lastUsedDate: today,
      confidence: preset.confidence,
      risk: BatteryRisk.low,
      qrCode: 'BV-QR-${now.millisecondsSinceEpoch}',
      photoUrl: _presetImages[preset.name] ??
          'https://images.unsplash.com/photo-1558244661-d248897f7bc4?auto=format&fit=crop&q=80&w=600',
      chargeHistory: [
        ChargeEvent(
          id: 'init-${now.millisecondsSinceEpoch}',
          date: today,
          action: ChargeEventAction.replace,
          notes: 'Asset registered in database via barcode profile auto-resolve.',
        ),
      ],
    );

    _storageService.addDevice(newDevice);
    widget.onDeviceAdded?.call(newDevice);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF89FA9B), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '"${preset.name}" registered in Battery Vault!',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF006E2C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showManualEntryDialog() {
    // When the shell provides a full-screen manual entry flow, use it instead
    // of the fallback modal bottom sheet.
    if (widget.onManualEntry != null) {
      widget.onManualEntry!();
      return;
    }

    final formKey = GlobalKey<FormState>();
    String name = '';
    String manufacturer = '';
    String model = '';
    String category = 'Drone';
    String batteryType = 'Li-ion';
    int capacity = 5000;
    int maxInterval = 30;
    String storageLocation = 'Cabinet A';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            top: 24,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Manual Device Entry',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Device Name*',
                      hintText: 'e.g. DJI FPV Drone Battery',
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Name required' : null,
                    onSaved: (val) => name = val!.trim(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Manufacturer',
                            hintText: 'e.g. DJI',
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                          ),
                          onSaved: (val) => manufacturer = val?.trim() ?? 'Generic',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Model',
                            hintText: 'e.g. Pro-X',
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                          ),
                          onSaved: (val) => model = val?.trim() ?? 'Standard',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: '5000',
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Capacity (mAh)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                          ),
                          onSaved: (val) => capacity = int.tryParse(val ?? '') ?? 5000,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: '30',
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Max Interval (Days)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                          ),
                          onSaved: (val) => maxInterval = int.tryParse(val ?? '') ?? 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: storageLocation,
                    decoration: const InputDecoration(
                      labelText: 'Storage Location',
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                    ),
                    onSaved: (val) => storageLocation = val?.trim() ?? 'Cabinet A',
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006E2C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          formKey.currentState!.save();
                          final now = DateTime.now();
                          final today = now.toIso8601String().split('T')[0];

                          final manualDevice = BatteryDevice(
                            id: 'dev-${now.millisecondsSinceEpoch}',
                            name: name,
                            category: category,
                            manufacturer: manufacturer.isNotEmpty ? manufacturer : 'Unknown',
                            model: model.isNotEmpty ? model : 'Standard',
                            serialNumber: 'SN-${now.millisecondsSinceEpoch % 90000 + 10000}',
                            batteryType: batteryType,
                            capacity: capacity,
                            storageLocation: storageLocation,
                            purchaseDate: today,
                            notes: 'Manually entered asset passport.',
                            maxStorageInterval: maxInterval,
                            lastChargedDate: today,
                            lastUsedDate: today,
                            confidence: 70,
                            risk: BatteryRisk.low,
                            qrCode: 'BV-QR-${now.millisecondsSinceEpoch}',
                            photoUrl:
                                'https://images.unsplash.com/photo-1558244661-d248897f7bc4?auto=format&fit=crop&q=80&w=600',
                            chargeHistory: [
                              ChargeEvent(
                                id: 'init-${now.millisecondsSinceEpoch}',
                                date: today,
                                action: ChargeEventAction.replace,
                                notes: 'Manually registered in Battery Vault.',
                              ),
                            ],
                          );

                          _storageService.addDevice(manualDevice);
                          widget.onDeviceAdded?.call(manualDevice);
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('"$name" added successfully!'),
                              backgroundColor: const Color(0xFF006E2C),
                            ),
                          );
                        }
                      },
                      child: const Text('Add to Vault', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'drone':
      case 'drone controller':
        return Icons.videocam;
      case 'earbuds':
      case 'headphones':
        return Icons.headphones;
      case 'power tool':
      case 'power tool battery':
        return Icons.construction;
      default:
        return Icons.battery_charging_full;
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = AppColors.primary;
    const bgColor = AppColors.background;
    const outlineColor = AppColors.outlineVariant;

    return Scaffold(
      backgroundColor: bgColor,
      // Top App Bar
      appBar: AppBar(
        backgroundColor: AppColors.surfaceContainerLowest,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          'Battery Vault',
          style: AppTypography.titleLg.copyWith(
            color: primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: outlineColor),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDVavp3iMWo56qX5hAuXy7i7VpiVQ97rbiAV1IpOkwkLFCNLEHzACKwpg9w69e2hQQb5zhHCv-sHSV28UuIOQ5rJypAkBivE2NzJHxisIsX8CDZYlIsO_9XjMaYvR8VbGYiFSnkz3hhPGMUYkIj70cQcg7uIa6KCJ8bhE5h5rjpW6oQnkuukgT0MBjuPmIsBH-UqpBCUlggHCuYtFUn11jHREXZnJ66H2GL7tdFD5Ltnkpycy5uCOl76N6cH3UY9tkV9cbrsxoX6g',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),

      // Scrollable Content
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // -------------------------------------------------------------
                  // Scanner Viewfinder Section
                  // -------------------------------------------------------------
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      height: 320,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        image: DecorationImage(
                          image: NetworkImage(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuCwkfM5-mkwi-itVHsnoPMLbatxyFFx8HL36aPmdSpSGDXghRpvfpKhY-dRLlDhe_XMZh5GwmceuayagI5fgagLPO3R_XK5hOTSnW4wn1wVNOrhUN75gJsRRZBTPfPI1C5DP5mLahbAbmYRobQjnt_1T50g-zbqdmkXE6qYzpkc1UELUQsilFqo04hBFMo9tEF3Ew79nvAa3NgPS1fWf_mNI08PIzjG0TICt_qGaOWBU9s8x8o2TMkxhrMTgTYKORd8N-kj9C_80Q',
                          ),
                          fit: BoxFit.cover,
                          opacity: 0.65,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Dark tint overlay
                          Container(color: const Color(0x4D000000)),

                          // Viewfinder bounding box
                          Container(
                            width: 260,
                            height: 140,
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0x8CFFFFFF), width: 2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: AnimatedBuilder(
                              animation: _scannerAnimation,
                              builder: (context, child) {
                                return Stack(
                                  children: [
                                    Positioned(
                                      top: _scannerAnimation.value * 136,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 3,
                                        decoration: const BoxDecoration(
                                          color: Colors.redAccent,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color(0xD9FF5252),
                                              blurRadius: 16,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          // Text instruction
                          const Positioned(
                            bottom: 20,
                            child: Text(
                              'Position barcode within frame',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                shadows: [
                                  Shadow(color: Color(0xCC000000), blurRadius: 8),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // -------------------------------------------------------------
                  // "OR" Divider
                  // -------------------------------------------------------------
                  Row(
                    children: [
                      const Expanded(child: Divider(color: outlineColor, thickness: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider(color: outlineColor, thickness: 1)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // -------------------------------------------------------------
                  // Search Shared Database
                  // -------------------------------------------------------------
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F0F5),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey.shade600),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Search Shared Database',
                              hintStyle: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 15,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => _searchController.clear(),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // -------------------------------------------------------------
                  // Suggested Devices
                  // -------------------------------------------------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Suggested Devices',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 500;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: _filteredPresets.map((preset) {
                          final isSelected = _selectedPreset?.name == preset.name;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedPreset = preset;
                              });
                            },
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              width: isWide ? (constraints.maxWidth - 24) / 3 : double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFE8F5E9) : const Color(0xFFF6F5FA),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isSelected ? primaryColor : const Color(0x66D1D5DB),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(_getIconForCategory(preset.category), color: primaryColor, size: 24),
                                  const SizedBox(height: 10),
                                  Text(
                                    preset.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF111827),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${preset.batteryType} Chemistry',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${preset.batteryType == 'LiPo' ? '50%' : preset.capacity > 4000 ? '40%' : '80%'} Storage Target',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${preset.maxStorageInterval} Day Interval',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // -------------------------------------------------------------
                  // Profile Found Card (Active State Simulation)
                  // -------------------------------------------------------------
                  if (_selectedPreset != null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0x80E8F5E9),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFA5D6A7), width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product Thumbnail
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: outlineColor),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    _presetImages[_selectedPreset!.name] ??
                                        'https://images.unsplash.com/photo-1558244661-d248897f7bc4?auto=format&fit=crop&q=80&w=600',
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) => const Icon(
                                      Icons.battery_charging_full,
                                      color: primaryColor,
                                      size: 36,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Text specs
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.check_circle, color: primaryColor, size: 20),
                                        SizedBox(width: 6),
                                        Text(
                                          'Profile Found',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          color: Color(0xFF374151),
                                          height: 1.4,
                                        ),
                                        children: [
                                          const TextSpan(text: 'Automatic specs loaded: '),
                                          TextSpan(
                                            text: '${_selectedPreset!.batteryType} chemistry',
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
                                          ),
                                          const TextSpan(text: ', '),
                                          TextSpan(
                                            text: '${_selectedPreset!.batteryType == 'LiPo' ? '50%' : '40%'} storage recommendation',
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
                                          ),
                                          const TextSpan(text: ', and '),
                                          TextSpan(
                                            text: '${_selectedPreset!.maxStorageInterval}-day maintenance cycle',
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
                                          ),
                                          const TextSpan(text: '.'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                              ),
                              onPressed: _applyProfileAndAdd,
                              child: const Text(
                                'Apply Profile & Add',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // -------------------------------------------------------------
                  // Manual Entry Option
                  // -------------------------------------------------------------
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: const BorderSide(color: outlineColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      onPressed: _showManualEntryDialog,
                      child: const Text(
                        'Manual Entry',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Don't see your device? Help the vault grow by adding it manually.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),

      // -----------------------------------------------------------------
      // Bottom Navigation Bar Shell
      // -----------------------------------------------------------------
      bottomNavigationBar: Container(
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F2F7),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(icon: Icons.home_outlined, label: 'Home', index: 0),
            _buildNavItem(icon: Icons.reorder, label: 'Collections', index: 1, isPill: true),
            _buildNavItem(icon: Icons.insights_outlined, label: 'Stats', index: 2),
            _buildNavItem(icon: Icons.settings_outlined, label: 'Settings', index: 3),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    bool isPill = false,
  }) {
    final isSelected = _selectedNavIndex == index;
    const primaryColor = Color(0xFF006E2C);

    if (isPill && isSelected) {
      return GestureDetector(
        onTap: () => setState(() => _selectedNavIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFD7E8DC),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: primaryColor, size: 22),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => setState(() => _selectedNavIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? primaryColor : const Color(0xFF4B5563),
            size: 22,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? primaryColor : const Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }
}
