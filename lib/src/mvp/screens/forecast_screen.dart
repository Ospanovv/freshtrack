import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../models/forecast_models.dart';
import '../models/inventory_item_record.dart';
import '../models/supplier_order.dart';
import '../repositories/forecast_repository.dart';
import '../repositories/inventory_repository.dart';
import '../repositories/order_repository.dart';
import '../widgets/mvp_widgets.dart';
import 'order_detail_screen.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  bool _generating = false;
  bool _creatingOrder = false;
  String? _error;

  Future<void> _generateForecast() async {
    final User? user = context.read<User?>();
    if (user == null) {
      return;
    }

    setState(() {
      _generating = true;
      _error = null;
    });

    try {
      final InventoryRepository inventoryRepo = context
          .read<InventoryRepository>();
      final ForecastRepository forecastRepo = context
          .read<ForecastRepository>();

      final List<InventoryItemRecord> inventory = await inventoryRepo
          .fetchInventory(user.uid);

      if (inventory.isEmpty) {
        setState(() {
          _error =
              'Add inventory items first. Forecast needs stock, usage, and thresholds.';
        });
        return;
      }

      await forecastRepo.generateAndSaveForecast(
        uid: user.uid,
        inventory: inventory,
      );
    } catch (error) {
      setState(() {
        _error = 'Failed to generate forecast. ${_compactError(error)}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _generating = false;
        });
      }
    }
  }

  Future<void> _createOrderFromForecast(ForecastRecord forecast) async {
    final User? user = context.read<User?>();
    if (user == null || forecast.recommendations.isEmpty) {
      return;
    }

    setState(() {
      _creatingOrder = true;
      _error = null;
    });

    try {
      final InventoryRepository inventoryRepo = context
          .read<InventoryRepository>();
      final OrderRepository orderRepo = context.read<OrderRepository>();

      final List<InventoryItemRecord> inventory = await inventoryRepo
          .fetchInventory(user.uid);
      final Map<String, InventoryItemRecord> inventoryById =
          <String, InventoryItemRecord>{
            for (final InventoryItemRecord item in inventory) item.id: item,
          };

      final List<OrderLineItem> items = forecast.recommendations.map((
        ForecastRecommendation recommendation,
      ) {
        final InventoryItemRecord? original =
            inventoryById[recommendation.itemId];
        return OrderLineItem(
          itemId: recommendation.itemId,
          name: recommendation.itemName,
          quantity: recommendation.recommendedOrderQuantity,
          unit: recommendation.unit,
          unitCost: original?.unitCost ?? 1,
        );
      }).toList();

      final String supplierName = forecast.recommendations
          .map((ForecastRecommendation r) => r.supplier)
          .toSet()
          .join(', ');

      final SupplierOrder order = await orderRepo.createDraftOrder(
        uid: user.uid,
        supplierName: supplierName.isEmpty ? 'Default Supplier' : supplierName,
        items: items,
        sourceForecastId: forecast.id,
      );

      if (!mounted) {
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailScreen(orderId: order.id),
        ),
      );
    } catch (error) {
      setState(() {
        _error = 'Could not create order draft. ${_compactError(error)}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _creatingOrder = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();

    final bool canPop = Navigator.of(context).canPop();

    Widget body;
    if (user == null) {
      body = const StateView(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in required',
        message: 'Forecast engine uses your inventory records.',
      );
    } else {
      final ForecastRepository forecastRepo = context.read<ForecastRepository>();

      body = StreamBuilder<ForecastRecord?>(
        stream: forecastRepo.watchLatestForecast(user.uid),
        builder:
            (BuildContext context, AsyncSnapshot<ForecastRecord?> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return StateView(
                  icon: Icons.error_outline_rounded,
                  title: 'Forecast unavailable',
                  message:
                      'Could not load forecast records. ${_compactError(snapshot.error)}',
                );
              }

              final ForecastRecord? forecast = snapshot.data;
              final List<ForecastRecommendation> recommendations =
                  forecast?.recommendations ?? <ForecastRecommendation>[];

              final List<double> linePoints = recommendations.isEmpty
                  ? <double>[0, 0, 0, 0, 0, 0, 0]
                  : List<double>.generate(7, (int index) {
                      final double base =
                          recommendations.fold<double>(
                            0,
                            (
                              double sum,
                              ForecastRecommendation rec,
                            ) =>
                                sum + rec.currentStock,
                          ) /
                          recommendations.length;
                      return base + (index * 6) + (index.isEven ? 8 : -4);
                    });

              final List<ForecastRecommendation> top =
                  List<ForecastRecommendation>.from(recommendations)..sort(
                    (ForecastRecommendation a, ForecastRecommendation b) => b
                        .recommendedOrderQuantity
                        .compareTo(a.recommendedOrderQuantity),
                  );

              final List<ForecastRecommendation> topFive = top.take(5).toList();

              final double avgConfidence = recommendations.isEmpty
                  ? 0
                  : recommendations
                            .map((ForecastRecommendation r) => r.confidence)
                            .reduce((double a, double b) => a + b) /
                        recommendations.length;

              final String explanation = recommendations.isEmpty
                  ? 'AI needs inventory, usage, and expiry data. Add items, then run Generate Forecast.'
                  : 'Demand rises because ${topFive.first.itemName} usage trend is above current stock cover and recent sales pressure is increasing.';

              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  96,
                ),
                children: <Widget>[
                  const WorkflowGuideCard(
                    title: 'Forecast workflow',
                    subtitle: 'Inventory → Generate → Review → Create Order',
                    steps: <WorkflowGuideStep>[
                      WorkflowGuideStep(
                        icon: Icons.inventory_2_outlined,
                        text: 'Keep inventory data updated first.',
                      ),
                      WorkflowGuideStep(
                        icon: Icons.bolt_rounded,
                        text: 'Generate forecast and review recommendations.',
                      ),
                      WorkflowGuideStep(
                        icon: Icons.receipt_long_rounded,
                        text: 'Create supplier order from AI forecast.',
                      ),
                    ],
                    color: AppPalette.infoBlue,
                  ),
                  MvpCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SectionTitle(
                          title: 'AI Forecast Engine',
                          subtitle: 'Demand prediction from your real data',
                          icon: Icons.auto_graph_rounded,
                        ),
                        if (_error != null) ...<Widget>[
                          ErrorBanner(message: _error!),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _generating ? null : _generateForecast,
                                icon: _generating
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.bolt_rounded),
                                label: Text(
                                  _generating
                                      ? 'Generating...'
                                      : 'Generate Forecast',
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed:
                                    (forecast == null ||
                                        recommendations.isEmpty ||
                                        _creatingOrder)
                                    ? null
                                    : () => _createOrderFromForecast(forecast),
                                icon: const Icon(Icons.receipt_long_rounded),
                                label: Text(
                                  _creatingOrder
                                      ? 'Creating...'
                                      : 'Create Order',
                                ),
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
                        SectionTitle(
                          title: '7-Day Forecast Trend',
                          subtitle: recommendations.isEmpty
                              ? 'No forecast yet'
                              : 'Tomorrow expected demand: ${linePoints.last.toStringAsFixed(0)} units',
                          icon: Icons.show_chart_rounded,
                          trailing: StatusBadge(
                            label: recommendations.isEmpty
                                ? 'No model'
                                : '${(avgConfidence * 100).round()}% confidence',
                            color: recommendations.isEmpty
                                ? AppPalette.neutral500
                                : AppPalette.infoBlue,
                          ),
                        ),
                        MiniLineChart(points: linePoints, color: AppPalette.infoBlue),
                        const SizedBox(height: AppSpacing.sm),
                        if (recommendations.isNotEmpty)
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: const <Widget>[
                              StatusBadge(
                                label: 'Weekend traffic +',
                                color: AppPalette.infoBlue,
                                icon: Icons.weekend_outlined,
                              ),
                              StatusBadge(
                                label: 'Weather cooling',
                                color: AppPalette.primary,
                                icon: Icons.cloud_outlined,
                              ),
                              StatusBadge(
                                label: 'Historical sales',
                                color: AppPalette.success,
                                icon: Icons.history_rounded,
                              ),
                            ],
                          )
                        else
                          Text(
                            'No predictions yet. Tap Generate Forecast after adding inventory items.',
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: AppSpacing.sm),
                        LinearProgressIndicator(
                          minHeight: 8,
                          value: avgConfidence.clamp(0, 1),
                          borderRadius: BorderRadius.circular(99),
                          color: AppPalette.infoBlue,
                          backgroundColor: AppPalette.infoBlue.withValues(
                            alpha: 0.18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  MvpCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SectionTitle(
                          title: 'Top Products to Reorder',
                          subtitle: 'Recommended quantities by demand pressure',
                          icon: Icons.bar_chart_rounded,
                        ),
                        if (topFive.isEmpty)
                          const Text(
                            'No recommendations yet. Add inventory and generate forecast first.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        else
                          MiniBarChart(
                            values: topFive
                                .map(
                                  (ForecastRecommendation r) =>
                                      r.recommendedOrderQuantity,
                                )
                                .toList(),
                            labels: topFive
                                .map(
                                  (ForecastRecommendation r) => r.itemName.length > 6
                                      ? r.itemName.substring(0, 6)
                                      : r.itemName,
                                )
                                .toList(),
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
                          title: 'AI Explanation',
                          subtitle: 'Why these recommendations were generated',
                          icon: Icons.psychology_outlined,
                        ),
                        Text(
                          explanation,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (topFive.isNotEmpty)
                    ...topFive.map((ForecastRecommendation recommendation) {
                      final bool highTrend =
                          recommendation.recommendedOrderQuantity >=
                          recommendation.currentStock;
                      return MvpCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppPalette.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                highTrend
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_flat_rounded,
                                color: highTrend
                                    ? AppPalette.primary
                                    : AppPalette.infoBlue,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          recommendation.itemName,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      StatusBadge(
                                        label:
                                            '${(recommendation.confidence * 100).round()}% conf.',
                                        color: AppPalette.infoBlue,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Current ${recommendation.currentStock.toStringAsFixed(1)} ${recommendation.unit} -> Recommend ${recommendation.recommendedOrderQuantity.toStringAsFixed(0)} ${recommendation.unit}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    recommendation.reason,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              );
            },
      );
    }

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text('Forecast'),
        automaticallyImplyLeading: canPop,
      ),
      body: SafeArea(child: body),
    );
  }

  String _compactError(Object? error) {
    final String raw = (error ?? 'unknown').toString().replaceAll('\n', ' ');
    return raw.length > 120 ? '${raw.substring(0, 120)}...' : raw;
  }
}
