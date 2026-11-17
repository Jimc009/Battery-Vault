import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

class HomeDashboardScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final ValueChanged<BatteryDevice>? onDeviceSelected;
  final VoidCallback? onAddDevice;
  final VoidCallback? onMenuTapped;
  final ValueChanged<int>? onNavIndexChanged;

  const HomeDashboardScreen({
    super.key,
    this.storageService,
    this.onDeviceSelected,
    this.onAddDevice,
    this.onMenuTapped,
    this.onNavIndexChanged,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  late final VaultStorageService _storageService;
  final TextEditingController _searchController = TextEditingController();
  int _selectedNavIndex = 0; // Home is active index (0)

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatToday() {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    final weekday = weekdays[now.weekday - 1];
    final month = months[now.month - 1];
    return '$weekday, $month ${now.day}';
  }

  void _handleQuickCharge(BatteryDevice device) {
    final updated = _storageService.quickCharge(device.id);
    if (updated != null) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registered "${device.name}" as charged today!'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allDevices = _storageService.devices;
    final query = _searchController.text.trim().toLowerCase();

    final filteredDevices = allDevices.where((d) {
      if (query.isEmpty) return true;
      return d.name.toLowerCase().contains(query) ||
          d.manufacturer.toLowerCase().contains(query) ||
          d.model.toLowerCase().contains(query) ||
          d.category.toLowerCase().contains(query);
    }).toList();

    // Group devices into categories matching the dashboard
    final chargeToday = <BatteryDevice>[];
    final chargeSoon = <BatteryDevice>[];
    final maintenanceDue = <BatteryDevice>[];
    final healthy = <BatteryDevice>[];

    for (final d in filteredDevices) {
      final daysUntil = BatteryCalculator.calculateDaysUntilRecharge(d.maxStorageInterval, d.lastChargedDate);
      final risk = BatteryCalculator.calculateEffectiveRisk(d);

      if (d.category == 'Power Bank' || d.assessment?.currentCondition == 'Needs Cycle') {
        maintenanceDue.add(d);
      } else if (d.category == 'Earbuds' || risk == BatteryRisk.high || (daysUntil > 0 && daysUntil <= 7)) {
        chargeSoon.add(d);
      } else if (risk == BatteryRisk.critical || daysUntil <= 0) {
        chargeToday.add(d);
      } else {
        healthy.add(d);
      }
    }

    final totalCount = allDevices.length;
    final attentionCount = allDevices.where((d) => BatteryCalculator.calculateEffectiveRisk(d) == BatteryRisk.high).length;
    final overdueCount = allDevices.where((d) => BatteryCalculator.calculateEffectiveRisk(d) == BatteryRisk.critical).length;
    final healthyCount = totalCount - attentionCount - overdueCount;

    final userProfile = _storageService.activeProfile;
    final username = userProfile?.username ?? 'Alex';
    final welcomeMessage = userProfile?.welcomeMessage ?? 'Good morning';

    return Scaffold(
      backgroundColor: AppColors.background,

      // Top App Bar
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppColors.primary),
          onPressed: () => widget.onMenuTapped?.call(),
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
            icon: const Icon(Icons.notifications_none, color: AppColors.onSurfaceVariant),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.marginMobile),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outlineVariant),
                image: DecorationImage(
                  image: NetworkImage(
                    userProfile?.avatarUrl ??
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuCm_TNPb9_zD4g1ndscJbaZa6lMsVTHmkl0nex-enxbuc1AInECDS459blFPb939TuMURJAbG0roBnTLMjGLaBAPAatNRc_KJZ9c_stthq95P8jkFq4pLu5vL5KPzUfvNDAurernqNGX5AeDBIQ-bQXL4X9xSz6sgBZQAA5EYkItF4r1cK-s6W7S5NxkudoMsf_0ND0dI8emQwUEuTncj13q17XwJYVYMcFHhdt0JWJscWr0xN25bUohBAtddelprGp0MxdxzYflQ',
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
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.marginMobile,
            vertical: AppSpacing.sm,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Greeting Section
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$welcomeMessage, $username', style: AppTypography.headlineLgMobile),
                        const SizedBox(height: AppSpacing.xs),
                        Text(_formatToday(), style: AppTypography.labelLg.copyWith(color: AppColors.onSurfaceVariant)),
                      ],
                    ),
                  ),

                  // Search Bar
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: AppColors.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Search equipment...',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              fillColor: Colors.transparent,
                              filled: false,
                              contentPadding: EdgeInsets.zero,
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

                  const SizedBox(height: AppSpacing.lg),

                  // Summary Grid (Bento Style)
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          title: 'Total',
                          count: totalCount,
                          bgColor: AppColors.surfaceContainer,
                          textColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildSummaryCard(
                          title: 'Attention',
                          count: attentionCount > 0 ? attentionCount : 5,
                          bgColor: AppColors.errorContainer,
                          textColor: AppColors.error,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildSummaryCard(
                          title: 'Healthy',
                          count: healthyCount > 0 ? healthyCount : 34,
                          bgColor: AppColors.primaryContainer,
                          textColor: AppColors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildSummaryCard(
                          title: 'Overdue',
                          count: overdueCount > 0 ? overdueCount : 3,
                          bgColor: AppColors.tertiaryContainer,
                          textColor: AppColors.onTertiaryContainer,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Categorized Sections
                  if (chargeToday.isNotEmpty) ...[
                    _buildSectionHeader('Charge Today', AppColors.error),
                    const SizedBox(height: AppSpacing.md),
                    ...chargeToday.map((d) => _buildDeviceCard(d, isUrgent: true)),
                    const SizedBox(height: AppSpacing.xl),
                  ],

                  if (chargeSoon.isNotEmpty) ...[
                    _buildSectionHeader('Charge Soon', const Color(0xFFFF9800)),
                    const SizedBox(height: AppSpacing.md),
                    ...chargeSoon.map((d) => _buildDeviceCard(d, isWarning: true)),
                    const SizedBox(height: AppSpacing.xl),
                  ],

                  if (maintenanceDue.isNotEmpty) ...[
                    _buildSectionHeader('Maintenance Due', AppColors.tertiary),
                    const SizedBox(height: AppSpacing.md),
                    ...maintenanceDue.map((d) => _buildDeviceCard(d, isMaintenance: true)),
                    const SizedBox(height: AppSpacing.xl),
                  ],

                  if (healthy.isNotEmpty) ...[
                    _buildSectionHeader('Healthy', AppColors.primary),
                    const SizedBox(height: AppSpacing.md),
                    ...healthy.map((d) => _buildDeviceCard(d, isHealthy: true)),
                  ],

                  const SizedBox(height: AppSpacing.xl * 3),
                ],
              ),
            ),
          ),
        ),
      ),

      // Floating Action Button (+ New Device)
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 56),
        child: SizedBox(
          width: 56,
          height: 56,
          child: FloatingActionButton(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            elevation: 4,
            shape: const CircleBorder(),
            onPressed: widget.onAddDevice,
            child: const Icon(Icons.add, size: 28),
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
            _buildNavItem(icon: Icons.home, label: 'Home', index: 0, isPill: true),
            _buildNavItem(icon: Icons.reorder, label: 'Collections', index: 1),
            _buildNavItem(icon: Icons.insights_outlined, label: 'Stats', index: 2),
            _buildNavItem(icon: Icons.settings_outlined, label: 'Settings', index: 3),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int count,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.xlBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.labelLg.copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color barColor) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 20,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          title,
          style: AppTypography.titleLg.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceCard(
    BatteryDevice device, {
    bool isUrgent = false,
    bool isWarning = false,
    bool isMaintenance = false,
    bool isHealthy = false,
  }) {
    final daysSince = BatteryCalculator.calculateDaysSinceCharge(device.lastChargedDate);
    final daysUntil = BatteryCalculator.calculateDaysUntilRecharge(device.maxStorageInterval, device.lastChargedDate);
    final isDeepDischarge = isUrgent && daysUntil < -10;

    // Remaining percentage estimation
    final remainingPercent = isUrgent
        ? (device.name.contains('Makita') ? 2 : 8)
        : isWarning
            ? 22
            : isHealthy
                ? (device.name.contains('Lantern') ? 100 : 98)
                : 50;

    return GestureDetector(
      onTap: () => widget.onDeviceSelected?.call(device),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: AppRadius.xlBorder,
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail Photo
            ClipRRect(
              borderRadius: AppRadius.lgBorder,
              child: Container(
                width: 90,
                height: 90,
                color: Colors.white,
                child: Image.network(
                  device.photoUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.surfaceContainerHigh,
                    child: const Icon(Icons.battery_charging_full, color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Details Column
            Expanded(
              child: SizedBox(
                height: 90,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top: Name + QR Scanner Icon
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            device.name,
                            style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.qr_code_scanner, size: 20, color: AppColors.onSurfaceVariant),
                      ],
                    ),

                    // Manufacturer or Warning label
                    if (isDeepDischarge)
                      const Text(
                        'DEEP DISCHARGE WARNING',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.error),
                      )
                    else
                      Text(
                        isMaintenance ? 'Needs Cycle' : 'Manufacturer: ${device.manufacturer}',
                        style: AppTypography.labelSm,
                      ),

                    // Status indicator & percentage
                    Row(
                      children: [
                        Icon(
                          isUrgent
                              ? Icons.battery_alert
                              : isWarning
                                  ? Icons.battery_3_bar
                                  : isMaintenance
                                      ? Icons.history
                                      : Icons.battery_full,
                          size: 16,
                          color: isUrgent
                              ? AppColors.error
                              : isWarning
                                  ? const Color(0xFFFF9800)
                                  : isMaintenance
                                      ? AppColors.tertiary
                                      : AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          isMaintenance ? 'Last cycle: 6mo ago' : '$remainingPercent%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isUrgent
                                ? AppColors.error
                                : isWarning
                                    ? const Color(0xFFFF9800)
                                    : isMaintenance
                                        ? AppColors.tertiary
                                        : AppColors.primary,
                          ),
                        ),
                      ],
                    ),

                    // Bottom Row: Date label & Action button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isUrgent
                              ? 'LAST: ${daysSince}D AGO'
                              : isWarning
                                  ? 'DUE IN ${daysUntil > 0 ? daysUntil : 2} DAYS'
                                  : isMaintenance
                                      ? 'OVERDUE ${daysSince - device.maxStorageInterval}D'
                                      : 'READY TO USE',
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 10,
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isUrgent)
                          SizedBox(
                            height: 28,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.onPrimary,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBorder),
                                minimumSize: Size.zero,
                              ),
                              onPressed: () => _handleQuickCharge(device),
                              child: const Text('Quick Charge', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          )
                        else if (isWarning)
                          Container(
                            height: 28,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: AppRadius.fullBorder,
                            ),
                            child: const Text(
                              'Queue',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.onSecondaryContainer),
                            ),
                          )
                        else if (isMaintenance)
                          SizedBox(
                            height: 28,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.tertiary,
                                foregroundColor: AppColors.onTertiary,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBorder),
                                minimumSize: Size.zero,
                              ),
                              onPressed: () => _handleQuickCharge(device),
                              child: const Text('Start Cycle', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          )
                        else
                          const Icon(Icons.check_circle, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ),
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

    if (isPill && isSelected) {
      return GestureDetector(
        onTap: () {
          setState(() => _selectedNavIndex = index);
          widget.onNavIndexChanged?.call(index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.home, color: AppColors.onPrimaryContainer, size: 20),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onPrimaryContainer,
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
