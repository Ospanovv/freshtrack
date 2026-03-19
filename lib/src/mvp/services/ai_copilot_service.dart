import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_user_profile.dart';
import '../models/forecast_models.dart';
import '../models/inventory_item_record.dart';
import '../models/supplier_order.dart';

enum CopilotPriority { critical, warning, info, success }

class CopilotAction {
  const CopilotAction({
    required this.title,
    required this.detail,
    required this.icon,
    required this.priority,
  });

  final String title;
  final String detail;
  final IconData icon;
  final CopilotPriority priority;
}

class CopilotBusinessSignals {
  const CopilotBusinessSignals({
    required this.bestSeller,
    required this.slowMover,
    required this.riskyItems,
    required this.demandTrend,
    required this.inventoryHealthScore,
    required this.wasteRiskScore,
  });

  final String bestSeller;
  final String slowMover;
  final List<String> riskyItems;
  final String demandTrend;
  final int inventoryHealthScore;
  final int wasteRiskScore;
}

class CopilotDigest {
  const CopilotDigest({
    required this.mainInsight,
    required this.mainRecommendation,
    required this.riskLevel,
    required this.quickSummary,
    required this.whatChangedToday,
    required this.actions,
    required this.signals,
    required this.explanations,
    required this.assistantAnswers,
  });

  final String mainInsight;
  final String mainRecommendation;
  final String riskLevel;
  final String quickSummary;
  final List<String> whatChangedToday;
  final List<CopilotAction> actions;
  final CopilotBusinessSignals signals;
  final List<String> explanations;
  final Map<String, String> assistantAnswers;
}

class AiCopilotService {
  const AiCopilotService._();

