import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../models/app_user_profile.dart';
import '../models/inventory_item_record.dart';
import '../models/supplier_order.dart';
import '../repositories/inventory_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/user_repository.dart';
import '../services/ai_copilot_service.dart';
import '../widgets/mvp_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigateToTab});

  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();
    if (user == null) {
      return const StateView(
        icon: Icons.lock_outline_rounded,
        title: 'Session missing',
        message: 'Please sign in again to access your dashboard.',
      );
    }

    final InventoryRepository inventoryRepo = context
        .read<InventoryRepository>();
    final OrderRepository orderRepo = context.read<OrderRepository>();
    final UserRepository userRepo = context.read<UserRepository>();

    return StreamBuilder<AppUserProfile?>(
      stream: userRepo.watchProfile(user.uid),
      builder: (BuildContext context, AsyncSnapshot<AppUserProfile?> profileSnapshot) {
        final AppUserProfile? profile = profileSnapshot.data;

        return StreamBuilder<List<InventoryItemRecord>>(
          stream: inventoryRepo.watchInventory(user.uid),
          builder:
              (
                BuildContext context,
                AsyncSnapshot<List<InventoryItemRecord>> inventorySnapshot,
              ) {
                return StreamBuilder<List<SupplierOrder>>(
                  stream: orderRepo.watchOrders(user.uid),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<SupplierOrder>> orderSnapshot,
                      ) {
                        if (inventorySnapshot.connectionState ==
                                ConnectionState.waiting ||
                            orderSnapshot.connectionState ==
                                ConnectionState.waiting ||
                            profileSnapshot.connectionState ==
                                ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (inventorySnapshot.hasError ||
                            orderSnapshot.hasError ||
                            profileSnapshot.hasError) {
                          return StateView(
                            icon: Icons.error_outline_rounded,
                            title: 'Unable to load dashboard',
                            message: _compactError(
                              inventorySnapshot.error ??
                                  orderSnapshot.error ??
                                  profileSnapshot.error,
                            ),
                          );
                        }

                        final List<InventoryItemRecord> inventory =
                            inventorySnapshot.data ?? <InventoryItemRecord>[];
                        final List<SupplierOrder> orders =
                            orderSnapshot.data ?? <SupplierOrder>[];

                        final _DashboardStats stats = _DashboardStats.fromData(
                          inventory: inventory,
                          orders: orders,
                        );

                        final CopilotDigest digest =
                            AiCopilotService.buildDigest(
                              profile: profile,
                              inventory: inventory,
                              orders: orders,
                            );

                        final List<_AiCardData> aiCards = digest.actions
                            .take(4)
                            .map(
                              (CopilotAction action) => _AiCardData(
                                title: action.title,
                                detail: action.detail,
                                priority: _priorityLabel(action.priority),
                                color: _priorityColor(action.priority),
                                icon: action.icon,
                              ),
                            )
                            .toList();
                        final List<_AlertData> alerts = _buildAlerts(inventory);

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.xs,
                            AppSpacing.md,
                            104,
                          ),
                          children: <Widget>[
                            _heroHeader(context, user, profile, stats),
                            const WorkflowGuideCard(
                              title: 'How to use this dashboard',
                              subtitle:
                                  'Simple daily flow for owners and managers',
                              steps: <WorkflowGuideStep>[
                                WorkflowGuideStep(
                                  icon: Icons.warning_amber_rounded,
                                  text:
                                      'Check Alerts and fix critical/expiring stock first.',
                                ),
                                WorkflowGuideStep(
                                  icon: Icons.auto_graph_rounded,
                                  text:
                                      'Open AI Assistant and review demand actions.',
                                ),
                                WorkflowGuideStep(
                                  icon: Icons.chat_rounded,
                                  text:
                                      'Create order draft and send to supplier via WhatsApp.',
                                ),
                              ],
                            ),
                            if (!stats.hasInventory)
                              MvpCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const SectionTitle(
                                      title: 'Start Here',
                                      subtitle:
                                          'Add real inventory data to unlock meaningful AI insights',
                                      icon: Icons.flag_outlined,
                                    ),
                                    Text(
                                      'No live records yet. First add your products and quantities, then generate forecast.',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => onNavigateToTab(1),
                                        icon: const Icon(
                                          Icons.add_box_outlined,
                                        ),
                                        label: const Text(
                                          'Add First Inventory Item',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            MvpCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SectionTitle(
                                    title: 'Today Overview',
                                    subtitle:
                                        'Live operational KPIs for ${profile?.businessTypeLabel ?? 'your business'}',
                                    icon: Icons.grid_view_rounded,
                                  ),
                                  GridView.count(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    crossAxisCount: 2,
                                    mainAxisSpacing: AppSpacing.sm,
                                    crossAxisSpacing: AppSpacing.sm,
                                    childAspectRatio: 1.12,
                                    children: <Widget>[
                                      MetricTile(
                                        label: 'Today Sales',
                                        value:
                                            '\$${stats.todaySales.toStringAsFixed(0)}',
                                        icon: Icons.payments_outlined,
                                        color: AppPalette.accentLime,
                                        trend: '+${stats.salesTrend}%',
                                      ),
                                      MetricTile(
                                        label: 'Waste Risk',
                                        value: '${stats.wasteRisk}%',
                                        icon: Icons.delete_sweep_outlined,
                                        color: stats.wasteRisk > 35
                                            ? AppPalette.criticalRed
                                            : AppPalette.accentOrange,
                                        trend: stats.wasteRisk > 35
                                            ? 'High'
                                            : 'Moderate',
                                      ),
                                      MetricTile(
                                        label: 'Tomorrow Forecast',
                                        value:
                                            '${stats.tomorrowDemand.toStringAsFixed(0)} units',
                                        icon: Icons.auto_graph_rounded,
                                        color: AppPalette.infoBlue,
                                        trend: '+${stats.forecastTrend}%',
                                      ),
                                      MetricTile(
                                        label: 'Profit Impact',
                                        value:
                                            '\$${stats.profitImpact.toStringAsFixed(0)}',
                                        icon: Icons.trending_up_rounded,
                                        color: AppPalette.primary,
                                        trend: '+${stats.profitTrend}%',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            MvpCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SectionTitle(
                                    title: 'AI Recommendations',
                                    subtitle:
                                        'FreshTrack copilot actions for today',
                                    icon: Icons.auto_awesome_rounded,
                                    trailing: StatusBadge(
                                      label: '${aiCards.length} suggestions',
                                      color: AppPalette.infoBlue,
                                    ),
                                  ),
                                  ...aiCards.map((_AiCardData card) {
                                    return Container(
                                      margin: const EdgeInsets.only(
                                        bottom: AppSpacing.sm,
                                      ),
                                      padding: const EdgeInsets.all(
                                        AppSpacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: card.color.withValues(
                                          alpha: 0.08,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: card.color.withValues(
                                            alpha: 0.2,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: card.color.withValues(
                                                alpha: 0.16,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                            child: Icon(
                                              card.icon,
                                              size: 16,
                                              color: card.color,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  card.title,
                                                  style: Theme.of(
                                                    context,
                                                  ).textTheme.titleSmall,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  card.detail,
                                                  style: Theme.of(
                                                    context,
                                                  ).textTheme.bodySmall,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          StatusBadge(
                                            label: card.priority,
                                            color: card.color,
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            MvpCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const SectionTitle(
                                    title: 'Alerts',
                                    subtitle:
                                        'Low stock, expiring and critical items',
                                    icon: Icons.notifications_active_outlined,
                                  ),
                                  if (alerts.isEmpty)
                                    Text(
                                      'No critical alerts. Inventory is in healthy range.',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  else
                                    ...alerts.map((_AlertData alert) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.xs,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Icon(
                                              alert.icon,
                                              size: 16,
                                              color: alert.color,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            Expanded(
                                              child: Text(
                                                alert.message,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color:
                                                          AppPalette.neutral700,
                                                    ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                ],
                              ),
                            ),
                            MvpCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const SectionTitle(
                                    title: 'Performance Signals',
                                    subtitle:
                                        'Sales trend and top reorder pressure',
                                    icon: Icons.analytics_outlined,
                                  ),
                                  MiniLineChart(
                                    points: stats.salesTrendPoints,
                                    color: AppPalette.infoBlue,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  MiniBarChart(
                                    values: stats.topItemPressureValues,
                                    labels: stats.topItemPressureLabels,
                                    color: AppPalette.primary,
                                  ),
                                ],
                              ),
                            ),
                            MvpCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const SectionTitle(
                                    title: 'Quick Actions',
                                    subtitle: 'Core workflow shortcuts',
                                    icon: Icons.flash_on_outlined,
                                  ),
                                  GridView.count(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    crossAxisCount: 2,
                                    mainAxisSpacing: AppSpacing.sm,
                                    crossAxisSpacing: AppSpacing.sm,
                                    childAspectRatio: 1.45,
                                    children: <Widget>[
                                      ActionGridButton(
                                        label: 'Add Inventory',
                                        icon: Icons.add_box_outlined,
                                        onTap: () => onNavigateToTab(1),
                                      ),
                                      ActionGridButton(
                                        label: 'Generate Order',
                                        icon: Icons.receipt_long_rounded,
                                        onTap: () => onNavigateToTab(3),
                                        color: AppPalette.infoBlue,
                                      ),
                                      ActionGridButton(
                                        label: 'AI Assistant',
                                        icon: Icons.auto_awesome_rounded,
                                        onTap: () => onNavigateToTab(2),
                                        color: AppPalette.primaryDark,
                                      ),
                                      ActionGridButton(
                                        label: 'Contact Supplier',
                                        icon: Icons.chat_outlined,
                                        onTap: () => onNavigateToTab(3),
                                        color: AppPalette.whatsapp,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            _workflowChecklist(context, stats),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _todayVsTomorrow(context, stats),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(child: _healthScore(context, stats)),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _whatChangedCard(context, stats),
                          ],
                        );
                      },
                );
              },
        );
      },
    );
  }

  Widget _heroHeader(
    BuildContext context,
    User user,
    AppUserProfile? profile,
    _DashboardStats stats,
  ) {
    final String firstName =
        user.displayName?.trim().split(' ').first ?? 'Owner';

    return MvpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Good morning, $firstName',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusBadge(
                label: 'AI Active',
                color: AppPalette.infoBlue,
                icon: Icons.auto_awesome_rounded,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${profile?.businessTypeLabel ?? 'Cafe'} workspace • ${stats.lowStockCount} low-stock alerts • Updated 2 min ago',
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    _heroPill(
                      context,
                      icon: Icons.storefront_outlined,
                      text: '${stats.todayDemand} cups today',
                    ),
                    _heroPill(
                      context,
                      icon: Icons.warning_amber_rounded,
                      text: '${stats.expiringSoonCount} expiring soon',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: () => onNavigateToTab(2),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: const Text('AI Assistant'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroPill(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    return Container(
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
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: AppPalette.neutral700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _todayVsTomorrow(BuildContext context, _DashboardStats stats) {
    return MvpCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Today vs Tomorrow',
            icon: Icons.compare_arrows_rounded,
          ),
          _comparisonRow(
            context,
            'Demand',
            '${stats.todayDemand} cups',
            '${stats.tomorrowDemand.toStringAsFixed(0)} cups',
          ),
          _comparisonRow(
            context,
            'Waste risk',
            '${stats.todayWasteRisk}%',
            '${stats.wasteRisk}%',
          ),
          _comparisonRow(
            context,
            'Orders',
            '${stats.todayOrders}',
            '${stats.tomorrowOrders}',
          ),
        ],
      ),
    );
  }

  Widget _workflowChecklist(BuildContext context, _DashboardStats stats) {
    return MvpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'What To Do Next',
            subtitle: 'Daily checklist to keep operations under control',
            icon: Icons.checklist_rounded,
          ),
          _checkItem(
            context,
            done: stats.hasInventory,
            text: '1) Add inventory records (milk, beans, pastries, packaging)',
          ),
          _checkItem(
            context,
            done: stats.hasForecastReady,
            text: '2) Review AI demand and reorder recommendations',
          ),
          _checkItem(
            context,
            done: stats.hasOrderDraft,
            text: '3) Create and review supplier order draft',
          ),
          _checkItem(
            context,
            done: stats.hasOrderSent,
            text: '4) Move order status to Sent/Confirmed',
          ),
        ],
      ),
    );
  }

  Widget _healthScore(BuildContext context, _DashboardStats stats) {
    final Color scoreColor = stats.inventoryHealthScore >= 75
        ? AppPalette.success
        : (stats.inventoryHealthScore >= 55
              ? AppPalette.accentOrange
              : AppPalette.criticalRed);

    return MvpCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Inventory Health',
            icon: Icons.favorite_border_rounded,
          ),
          Text(
            '${stats.inventoryHealthScore}',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: scoreColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            stats.healthLabel,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(
            minHeight: 8,
            borderRadius: BorderRadius.circular(99),
            value: (stats.inventoryHealthScore / 100).clamp(0, 1),
            color: scoreColor,
            backgroundColor: scoreColor.withValues(alpha: 0.16),
          ),
        ],
      ),
    );
  }

  Widget _whatChangedCard(BuildContext context, _DashboardStats stats) {
    return MvpCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'What Changed Today',
            subtitle: 'Operational deltas vs yesterday',
            icon: Icons.change_circle_outlined,
          ),
          _changeRow(
            context,
            icon: Icons.arrow_downward_rounded,
            color: AppPalette.accentOrange,
            text:
                '${stats.expiringSoonCount} items moved to expiring-soon bucket.',
          ),
          _changeRow(
            context,
            icon: Icons.arrow_upward_rounded,
            color: AppPalette.infoBlue,
            text:
                'Forecast confidence improved to ${stats.forecastConfidence}%.',
          ),
          _changeRow(
            context,
            icon: Icons.local_offer_outlined,
            color: AppPalette.primary,
            text: 'AI suggests promoting iced latte after 3 PM today.',
          ),
        ],
      ),
    );
  }

  Widget _comparisonRow(
    BuildContext context,
    String label,
    String left,
    String right,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              left,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              right,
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

  Widget _changeRow(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkItem(
    BuildContext context, {
    required bool done,
    required String text,
  }) {
    final Color color = done ? AppPalette.success : AppPalette.neutral500;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 17,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: done ? AppPalette.neutral700 : AppPalette.neutral500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  List<_AlertData> _buildAlerts(List<InventoryItemRecord> inventory) {
    final DateTime now = DateTime.now();
    final List<_AlertData> alerts = <_AlertData>[];

    final Iterable<InventoryItemRecord> criticalItems = inventory
        .where((InventoryItemRecord item) => item.quantity <= 1)
        .take(2);
    for (final InventoryItemRecord item in criticalItems) {
      alerts.add(
        _AlertData(
          message:
              '${item.name} is critical (${item.quantity.toStringAsFixed(1)} ${item.unit} left).',
          color: AppPalette.criticalRed,
          icon: Icons.error_outline_rounded,
        ),
      );
    }

    final Iterable<InventoryItemRecord> expiring = inventory
        .where(
          (InventoryItemRecord item) =>
              item.expiryDate.difference(now).inDays <= 2,
        )
        .take(2);
    for (final InventoryItemRecord item in expiring) {
      final int daysLeft = item.expiryDate.difference(now).inDays;
      alerts.add(
        _AlertData(
          message:
              '${item.name} expires in ${daysLeft <= 0 ? '0' : daysLeft} day(s).',
          color: AppPalette.accentOrange,
          icon: Icons.schedule_rounded,
        ),
      );
    }

    if (alerts.isEmpty && inventory.isNotEmpty) {
      alerts.add(
        const _AlertData(
          message: 'Inventory levels are stable. No urgent action needed.',
          color: AppPalette.success,
          icon: Icons.check_circle_outline_rounded,
        ),
      );
    }

    return alerts;
  }

  Color _priorityColor(CopilotPriority priority) {
    switch (priority) {
      case CopilotPriority.critical:
        return AppPalette.criticalRed;
      case CopilotPriority.warning:
        return AppPalette.accentOrange;
      case CopilotPriority.info:
        return AppPalette.infoBlue;
      case CopilotPriority.success:
        return AppPalette.success;
    }
  }

  String _priorityLabel(CopilotPriority priority) {
    switch (priority) {
      case CopilotPriority.critical:
        return 'High';
      case CopilotPriority.warning:
        return 'Medium';
      case CopilotPriority.info:
        return 'Info';
      case CopilotPriority.success:
        return 'Positive';
    }
  }

  static String _compactError(Object? error) {
    final String raw = (error ?? 'unknown error').toString().replaceAll(
      '\n',
      ' ',
    );
    return raw.length > 140
        ? 'Could not load dashboard. ${raw.substring(0, 140)}...'
        : 'Could not load dashboard. $raw';
  }
}

class _DashboardStats {
  const _DashboardStats({
    required this.todaySales,
    required this.salesTrend,
    required this.wasteRisk,
    required this.todayWasteRisk,
    required this.tomorrowDemand,
    required this.todayDemand,
    required this.forecastTrend,
    required this.profitImpact,
    required this.profitTrend,
    required this.lowStockCount,
    required this.expiringSoonCount,
    required this.inventoryHealthScore,
    required this.healthLabel,
    required this.todayOrders,
    required this.tomorrowOrders,
    required this.forecastConfidence,
    required this.salesTrendPoints,
    required this.topItemPressureValues,
    required this.topItemPressureLabels,
    required this.hasInventory,
    required this.hasForecastReady,
    required this.hasOrderDraft,
    required this.hasOrderSent,
  });

  final double todaySales;
  final int salesTrend;
  final int wasteRisk;
  final int todayWasteRisk;
  final double tomorrowDemand;
  final int todayDemand;
  final int forecastTrend;
  final double profitImpact;
  final int profitTrend;
  final int lowStockCount;
  final int expiringSoonCount;
  final int inventoryHealthScore;
  final String healthLabel;
  final int todayOrders;
  final int tomorrowOrders;
  final int forecastConfidence;
  final List<double> salesTrendPoints;
  final List<double> topItemPressureValues;
  final List<String> topItemPressureLabels;
  final bool hasInventory;
  final bool hasForecastReady;
  final bool hasOrderDraft;
  final bool hasOrderSent;

  factory _DashboardStats.fromData({
    required List<InventoryItemRecord> inventory,
    required List<SupplierOrder> orders,
  }) {
    if (inventory.isEmpty && orders.isEmpty) {
      return const _DashboardStats(
        todaySales: 0,
        salesTrend: 0,
        wasteRisk: 0,
        todayWasteRisk: 0,
        tomorrowDemand: 0,
        todayDemand: 0,
        forecastTrend: 0,
        profitImpact: 0,
        profitTrend: 0,
        lowStockCount: 0,
        expiringSoonCount: 0,
        inventoryHealthScore: 0,
        healthLabel: 'Add inventory to start live analytics',
        todayOrders: 0,
        tomorrowOrders: 0,
        forecastConfidence: 0,
        salesTrendPoints: <double>[0, 0, 0, 0, 0, 0, 0],
        topItemPressureValues: <double>[0, 0, 0, 0],
        topItemPressureLabels: <String>['N/A', 'N/A', 'N/A', 'N/A'],
        hasInventory: false,
        hasForecastReady: false,
        hasOrderDraft: false,
        hasOrderSent: false,
      );
    }

    final DateTime now = DateTime.now();
    final int lowStock = inventory
        .where((InventoryItemRecord item) => item.isLowStock)
        .length;
    final int expiring = inventory
        .where(
          (InventoryItemRecord item) =>
              item.expiryDate.difference(now).inDays <= 2,
        )
        .length;

    final double orderBase = orders.fold<double>(
      0,
      (double sum, SupplierOrder order) => sum + order.totalCost,
    );

    final double usage = inventory.fold<double>(
      0,
      (double sum, InventoryItemRecord item) => sum + item.dailyUsage,
    );

    final double sales = math.max(280, (orderBase * 1.55) + (usage * 18) + 220);
    final double tomorrowDemand = math.max(
      40,
      usage * 4.2 + (lowStock * 3.0) + 30,
    );
    final double profitImpact = math.max(75, sales * 0.19 - (expiring * 12));

    final int wasteRisk = math.min(
      92,
      math.max(8, (lowStock * 9) + (expiring * 12) + 10),
    );
    final int inventoryHealth = math.max(
      22,
      100 - (lowStock * 11) - (expiring * 13),
    );

    final String healthLabel = inventoryHealth >= 75
        ? 'Healthy and balanced'
        : (inventoryHealth >= 55
              ? 'Moderate risk pockets'
              : 'Needs immediate attention');

    final List<double> salesTrendPoints = List<double>.generate(7, (int index) {
      final double base = sales * 0.65;
      return base + (index * 22) + (index.isEven ? 15 : -10);
    });

    final List<InventoryItemRecord> pressureItems =
        List<InventoryItemRecord>.from(inventory)
          ..sort((InventoryItemRecord a, InventoryItemRecord b) {
            final double pressureA =
                (a.lowStockThreshold + (a.dailyUsage * 2)) - a.quantity;
            final double pressureB =
                (b.lowStockThreshold + (b.dailyUsage * 2)) - b.quantity;
            return pressureB.compareTo(pressureA);
          });

    final List<InventoryItemRecord> top = pressureItems.take(4).toList();
    final List<double> topValues = top
        .map(
          (InventoryItemRecord item) => math
              .max(
                1.0,
                (item.lowStockThreshold + item.dailyUsage) - item.quantity,
              )
              .toDouble(),
        )
        .toList();
    final List<String> topLabels = top
        .map(
          (InventoryItemRecord item) =>
              item.name.length > 5 ? item.name.substring(0, 5) : item.name,
        )
        .toList();

    while (topValues.length < 4) {
      topValues.add(1);
      topLabels.add('N/A');
    }

    return _DashboardStats(
      todaySales: sales,
      salesTrend: 11,
      wasteRisk: wasteRisk,
      todayWasteRisk: math.max(5, wasteRisk - 4),
      tomorrowDemand: tomorrowDemand,
      todayDemand: math.max(34, (tomorrowDemand - 7).round()),
      forecastTrend: 14,
      profitImpact: profitImpact,
      profitTrend: 9,
      lowStockCount: lowStock,
      expiringSoonCount: expiring,
      inventoryHealthScore: inventoryHealth,
      healthLabel: healthLabel,
      todayOrders: orders.where((SupplierOrder order) {
        final DateTime created = order.createdAt;
        return created.year == now.year &&
            created.month == now.month &&
            created.day == now.day;
      }).length,
      tomorrowOrders: math.max(1, (lowStock / 2).ceil()),
      forecastConfidence: math.min(96, 68 + (inventory.length ~/ 2)),
      salesTrendPoints: salesTrendPoints,
      topItemPressureValues: topValues,
      topItemPressureLabels: topLabels,
      hasInventory: inventory.isNotEmpty,
      hasForecastReady:
          inventory
              .where((InventoryItemRecord item) => item.isLowStock)
              .isNotEmpty ||
          inventory.length >= 3,
      hasOrderDraft: orders.any(
        (SupplierOrder order) => order.status == 'Draft',
      ),
      hasOrderSent: orders.any(
        (SupplierOrder order) =>
            order.status == 'Sent' ||
            order.status == 'Confirmed' ||
            order.status == 'Delivered',
      ),
    );
  }
}

class _AiCardData {
  const _AiCardData({
    required this.title,
    required this.detail,
    required this.priority,
    required this.color,
    required this.icon,
  });

  final String title;
  final String detail;
  final String priority;
  final Color color;
  final IconData icon;
}

class _AlertData {
  const _AlertData({
    required this.message,
    required this.color,
    required this.icon,
  });

  final String message;
  final Color color;
  final IconData icon;
}
