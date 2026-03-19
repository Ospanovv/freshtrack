import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'inventory_edit_screen.dart';

class InventoryDetailScreen extends StatelessWidget {
  const InventoryDetailScreen({super.key, required this.item});

  final InventoryItem item;

  Future<void> _edit(BuildContext context) async {
    final InventoryItem? edited = await Navigator.of(context)
        .push<InventoryItem>(
          MaterialPageRoute<InventoryItem>(
            builder: (_) => InventoryEditScreen(item: item),
          ),
        );

    if (edited != null && context.mounted) {
      Navigator.of(context).pop(edited);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int daysToExpiry = item.expiryDate.difference(DateTime.now()).inDays;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Details'),
        actions: <Widget>[
          IconButton(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit item',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StatusChip(
                      label: item.status.label,
                      color: inventoryStatusColor(item.status),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _detailRow(context, 'Category', item.category),
                _detailRow(
                  context,
                  'Stock Quantity',
                  '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                ),
                _detailRow(
                  context,
                  'Expiry Date',
                  '${item.expiryDate.day}/${item.expiryDate.month}/${item.expiryDate.year}',
                ),
                _detailRow(
                  context,
                  'Days Until Expiry',
                  '$daysToExpiry day(s)',
                ),
              ],
            ),
          ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeading(
                  title: 'AI Risk Snapshot',
                  subtitle: 'Predicted waste and actions',
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: LinearProgressIndicator(
                          minHeight: 10,
                          value: item.wasteRisk,
                          backgroundColor: const Color(0xFFEAF0F2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            item.wasteRisk > 0.5
                                ? AppPalette.critical
                                : AppPalette.lowStock,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${(item.wasteRisk * 100).round()}%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  item.wasteRisk > 0.5
                      ? 'High risk detected. Consider same-day promotion or reduced reorder volume.'
                      : 'Risk is manageable. Keep monitoring sell-through before next order cycle.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.local_offer_outlined),
                  label: const Text('Create Smart Promotion Suggestion'),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.edit_rounded),
              label: const Text('Edit Inventory Item'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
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
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
