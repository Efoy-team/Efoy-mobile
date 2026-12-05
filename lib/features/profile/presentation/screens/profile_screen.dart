import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../data/models/patient_profile.dart';
import '../providers/profile_provider.dart';

/// Displays the signed-in patient's profile details.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _languageLabel(String code) {
    return switch (code) {
      'am' => 'አማርኛ',
      _ => 'English',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileAsync = ref.watch(profileProvider);

    return ScreenScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(RouteNames.home);
            }
          },
        ),
        title: Text('Profile', style: theme.textTheme.titleLarge),
      ),
      child: profileAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: CircularProgressIndicator(color: AppColors.brandBrown),
          ),
        ),
        error: (error, _) {
          final message = error is AppFailure
              ? error.message
              : 'Could not load your profile. Please try again.';
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Unable to load profile',
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.subtleText,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Retry',
                onPressed: () => ref.read(profileProvider.notifier).refresh(),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'Log out',
                onPressed: () => ref.read(authProvider.notifier).logout(),
              ),
            ],
          );
        },
        data: (profile) => _ProfileContent(
          profile: profile,
          initials: _initials(profile.fullName),
          languageLabel: _languageLabel(profile.language),
          onEdit: () => context.pushNamed(RouteNames.editProfile),
          onLogout: () => ref.read(authProvider.notifier).logout(),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.profile,
    required this.initials,
    required this.languageLabel,
    required this.onEdit,
    required this.onLogout,
  });

  final PatientProfile profile;
  final String initials;
  final String languageLabel;
  final VoidCallback onEdit;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName =
        (profile.displayName == null || profile.displayName!.trim().isEmpty)
        ? 'Not set'
        : profile.displayName!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.avatarFill,
              child: Text(
                initials,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.fullName, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    profile.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtleText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileRow(label: 'Full name', value: profile.fullName),
              const Divider(height: AppSpacing.lg),
              _ProfileRow(label: 'Display name', value: displayName),
              const Divider(height: AppSpacing.lg),
              _ProfileRow(label: 'Email', value: profile.email),
              const Divider(height: AppSpacing.lg),
              _ProfileRow(label: 'Language', value: languageLabel),
              const Divider(height: AppSpacing.lg),
              _ProfileRow(label: 'Time zone', value: profile.timezone),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(label: 'Edit profile', onPressed: onEdit),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(label: 'Log out', onPressed: onLogout),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.subtleText,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
