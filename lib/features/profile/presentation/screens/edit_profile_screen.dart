import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/timezones.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/inline_error_banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../../data/models/patient_profile.dart';
import '../../data/models/update_profile_request.dart';
import '../providers/profile_provider.dart';

/// Screen for editing the signed-in patient's profile.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _displayNameController = TextEditingController();

  PatientProfile? _initialProfile;
  String _selectedLanguage = 'en';
  String _selectedTimezone = AppTimezones.defaultTimezone;

  bool _hasSubmitted = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _fullNameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  void _prefillIfNeeded(PatientProfile profile) {
    if (_initialProfile != null) return;
    _initialProfile = profile;
    _fullNameController.text = profile.fullName;
    _displayNameController.text = profile.displayName ?? '';
    _selectedLanguage = profile.language;
    _selectedTimezone = profile.timezone;
  }

  UpdateProfileRequest _buildExactDiffRequest() {
    final initial = _initialProfile;
    if (initial == null) return const UpdateProfileRequest();

    final trimmedFullName = _fullNameController.text.trim();
    final trimmedDisplayName = _displayNameController.text.trim();
    final initialDisplayName = initial.displayName?.trim() ?? '';

    final fullNameChanged = trimmedFullName != initial.fullName;
    final displayNameChanged = trimmedDisplayName != initialDisplayName;
    final languageChanged = _selectedLanguage != initial.language;
    final timezoneChanged = _selectedTimezone != initial.timezone;

    if (!fullNameChanged &&
        !displayNameChanged &&
        !languageChanged &&
        !timezoneChanged) {
      return const UpdateProfileRequest();
    }

    if (fullNameChanged &&
        !displayNameChanged &&
        !languageChanged &&
        !timezoneChanged) {
      return UpdateProfileRequest(fullName: trimmedFullName);
    }

    // Build with exact presence flags for any combination of changed fields.
    return _composeDiff(
      fullNameChanged: fullNameChanged,
      fullName: trimmedFullName,
      displayNameChanged: displayNameChanged,
      displayName: trimmedDisplayName.isEmpty ? null : trimmedDisplayName,
      languageChanged: languageChanged,
      language: _selectedLanguage,
      timezoneChanged: timezoneChanged,
      timezone: _selectedTimezone,
    );
  }

  UpdateProfileRequest _composeDiff({
    required bool fullNameChanged,
    required String fullName,
    required bool displayNameChanged,
    required String? displayName,
    required bool languageChanged,
    required String language,
    required bool timezoneChanged,
    required String timezone,
  }) {
    // Use named constructor combinations cleanly without sending untouched fields.
    return _PatchBuilder()
        .withFullName(fullNameChanged, fullName)
        .withDisplayName(displayNameChanged, displayName)
        .withLanguage(languageChanged, language)
        .withTimezone(timezoneChanged, timezone)
        .build();
  }

  bool get _hasUnsavedChanges => !_buildExactDiffRequest().isEmpty;

  void _onFieldChanged() {
    setState(() {
      if (_errorMessage != null) _errorMessage = null;
    });
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (!_hasUnsavedChanges || _isSaving) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes to your profile. Leave without saving?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _handleBackPressed() async {
    final canLeave = await _confirmDiscardIfNeeded();
    if (canLeave && mounted) {
      context.pop();
    }
  }

  Future<void> _save() async {
    if (_isSaving || !_hasUnsavedChanges) return;

    FocusScope.of(context).unfocus();

    if (!_hasSubmitted || _errorMessage != null) {
      setState(() {
        _hasSubmitted = true;
        _errorMessage = null;
      });
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final request = _buildExactDiffRequest();
    if (request.isEmpty) return;

    setState(() => _isSaving = true);

    try {
      await ref.read(profileProvider.notifier).updateProfile(request);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated')));
      context.pop();
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _errorMessage = failure.message);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileAsync = ref.watch(profileProvider);
    final profile = profileAsync.asData?.value;

    if (profile != null) {
      _prefillIfNeeded(profile);
    }

    final timezoneOptions = AppTimezones.optionsWithCurrent(
      _initialProfile?.timezone,
    );

    return PopScope(
      canPop: !_hasUnsavedChanges || _isSaving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final canLeave = await _confirmDiscardIfNeeded();
        if (canLeave && context.mounted) {
          context.pop();
        }
      },
      child: ScreenScaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back',
            onPressed: _handleBackPressed,
          ),
          title: Text('Edit profile', style: theme.textTheme.titleLarge),
        ),
        child: profile == null
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: CircularProgressIndicator(color: AppColors.brandBrown),
                ),
              )
            : Form(
                key: _formKey,
                autovalidateMode: _hasSubmitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Full name',
                      hintText: 'Your full name',
                      controller: _fullNameController,
                      validator: Validators.validateProfileFullName,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      enabled: !_isSaving,
                      onChanged: (_) => _onFieldChanged(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Display name (optional)',
                      hintText: 'What you prefer to be called',
                      controller: _displayNameController,
                      validator: Validators.validateDisplayName,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.done,
                      enabled: !_isSaving,
                      onChanged: (_) => _onFieldChanged(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Email',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softGray,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusInput,
                        ),
                        border: Border.all(
                          color: AppColors.divider,
                          width: AppSpacing.borderWidth,
                        ),
                      ),
                      child: Text(
                        profile.email,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.subtleText,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Language',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment<String>(
                            value: 'en',
                            label: Text('English'),
                          ),
                          ButtonSegment<String>(
                            value: 'am',
                            label: Text('አማርኛ'),
                          ),
                        ],
                        selected: {_selectedLanguage},
                        onSelectionChanged: _isSaving
                            ? null
                            : (selection) {
                                setState(() {
                                  _selectedLanguage = selection.first;
                                  _errorMessage = null;
                                });
                              },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Time zone',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTimezone,
                      isExpanded: true,
                      validator: Validators.validateTimezone,
                      items: timezoneOptions
                          .map(
                            (tz) => DropdownMenuItem<String>(
                              value: tz.id,
                              child: Text(
                                tz.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() {
                                _selectedTimezone = value;
                                _errorMessage = null;
                              });
                            },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (_errorMessage != null) ...[
                      InlineErrorBanner(message: _errorMessage!),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    PrimaryButton(
                      label: 'Save changes',
                      isLoading: _isSaving,
                      onPressed: _hasUnsavedChanges ? _save : null,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _PatchBuilder {
  final Map<String, Object?> _fields = {};

  _PatchBuilder withFullName(bool changed, String value) {
    if (changed) _fields['fullName'] = value;
    return this;
  }

  _PatchBuilder withDisplayName(bool changed, String? value) {
    if (changed) _fields['displayName'] = value;
    return this;
  }

  _PatchBuilder withLanguage(bool changed, String value) {
    if (changed) _fields['language'] = value;
    return this;
  }

  _PatchBuilder withTimezone(bool changed, String value) {
    if (changed) _fields['timezone'] = value;
    return this;
  }

  UpdateProfileRequest build() {
    // Delegate to a dynamic-free UpdateProfileRequest factory via explicit flags.
    return _fields.isEmpty
        ? const UpdateProfileRequest()
        : _MapBackedUpdateProfileRequest(_fields);
  }
}

class _MapBackedUpdateProfileRequest extends UpdateProfileRequest {
  const _MapBackedUpdateProfileRequest(this._map);

  final Map<String, Object?> _map;

  @override
  bool get hasFullName => _map.containsKey('fullName');
  @override
  bool get hasDisplayName => _map.containsKey('displayName');
  @override
  bool get hasLanguage => _map.containsKey('language');
  @override
  bool get hasTimezone => _map.containsKey('timezone');

  @override
  String? get fullName => _map['fullName'] as String?;
  @override
  String? get displayName => _map['displayName'] as String?;
  @override
  String? get language => _map['language'] as String?;
  @override
  String? get timezone => _map['timezone'] as String?;

  @override
  bool get isEmpty => _map.isEmpty;

  @override
  Map<String, dynamic> toJson() => Map<String, dynamic>.from(_map);
}
