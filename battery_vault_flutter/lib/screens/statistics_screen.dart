import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

/// Statistics & Trends dashboard.
///
/// Mirrors the reference design (stich_temp/statistics): hero header with
/// range/export actions, an average battery health trend chart, a fleet
/// health donut, daily charge cycles bar chart, and three list cards
/// (High Utility, Inactive Risk, Warranties).
class StatisticsScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final VoidCallback? onBack;
  final ValueChanged<int>? onNavIndexChanged;
  final ValueChanged<BatteryDevice>? onDeviceSelected;

  const StatisticsScreen({
    super.key,
    this.storageService,
    this.onBack,
    this.onNavIndexChanged,
    this.onDeviceSelected,
  });

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late final VaultStorageService _storageService;

  static const List<String> _monthAbbreviations = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];
  static const List<String> _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  int _selectedNavIndex = 2; // Stats pill is active in the design

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
  }

  // ── Data (real service connections) ─────────────────────────────────────────

  DateTime get _now => DateTime.now();

  List<BatteryDevice> get _devices => _storageService.devices;

  FleetStats get _fleetStats => BatteryCalculator.calculateFleetStats(_devices, _now);

  /// Average fleet health per month for the last 6 months, derived from each
  /// device's storage-interval progress (100% = freshly charged).
  List<MonthTrendPoint> _computeHealthTrend() {
    final now = _now;
    final points = <MonthTrendPoint>[];

    for (int i = 5; i >= 0; i--) {
      final monthEnd = DateTime(now.year, now.month - i + 1, 0, 23, 59);
      double sum = 0;
      for (final device in _devices) {
        final progress = BatteryCalculator.calculateStorageProgressPercent(
          device.maxStorageInterval,
          device.lastChargedDate,
          monthEnd,
        );
        sum += 100 - progress;
      }
      final average = _devices.isEmpty ? 0.0 : sum / _devices.length;
      points.add(
        MonthTrendPoint(label: _monthAbbreviations[monthEnd.month - 1], value: average),
      );
    }
    return points;
  }

  /// Charge events per day across the fleet for the last 30 days.
  List<int> _computeDailyChargeCycles() {
    final counts = List<int>.filled(30, 0);
    final today = DateTime(_now.year, _now.month, _now.day);

    for (final device in _devices) {
      for (final event in device.chargeHistory) {
        final date = BatteryCalculator.parseDate(event.date);
        final dayDiff =
            today.difference(DateTime(date.year, date.month, date.day)).inDays;
        if (dayDiff >= 0 && dayDiff < 30) {
          counts[29 - dayDiff] += 1;
        }
      }
    }
    return counts;
  }

  int _eventsThisMonth(BatteryDevice device) {
    return device.chargeHistory.where((event) {
      final date = BatteryCalculator.parseDate(event.date);
      return date.year == _now.year && date.month == _now.month;
    }).length;
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'drone':
      case 'drone controller':
        return Icons.flight;
      case 'power tool battery':
      case 'tools':
        return Icons.construction;
      case 'earbuds':
      case 'audio':
        return Icons.headphones;
      case 'camera battery':
        return Icons.photo_camera;
      default:
        return Icons.battery_charging_full;
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  void _showSnackbar(String message, {IconData? icon}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: AppColors.primaryFixed, size: 20),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }

  String _formatShortDate(DateTime date) =>
      '${_monthAbbreviations[date.month - 1].substring(0, 1)}'
      '${_monthAbbreviations[date.month - 1].substring(1, 3).toLowerCase()}'
      ' ${date.day}';

  String _formatWarrantyDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length < 3) return isoDate;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return isoDate;
    if (month < 1 || month > 12) return isoDate;
    final name = _monthNames[month - 1];
    return '${name.substring(0, 3)} $day, $year';
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.marginMobile,
                      AppSpacing.md,
                      AppSpacing.marginMobile,
                      120,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1280),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeroHeader(),
                            const SizedBox(height: AppSpacing.lg),
                            _buildChartsRow(),
                            const SizedBox(height: AppSpacing.gutter),
                            _buildDailyCyclesCard(),
                            const SizedBox(height: AppSpacing.lg),
                            _buildListsRow(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomNav(),
            ),
          ],
        ),
      ),
    );
  }

  // ── App bar ─────────────────────────────────────────────────────────────────

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: AppColors.primary),
            onPressed: widget.onBack,
          ),
          Expanded(
            child: Text(
              'Battery Vault',
              style: AppTypography.headlineLgMobile.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerHigh,
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: const ClipOval(
              child: Icon(
                Icons.person,
                size: 22,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ── Hero header ─────────────────────────────────────────────────────────────

  Widget _buildHeroHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final title = Column(
          crossAxisAlignment: isWide
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics & Trends',
              style: AppTypography.headlineLgMobile.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            Text(
              'Fleet-wide health insights for '
              '${_monthNames[_now.month - 1]} ${_now.year}',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        );

        final actions = Row(
          children: [
            _buildPillButton(
              icon: Icons.calendar_today,
              label: 'Last 30 Days',
              background: AppColors.secondaryContainer,
              foreground: AppColors.onSecondaryContainer,
              onTap: () => _showSnackbar(
                'Showing the last 30 days of fleet data.',
                icon: Icons.calendar_today,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _buildPillButton(
              icon: Icons.download,
              label: 'Export PDF',
              background: AppColors.primary,
              foreground: AppColors.onPrimary,
              onTap: () => _showSnackbar(
                'Statistics report PDF generated.',
                icon: Icons.picture_as_pdf,
              ),
            ),
          ],
        );

        if (isWide) {
          return Row(
            children: [
              Expanded(child: title),
              const SizedBox(width: AppSpacing.md),
              actions,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            const SizedBox(height: AppSpacing.md),
            actions,
          ],
        );
      },
    );
  }

  Widget _buildPillButton({
    required IconData icon,
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.labelLg.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }

  // ── Charts row (trend + donut) ──────────────────────────────────────────────

  Widget _buildChartsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        if (isWide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 8, child: _buildHealthTrendCard()),
                const SizedBox(width: AppSpacing.gutter),
                Expanded(flex: 4, child: _buildFleetHealthCard()),
              ],
            ),
          );
        }
        return Column(
          children: [
            _buildHealthTrendCard(),
            const SizedBox(height: AppSpacing.gutter),
            _buildFleetHealthCard(),
          ],
        );
      },
    );
  }

  BoxDecoration get _chartCardDecoration => BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      );

  // ── Average Battery Health Trend ────────────────────────────────────────────

  Widget _buildHealthTrendCard() {
    final points = _computeHealthTrend();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: _chartCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Average Battery Health Trend',
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.trending_up,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '+2.4% vs last period',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final point in points) ...[
                  Expanded(child: _buildTrendColumn(point, isCurrent: point == points.last)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendColumn(MonthTrendPoint point, {required bool isCurrent}) {
    final fraction = (point.value / 100).clamp(0.05, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.md),
                ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: fraction,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            point.label,
            style: AppTypography.labelSm.copyWith(
              color: isCurrent ? AppColors.primary : AppColors.onSurfaceVariant,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ── Fleet Health donut ──────────────────────────────────────────────────────

  Widget _buildFleetHealthCard() {
    final stats = _fleetStats;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: _chartCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Fleet Health Status',
            style: AppTypography.titleLg.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: SizedBox(
              width: 160,
              height: 160,
              child: CustomPaint(
                painter: _FleetHealthDonutPainter(
                  healthyFraction: stats.totalCount == 0
                      ? 0
                      : stats.healthyCount / stats.totalCount,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${stats.healthyPercent}%',
                        style: AppTypography.headlineLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'Healthy',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildLegendRow(
            dotColor: AppColors.primary,
            label: 'Healthy',
            value: '${stats.healthyCount} units',
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildLegendRow(
            dotColor: AppColors.error,
            label: 'Overdue',
            value: '${stats.overdueCount} units',
          ),
        ],
      ),
    );
  }

  Widget _buildLegendRow({
    required Color dotColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: AppTypography.labelLg.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: AppTypography.labelLg.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ── Daily Charge Cycles ─────────────────────────────────────────────────────

  Widget _buildDailyCyclesCard() {
    final cycles = _computeDailyChargeCycles();
    final total = cycles.fold<int>(0, (sum, c) => sum + c);

    // Index of the maximum value (-1 when no charge data exists).
    int peakIdx = -1;
    int peakValue = 0;
    for (int i = 0; i < cycles.length; i++) {
      if (cycles[i] > peakValue) {
        peakValue = cycles[i];
        peakIdx = i;
      }
    }
    final peakDay = peakIdx == -1 ? null : _now.subtract(Duration(days: 29 - peakIdx));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: _chartCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 560;
              final header = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Charge Cycles',
                    style: AppTypography.titleLg.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    'Total energy throughput for current billing period',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              );

              final statsBox = Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PEAK DAY',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          peakDay == null ? '—' : _formatShortDate(peakDay),
                          style: AppTypography.titleLg.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      color: AppColors.outlineVariant,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL CYCLES',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '$total',
                          style: AppTypography.titleLg.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(child: header),
                    const SizedBox(width: AppSpacing.md),
                    statsBox,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header,
                  const SizedBox(height: AppSpacing.md),
                  statsBox,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < cycles.length; i++) ...[
                  Expanded(
                    child: _buildCycleBar(
                      cycles[i],
                      peakValue,
                      isPeak: i == peakIdx && peakIdx != -1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleBar(int count, int maxValue, {required bool isPeak}) {
    final fraction =
        maxValue <= 0 ? 0.04 : (count / maxValue).clamp(0.04, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: FractionallySizedBox(
        heightFactor: fraction,
        child: Container(
          decoration: BoxDecoration(
            color: isPeak ? AppColors.primary : AppColors.surfaceContainer,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.sm),
            ),
          ),
        ),
      ),
    );
  }

  // ── Lists row ───────────────────────────────────────────────────────────────

  Widget _buildListsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 1000;
        final lists = [
          _buildHighUtilitySection(),
          _buildInactiveRiskSection(),
          _buildWarrantiesSection(),
        ];

        if (isWide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final list in lists) ...[
                  Expanded(child: list),
                  if (list != lists.last)
                    const SizedBox(width: AppSpacing.gutter),
                ],
              ],
            ),
          );
        }
        return Column(
          children: [
            for (final list in lists) ...[
              list,
              if (list != lists.last) const SizedBox(height: AppSpacing.lg),
            ],
          ],
        );
      },
    );
  }

  Widget _buildListHeader(IconData icon, Color color, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Text(
            title,
            style: AppTypography.titleLg.copyWith(color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }

  BoxDecoration _listCardDecoration() {
    return BoxDecoration(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: const Border.fromBorderSide(
        BorderSide(color: AppColors.outlineVariant),
      ),
    );
  }

  /// Builds a rounded list card with uniform border; optionally overlays a
  /// 4px error accent strip on the left edge (clipped to the rounded shape).
  Widget _buildListCard({
    required List<Widget> children,
    bool errorAccent = false,
  }) {
    return Container(
      decoration: _listCardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(children: children),
          if (errorAccent)
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: AppColors.error),
            ),
        ],
      ),
    );
  }

  // ── High Utility ────────────────────────────────────────────────────────────

  Widget _buildHighUtilitySection() {
    final devices = BatteryCalculator.getMostActiveDevices(_devices, limit: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildListHeader(Icons.bolt, AppColors.primary, 'High Utility'),
        const SizedBox(height: AppSpacing.md),
        _buildListCard(
          children: [
            if (devices.isEmpty)
              _buildEmptyListRow('No devices registered yet.')
            else
              for (int i = 0; i < devices.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.outlineVariant),
                _buildUtilityRow(devices[i]),
              ],
          ],
        ),
      ],
    );
  }

  Widget _buildUtilityRow(BatteryDevice device) {
    final cycles = _eventsThisMonth(device);

    return InkWell(
      onTap: () => widget.onDeviceSelected?.call(device),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
              ),
              child: Icon(
                _iconForCategory(device.category),
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '$cycles cycles this month',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${device.confidence}%',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Efficient',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Inactive Risk ───────────────────────────────────────────────────────────

  Widget _buildInactiveRiskSection() {
    final devices = BatteryCalculator.getInactiveRisks(_devices, limit: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildListHeader(Icons.warning, AppColors.error, 'Inactive Risk'),
        const SizedBox(height: AppSpacing.md),
        _buildListCard(
          errorAccent: true,
          children: [
            if (devices.isEmpty)
              _buildEmptyListRow('No devices registered yet.')
            else
              for (int i = 0; i < devices.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.outlineVariant),
                _buildInactiveRow(devices[i]),
              ],
          ],
        ),
      ],
    );
  }

  Widget _buildInactiveRow(BatteryDevice device) {
    final idleDays = BatteryCalculator.calculateDaysSinceCharge(
      device.lastChargedDate,
      _now,
    );

    return InkWell(
      onTap: () => widget.onDeviceSelected?.call(device),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
              ),
              child: const Icon(
                Icons.inventory_2,
                color: AppColors.error,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Idle for $idleDays days',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.onSurfaceVariant,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ── Warranties ──────────────────────────────────────────────────────────────

  Widget _buildWarrantiesSection() {
    final devices = BatteryCalculator.getUpcomingWarranties(_devices, limit: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildListHeader(Icons.history_edu, AppColors.tertiary, 'Warranties'),
        const SizedBox(height: AppSpacing.md),
        _buildListCard(
          children: [
            if (devices.isEmpty)
              _buildEmptyListRow('No warranty data registered.')
            else
              for (int i = 0; i < devices.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.outlineVariant),
                _buildWarrantyRow(devices[i]),
              ],
          ],
        ),
      ],
    );
  }

  Widget _buildWarrantyRow(BatteryDevice device) {
    final expiry = device.warrantyExpiry ?? '';
    final daysLeft = BatteryCalculator.calculateRemainingWarrantyDays(expiry, _now);

    final String pillLabel;
    final Color pillBackground;
    final Color pillForeground;

    if (daysLeft < 0) {
      pillLabel = 'Expired';
      pillBackground = AppColors.errorContainer;
      pillForeground = AppColors.onErrorContainer;
    } else if (daysLeft <= 30) {
      pillLabel = '${daysLeft}d left';
      pillBackground = AppColors.tertiaryContainer;
      pillForeground = AppColors.onTertiaryContainer;
    } else {
      pillLabel = '${daysLeft}d left';
      pillBackground = AppColors.surfaceVariant;
      pillForeground = AppColors.onSurfaceVariant;
    }

    return InkWell(
      onTap: () => widget.onDeviceSelected?.call(device),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.tertiary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
              ),
              child: const Icon(
                Icons.verified,
                color: AppColors.tertiary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Expires ${_formatWarrantyDate(expiry)}',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: pillBackground,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                pillLabel,
                style: AppTypography.labelSm.copyWith(color: pillForeground),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyListRow(String message) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Text(
        message,
        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
      ),
    );
  }

  // ── Bottom nav ──────────────────────────────────────────────────────────────

  Widget _buildBottomNav() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(icon: Icons.home_outlined, label: 'Home', index: 0),
          _buildNavItem(icon: Icons.reorder, label: 'Collections', index: 1),
          _buildNavItem(
            icon: Icons.insights,
            label: 'Stats',
            index: 2,
            isPill: true,
          ),
          _buildNavItem(icon: Icons.settings_outlined, label: 'Settings', index: 3),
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
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.onPrimaryContainer, size: 20),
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

/// One point of the average health trend chart.
class MonthTrendPoint {
  final String label;
  final double value;

  const MonthTrendPoint({required this.label, required this.value});
}

/// Paints the Fleet Health donut: error-container track with a primary arc
/// proportional to the healthy fleet fraction.
class _FleetHealthDonutPainter extends CustomPainter {
  final double healthyFraction;

  const _FleetHealthDonutPainter({required this.healthyFraction});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const stroke = 12.0;

    final trackPaint = Paint()
      ..color = AppColors.errorContainer
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final sweep = 2 * 3.141592653589793 * healthyFraction.clamp(0.0, 1.0);
    if (sweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -3.141592653589793 / 2,
        sweep,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_FleetHealthDonutPainter oldDelegate) =>
      healthyFraction != oldDelegate.healthyFraction;
}
