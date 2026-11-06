import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/localization/language_dialog.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../language/presentation/bloc/language_cubit.dart';
import '../../domain/entities/profile.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/usecases/upload_profile_document.dart';
import '../bloc/profile_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ProfileView();
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.status == ProfileStatus.updated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.fixed,
                content: Text(
                  state.successMessage ?? l10n.profileUpdatedSuccessfully,
                ),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state.status == ProfileStatus.failure &&
              state.profile != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.fixed,
                content: Text(state.errorMessage ?? 'Update failed'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final profile = state.profile;
          return Column(
            children: [
              BrandHeader(
                title: l10n.profile,
                subtitle: profile?.role,
                child: profile == null
                    ? null
                    : _ProfileAvatarCard(profile: profile),
              ),
              Expanded(child: _buildBody(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProfileState state) {
    final l10n = context.l10n;

    if (state.isLoading && state.profile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == ProfileStatus.failure && state.profile == null) {
      return ErrorStateView(
        message: state.errorMessage ?? l10n.failedToLoadProfile,
        onRetry: () =>
            context.read<ProfileBloc>().add(const ProfileRequested()),
      );
    }
    final profile = state.profile;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (profile != null) ...[
          // Editable Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SectionTitle(l10n.contactInformation),
              TextButton.icon(
                onPressed: () => _showEditProfileSheet(context, profile),
                icon: const Icon(Icons.edit, size: 18),
                label: Text(l10n.editProfile),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _EditableFieldsCard(profile: profile),
          const SizedBox(height: 24),

          // Work & Account Information (Read-only)
          SectionTitle(l10n.workInformation),
          const SizedBox(height: 12),
          _WorkInfoCard(profile: profile),
          const SizedBox(height: 24),

          // Personal Details (Read-only)
          SectionTitle(l10n.personalInformation),
          const SizedBox(height: 12),
          _PersonalInfoCard(profile: profile),
          const SizedBox(height: 24),

          // Statutory Compliance Documents
          SectionTitle('Statutory Documents'),
          const SizedBox(height: 12),
          _StatutoryDocumentsCard(
            profile: profile,
            onEditRequested: () => _showEditProfileSheet(context, profile),
          ),
          const SizedBox(height: 24),
        ],

        // App Settings
        SectionTitle(l10n.language),
        const SizedBox(height: 12),
        const _LanguageSelectorCard(),
        const SizedBox(height: 24),

        SectionTitle(l10n.appearance),
        const SizedBox(height: 12),
        const _ThemeSelectorCard(),
        const SizedBox(height: 32),

        _LogoutButton(),
        const SizedBox(height: 40),
      ],
    );
  }

  void _showEditProfileSheet(BuildContext context, Profile profile) {
    final bloc = context.read<ProfileBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: bloc,
          child: _EditProfileModal(profile: profile),
        );
      },
    );
  }
}

/// Modal for updating profile details.
class _EditProfileModal extends StatefulWidget {
  const _EditProfileModal({required this.profile});

  final Profile profile;

  @override
  State<_EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<_EditProfileModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _mobile2Controller;
  late final TextEditingController _licenseNumberController;
  late final TextEditingController _licenseExpiryController;
  String? _licenseDocumentPath;
  String? _aadhaarDocumentPath;

  @override
  void initState() {
    super.initState();
    _mobile2Controller = TextEditingController(
      text: widget.profile.mobileNumber2 ?? '',
    );
    _licenseNumberController = TextEditingController(
      text: widget.profile.licenseNumber ?? '',
    );
    _licenseExpiryController = TextEditingController(
      text: _formatDate(widget.profile.licenseExpiryDate),
    );
  }

