import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'ai_assistant_screen.dart';
import 'dashboard_screen.dart';
import 'insights_screen.dart';
import 'inventory_list_screen.dart';
import 'orders_list_screen.dart';
import 'profile_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'Home',
    'Inventory',
    'AI Assistant',
    'Orders',
    'Analysis',
  ];

  static const List<String> _subtitles = <String>[
    'FreshTrack workspace',
    'Simple stock control',
    'Chat-based guidance',
    'Supplier orders',
    'Business insights',
  ];

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      DashboardScreen(onNavigateToTab: _setTab),
      const InventoryListScreen(),
      AiAssistantScreen(onNavigateToTab: _setTab),
      const OrdersListScreen(),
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
              Text(_titles[_index], maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                _subtitles[_index],
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: IconButton.filledTonal(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline_rounded),
              ),
            ),
          ],
        ),
        body: SafeArea(child: IndexedStack(index: _index, children: pages)),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFE5EAF1)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x220E121A),
                blurRadius: 30,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: List<Widget>.generate(_navItems.length, (int idx) {
                final _NavItem item = _navItems[idx];
                final bool selected = idx == _index;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _setTab(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppPalette.primary.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              selected ? item.selectedIcon : item.icon,
                              size: 20,
                              color: selected
                                  ? AppPalette.primary
                                  : AppPalette.neutral500,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.label,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: selected
                                        ? AppPalette.primary
                                        : AppPalette.neutral500,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  void _setTab(int value) {
    setState(() {
      _index = value;
    });
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<_NavItem> _navItems = <_NavItem>[
  _NavItem(
    label: 'Home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  _NavItem(
    label: 'Inventory',
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_rounded,
  ),
  _NavItem(
    label: 'AI',
    icon: Icons.chat_bubble_outline_rounded,
    selectedIcon: Icons.chat_rounded,
  ),
  _NavItem(
    label: 'Orders',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
  ),
  _NavItem(
    label: 'Analysis',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights_rounded,
  ),
];
