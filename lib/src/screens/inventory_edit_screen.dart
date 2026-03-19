import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../widgets/common_widgets.dart';

class InventoryEditScreen extends StatefulWidget {
  const InventoryEditScreen({super.key, this.item});

  final InventoryItem? item;

  @override
  State<InventoryEditScreen> createState() => _InventoryEditScreenState();
}

class _InventoryEditScreenState extends State<InventoryEditScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  final List<String> _categories = <String>[
    'Milk',
    'Coffee Beans',
    'Syrups',
    'Pastries',
    'Fruits',
    'Cups / Packaging',
  ];
  final List<String> _units = <String>['L', 'kg', 'packs', 'bottles', 'pcs'];

  late String _selectedCategory;
  late String _selectedUnit;
  late InventoryStatus _selectedStatus;
  late DateTime _selectedExpiry;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _quantityController = TextEditingController(
      text: widget.item?.quantity.toStringAsFixed(0) ?? '',
    );
    _selectedCategory = widget.item?.category ?? _categories.first;
    _selectedUnit = widget.item?.unit ?? _units.first;
    _selectedStatus = widget.item?.status ?? InventoryStatus.healthy;
    _selectedExpiry =
        widget.item?.expiryDate ?? DateTime.now().add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final DateTime now = DateTime.now();
    final DateTime? selected = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      initialDate: _selectedExpiry,
    );

    if (selected != null) {
      setState(() {
        _selectedExpiry = selected;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double quantity =
        double.tryParse(_quantityController.text.trim()) ?? 0;
    final InventoryItem item = InventoryItem(
      id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      category: _selectedCategory,
      quantity: quantity,
      unit: _selectedUnit,
      expiryDate: _selectedExpiry,
      status: _selectedStatus,
      wasteRisk: widget.item?.wasteRisk ?? 0.2,
    );

    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.item != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Inventory Item' : 'Add Inventory Item'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            SoftCard(
              child: Column(
                children: <Widget>[
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Product Name',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a product name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: _categories
                        .map(
                          (String category) => DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      prefixIcon: Icon(Icons.scale_outlined),
                    ),
                    validator: (String? value) {
                      final double? quantity = double.tryParse(
                        (value ?? '').trim(),
                      );
                      if (quantity == null || quantity <= 0) {
                        return 'Enter a valid quantity';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedUnit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      prefixIcon: Icon(Icons.straighten_outlined),
                    ),
                    items: _units
                        .map(
                          (String unit) => DropdownMenuItem<String>(
                            value: unit,
                            child: Text(unit),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _selectedUnit = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<InventoryStatus>(
                    initialValue: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Stock Status',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    items: InventoryStatus.values
                        .map(
                          (InventoryStatus status) =>
                              DropdownMenuItem<InventoryStatus>(
                                value: status,
                                child: Text(status.label),
                              ),
                        )
                        .toList(),
                    onChanged: (InventoryStatus? value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _selectedStatus = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickExpiryDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Expiry Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(
                        '${_selectedExpiry.day.toString().padLeft(2, '0')}/'
                        '${_selectedExpiry.month.toString().padLeft(2, '0')}/'
                        '${_selectedExpiry.year}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _save,
              child: Text(isEditing ? 'Save Changes' : 'Add Item'),
            ),
          ],
        ),
      ),
    );
  }
}
