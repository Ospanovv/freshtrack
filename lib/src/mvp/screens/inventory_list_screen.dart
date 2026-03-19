import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../models/inventory_item_record.dart';
import '../repositories/inventory_repository.dart';
import '../widgets/mvp_widgets.dart';
import 'inventory_form_screen.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({super.key});

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();
    if (user == null) {
      return const StateView(
        icon: Icons.lock_outline_rounded,
        title: 'Please sign in',
        message: 'Inventory is linked to your account.',
      );
    }

    return StreamBuilder<List<InventoryItemRecord>>(
      stream: context.read<InventoryRepository>().watchInventory(user.uid),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<List<InventoryItemRecord>> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const StateView(
                icon: Icons.error_outline_rounded,
                title: 'Inventory unavailable',
                message: 'Could not load inventory records.',
              );
            }

            final List<InventoryItemRecord> all =
                snapshot.data ?? <InventoryItemRecord>[];
            final String query = _searchController.text.trim().toLowerCase();

            final List<InventoryItemRecord> items = all.where((
              InventoryItemRecord item,
            ) {
              if (query.isEmpty) {
                return true;
              }
              return item.name.toLowerCase().contains(query) ||
                  item.category.toLowerCase().contains(query);
            }).toList();

            return Stack(
              children: <Widget>[
                ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    110,
                  ),
                  children: <Widget>[
                    MvpCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SectionTitle(
                            title: 'Inventory',
                            subtitle: 'Track quantity and expiry',
                            icon: Icons.inventory_rounded,
                          ),
                          TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Search item',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (items.isEmpty)
                      const MvpCard(
                        margin: EdgeInsets.zero,
                        child: StateView(
                          icon: Icons.inventory_2_outlined,
                          title: 'No items yet',
                          message: 'Tap + Add item to start tracking stock.',
                        ),
                      )
                    else
                      ...items.map(_itemCard),
                  ],
                ),
                Positioned(
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: FloatingActionButton.extended(
                    onPressed: _openAdd,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add item'),
                  ),
                ),
              ],
            );
          },
    );
  }

  Widget _itemCard(InventoryItemRecord item) {
    final int daysLeft = item.expiryDate.difference(DateTime.now()).inDays;
    final _Status status = _status(item, daysLeft);

    return MvpCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: status.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.inventory_2_outlined, color: status.color),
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
                        item.name,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StatusBadge(label: status.label, color: status.color),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.quantity.toStringAsFixed(1)} ${item.unit} • ${_normalizeCategory(item.category)}',
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  daysLeft <= 0
                      ? 'Expires today'
                      : 'Expiry in $daysLeft day(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    TextButton.icon(
                      onPressed: () => _openEdit(item),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    TextButton.icon(
                      onPressed: () => _deleteItem(item.id),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAdd() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const InventoryFormScreen()),
    );
  }

  Future<void> _openEdit(InventoryItemRecord item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => InventoryFormScreen(item: item)),
    );
  }

  Future<void> _deleteItem(String id) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete item'),
          content: const Text('This item will be removed permanently.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    await context.read<InventoryRepository>().deleteItem(id);
  }

  _Status _status(InventoryItemRecord item, int daysLeft) {
    if (item.quantity <= 1) {
      return const _Status('Critical', AppPalette.criticalRed);
    }
    if (item.isLowStock) {
      return const _Status('Low', AppPalette.accentOrange);
    }
    if (daysLeft <= 1) {
      return const _Status('Expiring', AppPalette.accentOrange);
    }
    return const _Status('Healthy', AppPalette.success);
  }

  String _normalizeCategory(String raw) {
    final String key = raw.trim().toLowerCase();
    if (key.contains('milk') || key.contains('dairy')) {
      return 'Dairy';
    }
    if (key.contains('bean') || key.contains('coffee')) {
      return 'Coffee Beans';
    }
    if (key.contains('pastr') || key.contains('bakery')) {
      return 'Bakery';
    }
    if (key.contains('syrup')) {
      return 'Syrups';
    }
    if (key.contains('fruit')) {
      return 'Fruits';
    }
    if (key.contains('pack') || key.contains('cup')) {
      return 'Packaging';
    }
    return 'Ingredients';
  }
}

class _Status {
  const _Status(this.label, this.color);

  final String label;
  final Color color;
}
