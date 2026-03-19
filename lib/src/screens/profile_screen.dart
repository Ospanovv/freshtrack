import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'suppliers_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.currentRole,
    required this.onRoleChanged,
    required this.onLogout,
  });

  final UserRole currentRole;
  final ValueChanged<UserRole> onRoleChanged;
  final VoidCallback onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserRole _selectedRole;
  bool _notificationsEnabled = true;
  bool _manualInputEnabled = true;
  bool _darkThemePlaceholder = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.currentRole;
  }

  void _openSuppliers() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SuppliersScreen()));
  }

  void _logout() {
    Navigator.of(context).pop();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final CafeProfile profile = MockData.cafeProfile;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeading(
                  title: 'Cafe Profile',
                  subtitle: 'Operational identity and preferences',
                ),
                _detailRow(context, 'Cafe', profile.name),
                _detailRow(context, 'Location', profile.location),
                _detailRow(context, 'Business Type', profile.businessType),
                _detailRow(
                  context,
                  'Preferred Order Time',
                  profile.preferredOrderTime,
                ),
              ],
            ),
          ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeading(
                  title: 'Role-Based View',
                  subtitle: 'Switch between owner and manager workflow',
                ),
                SegmentedButton<UserRole>(
                  selected: <UserRole>{_selectedRole},
                  showSelectedIcon: false,
                  onSelectionChanged: (Set<UserRole> selection) {
                    final UserRole role = selection.first;
                    setState(() {
                      _selectedRole = role;
                    });
                    widget.onRoleChanged(role);
                  },
                  segments: const <ButtonSegment<UserRole>>[
                    ButtonSegment<UserRole>(
                      value: UserRole.owner,
                      label: Text('Owner'),
                    ),
                    ButtonSegment<UserRole>(
                      value: UserRole.manager,
                      label: Text('Manager'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeading(
                  title: 'Integrations',
                  subtitle: 'Connected systems and communication channels',
                ),
                _integrationTile(
                  context,
                  title: 'POS Integration Status',
                  connected: profile.posConnected,
                  detail: profile.posConnected
                      ? 'Connected to local POS feed'
                      : 'Not connected yet',
                ),
                const SizedBox(height: AppSpacing.sm),
                _integrationTile(
                  context,
                  title: 'WhatsApp Integration Status',
                  connected: profile.whatsAppConnected,
                  detail: profile.whatsAppConnected
                      ? 'Message template automation enabled'
                      : 'Pending setup',
                ),
                const SizedBox(height: AppSpacing.sm),
                _integrationTile(
                  context,
                  title: 'CSV Upload Placeholder',
                  connected: true,
                  detail: 'Manual CSV import available for non-POS cafes',
                ),
              ],
            ),
          ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeading(
                  title: 'Supplier Contacts',
                  subtitle: 'Manage supplier directory and communication',
                ),
                ElevatedButton.icon(
                  onPressed: _openSuppliers,
                  icon: const Icon(Icons.group_outlined),
                  label: const Text('Open Supplier Management'),
                ),
              ],
            ),
          ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeading(
                  title: 'Preferences',
                  subtitle: 'Theme, notifications, and manual fallback mode',
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _notificationsEnabled,
                  onChanged: (bool value) {
                    setState(() {
                      _notificationsEnabled = value;
                    });
                  },
                  title: const Text('Notifications'),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _manualInputEnabled,
                  onChanged: (bool value) {
                    setState(() {
                      _manualInputEnabled = value;
                    });
                  },
                  title: const Text('Manual input mode'),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _darkThemePlaceholder,
                  onChanged: (bool value) {
                    setState(() {
                      _darkThemePlaceholder = value;
                    });
                  },
                  title: const Text('Theme preference placeholder'),
                  subtitle: const Text('Light theme currently active'),
                ),
              ],
            ),
          ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeading(
                  title: 'Multi-Branch Placeholder',
                  subtitle: 'Scalable support for growing cafe networks',
                ),
                Text(
                  'Active branches: ${profile.branches}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Cross-branch stock balancing module: Coming soon',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _integrationTile(
    BuildContext context, {
    required String title,
    required bool connected,
    required String detail,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFF8FBFC),
        border: Border.all(color: const Color(0xFFE4ECEF)),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            connected
                ? Icons.check_circle_rounded
                : Icons.error_outline_rounded,
            color: connected ? AppPalette.success : AppPalette.critical,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          AppTag(text: connected ? 'Connected' : 'Pending'),
        ],
      ),
    );
  }
}
