import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

class DeviceDetailScreen extends StatefulWidget {
  final BatteryDevice device;
  final VaultStorageService? storageService;
  final VoidCallback? onBack;
  final ValueChanged<BatteryDevice>? onDeviceUpdated;
  final VoidCallback? onDeviceDeleted;

  const DeviceDetailScreen({
    super.key,
    required this.device,
    this.storageService,
    this.onBack,
    this.onDeviceUpdated,
    this.onDeviceDeleted,
  });

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> with SingleTickerProviderStateMixin {
  late BatteryDevice _device;
  late final VaultStorageService _storageService;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _device = widget.device;
    _storageService = widget.storageService ?? VaultStorageService();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleMarkCharged() {
    final updated = _storageService.quickCharge(_device.id);
    if (updated != null) {
      setState(() => _device = updated);
      widget.onDeviceUpdated?.call(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registered "${_device.name}" as charged today!'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _handleMarkUsed() {
    final updated = _storageService.markUsed(_device.id);
    if (updated != null) {
      setState(() => _device = updated);
      widget.onDeviceUpdated?.call(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Marked "${_device.name}" as used today.'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Asset'),
        content: Text('Are you sure you want to remove "${_device.name}" from Battery Vault?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              _storageService.deleteDevice(_device.id);
              Navigator.pop(ctx);
              widget.onDeviceDeleted?.call();
              if (widget.onBack != null) {
                widget.onBack!();
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleEdit() {
    final nameController = TextEditingController(text: _device.name);
    final mfrController = TextEditingController(text: _device.manufacturer);
    final modelController = TextEditingController(text: _device.model);
    final snController = TextEditingController(text: _device.serialNumber);
    final capacityController = TextEditingController(text: _device.capacity.toString());
    final intervalController = TextEditingController(text: _device.maxStorageInterval.toString());
    final locationController = TextEditingController(text: _device.storageLocation);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          top: AppSpacing.lg,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Edit Hardware Specs', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(child: TextField(controller: mfrController, decoration: const InputDecoration(labelText: 'Manufacturer'))),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: TextField(controller: modelController, decoration: const InputDecoration(labelText: 'Model'))),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(controller: snController, decoration: const InputDecoration(labelText: 'Serial Number')),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(child: TextField(controller: capacityController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Capacity (mAh)'))),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: TextField(controller: intervalController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Interval (Days)'))),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Storage Location')),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: () {
                  final updated = _device.copyWith(
                    name: nameController.text.trim(),
                    manufacturer: mfrController.text.trim(),
                    model: modelController.text.trim(),
                    serialNumber: snController.text.trim(),
                    capacity: int.tryParse(capacityController.text.trim()) ?? _device.capacity,
                    maxStorageInterval: int.tryParse(intervalController.text.trim()) ?? _device.maxStorageInterval,
                    storageLocation: locationController.text.trim(),
                  );
                  _storageService.updateDevice(updated);
                  setState(() => _device = updated);
                  widget.onDeviceUpdated?.call(updated);
                  Navigator.pop(ctx);
                },
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daysSinceCharge = BatteryCalculator.calculateDaysSinceCharge(_device.lastChargedDate);
    final daysUntilRecharge = BatteryCalculator.calculateDaysUntilRecharge(_device.maxStorageInterval, _device.lastChargedDate);
    final effectiveRisk = BatteryCalculator.calculateEffectiveRisk(_device);
    final isCritical = effectiveRisk == BatteryRisk.critical;

    // Remaining percentage estimation
    final remainingPercent = math.max(5, math.min(100, 100 - ((daysSinceCharge / _device.maxStorageInterval) * 100).round()));

    return Scaffold(
      backgroundColor: AppColors.background,
      // Top App Bar
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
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
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.marginMobile),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outlineVariant),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDcPbWBnQLXD8vHcHeLZjp7V88NZE9LszNn1BOMc0J9GFdQv0-KBqv9uHWcL3jr5EvnLLfWLKDvGVtWYfseoOewxQSek6Wn2rGwK_KCl5HNvQ-h-2_g4glB_KXX_-upIOSJa0l4gTienpEAZ5kr1WkxjkaM044Nnxjyuc0YEB6Y9ClyxbVXjzwLJZewcEh12r8Sd8rnXB4yiCf56pBu_LwtC3acmjdwPM8m6F7XYrMUkkwH_8zyOtkT8W21Z8ScRU2CesX5Inzm2g',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.marginMobile,
            vertical: AppSpacing.sm,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // -------------------------------------------------------------
                  // Hero Section: Product Photo & Title
                  // -------------------------------------------------------------
                  ClipRRect(
                    borderRadius: AppRadius.xlBorder,
                    child: Container(
                      height: 280,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        image: DecorationImage(
                          image: NetworkImage(_device.photoUrl),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.75),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: AppSpacing.lg,
                            left: AppSpacing.lg,
                            right: AppSpacing.lg,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _device.manufacturer,
                                  style: AppTypography.labelLg.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  _device.name,
                                  style: AppTypography.headlineLg.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // -------------------------------------------------------------
                  // Health / Status Card (Critical / Warning / Healthy State)
                  // -------------------------------------------------------------
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: isCritical
                          ? AppColors.errorContainer.withValues(alpha: 0.4)
                          : AppColors.surfaceContainerLow,
                      borderRadius: AppRadius.xlBorder,
                      border: Border.all(
                        color: isCritical
                            ? AppColors.error.withValues(alpha: 0.25)
                            : AppColors.outlineVariant,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isCritical ? 'Critical Charge' : 'Healthy State',
                                    style: AppTypography.titleLg.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isCritical ? AppColors.onErrorContainer : AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    isCritical
                                        ? 'Maintenance required. Device has been idle for $daysSinceCharge days.'
                                        : 'Operating within safe parameters. Due in $daysUntilRecharge days.',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: isCritical ? AppColors.onErrorContainer : AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Opacity(
                                  opacity: isCritical ? 0.4 + (_pulseAnimation.value * 0.6) : 1.0,
                                  child: Icon(
                                    isCritical ? Icons.warning_rounded : Icons.check_circle_rounded,
                                    size: 32,
                                    color: isCritical ? AppColors.error : AppColors.primary,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // Progress Gauge Ring & Level Bar
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SizedBox(
                              width: 84,
                              height: 84,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(84, 84),
                                    painter: _StatusRingPainter(
                                      progress: remainingPercent / 100.0,
                                      progressColor: isCritical ? AppColors.error : AppColors.primary,
                                      backgroundColor: AppColors.surfaceVariant,
                                      strokeWidth: 9,
                                    ),
                                  ),
                                  Text(
                                    '$remainingPercent%',
                                    style: AppTypography.headlineLgMobile.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: remainingPercent / 100.0,
                                      minHeight: 8,
                                      backgroundColor: AppColors.surfaceVariant,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        isCritical ? AppColors.error : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        isCritical ? 'STATUS: DEPLETED' : 'STATUS: OPTIMAL',
                                        style: AppTypography.labelSm.copyWith(
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      Text(
                                        'LIMIT: 20%',
                                        style: AppTypography.labelSm.copyWith(
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // -------------------------------------------------------------
                  // Confidence Meter Card
                  // -------------------------------------------------------------
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: AppRadius.xlBorder,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Confidence Meter',
                                  style: AppTypography.titleLg.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                const Icon(
                                  Icons.info_outline,
                                  size: 18,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  '${_device.confidence}% Confidence',
                                  style: AppTypography.labelLg.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: LinearProgressIndicator(
                            value: _device.confidence / 100.0,
                            minHeight: 10,
                            backgroundColor: AppColors.surfaceVariant,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Based on manufacturer data plus ${_device.chargeHistory.isNotEmpty ? _device.chargeHistory.length : 18} recorded charge cycles.',
                          style: AppTypography.bodyMd,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // -------------------------------------------------------------
                  // Device Model & Serial Number
                  // -------------------------------------------------------------
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: AppRadius.xlBorder,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DEVICE MODEL', style: AppTypography.labelSm.copyWith(letterSpacing: 1.0, fontWeight: FontWeight.bold)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(_device.model.isNotEmpty ? _device.model : 'Standard Unit', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: AppRadius.xlBorder,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SERIAL NUMBER', style: AppTypography.labelSm.copyWith(letterSpacing: 1.0, fontWeight: FontWeight.bold)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _device.serialNumber.isNotEmpty ? _device.serialNumber : 'BV-N/A',
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // -------------------------------------------------------------
                  // Battery Tech Specs (2x2 Grid)
                  // -------------------------------------------------------------
                  Row(
                    children: [
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.battery_charging_full,
                          label: 'Battery Type',
                          value: _device.batteryType,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.bolt,
                          label: 'Capacity',
                          value: '${_device.capacity}mAh',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.save,
                          label: 'Storage Rec.',
                          value: _device.batteryType == 'LiPo' ? '50-60%' : '40-50%',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.event_repeat,
                          label: 'Interval',
                          value: '${_device.maxStorageInterval} Days',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // -------------------------------------------------------------
                  // Asset Management (Purchase Date & Warranty)
                  // -------------------------------------------------------------
                  Text('Asset Management', style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.md),

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.lgBorder,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('PURCHASE DATE', style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text(_device.purchaseDate.isNotEmpty ? _device.purchaseDate : 'October 14, 2023', style: AppTypography.bodyLg),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.lgBorder,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.verified, color: AppColors.error, size: 20),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('WARRANTY EXPIRY', style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text(_device.warrantyExpiry ?? 'October 14, 2024', style: AppTypography.bodyLg),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // -------------------------------------------------------------
                  // Timeline / Care Passport History
                  // -------------------------------------------------------------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Timeline', style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          'View All Logs',
                          style: AppTypography.labelLg.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Timeline Tree
                  _buildTimeline(),

                  const SizedBox(height: AppSpacing.xl),

                  // -------------------------------------------------------------
                  // Footer Actions
                  // -------------------------------------------------------------
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 52),
                            shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBorder),
                          ),
                          onPressed: _handleMarkCharged,
                          icon: const Icon(Icons.battery_charging_full, size: 20),
                          label: const Text('Mark Charged', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.secondaryContainer,
                            foregroundColor: AppColors.onSecondaryContainer,
                            side: BorderSide.none,
                            minimumSize: const Size(double.infinity, 52),
                            shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBorder),
                          ),
                          onPressed: _handleMarkUsed,
                          icon: const Icon(Icons.play_arrow, size: 20),
                          label: const Text('Mark Used', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        width: 48,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: AppColors.onSurfaceVariant, size: 20),
                          onPressed: _handleEdit,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        width: 48,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.errorContainer.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
                          onPressed: _handleDelete,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl * 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 16),
              const SizedBox(width: 4),
              Text(label, style: AppTypography.labelSm),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final history = _device.chargeHistory;

    // Default timeline items if history is empty
    final items = history.isNotEmpty
        ? history
        : [
            ChargeEvent(id: '1', date: 'Yesterday', action: ChargeEventAction.maintenanceCheck, notes: 'Critical Low Alert: Battery reached 8%. Needs immediate recharge.'),
            ChargeEvent(id: '2', date: '32 days ago', action: ChargeEventAction.use, notes: 'Marked Used: Used for 45 minute flight session in windy conditions.'),
            ChargeEvent(id: '3', date: '33 days ago', action: ChargeEventAction.charge, notes: 'Charged to 100%: Full charge cycle completed before storage.'),
            ChargeEvent(id: '4', date: 'Oct 14, 2023', action: ChargeEventAction.replace, notes: 'Device Registered: Initial setup and battery health baseline recorded.'),
          ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, idx) {
        final item = items[idx];
        final isLast = idx == items.length - 1;
        final isAlert = item.action == ChargeEventAction.maintenanceCheck || item.notes.contains('Critical');
        final isUse = item.action == ChargeEventAction.use;
        final isCharge = item.action == ChargeEventAction.charge;

        final nodeColor = isAlert
            ? AppColors.error
            : isUse
                ? AppColors.primary
                : isCharge
                    ? AppColors.secondary
                    : AppColors.outline;

        final nodeIcon = isAlert
            ? Icons.battery_alert
            : isUse
                ? Icons.flight_takeoff
                : isCharge
                    ? Icons.bolt
                    : Icons.inventory_2;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vertical connecting line + icon node
              SizedBox(
                width: 44,
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: nodeColor, width: 2),
                      ),
                      child: Icon(nodeIcon, color: nodeColor, size: 18),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: AppColors.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              // Content details
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isAlert
                                ? 'Critical Low Alert'
                                : isUse
                                    ? 'Marked Used'
                                    : isCharge
                                        ? 'Charged to 100%'
                                        : 'Device Registered',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.onSurface),
                          ),
                          Text(item.date, style: AppTypography.labelSm),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(item.notes, style: AppTypography.bodyMd),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Custom Painter for status ring gauge
class _StatusRingPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  const _StatusRingPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // Arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StatusRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
