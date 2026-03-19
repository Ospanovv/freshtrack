import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'inventory_detail_screen.dart';
import 'inventory_edit_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  bool _loading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  InventoryStatus? _selectedStatus;
  late List<InventoryItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List<InventoryItem>.from(MockData.inventoryItems);
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    });
  }

  List<String> get _categoryOptions {
    final Set<String> categories = _items
        .map((InventoryItem i) => i.category)
        .toSet();
    return <String>['All', ...categories];
  }

  List<InventoryItem> get _filteredItems {
    return _items.where((InventoryItem item) {
      final bool matchesSearch =
          _searchQuery.trim().isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final bool matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final bool matchesStatus =
          _selectedStatus == null || item.status == _selectedStatus;
      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  Future<void> _openEditor({InventoryItem? item}) async {
    final InventoryItem? edited = await Navigator.of(context)
        .push<InventoryItem>(
          MaterialPageRoute<InventoryItem>(
            builder: (_) => InventoryEditScreen(item: item),
          ),
        );

    if (edited == null || !mounted) {
      return;
    }

    setState(() {
      final int index = _items.indexWhere(
        (InventoryItem existing) => existing.id == edited.id,
      );
      if (index == -1) {
        _items.insert(0, edited);
      } else {
        _items[index] = edited;
      }
    });
  }

  Future<void> _openDetails(InventoryItem item) async {
    final InventoryItem? updated = await Navigator.of(context)
        .push<InventoryItem>(
          MaterialPageRoute<InventoryItem>(
            builder: (_) => InventoryDetailScreen(item: item),
          ),
        );

    if (updated == null || !mounted) {
      return;
    }

    setState(() {
      final int index = _items.indexWhere(
        (InventoryItem existing) => existing.id == updated.id,
      );
      if (index != -1) {
        _items[index] = updated;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingStateView(
        message: 'Syncing inventory intelligence...',
      );
    }

    final List<InventoryItem> items = _filteredItems;
    final int lowStockCount = _items
        .where((InventoryItem item) => item.status == InventoryStatus.lowStock)
        .length;
    final int criticalCount = _items
        .where((InventoryItem item) => item.status == InventoryStatus.critical)
        .length;

    return Stack(
      children: <Widget>[
        ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            112,
          ),
          children: <Widget>[
            SoftCard(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFFFFFFF), Color(0xFFF2F8F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionHeading(
                    title: 'Inventory Intelligence',
                    subtitle: 'Status, expiry, and stock-level control',
                    icon: Icons.inventory_rounded,
                  ),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      AppTag(
                        text: '${_items.length} total items',
                        color: AppPalette.primary,
                        icon: Icons.apps_rounded,
                      ),
                      AppTag(
                        text: '$lowStockCount low stock',
                        color: AppPalette.accentOrange,
                        icon: Icons.warning_amber_rounded,
                      ),
                      AppTag(
                        text: '$criticalCount critical',
                        color: AppPalette.criticalRed,
                        icon: Icons.error_outline_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search items, e.g. milk, pastries, beans...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (String value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionHeading(
                    title: 'Category Tabs',
                    subtitle: 'Filter products by category and stock health',
                    icon: Icons.category_outlined,
                  ),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _categoryOptions
                          .map(
                            (String category) => Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.xs,
                              ),
                              child: ChoiceChip(
                                label: Text(
                                  category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                selected: _selectedCategory == category,
                                onSelected: (bool selected) {
                                  if (selected) {
                                    setState(() {
                                      _selectedCategory = category;
                                    });
                                  }
                                },
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('All statuses'),
                        selected: _selectedStatus == null,
                        onSelected: (bool selected) {
                          if (selected) {
                            setState(() {
                              _selectedStatus = null;
                            });
                          }
                        },
                      ),
                      ...InventoryStatus.values.map(
                        (InventoryStatus status) => ChoiceChip(
                          label: Text(status.label),
                          selected: _selectedStatus == status,
                          onSelected: (bool selected) {
                            if (selected) {
                              setState(() {
                                _selectedStatus = status;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (items.isEmpty)
              const SizedBox(
                height: 300,
                child: Center(
                  child: EmptyStateView(
                    title: 'No inventory matches',
                    description:
                        'Try changing your category or status filters.',
                    icon: Icons.inventory_2_outlined,
                  ),
                ),
              )
            else
              ...items.map(
                (InventoryItem item) => _buildItemCard(context, item),
              ),
          ],
        ),
        Positioned(
          right: AppSpacing.lg,
          bottom: AppSpacing.xl,
          child: FloatingActionButton.extended(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Item'),
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(BuildContext context, InventoryItem item) {
    final int daysLeft = item.expiryDate.difference(DateTime.now()).inDays;
    final Color statusColor = inventoryStatusColor(item.status);

    return SoftCard(
      onTap: () => _openDetails(item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 164),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _categoryIcon(item.category),
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.name,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.category,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    StatusChip(label: item.status.label, color: statusColor),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    AppTag(
                      text: '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                      color: AppPalette.primary,
                      icon: Icons.scale_outlined,
                    ),
                    AppTag(
                      text: daysLeft <= 0
                          ? 'Expires today'
                          : '$daysLeft days left',
                      color: daysLeft <= 1
                          ? AppPalette.criticalRed
                          : AppPalette.accentOrange,
                      icon: Icons.schedule_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Stock level',
                            style: Theme.of(context).textTheme.labelSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              minHeight: 8,
                              value: _stockProgress(item),
                              backgroundColor: const Color(0xFFE3ECE8),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton(
                      onPressed: () => _openEditor(item: item),
                      icon: const Icon(Icons.edit_outlined),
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

  double _stockProgress(InventoryItem item) {
    return switch (item.status) {
      InventoryStatus.healthy => 0.84,
      InventoryStatus.lowStock => 0.44,
      InventoryStatus.expiringSoon => 0.36,
      InventoryStatus.critical => 0.19,
    };
  }

  IconData _categoryIcon(String category) {
    final String normalized = category.toLowerCase();
    if (normalized.contains('milk')) {
      return Icons.local_drink_rounded;
    }
    if (normalized.contains('bean')) {
      return Icons.coffee_rounded;
    }
    if (normalized.contains('pastr')) {
      return Icons.bakery_dining_rounded;
    }
    if (normalized.contains('fruit')) {
      return Icons.apple_rounded;
    }
    if (normalized.contains('cup')) {
      return Icons.local_cafe_rounded;
    }
    return Icons.inventory_2_outlined;
  }
}
