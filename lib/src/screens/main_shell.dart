import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'alerts_screen.dart';
import 'dashboard_screen.dart';
import 'forecast_screen.dart';
import 'insights_screen.dart';
import 'inventory_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  UserRole _role = UserRole.owner;

  static const List<String> _titles = <String>[
    'Operations Dashboard',
    'Inventory Control',
    'Demand Forecast',
    'Smart Orders',
    'Business Insights',
  ];

  void _openAlerts() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AlertsScreen()));
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          currentRole: _role,
          onRoleChanged: (UserRole role) {
            setState(() {
              _role = role;
            });
          },
          onLogout: widget.onLogout,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      DashboardScreen(
        role: _role,
        onRoleChanged: (UserRole role) {
          setState(() {
            _role = role;
          });
        },
        onNavigateToTab: (int index) {
          setState(() {
            _tabIndex = index;
          });
        },
      ),
      const InventoryScreen(),
      const ForecastScreen(),
      const OrdersScreen(),
      const InsightsScreen(),
    ];

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.page),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          titleSpacing: AppSpacing.md,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _titles[_tabIndex],
                style: Theme.of(context).textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                'FreshTrack AI  |  Luna Brew Cafe',
                style: Theme.of(context).textTheme.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: <Widget>[
            IconButton.filledTonal(
              onPressed: _openAlerts,
              icon: const Icon(Icons.notifications_none_rounded),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppPalette.infoBlue,
              ),
              tooltip: 'Alerts',
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              onPressed: _openProfile,
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppPalette.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: AppPalette.primaryDark,
                ),
              ),
              tooltip: 'Profile',
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: SafeArea(
          child: IndexedStack(index: _tabIndex, children: pages),
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8EC)),
            boxShadow: AppShadows.glow,
          ),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            selectedIndex: _tabIndex,
            indicatorColor: AppPalette.primary.withValues(alpha: 0.16),
            onDestinationSelected: (int value) {
              setState(() {
                _tabIndex = value;
              });
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.space_dashboard_outlined),
                selectedIcon: Icon(Icons.space_dashboard_rounded),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded),
                label: 'Inventory',
              ),
              NavigationDestination(
                icon: Icon(Icons.multiline_chart_rounded),
                selectedIcon: Icon(Icons.show_chart_rounded),
                label: 'Forecast',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics_rounded),
                label: 'Insights',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
