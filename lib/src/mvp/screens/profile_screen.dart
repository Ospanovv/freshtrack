import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../models/app_user_profile.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';
import '../widgets/mvp_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text(
          'Profile',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: user == null
            ? const StateView(
                icon: Icons.person_off_outlined,
                title: 'Not signed in',
                message: 'Please sign in to view profile settings.',
              )
            : StreamBuilder<AppUserProfile?>(
                stream: context.read<UserRepository>().watchProfile(user.uid),
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<AppUserProfile?> snapshot,
                    ) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return const StateView(
                          icon: Icons.error_outline_rounded,
                          title: 'Profile unavailable',
                          message:
                              'Could not load profile right now. Please retry.',
                        );
                      }

                      final AppUserProfile? profile = snapshot.data;
                      final String posMode =
                          profile?.dataInputMode.isNotEmpty == true
                          ? profile!.dataInputMode
                          : 'Manual Entry';
                      final String posSystem =
                          profile?.posSystemName.isNotEmpty == true
                          ? profile!.posSystemName
                          : 'Not connected';

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          96,
                        ),
                        children: <Widget>[
                          _accountCard(context, user, profile),
                          _businessCard(context, profile),
                          _integrationCard(context, profile, posSystem, posMode),
                          _supplierCard(context),
                          _logoutCard(context),
                        ],
                      );
                    },
              ),
      ),
    );
  }

  Widget _accountCard(
    BuildContext context,
    User user,
    AppUserProfile? profile,
  ) {
    return MvpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 26,
                backgroundColor: AppPalette.accentLime,
                backgroundImage: (profile?.avatarUrl.isNotEmpty ?? false)
                    ? NetworkImage(profile!.avatarUrl)
                    : null,
                child: (profile?.avatarUrl.isNotEmpty ?? false)
                    ? null
                    : const Icon(Icons.person_rounded),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      profile?.name.trim().isNotEmpty == true
                          ? profile!.name
                          : (user.displayName ?? 'Cafe Owner'),
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile?.email.isNotEmpty == true
                          ? profile!.email
                          : (user.email ?? ''),
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: 'Active',
                color: AppPalette.success,
                icon: Icons.verified_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(),
          const SizedBox(height: AppSpacing.xs),
          _metaPillRow(
            context,
            icon: Icons.storefront_outlined,
            text: profile?.businessTypeLabel ?? 'Cafe',
          ),
        ],
      ),
    );
  }

  Widget _businessCard(BuildContext context, AppUserProfile? profile) {
    return MvpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Business Profile',
            subtitle: 'Your operational setup',
            icon: Icons.business_center_outlined,
          ),
          _profileRow(
            context,
            icon: Icons.storefront_outlined,
            label: 'Business type',
            value: profile?.businessTypeLabel ?? 'Not set',
          ),
          _profileRow(
            context,
            icon: Icons.apartment_outlined,
            label: 'Business size',
            value: profile?.businessSize.isNotEmpty == true
                ? profile!.businessSize
                : 'Not set',
          ),
          _profileRow(
            context,
            icon: Icons.point_of_sale_outlined,
            label: 'POS status',
            value: profile?.posStatus.isNotEmpty == true
                ? profile!.posStatus
                : 'Not set',
          ),
          _profileRow(
            context,
            icon: Icons.inventory_2_outlined,
            label: 'Inventory mode',
            value: profile?.inventoryManagement.isNotEmpty == true
                ? profile!.inventoryManagement
                : 'Not set',
          ),
          _profileRow(
            context,
            icon: Icons.flag_outlined,
            label: 'Main goal',
            value: profile?.mainGoal.isNotEmpty == true
                ? profile!.mainGoal
                : 'Not set',
          ),
        ],
      ),
    );
  }

  Widget _integrationCard(
    BuildContext context,
    AppUserProfile? profile,
    String posSystem,
    String posMode,
  ) {
    final bool hasPos = profile?.hasPos ?? false;
    return MvpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Integrations',
            subtitle: 'POS and data source configuration',
            icon: Icons.extension_outlined,
          ),
          _profileRow(
            context,
            icon: Icons.hub_outlined,
            label: 'POS system',
            value: posSystem,
          ),
          _profileRow(
            context,
            icon: Icons.upload_file_outlined,
            label: 'Data mode',
            value: posMode,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              StatusBadge(
                label: hasPos ? 'POS ready' : 'Manual mode',
                color: hasPos ? AppPalette.infoBlue : AppPalette.neutral500,
                icon: hasPos
                    ? Icons.link_rounded
                    : Icons.edit_note_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _supplierCard(BuildContext context) {
    return MvpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Supplier Contacts',
            subtitle: 'Quick access for ordering',
            icon: Icons.contact_phone_outlined,
          ),
          _simpleContact(context, 'DairyHub Supplies', '+7 700 123 45 67'),
          _simpleContact(context, 'BeanCraft Roasters', '+7 701 222 66 10'),
          _simpleContact(context, 'PastryLine Distribution', '+7 700 884 10 10'),
        ],
      ),
    );
  }

  Widget _logoutCard(BuildContext context) {
    return MvpCard(
      margin: EdgeInsets.zero,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => context.read<AuthService>().signOut(),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign Out'),
        ),
      ),
    );
  }

  Widget _profileRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: AppPalette.infoBlue),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _simpleContact(BuildContext context, String name, String phone) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          const Icon(Icons.phone_outlined, size: 16, color: AppPalette.infoBlue),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              '$name • $phone',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppPalette.neutral700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaPillRow(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppPalette.surfaceMuted,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFE5EAF1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 14, color: AppPalette.neutral700),
              const SizedBox(width: 4),
              Text(
                text,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppPalette.neutral700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
