import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

/// Full-screen manual device entry form.
///
/// Mirrors the "Manual Entry" reference design (stich_temp/manual_entry):
/// dashed photo-upload tile, Basic Info / Battery Specs / Asset Management /
/// Notes sections, and a fixed bottom "Save Device" action bar.
class ManualEntryScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final VoidCallback? onBack;
  final ValueChanged<BatteryDevice>? onDeviceAdded;

  const ManualEntryScreen({
    super.key,
    this.storageService,
    this.onBack,
    this.onDeviceAdded,
  });

  @override
  State<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  late final VaultStorageService _storageService;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _manufacturerCtrl = TextEditingController();
  final TextEditingController _modelCtrl = TextEditingController();
  final TextEditingController _capacityCtrl = TextEditingController();
  final TextEditingController _intervalCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _warrantyCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  final TextEditingController _purchaseDateCtrl = TextEditingController();

  static const List<String> _categoryOptions = [
    'Drone',
    'Tools',
    'Audio',
    'Laptop / Tech',
    'Other',
  ];

  static const List<BatteryTypeOption> _batteryTypeOptions = [
    BatteryTypeOption(value: 'Li-ion', label: 'Li-ion (Lithium Ion)'),
    BatteryTypeOption(value: 'LiPo', label: 'LiPo (Lithium Polymer)'),
    BatteryTypeOption(value: 'NiMH', label: 'NiMH (Nickel Metal Hydride)'),
    BatteryTypeOption(value: 'Lead Acid', label: 'Lead Acid'),
  ];

  static const List<String> _warrantyUnitOptions = ['Years', 'Months'];

  // Same faint reference photo as the mock's upload tile.
  static const String _placeholderPhotoUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCilqTn80wUwzza1nmdVmv3mjhrt0wBxLN-sViOcdMly8zUn4DZSkwSCAVeLcRvVGorq1f_Gy1eXoQlqgO2kV1cRnu7hJ3jio8Tto45ZhajAC2qZJRXN7ZzChzSqkJcIJTurlpvikAPE3YXi-P1CcLdz7k2sxqYD95oFyEVzNbonLyvUy0DWQwbXc3GZe0QZZv-gIHkFR_gzbAmNcbqtrNN0dit2q17HklPXFhorUZwnV8Goehr3gMVmLaPUAThDSDo2Q58WXQ4Zw';
  static const String _avatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA5TgjhRVZo4NV-NX1I13lU7xjivFwFVU-HQJV24GBqyh8YAlvfGJ6uorHx9PPN_x6uUncSTdCcwLeJfmSd756NEUGSp6inhtxvDo7L5cCA6AEaijWR5XfmfDw56AOUrZdOrYdwg8HWZ11x7IBpKGWXoStuDvYFzardN2u_Qt_xBv_8vthCd466_g7rk8u8ewGMrjmj2M5ROZihnWozbgEMgC36gwwaDxKGUdlHkpMuozRzUXnac_BK19Rg8fzI5W8kZdmHPeTHnA';

  String? _selectedCategory;
  String _selectedBatteryType = 'Li-ion';
  String _warrantyUnit = 'Years';
  DateTime _purchaseDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
    _capacityCtrl.text = '5000';
    _intervalCtrl.text = '30';
    _warrantyCtrl.text = '1';
    _purchaseDateCtrl.text = _formatDate(_purchaseDate);
  }

  @override
  void dispose() {
    _manufacturerCtrl.dispose();
    _modelCtrl.dispose();
    _capacityCtrl.dispose();
    _intervalCtrl.dispose();
    _locationCtrl.dispose();
    _priceCtrl.dispose();
    _warrantyCtrl.dispose();
    _notesCtrl.dispose();
    _purchaseDateCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  String _formatDate(DateTime date) =>
      CalendarService.formatDate(date.year, date.month, date.day);

  /// Warranty expiry = purchase date + period (months or years), or null.
  String? _computeWarrantyExpiry() {
    final period = int.tryParse(_warrantyCtrl.text.trim()) ?? 0;
    if (period <= 0) return null;
    final months = _warrantyUnit == 'Years' ? period * 12 : period;
    final expiry = DateTime(
      _purchaseDate.year,
      _purchaseDate.month + months,
      _purchaseDate.day,
    );
    return _formatDate(expiry);
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  Future<void> _pickPurchaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _purchaseDate = picked;
        _purchaseDateCtrl.text = _formatDate(picked);
      });
    }
  }

  void _pickPhoto() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Camera / gallery picker would open here.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _saveDevice() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final manufacturer = _manufacturerCtrl.text.trim();
    final model = _modelCtrl.text.trim();
    final name = model.isNotEmpty ? '$manufacturer $model' : manufacturer;

    final now = DateTime.now();
    final today = _formatDate(now);
    final capacity = int.tryParse(_capacityCtrl.text.trim()) ?? 5000;
    final interval = int.tryParse(_intervalCtrl.text.trim()) ?? 30;
    final price = double.tryParse(_priceCtrl.text.trim().replaceAll(',', ''));
    final location = _locationCtrl.text.trim();

    final device = BatteryDevice(
      id: 'dev-${now.millisecondsSinceEpoch}',
      name: name,
      category: _selectedCategory ?? 'Other',
      manufacturer: manufacturer,
      model: model,
      serialNumber: 'SN-${now.millisecondsSinceEpoch % 90000 + 10000}',
      batteryType: _selectedBatteryType,
      capacity: capacity,
      storageLocation: location.isNotEmpty ? location : 'Unassigned',
      purchaseDate: _formatDate(_purchaseDate),
      purchasePrice: price,
      warrantyExpiry: _computeWarrantyExpiry(),
      notes: _notesCtrl.text.trim().isNotEmpty
          ? _notesCtrl.text.trim()
          : 'Manually entered asset passport.',
      maxStorageInterval: interval,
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

    _storageService.addDevice(device);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.primaryFixed, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '"$name" saved to Battery Vault!',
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

    widget.onDeviceAdded?.call(device);

    // If no callback consumed the save (standalone push), return to previous.
    if (widget.onDeviceAdded == null && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 896),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildPhotoUpload(),
                              const SizedBox(height: AppSpacing.xl),
                              _buildBasicInfoSection(),
                              const SizedBox(height: AppSpacing.xl),
                              _buildBatterySpecsSection(),
                              const SizedBox(height: AppSpacing.xl),
                              _buildAssetManagementSection(),
                              const SizedBox(height: AppSpacing.xl),
                              _buildNotesSection(),
                            ],
                          ),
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
              child: _buildBottomActionBar(),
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
            icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
            onPressed: _handleBack,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'Manual Entry',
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
            child: ClipOval(
              child: Image.network(
                _avatarUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.person,
                  size: 22,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ── Photo upload ────────────────────────────────────────────────────────────

  Widget _buildPhotoUpload() {
    return GestureDetector(
      onTap: _pickPhoto,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: CustomPaint(
            painter: const DashedRRectPainter(color: AppColors.outlineVariant),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Faint reference product photo behind the upload prompt
                  Image.network(
                    _placeholderPhotoUrl,
                    fit: BoxFit.cover,
                    opacity: const AlwaysStoppedAnimation(0.1),
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.shrink(),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_a_photo,
                          size: 40,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add Device Photo',
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'High quality image for visual identification',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Section header ──────────────────────────────────────────────────────────

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTypography.titleLg.copyWith(color: AppColors.onSurface),
        ),
      ],
    );
  }

  // ── Basic Info ──────────────────────────────────────────────────────────────

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(Icons.info, 'Basic Info'),
        const SizedBox(height: AppSpacing.md),
        _responsiveFieldGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          desktopColumns: 3,
          children: [
            _buildTextFormField(
              controller: _manufacturerCtrl,
              label: 'Manufacturer',
              hint: 'e.g., DJI, Makita, Bose',
              validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Manufacturer is required' : null,
            ),
            _buildTextFormField(
              controller: _modelCtrl,
              label: 'Model',
              hint: 'e.g., Mavic 3 Pro, BL1850B',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Model is required' : null,
            ),
            _buildDropdownField(
              label: 'Category',
              value: _selectedCategory,
              hint: 'Select Category',
              items: _categoryOptions,
              onChanged: (v) => setState(() => _selectedCategory = v),
              validator: (v) => v == null ? 'Category is required' : null,
            ),
          ],
        ),
      ],
    );
  }

  // ── Battery Specs ───────────────────────────────────────────────────────────

  Widget _buildBatterySpecsSection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.battery_charging_full, 'Battery Specs'),
          const SizedBox(height: AppSpacing.lg),
          _responsiveFieldGrid(
            mobileColumns: 1,
            tabletColumns: 3,
            desktopColumns: 3,
            children: [
              _buildDropdownField(
                label: 'Battery Type',
                value: _selectedBatteryType,
                items: _batteryTypeOptions.map((o) => o.value).toList(),
                itemLabels: {for (final o in _batteryTypeOptions) o.value: o.label},
                onChanged: (v) {
                  if (v != null) setState(() => _selectedBatteryType = v);
                },
              ),
              _buildTextFormField(
                controller: _capacityCtrl,
                label: 'Capacity (mAh)',
                hint: '5000',
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n <= 0) return 'Enter a valid capacity';
                  return null;
                },
              ),
              _buildTextFormField(
                controller: _intervalCtrl,
                label: 'Recharge Interval (Days)',
                hint: '30',
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n <= 0) return 'Enter a valid interval';
                  return null;
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Asset Management ────────────────────────────────────────────────────────

  Widget _buildAssetManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(Icons.inventory_2, 'Asset Management'),
        const SizedBox(height: AppSpacing.md),
        _responsiveFieldGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          desktopColumns: 2,
          children: [
            _buildTextFormField(
              controller: _locationCtrl,
              label: 'Storage Location',
              hint: 'e.g., Cabinet A, Top Shelf',
            ),
            _buildDateField(),
            _buildTextFormField(
              controller: _priceCtrl,
              label: 'Purchase Price (\$)',
              hint: '0.00',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final trimmed = v?.trim() ?? '';
                if (trimmed.isEmpty) return null; // optional
                if (double.tryParse(trimmed.replaceAll(',', '')) == null) {
                  return 'Enter a valid price';
                }
                return null;
              },
            ),
            _buildWarrantyField(),
          ],
        ),
      ],
    );
  }

  /// Warranty period composite field: numeric input + Years/Months unit picker.
  Widget _buildWarrantyField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('Warranty Period'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildTextFormField(
                controller: _warrantyCtrl,
                hint: '1',
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 0) return 'Invalid';
                  return null;
                },
                withLabel: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildDropdownField(
                label: '',
                value: _warrantyUnit,
                items: _warrantyUnitOptions,
                onChanged: (v) {
                  if (v != null) setState(() => _warrantyUnit = v);
                },
                withLabel: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('Purchase Date'),
        TextFormField(
          controller: _purchaseDateCtrl,
          readOnly: true,
          onTap: _pickPurchaseDate,
          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
          decoration: _inputDecoration().copyWith(suffixIcon: const Icon(
            Icons.calendar_today,
            size: 18,
            color: AppColors.onSurfaceVariant,
          )),
        ),
      ],
    );
  }

  // ── Notes ───────────────────────────────────────────────────────────────────

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(Icons.notes, 'Notes'),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: _notesCtrl,
          maxLines: 4,
          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
          decoration: _inputDecoration(
            hint: 'Add any specific handling instructions or additional technical details...',
          ).copyWith(
            contentPadding: const EdgeInsets.all(AppSpacing.md),
          ),
        ),
      ],
    );
  }

  // ── Shared field builders ───────────────────────────────────────────────────

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant),
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTypography.bodyMd.copyWith(
        color: AppColors.outline.withValues(alpha: 0.8),
      ),
      filled: true,
      fillColor: AppColors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
        borderSide: const BorderSide(color: AppColors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
        borderSide: const BorderSide(color: AppColors.outlineVariant),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    String? label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool withLabel = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (withLabel && label != null) ...[
          _buildFieldLabel(label),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
            decoration: _inputDecoration(hint: hint),
          ),
        ] else
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
            decoration: _inputDecoration(hint: hint),
          ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    Map<String, String> itemLabels = const {},
    required ValueChanged<String?> onChanged,
    String? hint,
    String? Function(String?)? validator,
    bool withLabel = true,
  }) {
    final field = DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: AppColors.onSurfaceVariant,
      ),
      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
      dropdownColor: AppColors.surfaceContainerLowest,
      decoration: _inputDecoration(hint: hint),
      items: items
          .map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(
                itemLabels[item] ?? item,
                style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );

    if (!withLabel) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        field,
      ],
    );
  }

  // ── Responsive grid ─────────────────────────────────────────────────────────

  /// Lays out form fields in 1 column on mobile, more on wider screens,
  /// mirroring the reference's md/lg responsive grids.
  Widget _responsiveFieldGrid({
    required List<Widget> children,
    required int mobileColumns,
    required int tabletColumns,
    required int desktopColumns,
  }) {
    const gap = AppSpacing.md;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 860
            ? desktopColumns
            : width >= 560
                ? tabletColumns
                : mobileColumns;

        if (cols <= 1) {
          return Column(
            children: [
              for (final child in children)
                Padding(
                  padding: const EdgeInsets.only(bottom: gap),
                  child: child,
                ),
            ],
          );
        }

        final itemWidth = (width - (cols - 1) * gap) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }

  // ── Bottom action bar ───────────────────────────────────────────────────────

  Widget _buildBottomActionBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.marginMobile,
        vertical: AppSpacing.md,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _saveDevice,
              icon: const Icon(Icons.save, size: 20),
              label: Text(
                'Save Device',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                elevation: 4,
                shadowColor: AppColors.primary.withValues(alpha: 0.4),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Value object pairing a battery type's storage value with its display label.
class BatteryTypeOption {
  final String value;
  final String label;

  const BatteryTypeOption({required this.value, required this.label});
}

/// Paints a dashed rounded-rectangle border (the mock's `border-dashed` tile).
class DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;

  const DashedRRectPainter({
    required this.color,
    this.radius = AppRadius.md,
    this.strokeWidth = 2,
    this.dashWidth = 6,
    this.dashGap = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppRadius.md),
    );
    final path = Path()..addRRect(rrect);

    final dashedPath = Path();
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashGap;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(DashedRRectPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
