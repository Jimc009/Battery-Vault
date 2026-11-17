import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

class CollectionsScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final VoidCallback? onAddDevice;
  final VoidCallback? onOpenCalendar;
  final ValueChanged<CollectionKit>? onKitSelected;
  final ValueChanged<int>? onNavIndexChanged;

  const CollectionsScreen({
    super.key,
    this.storageService,
    this.onAddDevice,
    this.onOpenCalendar,
    this.onKitSelected,
    this.onNavIndexChanged,
  });

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  late final VaultStorageService _storageService;
  int _selectedNavIndex = 1; // Collections is active index

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
  }

  void _showNewKitDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    String selectedIcon = 'flight';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                top: AppSpacing.lg,
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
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
                        const Text(
                          'Assemble New Kit',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Kit Name*',
                        hintText: 'e.g. Cinema Rig, SHTF Pack',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Project mission & purpose',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Select Icon',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        _iconChoice('flight', Icons.flight, selectedIcon, (v) => setModalState(() => selectedIcon = v)),
                        const SizedBox(width: AppSpacing.sm),
                        _iconChoice('landscape', Icons.landscape, selectedIcon, (v) => setModalState(() => selectedIcon = v)),
                        const SizedBox(width: AppSpacing.sm),
                        _iconChoice('camera', Icons.camera_alt, selectedIcon, (v) => setModalState(() => selectedIcon = v)),
                        const SizedBox(width: AppSpacing.sm),
                        _iconChoice('emergency', Icons.emergency, selectedIcon, (v) => setModalState(() => selectedIcon = v)),
                        const SizedBox(width: AppSpacing.sm),
                        _iconChoice('folder', Icons.folder, selectedIcon, (v) => setModalState(() => selectedIcon = v)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ElevatedButton(
                      onPressed: () {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;

                        final newKit = KitService.createKit(
                          name: name,
                          description: descController.text.trim(),
                          icon: selectedIcon,
                        );

                        setState(() {
                          _storageService.addKit(newKit);
                        });

                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Kit "$name" assembled successfully!'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                      child: const Text('Create Kit'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _iconChoice(String value, IconData icon, String current, ValueChanged<String> onSelected) {
    final isSelected = current == value;
    return GestureDetector(
      onTap: () => onSelected(value),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          color: isSelected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
          size: 20,
        ),
      ),
    );
  }

  IconData _resolveKitIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'plane':
      case 'flight':
        return Icons.flight;
      case 'tent':
      case 'landscape':
        return Icons.landscape;
      case 'camera':
        return Icons.camera_alt;
      case 'shieldalert':
      case 'emergency':
        return Icons.emergency;
      default:
        return Icons.folder;
    }
  }

  Color _resolveKitIconBg(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'plane':
      case 'flight':
        return AppColors.primaryContainer;
      case 'tent':
      case 'landscape':
        return AppColors.tertiaryContainer;
      case 'camera':
        return AppColors.secondaryContainer;
      case 'shieldalert':
      case 'emergency':
        return AppColors.primaryContainer;
      default:
        return AppColors.surfaceContainerHigh;
    }
  }

  Color _resolveKitIconColor(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'plane':
      case 'flight':
        return AppColors.onPrimaryContainer;
      case 'tent':
      case 'landscape':
        return AppColors.onTertiaryContainer;
      case 'camera':
        return AppColors.onSecondaryContainer;
      case 'shieldalert':
      case 'emergency':
        return AppColors.onPrimaryContainer;
      default:
        return AppColors.onSurface;
    }
  }

  @override
  Widget build(BuildContext context) {
    final kits = _storageService.kits;
    final devices = _storageService.devices;

    return Scaffold(
      backgroundColor: AppColors.background,

      // Top App Bar
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppColors.primary),
          onPressed: () {},
        ),
        title: Text(
          'Battery Vault',
          style: AppTypography.titleLg.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: AppColors.onSurfaceVariant),
            tooltip: 'Maintenance Calendar',
            onPressed: () => widget.onOpenCalendar?.call(),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.onSurfaceVariant),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.marginMobile),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryContainer, width: 2),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuB-SwVPzbUd_cbpu7E_Zwjz7elqsKemNkq5f0j0EuepK80zigZpIXWbVFLVHB0wBEj_07qpJ2Bo_725PSY1YySsEp4rMD37PhIppJGtzdDDFUHjI27fk34eqvANzysjyHNmobacJoFa7F7PhnOsIeQjpyFWpDRCHig0QAJrUOOeSKHohyE2zieTXFX28EcYoIUYc3_cD0b2WgxCqJSHGWFlGMcUatkw4mj05ctzr5790GISRrtyf37byBFXwv7edDenCIEPPttAGA',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),

      // Main Scroll View
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.marginMobile,
            vertical: AppSpacing.sm,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Screen Header Title & Action
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Collections', style: AppTypography.headlineLgMobile),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Manage your power distribution by project kits.',
                                style: AppTypography.bodyMd,
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            minimumSize: const Size(130, 42),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBorder),
                          ),
                          onPressed: _showNewKitDialog,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('New Kit', style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),

                  // Collections Bento Grid / List
                  LayoutBuilder(
                    builder: (context, constraints) {
                      int cols = 1;
                      if (constraints.maxWidth >= 960) {
                        cols = 4;
                      } else if (constraints.maxWidth >= 540) {
                        cols = 2;
                      }
                      final cardWidth = cols == 1
                          ? double.infinity
                          : (constraints.maxWidth - (AppSpacing.gutter * (cols - 1))) / cols;

                      return Wrap(
                        spacing: AppSpacing.gutter,
                        runSpacing: AppSpacing.gutter,
                        children: kits.map((kit) {
                          final stats = KitService.getKitStats(kit, devices);
                          return SizedBox(
                            width: cardWidth,
                            child: GestureDetector(
                              onTap: () => widget.onKitSelected?.call(kit),
                              child: _buildKitCard(kit, stats),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // System-wide Health Analytics Section
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isDesktop = constraints.maxWidth > 780;
                      if (isDesktop) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: _buildChargingVelocityCard()),
                            const SizedBox(width: AppSpacing.gutter),
                            Expanded(flex: 1, child: _buildStorageOptimizationCard()),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildChargingVelocityCard(),
                            const SizedBox(height: AppSpacing.gutter),
                            _buildStorageOptimizationCard(),
                          ],
                        );
                      }
                    },
                  ),

                  const SizedBox(height: AppSpacing.xl * 2),
                ],
              ),
            ),
          ),
        ),
      ),

      // Bottom Navigation Bar Shell
      bottomNavigationBar: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
          boxShadow: [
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

  // Kit Card matching glass-card & spec
  Widget _buildKitCard(CollectionKit kit, KitStats stats) {
    final hasCritical = stats.chargeNeeded > 0;
    final ringColor = hasCritical ? AppColors.statusCritical : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(
          color: hasCritical ? const Color(0x33BA1A1A) : AppColors.surfaceContainerHigh,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Category Icon & Progress Ring
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _resolveKitIconBg(kit.icon),
                  borderRadius: AppRadius.mdBorder,
                ),
                child: Icon(
                  _resolveKitIcon(kit.icon),
                  color: _resolveKitIconColor(kit.icon),
                  size: 24,
                ),
              ),
              _buildProgressRing(stats.readyPercent, ringColor),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Title & Items count
          Text(
            kit.name,
            style: AppTypography.titleLg.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            stats.total == 0
                ? 'Ready for deployment'
                : hasCritical
                    ? '${stats.total} items (Needs attention)'
                    : '${stats.total} items (${stats.healthy} Healthy${stats.chargeNeeded > 0 ? ', ${stats.chargeNeeded} Attention' : ', Ready'})',
            style: AppTypography.bodyMd,
          ),

          const SizedBox(height: AppSpacing.md),

          // Bottom indicators
          if (hasCritical)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: AppRadius.smBorder,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.onErrorContainer),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      '${stats.chargeNeeded} critical batteries',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )
          else if (kit.name.toLowerCase().contains('emergency'))
            Row(
              children: [
                const Icon(Icons.bolt, size: 16, color: AppColors.primary),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    'Vault Locked & Charged',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          else if (kit.name.toLowerCase().contains('camping'))
            Row(
              children: [
                const Icon(Icons.verified, size: 16, color: AppColors.primary),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    'All systems optimal',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                _avatarCircle(Icons.battery_charging_full),
                Transform.translate(offset: const Offset(-6, 0), child: _avatarCircle(Icons.battery_std)),
                Transform.translate(
                  offset: const Offset(-12, 0),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '+${math.max(1, stats.total - 2)}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _avatarCircle(IconData icon) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 2),
      ),
      child: Icon(icon, size: 14, color: AppColors.onSurfaceVariant),
    );
  }

  Widget _buildProgressRing(int percent, Color ringColor) {
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(54, 54),
            painter: _RingPainter(
              progress: percent / 100.0,
              progressColor: ringColor,
              backgroundColor: AppColors.surfaceVariant,
              strokeWidth: 4,
            ),
          ),
          Text(
            '$percent%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: ringColor,
            ),
          ),
        ],
      ),
    );
  }

  // Charging Velocity card with waveform
  Widget _buildChargingVelocityCard() {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.surfaceContainerHigh),
      ),
      child: Stack(
        children: [
          // Background subtle sine wave
          Positioned.fill(
            child: CustomPaint(
              painter: _WaveformPainter(),
            ),
          ),

          // Foreground Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Charging Velocity',
                style: AppTypography.titleLg.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AGGREGATE INPUT',
                        style: AppTypography.labelSm.copyWith(
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        '2.4 kW',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  Container(
                    width: 1,
                    height: 48,
                    color: AppColors.outlineVariant,
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HEALTH INDEX',
                        style: AppTypography.labelSm.copyWith(
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        '98.2%',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.tertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Storage Optimization recommendations card
  Widget _buildStorageOptimizationCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: AppRadius.xlBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Storage Optimization',
            style: AppTypography.titleLg.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Suggested maintenance for Photography Kit to prevent long-term degradation.',
            style: AppTypography.bodyMd,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Item 1
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: AppRadius.mdBorder,
            ),
            child: Row(
              children: [
                const Icon(Icons.thermostat, color: AppColors.tertiary, size: 24),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Store at 18°C', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text('Recommended for shelf-life', style: AppTypography.labelSm),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Item 2
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: AppRadius.mdBorder,
            ),
            child: Row(
              children: [
                const Icon(Icons.battery_3_bar, color: AppColors.primary, size: 24),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cycle to 50%', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text('Discharge 3 packs today', style: AppTypography.labelSm),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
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

    if (isPill && isSelected) {
      return GestureDetector(
        onTap: () {
          setState(() => _selectedNavIndex = index);
          widget.onNavIndexChanged?.call(index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.reorder, color: AppColors.onPrimary, size: 20),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() => _selectedNavIndex = index);
        widget.onNavIndexChanged?.call(index);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? AppColors.primary : AppColors.secondary,
            size: 22,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.primary : AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

// Progress Ring Custom Painter
class _RingPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  const _RingPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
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
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}

// Waveform Custom Painter for Charging Velocity
class _WaveformPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final path = Path();
    path.moveTo(0, size.height * 0.75);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.45,
      size.width * 0.5,
      size.height * 0.65,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.85,
      size.width,
      size.height * 0.4,
    );

    canvas.drawPath(path, paint);

    // Subtle gradient fill under curve
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: 0.08),
          AppColors.primary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