  @override
  void dispose() {
    _mobile2Controller.dispose();
    _licenseNumberController.dispose();
    _licenseExpiryController.dispose();
    super.dispose();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.contains('T') ? raw.split('T')[0] : raw;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    DateTime initial = now;
    if (_licenseExpiryController.text.isNotEmpty) {
      final parsed = DateTime.tryParse(_licenseExpiryController.text);
      if (parsed != null) initial = parsed;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {
        _licenseExpiryController.text = formatted;
      });
    }
  }

  Future<void> _pickLicenseDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf', 'webp'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _licenseDocumentPath = result.files.first.path;
      });
    }
  }

  Future<void> _pickAadhaarDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf', 'webp'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _aadhaarDocumentPath = result.files.first.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDriver = widget.profile.isDriver;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.status == ProfileStatus.updated) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final isUpdating = state.isUpdating;

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.editProfile,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: isUpdating
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Secondary Mobile (Editable by Driver & Conductor)
                  TextFormField(
                    controller: _mobile2Controller,
                    keyboardType: TextInputType.phone,
                    maxLength: 20,
                    decoration: InputDecoration(
                      labelText: l10n.secondaryMobile,
                      hintText: '+919876543211',
                      prefixIcon: const Icon(Icons.phone_android),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Driver-only editable fields
                  if (isDriver) ...[
                    TextFormField(
                      controller: _licenseNumberController,
                      decoration: InputDecoration(
                        labelText: l10n.licenseNumber,
                        hintText: 'DL-HP-2020-001',
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _licenseExpiryController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: InputDecoration(
                        labelText: l10n.licenseExpiryDate,
                        hintText: 'YYYY-MM-DD',
                        prefixIcon: const Icon(Icons.calendar_today),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.date_range),
                          onPressed: _pickDate,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DocumentPickerTile(
                      label: 'Driving License Document',
                      filePath: _licenseDocumentPath,
                      onTap: _pickLicenseDocument,
                      onClear: () =>
                          setState(() => _licenseDocumentPath = null),
                    ),
                    const SizedBox(height: 16),
                  ],

                  _DocumentPickerTile(
                    label: 'Aadhaar Card Document',
                    filePath: _aadhaarDocumentPath,
                    onTap: _pickAadhaarDocument,
                    onClear: () => setState(() => _aadhaarDocumentPath = null),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isUpdating
                          ? null
                          : () {
                              if (_formKey.currentState?.validate() ?? false) {
                                final mobile2 = _mobile2Controller.text.trim();
                                final licNum = _licenseNumberController.text
                                    .trim();
                                final licExp = _licenseExpiryController.text
                                    .trim();

                                context.read<ProfileBloc>().add(
                                  ProfileUpdateSubmitted(
                                    UpdateProfileParams(
                                      mobileNumber2: mobile2.isNotEmpty
                                          ? mobile2
                                          : null,
                                      licenseNumber:
                                          isDriver && licNum.isNotEmpty
                                          ? licNum
                                          : null,
                                      licenseExpiryDate:
                                          isDriver && licExp.isNotEmpty
                                          ? licExp
                                          : null,
                                      licenseDocumentPath: isDriver
                                          ? _licenseDocumentPath
                                          : null,
                                      aadhaarDocumentPath: _aadhaarDocumentPath,
                                      isDriver: isDriver,
                                    ),
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isUpdating
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l10n.saveChanges),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DocumentPickerTile extends StatelessWidget {
  const _DocumentPickerTile({
    required this.label,
    required this.filePath,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final String? filePath;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final fileName = filePath?.split('/').last;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(
            filePath != null ? Icons.insert_drive_file : Icons.upload_file,
            color: filePath != null ? Colors.green : Colors.grey.shade700,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  fileName ?? 'Tap to select document (PDF/Image)',
                  style: TextStyle(
                    fontSize: 14,
                    color: filePath != null
                        ? Colors.black87
                        : Colors.grey.shade500,
                    fontWeight: filePath != null
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (filePath != null)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red, size: 20),
              onPressed: onClear,
            )
          else
            TextButton(onPressed: onTap, child: const Text('Upload')),
        ],
      ),
    );
  }
}

/// Displays editable contact & license details depending on role.
class _EditableFieldsCard extends StatelessWidget {
  const _EditableFieldsCard({required this.profile});

  final Profile profile;

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.contains('T') ? raw.split('T')[0] : raw;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            _InfoRow(
              label: l10n.secondaryMobile,
              value: profile.mobileNumber2?.isNotEmpty == true
                  ? profile.mobileNumber2!
                  : l10n.notProvided,
            ),
            // Display License details ONLY for Drivers
            if (profile.isDriver) ...[
              const Divider(height: 1),
              _InfoRow(
                label: l10n.licenseNumber,
                value: profile.licenseNumber?.isNotEmpty == true
                    ? profile.licenseNumber!
                    : l10n.notProvided,
              ),
              const Divider(height: 1),
              _InfoRow(
                label: l10n.licenseExpiryDate,
                value: _formatDate(profile.licenseExpiryDate).isNotEmpty
                    ? _formatDate(profile.licenseExpiryDate)
                    : l10n.notProvided,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Work & Account Info Card (Read-only)
class _WorkInfoCard extends StatelessWidget {
  const _WorkInfoCard({required this.profile});

  final Profile profile;

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.contains('T') ? raw.split('T')[0] : raw;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            _InfoRow(label: l10n.employeeId, value: profile.empId ?? 'N/A'),
            const Divider(height: 1),
            _InfoRow(label: l10n.role, value: profile.role),
            const Divider(height: 1),
            _InfoRow(
              label: l10n.status,
              value: (profile.status ?? 'active').toUpperCase(),
            ),
            if (profile.joiningDate != null) ...[
              const Divider(height: 1),
              _InfoRow(
                label: l10n.joiningDate,
                value: _formatDate(profile.joiningDate),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Personal Details Card (Read-only)
class _PersonalInfoCard extends StatelessWidget {
  const _PersonalInfoCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            _InfoRow(label: l10n.userId, value: profile.id.toString()),
            const Divider(height: 1),
            _InfoRow(label: l10n.primaryMobile, value: profile.mobileNumber),
            const Divider(height: 1),
            _InfoRow(
              label: l10n.aadhaarNumber,
              value: profile.aadhaarNumber ?? 'N/A',
            ),
            const Divider(height: 1),
            _InfoRow(
              label: l10n.emergencyContact,
              value: profile.emergencyContact ?? 'N/A',
            ),
            if (profile.address != null) ...[
              const Divider(height: 1),
              _InfoRow(label: l10n.address, value: profile.address!),
            ],
            if (profile.email != null) ...[
              const Divider(height: 1),
              _InfoRow(label: l10n.email, value: profile.email!),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageSelectorCard extends StatelessWidget {
  const _LanguageSelectorCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentLocale = context.watch<LanguageCubit>().state;
    final currentLanguageLabel = currentLocale.languageCode == 'hi'
        ? l10n.hindi
        : l10n.english;

    return Card(
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: const Icon(Icons.translate, color: AppColors.indigo),
        title: Text(
          l10n.language,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(currentLanguageLabel),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showLanguageDialog(context),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          showDialog(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.logout),
              content: Text(l10n.areYouSureLogout),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    context.read<AuthBloc>().add(const AuthLoggedOut());
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: Text(l10n.logout),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.logout, color: Colors.red),
        label: Text(
          l10n.logout,
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatarCard extends StatelessWidget {
  const _ProfileAvatarCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            gradient: profile.profilePhotoUrl == null
                ? AppColors.accentGradient
                : null,
            borderRadius: BorderRadius.circular(18),
            image: profile.profilePhotoUrl != null
                ? DecorationImage(
                    image: NetworkImage(profile.profilePhotoUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: profile.profilePhotoUrl != null
              ? null
              : Text(
                  profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    profile.empId ?? profile.mobileNumber,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      (profile.status ?? 'active').toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lets the user pick between System / Light / Dark themes. The choice is
/// persisted by [ThemeCubit] and applied app-wide instantly.
class _ThemeSelectorCard extends StatelessWidget {
  const _ThemeSelectorCard();

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            _ThemeOption(
              icon: Icons.brightness_auto,
              label: l10n.systemDefault,
              selected: mode == ThemeMode.system,
              onTap: () => context.read<ThemeCubit>().setMode(ThemeMode.system),
            ),
            _ThemeOption(
              icon: Icons.light_mode_outlined,
              label: l10n.light,
              selected: mode == ThemeMode.light,
              onTap: () => context.read<ThemeCubit>().setMode(ThemeMode.light),
            ),
            _ThemeOption(
              icon: Icons.dark_mode_outlined,
              label: l10n.dark,
              selected: mode == ThemeMode.dark,
              onTap: () => context.read<ThemeCubit>().setMode(ThemeMode.dark),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected
                    ? AppColors.accentDeep
                    : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: AppColors.accentDeep),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays uploaded statutory compliance documents (Aadhaar & License).
class _StatutoryDocumentsCard extends StatelessWidget {
  const _StatutoryDocumentsCard({
    required this.profile,
    required this.onEditRequested,
  });

  final Profile profile;
  final VoidCallback onEditRequested;

  void _showUploadModal(BuildContext context, {String? initialType}) {
    final bloc = context.read<ProfileBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: bloc,
          child: _UploadDocumentModal(
            profile: profile,
            initialType: initialType,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Statutory Documents',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _showUploadModal(context),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Document'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ],
            ),
            const Divider(height: 12),
            _DocumentRow(
              title: 'Aadhaar Card',
              documentUrl: profile.aadhaarDocumentUrl,
              documentId: profile.aadhaarDocumentId,
              mimeType: profile.aadhaarMimeType,
              idNumber: profile.aadhaarNumber,
              onUploadTap: () =>
                  _showUploadModal(context, initialType: 'Aadhaar Card'),
            ),
            if (profile.isDriver) ...[
              const Divider(height: 24),
              _DocumentRow(
                title: 'Driving License',
                documentUrl: profile.licenseDocumentUrl,
                documentId: profile.licenseDocumentId,
                mimeType: profile.licenseMimeType,
                idNumber: profile.licenseNumber,
                onUploadTap: () =>
                    _showUploadModal(context, initialType: 'Driving License'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.title,
    required this.documentUrl,
    required this.onUploadTap,
    this.documentId,
    this.mimeType,
    this.idNumber,
  });

  final String title;
  final String? documentUrl;
  final int? documentId;
  final String? mimeType;
  final String? idNumber;
  final VoidCallback onUploadTap;

  void _confirmDelete(BuildContext context, int docId, String docTitle) {
    showDialog(
      context: context,
      builder: (confirmContext) => AlertDialog(
        title: Text('Delete $docTitle?'),
        content: Text(
          'Are you sure you want to permanently delete this $docTitle document scan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(confirmContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(confirmContext);
              context.read<ProfileBloc>().add(ProfileDocumentDeleted(docId));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _openOrDownloadDocument(
    BuildContext context,
    String url,
    String token,
    bool isPdf,
  ) async {
    try {
      if (isPdf) {
        final tempDir = await getTemporaryDirectory();
        final fileName =
            '${title.replaceAll(' ', '_').toLowerCase()}_${documentId ?? 0}.pdf';
        final filePath = '${tempDir.path}/$fileName';

        final dio = getIt.isRegistered<Dio>() ? getIt<Dio>() : Dio();
        await dio.download(
          url,
          filePath,
          options: Options(
            headers: token.isNotEmpty
                ? {'Authorization': 'Bearer $token'}
                : null,
          ),
        );

        final openResult = await OpenFilex.open(
          filePath,
          type: 'application/pdf',
        );
        if (openResult.type != ResultType.done) {
          if (context.mounted) {
            final message = openResult.type == ResultType.noAppToOpen
                ? 'No app found to open PDF'
                : 'Could not open file: ${openResult.message}';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.fixed,
                content: Text(message),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } else {
        _openFullscreenImage(context, url, token);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.fixed,
            content: Text('Could not open file: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openFullscreenImage(BuildContext context, String url, String token) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(title),
            actions: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ],
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.network(
                url,
                headers: token.isNotEmpty
                    ? {'Authorization': 'Bearer $token'}
                    : null,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, size: 60, color: Colors.white70),
                      SizedBox(height: 12),
                      Text(
                        'Unable to render image',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDocumentPreview(BuildContext context) async {
    final hasUrl = documentUrl != null && documentUrl!.isNotEmpty;
    if (!hasUrl) {
      onUploadTap();
      return;
    }

    final token = await getIt<SecureStorage>().readToken();
    final isPdf =
        (mimeType ?? '').toLowerCase().contains('pdf') ||
        documentUrl!.toLowerCase().endsWith('.pdf');

    if (!context.mounted) return;
    final screenWidth = MediaQuery.of(context).size.width;

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: screenWidth * 0.85,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.description, color: AppColors.indigo),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (idNumber?.isNotEmpty == true) ...[
                Text(
                  'Document No: $idNumber',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (isPdf)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _openOrDownloadDocument(
                      context,
                      documentUrl!,
                      token ?? '',
                      true,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.picture_as_pdf,
                          color: Colors.red,
                          size: 40,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$title Scan (PDF)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Tap to open full PDF document',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.open_in_new,
                          color: Colors.red,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _openFullscreenImage(context, documentUrl!, token ?? '');
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        Image.network(
                          documentUrl!,
                          headers: token != null
                              ? {'Authorization': 'Bearer $token'}
                              : null,
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                height: 140,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.verified_user_outlined,
                                      size: 44,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '$title Uploaded',
                                      style: TextStyle(
                                        color: Colors.grey.shade800,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.zoom_in,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Tap to Zoom',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (documentId != null)
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _confirmDelete(context, documentId!, title);
                      },
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 18,
                      ),
                      label: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      onUploadTap();
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Replace'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUploaded = documentUrl != null && documentUrl!.isNotEmpty;
    final isLinked = idNumber != null && idNumber!.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDocumentPreview(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isUploaded
                      ? Colors.green.withValues(alpha: 0.1)
                      : (isLinked
                            ? Colors.blue.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isUploaded
                      ? Icons.verified_user
                      : (isLinked ? Icons.badge_outlined : Icons.add_a_photo),
                  color: isUploaded
                      ? Colors.green
                      : (isLinked ? Colors.blue : Colors.orange),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      idNumber?.isNotEmpty == true
                          ? 'ID: $idNumber'
                          : 'Tap to upload scan',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isUploaded
                      ? Colors.green.withValues(alpha: 0.15)
                      : (isLinked
                            ? Colors.blue.withValues(alpha: 0.15)
                            : Colors.orange.withValues(alpha: 0.15)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isUploaded
                          ? Icons.visibility
                          : (isLinked ? Icons.cloud_upload : Icons.add_a_photo),
                      size: 14,
                      color: isUploaded
                          ? Colors.green
                          : (isLinked ? Colors.blue : Colors.orange),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isUploaded
                          ? 'Uploaded'
                          : (isLinked ? 'Linked' : 'Upload'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isUploaded
                            ? Colors.green
                            : (isLinked ? Colors.blue : Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
              if (isUploaded && documentId != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  tooltip: 'Delete $title',
                  onPressed: () => _confirmDelete(context, documentId!, title),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadDocumentModal extends StatefulWidget {
  const _UploadDocumentModal({required this.profile, this.initialType});

  final Profile profile;
  final String? initialType;

  @override
  State<_UploadDocumentModal> createState() => _UploadDocumentModalState();
}

class _UploadDocumentModalState extends State<_UploadDocumentModal> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedType;
  late final TextEditingController _docNumberController;
  late final TextEditingController _issueDateController;
  late final TextEditingController _expiryDateController;
  late final TextEditingController _notesController;
  String? _filePath;

  List<String> get _documentTypes {
    return [
      if (widget.profile.isDriver) 'Driving License',
      'Aadhaar Card',
      'PAN Card',
      'Police Verification',
      'Medical Fitness Certificate',
      'Driver Badge / Commercial Verification',
      'Training Certificate',
      'Address Proof',
      'Other',
    ];
  }

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? _documentTypes.first;
    _docNumberController = TextEditingController();
    _issueDateController = TextEditingController();
    _expiryDateController = TextEditingController();
    _notesController = TextEditingController();

    _prefillForType(_selectedType);
  }

  void _prefillForType(String type) {
    if (type == 'Driving License') {
      _docNumberController.text = widget.profile.licenseNumber ?? '';
      _expiryDateController.text = _formatDate(
        widget.profile.licenseExpiryDate,
      );
    } else if (type == 'Aadhaar Card') {
      _docNumberController.text = widget.profile.aadhaarNumber ?? '';
    } else {
      _docNumberController.clear();
      _expiryDateController.clear();
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.contains('T') ? raw.split('T')[0] : raw;
  }

  @override
  void dispose() {
    _docNumberController.dispose();
    _issueDateController.dispose();
    _expiryDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf', 'webp'],
    );
    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      if (file.size > 10 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              behavior: SnackBarBehavior.fixed,
              content: Text('File size exceeds 10 MB limit'),
            ),
          );
        }
        return;
      }
      setState(() {
        _filePath = file.path;
      });
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {
        controller.text = formatted;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.status == ProfileStatus.updated) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final isUpdating = state.isUpdating;

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Upload Statutory Document',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: isUpdating
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 1. Document Type Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Document Type *',
                      prefixIcon: Icon(Icons.assignment_ind),
                      border: OutlineInputBorder(),
                    ),
                    items: _documentTypes
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(type, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedType = val;
                          _prefillForType(val);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // 2. Document Number
                  TextFormField(
                    controller: _docNumberController,
                    decoration: InputDecoration(
                      labelText: 'Document Number',
                      hintText: _selectedType == 'Aadhaar Card'
                          ? '1234 5678 9012'
                          : 'DL-HP-2020-001',
                      prefixIcon: const Icon(Icons.pin),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Expiry Date (Optional)
                  TextFormField(
                    controller: _expiryDateController,
                    readOnly: true,
                    onTap: () => _pickDate(_expiryDateController),
                    decoration: InputDecoration(
                      labelText: 'Expiry Date (Optional)',
                      hintText: 'YYYY-MM-DD',
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.date_range),
                        onPressed: () => _pickDate(_expiryDateController),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Notes / Remarks (Optional)
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes / Remarks (Optional)',
                      hintText: 'Remarks or endorsement copy details',
                      prefixIcon: Icon(Icons.note_alt_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 5. File Attachment (Required)
                  _DocumentPickerTile(
                    label: 'Document Scan File (PDF / Image) *',
                    filePath: _filePath,
                    onTap: _pickFile,
                    onClear: () => setState(() => _filePath = null),
                  ),
                  const SizedBox(height: 20),

                  // 6. Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isUpdating
                          ? null
                          : () {
                              if (_filePath == null || _filePath!.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    behavior: SnackBarBehavior.fixed,
                                    content: Text(
                                      'Please attach a document file scan.',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              if (_formKey.currentState?.validate() ?? false) {
                                context.read<ProfileBloc>().add(
                                  ProfileDocumentUploadSubmitted(
                                    UploadDocumentParams(
                                      documentType: _selectedType,
                                      filePath: _filePath!,
                                      documentNumber:
                                          _docNumberController.text
                                              .trim()
                                              .isNotEmpty
                                          ? _docNumberController.text.trim()
                                          : null,
                                      expiryDate:
                                          _expiryDateController.text
                                              .trim()
                                              .isNotEmpty
                                          ? _expiryDateController.text.trim()
                                          : null,
                                      notes:
                                          _notesController.text
                                              .trim()
                                              .isNotEmpty
                                          ? _notesController.text.trim()
                                          : null,
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.cloud_upload),
                      label: isUpdating
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Upload Document'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