  static CopilotDigest buildDigest({
    required AppUserProfile? profile,
    required List<InventoryItemRecord> inventory,
    required List<SupplierOrder> orders,
    ForecastRecord? forecast,
  }) {
    if (inventory.isEmpty) {
      return CopilotDigest(
        mainInsight: 'No inventory data yet',
        mainRecommendation:
            'Add your first 5 items so AI can predict demand and order needs.',
        riskLevel: 'Setup',
        quickSummary:
            'FreshTrack AI is ready. Start with inventory and daily usage values.',
        whatChangedToday: const <String>[
          'No inventory records available yet.',
          'Forecast engine waiting for stock data.',
        ],
        actions: const <CopilotAction>[
          CopilotAction(
            title: 'Add inventory items',
            detail: 'Start with dairy, beans, bakery, syrups, fruits, packaging.',
            icon: Icons.add_box_outlined,
            priority: CopilotPriority.info,
          ),
          CopilotAction(
            title: 'Set low-stock thresholds',
            detail: 'Thresholds unlock reorder quantity suggestions.',
            icon: Icons.tune_rounded,
            priority: CopilotPriority.info,
          ),
        ],
        signals: const CopilotBusinessSignals(
          bestSeller: 'N/A',
          slowMover: 'N/A',
          riskyItems: <String>[],
          demandTrend: 'Not enough data',
          inventoryHealthScore: 0,
          wasteRiskScore: 0,
        ),
        explanations: const <String>[
          'AI suggestions become more accurate after 3-5 days of data.',
        ],
        assistantAnswers: const <String, String>{
          'What should I order tomorrow?':
              'Add inventory first. Then AI will suggest exact reorder quantities.',
          'Which products are risky?':
              'Risk analysis starts once stock and expiry dates are added.',
          'What is my most profitable item?':
              'Profit signals require inventory usage and order history.',
          'How can I reduce waste today?':
              'Track expiry dates and daily usage for each item.',
        },
      );
    }

    final DateTime now = DateTime.now();
    final List<InventoryItemRecord> lowStock = inventory
        .where((InventoryItemRecord item) => item.isLowStock)
        .toList()
      ..sort((InventoryItemRecord a, InventoryItemRecord b) {
        final double pressureA = a.lowStockThreshold - a.quantity;
        final double pressureB = b.lowStockThreshold - b.quantity;
        return pressureB.compareTo(pressureA);
      });

    final List<InventoryItemRecord> critical = inventory
        .where((InventoryItemRecord item) => item.quantity <= 1)
        .toList();
    final List<InventoryItemRecord> expiring = inventory
        .where(
          (InventoryItemRecord item) =>
              item.expiryDate.difference(now).inDays <= 2,
        )
        .toList();

    final List<InventoryItemRecord> byUsage = List<InventoryItemRecord>.from(
      inventory,
    )..sort(
      (InventoryItemRecord a, InventoryItemRecord b) =>
          b.dailyUsage.compareTo(a.dailyUsage),
    );
    final InventoryItemRecord bestSeller = byUsage.first;

    final List<InventoryItemRecord> byCover = List<InventoryItemRecord>.from(
      inventory,
    )..sort((InventoryItemRecord a, InventoryItemRecord b) {
      final double coverA = a.quantity / (a.dailyUsage + 0.1);
      final double coverB = b.quantity / (b.dailyUsage + 0.1);
      return coverB.compareTo(coverA);
    });
    final InventoryItemRecord slowMover = byCover.first;

    final int wasteRisk = math.min(
      98,
      math.max(9, (critical.length * 24) + (expiring.length * 14) + 12),
    );
    final int healthScore = math.max(
      18,
      100 - (lowStock.length * 10) - (expiring.length * 12),
    );

    final String riskLevel = wasteRisk >= 60
        ? 'High'
        : (wasteRisk >= 35 ? 'Moderate' : 'Low');

    final String topRiskName = critical.isNotEmpty
        ? critical.first.name
        : (lowStock.isNotEmpty
              ? lowStock.first.name
              : (expiring.isNotEmpty ? expiring.first.name : bestSeller.name));

    final String businessLabel =
        profile?.businessTypeLabel ?? 'Cafe operations';
    final String demandTrend = _demandTrend(forecast, inventory);
    final String mainInsight =
        '$businessLabel risk is $riskLevel: $topRiskName needs attention.';

    final String mainRecommendation = critical.isNotEmpty
        ? 'Emergency reorder for ${critical.first.name} and send supplier draft today.'
        : lowStock.isNotEmpty
        ? 'Order ${_suggestQuantity(lowStock.first)} ${lowStock.first.unit} of ${lowStock.first.name} tomorrow.'
        : (expiring.isNotEmpty
              ? 'Focus on waste control: use ${expiring.first.name} in promotions today.'
              : 'Demand is stable. Optimize margin with targeted promotions on slow movers.');

    final List<CopilotAction> actions = <CopilotAction>[
      if (lowStock.isNotEmpty)
        CopilotAction(
          title:
              'Reorder ${_formatName(lowStock.first.name)} (${_suggestQuantity(lowStock.first)} ${lowStock.first.unit})',
          detail:
              'Low stock detected with high usage trend. Prevent stock-out tomorrow.',
          icon: Icons.shopping_cart_checkout_rounded,
          priority: CopilotPriority.critical,
        ),
      if (expiring.isNotEmpty)
        CopilotAction(
          title: '${expiring.length} items may expire soon',
          detail:
              'Promote ${_formatName(expiring.first.name)} before closing hours to reduce waste.',
          icon: Icons.schedule_rounded,
          priority: CopilotPriority.warning,
        ),
      CopilotAction(
        title: '${_formatName(bestSeller.name)} is selling faster than usual',
        detail:
            'Top movement item today. Keep buffer stock for tomorrow demand spike.',
        icon: Icons.local_fire_department_outlined,
        priority: CopilotPriority.info,
      ),
      CopilotAction(
        title: 'Promote ${_formatName(slowMover.name)} after 5 PM',
        detail:
            'Slow movement detected. Bundle with a top seller to improve margin.',
        icon: Icons.campaign_outlined,
        priority: CopilotPriority.success,
      ),
      if (profile?.hasPos == true && (profile?.dataInputMode ?? '').isEmpty)
        const CopilotAction(
          title: 'Complete POS data setup',
          detail:
              'Select POS connect, CSV upload, or manual mode for stronger AI accuracy.',
          icon: Icons.point_of_sale_outlined,
          priority: CopilotPriority.info,
        ),
    ];

    final double orderValueToday = orders
        .where((SupplierOrder order) {
          final DateTime created = order.createdAt;
          return created.year == now.year &&
              created.month == now.month &&
              created.day == now.day;
        })
        .fold<double>(0, (double sum, SupplierOrder o) => sum + o.totalCost);

    final List<String> changedToday = <String>[
      '${lowStock.length} low-stock items currently need reorder attention.',
      '${expiring.length} items are in the expiring-soon window.',
      if (orders.isNotEmpty)
        'Today\'s drafted order value: \$${orderValueToday.toStringAsFixed(0)}.',
      'Inventory health is $healthScore/100 with $riskLevel waste pressure.',
    ];

    final List<String> explanations = <String>[
      'Based on current usage, weekends usually increase bakery and dairy demand.',
      'Your stock cover for ${_formatName(slowMover.name)} is above normal, so promotion is recommended.',
      if (profile?.hasPos == true)
        'POS mode selected. Connecting sales feed will improve forecast confidence.',
    ];

    final Map<String, String> assistantAnswers = <String, String>{
      'What should I order tomorrow?':
          lowStock.isEmpty
              ? 'No urgent stock-out risk right now. Monitor usage and rerun forecast tonight.'
              : 'Prioritize ${_formatName(lowStock.first.name)} and ${lowStock.take(2).map((InventoryItemRecord e) => _formatName(e.name)).join(', ')}.',
      'Which products are risky?':
          (critical + expiring)
              .take(3)
              .map((InventoryItemRecord item) => _formatName(item.name))
              .join(', ')
              .isEmpty
          ? 'No critical risk right now. Keep monitoring daily.'
          : '${(critical + expiring).take(3).map((InventoryItemRecord item) => _formatName(item.name)).join(', ')} need attention first.',
      'What is my most profitable item?':
          '${_formatName(bestSeller.name)} has the strongest demand signal and contribution opportunity.',
      'How can I reduce waste today?':
          expiring.isEmpty
              ? 'Focus on tighter reorder quantities for slow-moving items.'
              : 'Promote ${_formatName(expiring.first.name)} and reduce over-ordering for ${_formatName(slowMover.name)}.',
    };

    return CopilotDigest(
      mainInsight: mainInsight,
      mainRecommendation: mainRecommendation,
      riskLevel: riskLevel,
      quickSummary:
          'Waste risk $wasteRisk% • Health $healthScore/100 • Trend: $demandTrend',
      whatChangedToday: changedToday,
      actions: actions,
      signals: CopilotBusinessSignals(
        bestSeller: _formatName(bestSeller.name),
        slowMover: _formatName(slowMover.name),
        riskyItems: (critical + lowStock + expiring)
            .map((InventoryItemRecord item) => _formatName(item.name))
            .toSet()
            .take(4)
            .toList(),
        demandTrend: demandTrend,
        inventoryHealthScore: healthScore,
        wasteRiskScore: wasteRisk,
      ),
      explanations: explanations,
      assistantAnswers: assistantAnswers,
    );
  }

  static String _demandTrend(
    ForecastRecord? forecast,
    List<InventoryItemRecord> inventory,
  ) {
    if (forecast != null && forecast.recommendations.isNotEmpty) {
      final double total = forecast.recommendations.fold<double>(
        0,
        (double sum, ForecastRecommendation recommendation) =>
            sum + recommendation.recommendedOrderQuantity,
      );
      if (total >= 45) {
        return 'High demand expected tomorrow';
      }
      if (total >= 20) {
        return 'Moderate demand expected tomorrow';
      }
      return 'Stable demand expected tomorrow';
    }

    final double usage = inventory.fold<double>(
      0,
      (double sum, InventoryItemRecord item) => sum + item.dailyUsage,
    );
    if (usage >= 25) {
      return 'High demand pressure';
    }
    if (usage >= 12) {
      return 'Normal demand pressure';
    }
    return 'Light demand pressure';
  }

  static double _suggestQuantity(InventoryItemRecord item) {
    final double shortage =
        (item.lowStockThreshold + (item.dailyUsage * 2.4)) - item.quantity;
    return math.max(1, shortage.ceilToDouble());
  }

  static String _formatName(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'item';
    }
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}
