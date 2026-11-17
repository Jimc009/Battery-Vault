import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';
import 'manual_entry_screen.dart' show DashedRRectPainter;

/// QR & NFC Manager dashboard.
///
/// Mirrors the reference design (stich_temp/qr_nfc_manager): bento summary
/// cards (QR labels, NFC tags, fleet tagging progress ring), label generation
/// cards, NFC how-to guide, recent assignments table, scan FAB, and the
/// standard bottom navigation shell.
class QrNfcManagerScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final VoidCallback? onBack;
  final ValueChanged<int>? onNavIndexChanged;

  const QrNfcManagerScreen({
    super.key,
    this.storageService,
    this.onBack,
    this.onNavIndexChanged,
  });

  @override
  State<QrNfcManagerScreen> createState() => _QrNfcManagerScreenState();
}

class _QrNfcManagerScreenState extends State<QrNfcManagerScreen> {
  late final VaultStorageService _storageService;

  static const List<String> _monthAbbreviations = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  int _selectedNavIndex = 1; // Collections pill is active in the design
  bool _showAllAssignments = false;

  static const int _collapsedRowCount = 5;

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
  }

  // ── Derived stats (real service data) ───────────────────────────────────────

  List<BatteryDevice> get _devices => _storageService.devices;

  int get _totalDevices => _devices.length;

  int get _nfcAssignedCount =>
      _devices.where((d) => (d.nfcTag ?? '').isNotEmpty).length;

  double get _taggingProgress {
    if (_totalDevices == 0) return 0;
    return _nfcAssignedCount / _totalDevices;
  }

  // ── Actions ─────────────────────────────────────────────────────────────────

  void _generateIndividualSticker() {
    final code = 'BV-QR-${DateTime.now().millisecondsSinceEpoch % 100000}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.qr_code_2, color: AppColors.primaryFixed, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'High-resolution QR label "$code" generated.',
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

  void _printBatchSheet() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.print, color: AppColors.primaryFixed, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Printable A4/Letter sheet queued for $_totalDevices labels.',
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

  /// Simulates tapping a blank NFC tag against the device: the first
  /// untagged unit gets a fresh NFC tag via the storage service.
  void _scanNewTag() {
    BatteryDevice? target;
    for (final d in _devices) {
      if ((d.nfcTag ?? '').isEmpty) {
        target = d;
        break;
      }
    }

    if (target == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Every device in the fleet already has an NFC tag.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final tag = 'BV-NFC-${DateTime.now().millisecondsSinceEpoch % 1000000}';
    _storageService.assignNfcTag(target.id, tag);

    setState(() {}); // refresh stats + assignment list

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.nfc, color: AppColors.primaryFixed, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'NFC tag assigned to "${target.name}".',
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
                            _buildSummaryBento(),
                            const SizedBox(height: AppSpacing.lg),
                            _buildGenerateLabelsSection(),
                            const SizedBox(height: AppSpacing.lg),
                            _buildNfcGuide(),
                            const SizedBox(height: AppSpacing.lg),
                            _buildRecentAssignmentsSection(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // FAB
            Positioned(
              right: AppSpacing.marginMobile,
              bottom: 88,
              child: _buildScanFab(),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final showSubtitle = constraints.maxWidth >= 800;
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
              if (showSubtitle) ...[
                Text(
                  'QR & NFC Manager',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceContainerHigh,
                  border: Border.all(
                    color: AppColors.primaryContainer,
                    width: 2,
                  ),
                ),
                child: const ClipOval(
                  child: Icon(
                    Icons.person,
                    size: 22,
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        );
      },
    );
  }

  // ── Summary bento ───────────────────────────────────────────────────────────

  Widget _buildSummaryBento() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final cards = [
          _buildQrLabelsCard(),
          _buildNfcTagsCard(),
          _buildTaggingProgressCard(),
        ];

        if (isWide) {
          return IntrinsicHeight(
            child: Row(
              children: [
                for (final card in cards) ...[
                  Expanded(child: card),
                  if (card != cards.last)
                    const SizedBox(width: AppSpacing.gutter),
                ],
              ],
            ),
          );
        }

        return Column(
          children: [
            for (final card in cards) ...[
              card,
              if (card != cards.last) const SizedBox(height: AppSpacing.gutter),
            ],
          ],
        );
      },
    );
  }

  Widget _buildQrLabelsCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: _bentoDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.qr_code_2, color: AppColors.primary, size: 30),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Active QR Labels',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$_totalDevices',
                style: AppTypography.displayLg.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '+12 this month',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNfcTagsCard() {
    final activePct = _totalDevices == 0
        ? 0
        : (_nfcAssignedCount / _totalDevices * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: _bentoDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.nfc, color: AppColors.tertiary, size: 30),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Assigned NFC Tags',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$_nfcAssignedCount',
                style: AppTypography.displayLg.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$activePct% active',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.tertiary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaggingProgressCard() {
    final pct = (_taggingProgress * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: CustomPaint(
              painter: _ProgressRingPainter(progress: _taggingProgress),
              child: Center(
                child: Text(
                  '$pct%',
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Fleet Tagging Progress',
            textAlign: TextAlign.center,
            style: AppTypography.labelLg.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _bentoDecoration() {
    return BoxDecoration(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      border: Border.all(color: AppColors.outlineVariant),
    );
  }

  // ── Generate Labels section ─────────────────────────────────────────────────

  Widget _buildGenerateLabelsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final cards = [
          _buildIndividualStickerCard(),
          _buildBatchPrintingCard(),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generate Labels',
              style: AppTypography.headlineLgMobile.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (isWide)
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: AppSpacing.gutter),
                    Expanded(child: cards[1]),
                  ],
                ),
              )
            else
              Column(
                children: [
                  cards[0],
                  const SizedBox(height: AppSpacing.gutter),
                  cards[1],
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _buildIndividualStickerCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: _labelCardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // QR placeholder tile with dashed border
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: CustomPaint(
              painter: const DashedRRectPainter(
                color: AppColors.outline,
                strokeWidth: 1.5,
              ),
              child: const Icon(
                Icons.qr_code_scanner,
                size: 40,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Individual Sticker',
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Generate a single high-resolution QR code for a specific battery unit.',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: _generateIndividualSticker,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.onPrimaryContainer,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Create Now',
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBatchPrintingCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: _labelCardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Sheet-of-labels placeholder grid
          Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (int i = 0; i < 9; i++)
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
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
                Text(
                  'Batch Printing',
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Create printable PDF sheets (A4/Letter) for rapid fleet tagging.',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 36,
                  child: OutlinedButton(
                    onPressed: _printBatchSheet,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Print Sheet',
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _labelCardDecoration() {
    return BoxDecoration(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      border: Border.all(color: AppColors.outlineVariant),
    );
  }

  // ── NFC guide ───────────────────────────────────────────────────────────────

  Widget _buildNfcGuide() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final content = Expanded(
          child: Column(
            crossAxisAlignment: isWide
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Text(
                'How to assign NFC Tags',
                textAlign: isWide ? TextAlign.left : TextAlign.center,
                style: AppTypography.titleLg.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Tap a blank NFC tag against the top back of your mobile device. Ensure the tag is 13.56MHz NTAG213 or higher for best compatibility with Battery Vault's encryption.",
                textAlign: isWide ? TextAlign.left : TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );

        final iconCircle = Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.contactless,
            color: AppColors.primary,
            size: 30,
          ),
        );

        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: isWide
              ? Row(
                  children: [
                    iconCircle,
                    const SizedBox(width: AppSpacing.lg),
                    content,
                  ],
                )
              : Column(
                  children: [
                    iconCircle,
                    const SizedBox(height: AppSpacing.md),
                    content,
                  ],
                ),
        );
      },
    );
  }

  // ── Recent assignments ──────────────────────────────────────────────────────

  Widget _buildRecentAssignmentsSection() {
    final devices = List<BatteryDevice>.from(_devices);
    final visible = _showAllAssignments || devices.length <= _collapsedRowCount
        ? devices
        : devices.sublist(0, _collapsedRowCount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Recent Assignments',
                style: AppTypography.headlineLgMobile.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _showAllAssignments = !_showAllAssignments),
              child: Text(
                _showAllAssignments ? 'Show Less' : 'View All',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _buildAssignmentsHeaderRow(),
              for (int i = 0; i < visible.length; i++) ...[
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.outlineVariant),
                    ),
                  ),
                  child: _buildAssignmentRow(visible[i]),
                ),
              ],
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    'No devices registered yet.',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAssignmentsHeaderRow() {
    return Container(
      color: AppColors.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              'Device Name',
              style: AppTypography.labelLg.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          _assignmentsHeaderText('Tag Type'),
          _assignmentsHeaderText('Assigned Date'),
          _assignmentsHeaderText('Status', alignRight: true),
        ],
      ),
    );
  }

  Widget _assignmentsHeaderText(String label, {bool alignRight = false}) {
    return SizedBox(
      width: 92,
      child: Text(
        label,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: AppTypography.labelLg.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildAssignmentRow(BatteryDevice device) {
    final hasNfc = (device.nfcTag ?? '').isNotEmpty;
    final isDeactivated = device.risk == BatteryRisk.critical;

    final statusColor =
        isDeactivated ? AppColors.error : AppColors.primary;
    final statusLabel = isDeactivated ? 'Deactivated' : 'Active';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          // Device identity
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDeactivated
                        ? AppColors.errorContainer.withValues(alpha: 0.3)
                        : AppColors.primaryContainer.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
                  ),
                  child: Icon(
                    isDeactivated ? Icons.battery_alert : Icons.battery_std,
                    color: isDeactivated ? AppColors.error : AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.name,
                        style: AppTypography.bodyLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'SN: ${device.serialNumber}',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSecondaryContainer,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tag type pill
          SizedBox(
            width: 92,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: hasNfc
                    ? AppColors.secondaryContainer
                    : AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    hasNfc ? Icons.nfc : Icons.qr_code,
                    size: 13,
                    color: hasNfc
                        ? AppColors.onSecondaryContainer
                        : AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      hasNfc ? 'NFC Tag' : 'QR Sticker',
                      style: AppTypography.labelSm.copyWith(
                        color: hasNfc
                            ? AppColors.onSecondaryContainer
                            : AppColors.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Assigned date
          SizedBox(
            width: 92,
            child: Text(
              _formatShortDate(device.purchaseDate),
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Status
          SizedBox(
            width: 92,
            child: Text(
              statusLabel,
              textAlign: TextAlign.right,
              style: AppTypography.labelLg.copyWith(color: statusColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatShortDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length < 3) return isoDate;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return isoDate;
    if (month < 1 || month > 12) return isoDate;
    return '${_monthAbbreviations[month - 1]} $day, $year';
  }

  // ── FAB ─────────────────────────────────────────────────────────────────────

  Widget _buildScanFab() {
    return GestureDetector(
      onTap: _scanNewTag,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.nfc, color: AppColors.onPrimary, size: 30),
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

/// Paints the circular "Fleet Tagging Progress" ring.
class _ProgressRingPainter extends CustomPainter {
  final double progress;

  const _ProgressRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    const stroke = 8.0;

    final backgroundPaint = Paint()
      ..color = AppColors.surfaceContainerHighest
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawCircle(center, radius, backgroundPaint);

    final progressPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final sweep = 2 * 3.141592653589793 * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.141592653589793 / 2,
      sweep,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
