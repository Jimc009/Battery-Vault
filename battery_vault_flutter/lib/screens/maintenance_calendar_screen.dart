import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

class MaintenanceCalendarScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final ValueChanged<int>? onNavIndexChanged;

  const MaintenanceCalendarScreen({
    super.key,
    this.storageService,
    this.onNavIndexChanged,
  });

  @override
  State<MaintenanceCalendarScreen> createState() =>
      _MaintenanceCalendarScreenState();
}

class _MaintenanceCalendarScreenState
    extends State<MaintenanceCalendarScreen> {
  late final VaultStorageService _storageService;

  // The reference date for "today" and the displayed month
  late DateTime _today;
  late DateTime _displayedMonth;
  late int _selectedDay;

  // Cached task map for the displayed month
  Map<int, List<CalendarEvent>> _monthlyTasks = {};

  static const List<String> _weekdayLabels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
  static const List<String> _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  // For nav bar: calendar is treated as index 1 (Collections pill slot) in the
  // mock. We surface it as a standalone screen; active slot = 1.
  int _selectedNavIndex = 1;

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
    _today = DateTime.now();
    _displayedMonth = DateTime(_today.year, _today.month);
    _selectedDay = _today.day;
    _rebuildMonthlyTasks();
  }

  void _rebuildMonthlyTasks() {
    _monthlyTasks = CalendarService.getMonthlyTasks(
      devices: _storageService.devices,
      year: _displayedMonth.year,
      month: _displayedMonth.month,
      referenceDate: _today,
    );
  }

  // ── Month navigation ────────────────────────────────────────────────────────

  void _prevMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
      );
      _selectedDay = 1;
      _rebuildMonthlyTasks();
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
      );
      _selectedDay = 1;
      _rebuildMonthlyTasks();
    });
  }

  // ── Summary badges ──────────────────────────────────────────────────────────

  int get _overdueCount {
    int count = 0;
    final today = DateTime(_today.year, _today.month, _today.day);
    for (final entry in _monthlyTasks.entries) {
      final dayDate = DateTime(_displayedMonth.year, _displayedMonth.month, entry.key);
      if (dayDate.isBefore(today)) {
        count += entry.value.where((e) => !e.completed).length;
      }
    }
    return count;
  }

  int get _pendingCount {
    int count = 0;
    final today = DateTime(_today.year, _today.month, _today.day);
    for (final entry in _monthlyTasks.entries) {
      final dayDate = DateTime(_displayedMonth.year, _displayedMonth.month, entry.key);
      if (!dayDate.isBefore(today)) {
        count += entry.value.where((e) => !e.completed).length;
      }
    }
    return count;
  }

  // ── Dot colour for a given day ──────────────────────────────────────────────

  List<Color> _dotsForDay(int day) {
    final tasks = _monthlyTasks[day];
    if (tasks == null || tasks.isEmpty) return [];

    final today = DateTime(_today.year, _today.month, _today.day);
    final dayDate = DateTime(_displayedMonth.year, _displayedMonth.month, day);
    final isOverdue = dayDate.isBefore(today);

    final colors = <Color>[];
    for (final t in tasks) {
      if (t.completed) {
        colors.add(AppColors.primary);
      } else if (isOverdue) {
        colors.add(AppColors.error);
      } else {
        colors.add(AppColors.tertiaryContainer);
      }
    }
    return colors.take(3).toList(); // max 3 dots
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMonthSelector(),
                        const SizedBox(height: 20),
                        _buildCalendarGrid(),
                        const SizedBox(height: 24),
                        _buildTasksSection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // FAB
            Positioned(
              right: 16,
              bottom: 80,
              child: _buildFab(),
            ),
            // Bottom nav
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.menu, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Maintenance\nCalendar',
              style: AppTypography.headlineLgMobile.copyWith(
                color: AppColors.primary,
                height: 1.2,
              ),
            ),
          ),
          _buildAvatar(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryContainer, width: 2),
        color: AppColors.primaryContainer,
      ),
      child: const ClipOval(
        child: Icon(Icons.person, size: 24, color: AppColors.onPrimaryContainer),
      ),
    );
  }

  // ── Month selector ──────────────────────────────────────────────────────────

  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _prevMonth,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: const Icon(Icons.chevron_left, size: 20, color: AppColors.onSurface),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${_monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                style: AppTypography.titleLg.copyWith(color: AppColors.onSurface),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: _nextMonth,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: const Icon(Icons.chevron_right, size: 20, color: AppColors.onSurface),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge(
                dot: AppColors.error,
                label: '$_overdueCount Overdue',
              ),
              const SizedBox(width: 8),
              _buildBadge(
                dot: AppColors.tertiaryContainer,
                label: '$_pendingCount Pending',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({required Color dot, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border.all(color: AppColors.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }

  // ── Calendar grid ───────────────────────────────────────────────────────────

  Widget _buildCalendarGrid() {
    // First weekday of the month (0 = Mon … 6 = Sun in DateTime, we display Sun=0)
    final firstOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    // Convert DateTime weekday (1=Mon…7=Sun) to grid index (0=Sun…6=Sat)
    final firstWeekday = firstOfMonth.weekday % 7; // Sun=0, Mon=1 … Sat=6
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;

    // Leading days from the previous month
    final leadingDays = firstWeekday;
    final prevMonthDays = DateTime(_displayedMonth.year, _displayedMonth.month, 0).day;
    final totalCells = leadingDays + daysInMonth;
    final trailingDays = (7 - totalCells % 7) % 7;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Header row
          Row(
            children: _weekdayLabels
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4),
          // Day cells
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 2,
              crossAxisSpacing: 0,
              childAspectRatio: 1.0,
            ),
            itemCount: leadingDays + daysInMonth + trailingDays,
            itemBuilder: (context, idx) {
              if (idx < leadingDays) {
                // Previous month grey days
                final d = prevMonthDays - leadingDays + idx + 1;
                return _buildDayCell(day: d, isCurrentMonth: false, isToday: false, isSelected: false, dots: []);
              } else if (idx < leadingDays + daysInMonth) {
                final day = idx - leadingDays + 1;
                final isToday = _displayedMonth.year == _today.year &&
                    _displayedMonth.month == _today.month &&
                    day == _today.day;
                final isSelected = day == _selectedDay;
                final dots = _dotsForDay(day);
                return _buildDayCell(
                  day: day,
                  isCurrentMonth: true,
                  isToday: isToday,
                  isSelected: isSelected,
                  dots: dots,
                  onTap: () => setState(() => _selectedDay = day),
                );
              } else {
                // Trailing days
                final d = idx - leadingDays - daysInMonth + 1;
                return _buildDayCell(day: d, isCurrentMonth: false, isToday: false, isSelected: false, dots: []);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required int day,
    required bool isCurrentMonth,
    required bool isToday,
    required bool isSelected,
    required List<Color> dots,
    VoidCallback? onTap,
  }) {
    final bool highlight = isSelected && isCurrentMonth;

    final bg = highlight ? AppColors.primary : Colors.transparent;
    final textColor = !isCurrentMonth
        ? AppColors.outline.withValues(alpha: 0.5)
        : highlight
            ? AppColors.onPrimary
            : AppColors.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: isToday && !highlight
              ? Border.all(color: AppColors.primary, width: 1.5)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
                color: textColor,
              ),
            ),
            if (dots.isNotEmpty) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: dots
                    .map(
                      (c) => Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: highlight ? AppColors.onPrimary : c,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ] else ...[
              const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    );
  }

  // ── Tasks section ───────────────────────────────────────────────────────────

  Widget _buildTasksSection() {
    final tasks = CalendarService.getTasksForDay(
      devices: _storageService.devices,
      year: _displayedMonth.year,
      month: _displayedMonth.month,
      day: _selectedDay,
      referenceDate: _today,
    );

    final monthAbbr = _monthNames[_displayedMonth.month - 1].substring(0, 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tasks for $monthAbbr $_selectedDay',
              style: AppTypography.titleLg.copyWith(color: AppColors.onSurface),
            ),
            Text(
              '${tasks.length} Task${tasks.length == 1 ? '' : 's'} Scheduled',
              style: AppTypography.labelLg.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (tasks.isEmpty)
          _buildEmptyTasks()
        else
          ...tasks.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTaskCard(t),
              )),
      ],
    );
  }

  Widget _buildEmptyTasks() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.event_available, size: 40, color: AppColors.outlineVariant),
          const SizedBox(height: 8),
          Text(
            'No tasks scheduled',
            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(CalendarEvent task) {
    // Determine style from task type / completion / overdue status
    final today = DateTime(_today.year, _today.month, _today.day);
    final taskDate = DateTime(_displayedMonth.year, _displayedMonth.month, _selectedDay);
    final isOverdue = taskDate.isBefore(today) && !task.completed;

    final Color iconBg;
    final Color iconColor;
    final IconData iconData;
    final Color badgeBg;
    final Color badgeText;
    final String badgeLabel;
    final String timeLabel;

    if (task.completed) {
      iconBg = AppColors.primaryContainer.withValues(alpha: 0.2);
      iconColor = AppColors.primary;
      iconData = Icons.check_circle_outline;
      badgeBg = AppColors.primaryContainer;
      badgeText = AppColors.onPrimaryContainer;
      badgeLabel = 'Healthy';
      timeLabel = 'Done';
    } else if (isOverdue || task.type == CalendarEventType.charge) {
      iconBg = AppColors.errorContainer;
      iconColor = AppColors.onErrorContainer;
      iconData = Icons.battery_alert;
      badgeBg = AppColors.error;
      badgeText = AppColors.onError;
      badgeLabel = isOverdue ? 'Overdue' : 'Critical';
      timeLabel = isOverdue ? 'Past due' : 'Due 09:00 AM';
    } else {
      iconBg = AppColors.tertiaryContainer.withValues(alpha: 0.2);
      iconColor = AppColors.tertiary;
      iconData = Icons.analytics_outlined;
      badgeBg = AppColors.tertiaryContainer;
      badgeText = AppColors.onTertiaryContainer;
      badgeLabel = 'Scheduled';
      timeLabel = 'Due 01:30 PM';
    }

    final opacity = task.completed ? 0.75 : 1.0;

    return Opacity(
      opacity: opacity,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Row(
          children: [
            // Icon circle
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            // Name + subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.deviceName,
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _taskSubtitle(task),
                    style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            // Badge + time
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    badgeLabel,
                    style: AppTypography.labelSm.copyWith(color: badgeText),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  timeLabel,
                  style: AppTypography.labelSm.copyWith(color: AppColors.outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _taskSubtitle(CalendarEvent task) {
    switch (task.type) {
      case CalendarEventType.charge:
        return 'Recharge needed';
      case CalendarEventType.warranty:
        return 'Warranty check';
      case CalendarEventType.test:
        return 'Deep discharge check';
      case CalendarEventType.maintenance:
        return 'Routine cycle';
    }
  }

  // ── FAB ─────────────────────────────────────────────────────────────────────

  Widget _buildFab() {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add maintenance task')),
        );
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add_task, color: AppColors.onPrimary, size: 26),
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
          _buildNavItem(icon: Icons.reorder, label: 'Collections', index: 1, isPill: true),
          _buildNavItem(icon: Icons.insights_outlined, label: 'Stats', index: 2),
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
