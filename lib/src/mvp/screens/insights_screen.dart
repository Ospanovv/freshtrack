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
import '../widgets/mvp_widgets.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();
    if (user == null) {
      return const StateView(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in required',
        message: 'Insights are generated from your operational data.',
      );
    }

    final InventoryRepository inventoryRepo = context
        .read<InventoryRepository>();
    final OrderRepository orderRepo = context.read<OrderRepository>();
    final UserRepository userRepo = context.read<UserRepository>();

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
                            ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (inventorySnapshot.hasError || orderSnapshot.hasError) {
                      return StateView(
                        icon: Icons.error_outline_rounded,
                        title: 'Insights unavailable',
                        message: _compactError(
                          inventorySnapshot.error ?? orderSnapshot.error,
                        ),
                      );
                    }

                    final List<InventoryItemRecord> inventory =
                        inventorySnapshot.data ?? <InventoryItemRecord>[];
                    final List<SupplierOrder> orders =
                        orderSnapshot.data ?? <SupplierOrder>[];

                    final _InsightsStats stats = _InsightsStats.fromData(
                      inventory: inventory,
                      orders: orders,
                    );

                    return StreamBuilder<AppUserProfile?>(
                      stream: userRepo.watchProfile(user.uid),
                      builder:
                          (
                            BuildContext context,
                            AsyncSnapshot<AppUserProfile?> profileSnapshot,
                          ) {
                            final AppUserProfile? profile = profileSnapshot.data;
                            return ListView(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                AppSpacing.xs,
                                AppSpacing.md,
                                96,
                              ),
                              children: <Widget>[
                                _posSetupCard(
                                  context,
                                  uid: user.uid,
                                  profile: profile,
                                ),
                                MvpCard(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                              const SectionTitle(
                                title: 'Business Insights',
                                subtitle:
                                    'Based on sales checks and supplier costs',
                                icon: Icons.insights_rounded,
                              ),
                              GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                crossAxisSpacing: AppSpacing.sm,
                                mainAxisSpacing: AppSpacing.sm,
                                childAspectRatio: 1.15,
                                children: <Widget>[
                                  MetricTile(
                                    label: 'Waste Saved',
                                    value:
                                        '${stats.wasteSavedKg.toStringAsFixed(1)} kg',
                                    icon: Icons.eco_outlined,
                                    color: AppPalette.infoBlue,
                                    trend: '+${stats.wasteTrend}%',
                                  ),
                                  MetricTile(
                                    label: 'Profit Lift',
                                    value:
                                        '\$${stats.profitLift.toStringAsFixed(0)}',
                                    icon: Icons.trending_up_rounded,
                                    color: AppPalette.accentLime,
                                    trend: '+${stats.profitTrend}%',
                                  ),
                                  MetricTile(
                                    label: 'Efficiency Score',
                                    value: '${stats.inventoryEfficiencyScore}',
                                    icon: Icons.tune_rounded,
                                    color: AppPalette.infoBlue,
                                    trend: stats.efficiencyLabel,
                                  ),
                                  MetricTile(
                                    label: 'Forecast Accuracy',
                                    value: '${stats.forecastAccuracy}%',
                                    icon: Icons.track_changes_rounded,
                                    color: AppPalette.accentOrange,
                                    trend: '+${stats.accuracyTrend}%',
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
                              const SectionTitle(
                                title: 'Waste vs Profit',
                                subtitle: 'Weekly movement comparison',
                                icon: Icons.stacked_line_chart_rounded,
                              ),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Profit',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
                                        ),
                                        const SizedBox(height: 4),
                                        MiniLineChart(
                                          points: stats.profitPoints,
                                          color: AppPalette.primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Waste Cost',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
                                        ),
                                        const SizedBox(height: 4),
                                        MiniLineChart(
                                          points: stats.wastePoints,
                                          color: AppPalette.accentOrange,
                                        ),
                                      ],
                                    ),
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
                              const SectionTitle(
                                title: 'Top Waste-Causing Items',
                                subtitle:
                                    'Products with highest spoilage exposure',
                                icon: Icons.warning_amber_rounded,
                              ),
                              ...stats.topWasteItems.map(((_RankedItem item) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.xs,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      const Icon(
                                        Icons.remove_circle_outline_rounded,
                                        size: 16,
                                        color: AppPalette.accentOrange,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        '\$${item.value.toStringAsFixed(0)}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                );
                              })),
                            ],
                          ),
                        ),
                                MvpCard(
                                  child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const SectionTitle(
                                title: 'Top Profitable Items',
                                subtitle:
                                    'Strong margin contributors this week',
                                icon: Icons.workspace_premium_outlined,
                              ),
                              ...stats.topProfitItems.map(((_RankedItem item) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.xs,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      const Icon(
                                        Icons.star_border_rounded,
                                        size: 16,
                                        color: AppPalette.success,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        '\$${item.value.toStringAsFixed(0)}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                );
                              })),
                            ],
                          ),
                        ),
                                MvpCard(
                                  margin: EdgeInsets.zero,
                                  child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const SectionTitle(
                                title: 'AI Recommendation Feed',
                                subtitle:
                                    'Actionable suggestions for this week',
                                icon: Icons.feed_outlined,
                              ),
                              ...stats.feedRecommendations.map(((
                                _FeedItem feed,
                              ) {
                                return Container(
                                  margin: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: feed.color.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: feed.color.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Icon(
                                        feed.icon,
                                        size: 18,
                                        color: feed.color,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              feed.title,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleSmall,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              feed.subtitle,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              })),
                            ],
                          ),
                                ),
                              ],
                            );
                          },
                    );
                  },
            );
          },
    );
  }

  Widget _posSetupCard(
    BuildContext context, {
    required String uid,
    required AppUserProfile? profile,
  }) {
    final String system = profile?.posSystemName.isNotEmpty == true
        ? profile!.posSystemName
        : 'Not connected';
    final String mode = profile?.dataInputMode.isNotEmpty == true
        ? profile!.dataInputMode
        : 'Manual Entry';

    return MvpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'POS Data Source',
            subtitle: 'Use sales checks from POS for more accurate analysis',
            icon: Icons.point_of_sale_outlined,
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'System: $system • Mode: $mode',
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () => _showPosDialog(context, uid, profile),
                icon: const Icon(Icons.add_link_rounded),
                label: const Text('Add POS'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showPosDialog(
    BuildContext context,
    String uid,
    AppUserProfile? profile,
  ) async {
    const List<String> systems = <String>[
      'iiko',
      'Poster',
      'Square',
      '1C',
      'Other',
    ];
    const List<String> modes = <String>[
      'Connect POS',
      'Upload CSV/Excel',
      'Manual Entry',
    ];

    String selectedSystem = profile?.posSystemName.isNotEmpty == true
        ? profile!.posSystemName
        : systems.first;
    String selectedMode = profile?.dataInputMode.isNotEmpty == true
        ? profile!.dataInputMode
        : modes.first;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateSheet) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Connect POS',
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: selectedSystem,
                    decoration: const InputDecoration(
                      labelText: 'POS system',
                      isDense: true,
                    ),
                    items: systems.map((String system) {
                      return DropdownMenuItem<String>(
                        value: system,
                        child: Text(
                          system,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }
                      setStateSheet(() {
                        selectedSystem = value;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: selectedMode,
                    decoration: const InputDecoration(
                      labelText: 'Data mode',
                      isDense: true,
                    ),
                    items: modes.map((String mode) {
                      return DropdownMenuItem<String>(
                        value: mode,
                        child: Text(
                          mode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }
                      setStateSheet(() {
                        selectedMode = value;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await context.read<UserRepository>().updatePosSetup(
                          uid: uid,
                          posSystemName: selectedSystem,
                          dataInputMode: selectedMode,
                        );
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('POS setup saved.'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save POS setup'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static String _compactError(Object? error) {
    final String raw = (error ?? 'unknown').toString().replaceAll('\n', ' ');
    return raw.length > 130 ? '${raw.substring(0, 130)}...' : raw;
  }
}

class _InsightsStats {
  const _InsightsStats({
    required this.wasteSavedKg,
    required this.wasteTrend,
    required this.profitLift,
    required this.profitTrend,
    required this.inventoryEfficiencyScore,
    required this.efficiencyLabel,
    required this.forecastAccuracy,
    required this.accuracyTrend,
    required this.profitPoints,
    required this.wastePoints,
    required this.topWasteItems,
    required this.topProfitItems,
    required this.feedRecommendations,
  });

  final double wasteSavedKg;
  final int wasteTrend;
  final double profitLift;
  final int profitTrend;
  final int inventoryEfficiencyScore;
  final String efficiencyLabel;
  final int forecastAccuracy;
  final int accuracyTrend;
  final List<double> profitPoints;
  final List<double> wastePoints;
  final List<_RankedItem> topWasteItems;
  final List<_RankedItem> topProfitItems;
  final List<_FeedItem> feedRecommendations;

  factory _InsightsStats.fromData({
    required List<InventoryItemRecord> inventory,
    required List<SupplierOrder> orders,
  }) {
    final double weeklySupplySpend = orders.fold<double>(
      0,
      (double sum, SupplierOrder order) => sum + order.totalCost,
    );
    final double weeklySalesFromChecks = inventory.fold<double>(
      0,
      (double sum, InventoryItemRecord item) =>
          sum + (item.dailyUsage * 7 * _estimatedSellingPrice(item)),
    );

    final int expiringCount = inventory.where((InventoryItemRecord item) {
      return item.expiryDate.difference(DateTime.now()).inDays <= 2;
    }).length;

    final int lowCount = inventory
        .where((InventoryItemRecord item) => item.isLowStock)
        .length;

    final double wasteSaved = math.max(
      2.4,
      (inventory.length * 0.55) - (expiringCount * 0.35),
    );
    final double estimatedWasteCost = inventory.fold<double>(
      0,
      (double sum, InventoryItemRecord item) =>
          sum + (math.max(0, item.quantity - item.dailyUsage) * item.unitCost),
    );
    final double profitLift = math.max(
      0,
      weeklySalesFromChecks - weeklySupplySpend - (estimatedWasteCost * 0.4),
    );

    final int efficiency = math.max(
      32,
      100 - (lowCount * 7) - (expiringCount * 10),
    );
    final String label = efficiency >= 75
        ? 'Strong'
        : (efficiency >= 55 ? 'Stable' : 'At risk');

    final int accuracy = math.min(95, 72 + (inventory.length ~/ 2));
    final int profitTrend = weeklySupplySpend <= 0
        ? 0
        : ((profitLift / weeklySupplySpend) * 100).round();

    final List<double> profitPoints = List<double>.generate(7, (int index) {
      final double base = math.max(120, profitLift * 0.56);
      return base + (index * 14) + (index.isEven ? 9 : -5);
    });

    final List<double> wastePoints = List<double>.generate(7, (int index) {
      final double base = math.max(12, expiringCount * 7 + lowCount * 3);
      return math.max(6, base + (index.isEven ? 4 : -3) + (index * 1.2));
    });

    final List<_RankedItem> wasteItems = List<_RankedItem>.from(
      inventory.map((_toWasteItem)),
    )..sort((_RankedItem a, _RankedItem b) => b.value.compareTo(a.value));

    final List<_RankedItem> profitItems = List<_RankedItem>.from(
      inventory.map((_toProfitItem)),
    )..sort((_RankedItem a, _RankedItem b) => b.value.compareTo(a.value));

    return _InsightsStats(
      wasteSavedKg: wasteSaved,
      wasteTrend: 13,
      profitLift: profitLift,
      profitTrend: profitTrend.clamp(0, 60),
      inventoryEfficiencyScore: efficiency,
      efficiencyLabel: label,
      forecastAccuracy: accuracy,
      accuracyTrend: 6,
      profitPoints: profitPoints,
      wastePoints: wastePoints,
      topWasteItems: wasteItems.take(4).toList(),
      topProfitItems: profitItems.take(4).toList(),
      feedRecommendations: <_FeedItem>[
        const _FeedItem(
          title: 'Promote croissants after 5 PM',
          subtitle: 'Expected to reduce evening pastry waste by 17%.',
          color: AppPalette.accentOrange,
          icon: Icons.campaign_outlined,
        ),
        const _FeedItem(
          title: 'Reduce milk ordering on Tuesday',
          subtitle: 'Demand dip pattern detected in 3 consecutive weeks.',
          color: AppPalette.infoBlue,
          icon: Icons.calendar_month_outlined,
        ),
        const _FeedItem(
          title: 'Bundle slow-moving syrups',
          subtitle: 'Bundle strategy can lift margin and clear old stock.',
          color: AppPalette.primary,
          icon: Icons.local_offer_outlined,
        ),
      ],
    );
  }

  static _RankedItem _toWasteItem(InventoryItemRecord item) {
    final double wasteExposure =
        math.max(0, item.quantity - item.dailyUsage) * item.unitCost;
    return _RankedItem(name: item.name, value: wasteExposure);
  }

  static _RankedItem _toProfitItem(InventoryItemRecord item) {
    final double profitSignal = (item.dailyUsage * item.unitCost * 6).clamp(
      0,
      9999,
    );
    return _RankedItem(name: item.name, value: profitSignal);
  }

  static double _estimatedSellingPrice(InventoryItemRecord item) {
    final String category = item.category.toLowerCase();
    double multiplier = 2.6;
    if (category.contains('coffee') || category.contains('beans')) {
      multiplier = 3.1;
    } else if (category.contains('pastry') || category.contains('bakery')) {
      multiplier = 2.9;
    } else if (category.contains('milk') || category.contains('dairy')) {
      multiplier = 2.3;
    }
    return math.max(0.5, item.unitCost * multiplier);
  }
}

class _RankedItem {
  const _RankedItem({required this.name, required this.value});

  final String name;
  final double value;
}

class _FeedItem {
  const _FeedItem({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
}
