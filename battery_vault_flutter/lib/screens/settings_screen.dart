import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/theme.dart';

/// Settings screen.
///
/// Mirrors the reference design (stich_temp/settings): profile card,
/// grouped preference sections (App Preferences, Data Management, Hardware &
/// Labels, About), a destructive Sign Out action, and the standard bottom
/// navigation shell with the Settings pill active.
class SettingsScreen extends StatefulWidget {
  final VaultStorageService? storageService;
  final VoidCallback? onBack;
  final VoidCallback? onSignOut;
  final ValueChanged<int>? onNavIndexChanged;

  const SettingsScreen({
    super.key,
    this.storageService,
    this.onBack,
    this.onSignOut,
    this.onNavIndexChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final VaultStorageService _storageService;

  // App version mirrors VaultBackupData's default backup version.
  static const String _appVersion = '2.4.0-stable';
  static const String _fallbackAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuD6aXT20hQcm_GD939RxgPMsVs6wUCN4k5YpBoed-hMufuKLZdkMiMu5_ba1lu9uRTRLcUo60qG28nJzkt7dL-u4rK6QrWIAG2tjm_HsbeVzh_kD67p5KqHGtjOPCZXtmnjKNMofjdjsM18SwY5eENbdh80yjH8qQt32K5UI0KL8f680cy45OeSy0cwib9TkwUhSX8UIrItlTEZtAQDcuKsD3cFrxrA6R0LKNkunjM5mtAExubvyzhEaVqzDEStJjlhYvCQ70TNNw';

  // Local preference state (device-scoped in this prototype).
  String _appearance = 'System default';
  String _reminderFrequency = 'Daily';
  bool _notificationSounds = true;
  bool _cloudBackup = true;
  String _nfcEncryption = 'AES-256 (High)';

  int _selectedNavIndex = 3; // Settings pill is active in the design

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? VaultStorageService();
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  void _showSnackbar(String message, {IconData? icon, Color? background}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: AppColors.primaryFixed, size: 20),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        backgroundColor: background ?? AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }

  UserProfile get _activeProfile {
    return _storageService.activeProfile ??
        const UserProfile(
          id: '',
          username: 'Operator',
          welcomeMessage: 'Welcome',
          avatarUrl: '',
        );
  }

  // ── Actions ─────────────────────────────────────────────────────────────────

  void _cycleAppearance() {
    setState(() {
      switch (_appearance) {
        case 'System default':
          _appearance = 'Light';
        case 'Light':
          _appearance = 'Dark';
        default:
          _appearance = 'System default';
      }
    });
    _showSnackbar('Appearance set to $_appearance', icon: Icons.dark_mode);
  }

  void _cycleReminderFrequency() {
    setState(() {
      switch (_reminderFrequency) {
        case 'Daily':
          _reminderFrequency = 'Weekly';
        case 'Weekly':
          _reminderFrequency = 'Monthly';
        default:
          _reminderFrequency = 'Daily';
      }
    });
    _showSnackbar(
      'Reminder frequency: $_reminderFrequency',
      icon: Icons.notifications_active,
    );
  }

  void _cycleNfcEncryption() {
    setState(() {
      _nfcEncryption = _nfcEncryption == 'AES-256 (High)'
          ? 'AES-128 (Standard)'
          : 'AES-256 (High)';
    });
    _showSnackbar('NFC encryption: $_nfcEncryption', icon: Icons.nfc);
  }

  /// Exports the full vault database via the storage service and copies the
  /// JSON backup to the clipboard.
  Future<void> _exportDatabase() async {
    final backupJson = _storageService.exportBackupJson();
    await Clipboard.setData(ClipboardData(text: backupJson));

    if (!mounted) return;
    _showSnackbar(
      'Database exported to clipboard (${_storageService.devices.length} devices, '
      '${_storageService.kits.length} kits).',
      icon: Icons.upload_file,
    );
  }

  /// Opens a dialog to paste a backup JSON and restores it through the
  /// storage service's import routine.
  Future<void> _importDatabase() async {
    final pastedJson = await showDialog<String>(
      context: context,
      builder: (context) => const _ImportDatabaseDialog(),
    );

    if (pastedJson == null || pastedJson.trim().isEmpty) return;

    final success = _storageService.importBackupJson(pastedJson);

    if (!mounted) return;
    if (success) {
      setState(() {});
      _showSnackbar(
        'Database restored (${_storageService.devices.length} devices, '
        '${_storageService.kits.length} kits).',
        icon: Icons.check_circle,
      );
    } else {
      _showSnackbar(
        'Import failed: the backup JSON could not be parsed.',
        icon: Icons.error_outline,
        background: AppColors.error,
      );
    }
  }

  /// Opens an editor for the active profile and persists it via the
  /// storage service.
  Future<void> _editProfile() async {
    final profile = _activeProfile;

    final draft = await showDialog<ProfileDraft>(
      context: context,
      builder: (context) => _EditProfileDialog(profile: profile),
    );

    if (draft == null || draft.name.trim().isEmpty) return;

    _storageService.saveProfile(
      profile.copyWith(
        username: draft.name.trim(),
        welcomeMessage: draft.welcomeMessage.trim().isNotEmpty
            ? draft.welcomeMessage.trim()
            : profile.welcomeMessage,
      ),
    );
    setState(() {});

    if (mounted) {
      _showSnackbar('Profile updated.', icon: Icons.check_circle);
    }
  }

  void _signOut() {
    if (widget.onSignOut != null) {
      widget.onSignOut!();
      return;
    }
    _showSnackbar('Signed out of Battery Vault.', icon: Icons.logout,
        background: AppColors.error);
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
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.marginMobile,
                      AppSpacing.base,
                      AppSpacing.marginMobile,
                      120,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 768),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildProfileCard(),
                            const SizedBox(height: AppSpacing.lg),
                            _buildSection(
                              'App Preferences',
                              children: [
                                _buildChevronTile(
                                  icon: Icons.dark_mode,
                                  title: 'Appearance',
                                  subtitle: _appearance,
                                  onTap: _cycleAppearance,
                                ),
                                _buildDivider(),
                                _buildChevronTile(
                                  icon: Icons.notifications_active,
                                  title: 'Reminder Frequency',
                                  subtitle: _reminderFrequency,
                                  onTap: _cycleReminderFrequency,
                                ),
                                _buildDivider(),
                                _buildToggleTile(
                                  icon: Icons.volume_up,
                                  title: 'Notification Sounds',
                                  value: _notificationSounds,
                                  onChanged: (v) =>
                                      setState(() => _notificationSounds = v),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildSection(
                              'Data Management',
                              children: [
                                _buildToggleTile(
                                  icon: Icons.cloud_upload,
                                  title: 'Cloud Backup',
                                  subtitle: 'Last sync: 2 hours ago',
                                  value: _cloudBackup,
                                  onChanged: (v) => setState(() => _cloudBackup = v),
                                ),
                                _buildDivider(),
                                _buildActionTile(
                                  icon: Icons.upload_file,
                                  title: 'Export Database',
                                  onTap: _exportDatabase,
                                ),
                                _buildDivider(),
                                _buildActionTile(
                                  icon: Icons.download,
                                  title: 'Import Database',
                                  onTap: _importDatabase,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildSection(
                              'Hardware & Labels',
                              children: [
                                _buildChevronTile(
                                  icon: Icons.qr_code_2,
                                  title: 'QR Label Printing Setup',
                                  onTap: () => _showSnackbar(
                                    'QR label printer setup opens here.',
                                    icon: Icons.qr_code_2,
                                  ),
                                ),
                                _buildDivider(),
                                _buildChevronTile(
                                  icon: Icons.nfc,
                                  title: 'Default NFC Encryption',
                                  subtitle: _nfcEncryption,
                                  trailingIcon: Icons.settings,
                                  onTap: _cycleNfcEncryption,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildSection(
                              'About',
                              children: [
                                _buildStaticTile(
                                  icon: Icons.info,
                                  title: 'Version',
                                  trailing: Text(
                                    _appVersion,
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                _buildDivider(),
                                _buildActionTile(
                                  icon: Icons.policy,
                                  title: 'Privacy Policy & Terms',
                                  onTap: () => _showSnackbar(
                                    'Privacy Policy & Terms would open here.',
                                    icon: Icons.policy,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildSignOutButton(),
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
            icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
            onPressed: () {
              if (widget.onBack != null) {
                widget.onBack!();
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
          ),
          Expanded(
            child: Text(
              'Settings',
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
                _activeProfile.avatarUrl.isNotEmpty
                    ? _activeProfile.avatarUrl
                    : _fallbackAvatarUrl,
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

  // ── Profile card ────────────────────────────────────────────────────────────

  Widget _buildProfileCard() {
    final profile = _activeProfile;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
                width: 2,
              ),
              color: AppColors.surfaceContainerHigh,
            ),
            child: ClipOval(
              child: Image.network(
                profile.avatarUrl.isNotEmpty ? profile.avatarUrl : _fallbackAvatarUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.person,
                  size: 30,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.username,
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  'alex.vault@example.com',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: ElevatedButton(
              onPressed: _editProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Edit Profile',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section scaffolding ─────────────────────────────────────────────────────

  Widget _buildSection(String title, {required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.labelLg.copyWith(
              color: AppColors.primary,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 4),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.2),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: AppColors.outlineVariant.withValues(alpha: 0.2),
    );
  }

  // ── Tiles ───────────────────────────────────────────────────────────────────

  Widget _buildChevronTile({
    required IconData icon,
    required String title,
    String? subtitle,
    IconData trailingIcon = Icons.chevron_right,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: subtitle == null
                  ? Text(
                      title,
                      style: AppTypography.bodyLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.bodyLg.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
            ),
            Icon(trailingIcon, color: AppColors.outline, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: subtitle == null
                ? Text(
                    title,
                    style: AppTypography.bodyLg.copyWith(
                      color: AppColors.onSurface,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.bodyLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.onPrimary,
            activeTrackColor: AppColors.primaryContainer,
            inactiveThumbColor: AppColors.outline,
            inactiveTrackColor: AppColors.surfaceContainerHighest,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: AppSpacing.md),
            Text(
              title,
              style: AppTypography.bodyLg.copyWith(color: AppColors.onSurface),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticTile({
    required IconData icon,
    required String title,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              title,
              style: AppTypography.bodyLg.copyWith(color: AppColors.onSurface),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  // ── Sign out ────────────────────────────────────────────────────────────────

  Widget _buildSignOutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _signOut,
        icon: const Icon(Icons.logout, size: 20),
        label: Text(
          'Sign Out',
          style: AppTypography.labelLg.copyWith(
            color: AppColors.onErrorContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.errorContainer,
          foregroundColor: AppColors.onErrorContainer,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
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
          _buildNavItem(icon: Icons.insights_outlined, label: 'Stats', index: 2),
          _buildNavItem(
            icon: Icons.settings,
            label: 'Settings',
            index: 3,
            isPill: true,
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

// ═════════════════════════════════════════════════════════════════════════════
// Dialogs & value objects
// ═════════════════════════════════════════════════════════════════════════════

/// Mutable draft of the editable profile fields.
class ProfileDraft {
  final String name;
  final String welcomeMessage;

  const ProfileDraft({required this.name, required this.welcomeMessage});
}

/// Dialog for pasting a backup JSON, returning it via Navigator.pop.
class _ImportDatabaseDialog extends StatefulWidget {
  const _ImportDatabaseDialog();

  @override
  State<_ImportDatabaseDialog> createState() => _ImportDatabaseDialogState();
}

class _ImportDatabaseDialogState extends State<_ImportDatabaseDialog> {
  final TextEditingController _jsonController = TextEditingController();

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      title: Text(
        'Import Database',
        style: AppTypography.titleLg.copyWith(color: AppColors.onSurface),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Paste a Battery Vault backup JSON below. This will replace the current vault contents.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _jsonController,
              maxLines: 6,
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
              decoration: InputDecoration(
                hintText: '{"version": "2.4.0-stable", ...}',
                hintStyle: AppTypography.bodyMd.copyWith(
                  color: AppColors.outline.withValues(alpha: 0.8),
                ),
                filled: true,
                fillColor: AppColors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
                  borderSide: const BorderSide(color: AppColors.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
                  borderSide: const BorderSide(color: AppColors.outlineVariant),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: AppTypography.labelLg.copyWith(color: AppColors.secondary),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _jsonController.text),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
          ),
          child: Text(
            'Import',
            style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary),
          ),
        ),
      ],
    );
  }
}

/// Dialog for editing the active profile's display fields, returning a
/// [ProfileDraft] via Navigator.pop.
class _EditProfileDialog extends StatefulWidget {
  final UserProfile profile;

  const _EditProfileDialog({required this.profile});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _welcomeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.username);
    _welcomeController =
        TextEditingController(text: widget.profile.welcomeMessage);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _welcomeController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTypography.labelLg.copyWith(
        color: AppColors.onSurfaceVariant,
      ),
      filled: true,
      fillColor: AppColors.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
        borderSide: const BorderSide(color: AppColors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.defaultRadius),
        borderSide: const BorderSide(color: AppColors.outlineVariant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      title: Text(
        'Edit Profile',
        style: AppTypography.titleLg.copyWith(color: AppColors.onSurface),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              style: AppTypography.bodyLg.copyWith(color: AppColors.onSurface),
              decoration: _fieldDecoration('Name'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _welcomeController,
              style: AppTypography.bodyLg.copyWith(color: AppColors.onSurface),
              decoration: _fieldDecoration('Welcome Message'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: AppTypography.labelLg.copyWith(color: AppColors.secondary),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            ProfileDraft(
              name: _nameController.text,
              welcomeMessage: _welcomeController.text,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
          ),
          child: Text(
            'Save',
            style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary),
          ),
        ),
      ],
    );
  }
}
