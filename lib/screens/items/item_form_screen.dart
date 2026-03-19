// lib/screens/items/item_form_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/items_service.dart';
import '../../services/api_service.dart';
import '../../services/categories_service.dart';
import '../../services/locations_service.dart';
import '../../models/item_model.dart';

import '../../widgets/multi_photo_picker.dart';

class ItemFormScreen extends StatefulWidget {
  final ItemModel? item;
  const ItemFormScreen({super.key, this.item});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _notesController = TextEditingController();
  final _priceController = TextEditingController();
  int? _selectedCategoryId;
  int? _selectedLocationId;
  List<String> _newPhotos = [];
  List<Map<String, dynamic>> _existingPhotos = [];
  bool _isLoading = false;

  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<CategoriesService>(
          context,
          listen: false,
        ).fetchCategories();
        Provider.of<LocationsService>(context, listen: false).fetchLocations();
      }
    });

    if (isEditing) {
      _nameController.text = widget.item!.name;
      _descriptionController.text = widget.item!.description ?? '';
      _quantityController.text = widget.item!.quantity.toString();
      _barcodeController.text = widget.item!.barcode ?? '';
      _notesController.text = widget.item!.notes ?? '';
      _priceController.text = widget.item!.purchasePrice?.toString() ?? '';
      _selectedCategoryId = widget.item!.categoryId;
      _selectedLocationId = widget.item!.locationId;
      _existingPhotos = widget.item!.photos;
    } else {
      _quantityController.text = '1';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _barcodeController.dispose();
    _notesController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Categoría'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nombre',
            hintText: 'Ej: Electrónica, Papelería...',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (result == true && controller.text.trim().isNotEmpty && mounted) {
      await Provider.of<CategoriesService>(
        context,
        listen: false,
      ).createCategory(controller.text.trim());
    }
  }

  Future<void> _showAddLocationDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Ubicación'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nombre',
            hintText: 'Ej: Cajón escritorio, Estante...',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (result == true && controller.text.trim().isNotEmpty && mounted) {
      await Provider.of<LocationsService>(
        context,
        listen: false,
      ).createLocation(controller.text.trim());
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final item = ItemModel(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      quantity: int.tryParse(_quantityController.text) ?? 1,
      categoryId: _selectedCategoryId,
      locationId: _selectedLocationId,
      barcode: _barcodeController.text.trim().isEmpty
          ? null
          : _barcodeController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      purchasePrice: _priceController.text.trim().isEmpty
          ? null
          : double.tryParse(_priceController.text.trim()),
    );

    final itemsService = Provider.of<ItemsService>(context, listen: false);

    bool success;
    int? newItemId;

    if (isEditing) {
      success = await itemsService.updateItem(widget.item!.id!, item);
    } else {
      newItemId = await itemsService.createItem(item);
      success = newItemId != null;
    }

    setState(() => _isLoading = false);

    if (success && mounted) {
      // Subir fotos nuevas
      if (_newPhotos.isNotEmpty) {
        if (!context.mounted) return;
        final apiService = Provider.of<ApiService>(context, listen: false);
        final itemId = isEditing ? widget.item!.id! : newItemId!;
        for (int i = 0; i < _newPhotos.length; i++) {
          await apiService.post('items/$itemId/photos', {
            'photoBase64': _newPhotos[i],
            'isPrimary': i == 0 && _existingPhotos.isEmpty,
          });
        }
        await itemsService.fetchItems();
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Objeto actualizado' : 'Objeto creado'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Objeto' : 'Nuevo Objeto'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── FOTO ──
              // ── FOTOS ──
              MultiPhotoPicker(
                existingPhotos: _existingPhotos,
                onPhotosAdded: (photos) {
                  setState(() {
                    _newPhotos = photos;
                  });
                },
                onPhotoDeleted: isEditing
                    ? (photoId) async {
                        final apiService = Provider.of<ApiService>(
                          context,
                          listen: false,
                        );
                        await apiService.delete('photos/items/$photoId');
                        setState(() {
                          _existingPhotos.removeWhere(
                            (p) => p['id'] == photoId,
                          );
                        });
                      }
                    : null,
                onSetPrimary: isEditing
                    ? (photoId) async {
                        final apiService = Provider.of<ApiService>(
                          context,
                          listen: false,
                        );
                        await apiService.put('photos/items/$photoId/primary', {
                          'itemId': widget.item!.id,
                        });
                        setState(() {
                          for (var p in _existingPhotos) {
                            p['isPrimary'] = p['id'] == photoId;
                          }
                        });
                      }
                    : null,
              ),
              const SizedBox(height: 20),

              // Nombre
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre del objeto *',
                  prefixIcon: const Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Categoría
              Consumer<CategoriesService>(
                builder: (context, catService, _) {
                  final validCategoryId =
                      catService.categories.any(
                        (c) => c.id == _selectedCategoryId,
                      )
                      ? _selectedCategoryId
                      : null;
                  return Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: validCategoryId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Categoría',
                            prefixIcon: const Icon(Icons.category_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<int>(
                              value: null,
                              child: Text('Sin categoría'),
                            ),
                            ...catService.categories.map(
                              (cat) => DropdownMenuItem<int>(
                                value: cat.id,
                                child: Text(cat.name),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedCategoryId = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _showAddCategoryDialog,
                        icon: const Icon(
                          Icons.add_circle,
                          color: Colors.blue,
                          size: 32,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // Ubicación
              Consumer<LocationsService>(
                builder: (context, locService, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _selectedLocationId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Ubicación',
                            prefixIcon: const Icon(Icons.location_on_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<int>(
                              value: null,
                              child: Text('Sin ubicación'),
                            ),
                            ...locService.locations.map(
                              (loc) => DropdownMenuItem<int>(
                                value: loc.id,
                                child: Text(loc.name),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedLocationId = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _showAddLocationDialog,
                        icon: const Icon(
                          Icons.add_circle,
                          color: Colors.green,
                          size: 32,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // Descripción
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Descripción',
                  prefixIcon: const Icon(Icons.description_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Cantidad y Precio
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Cantidad *',
                        prefixIcon: const Icon(Icons.numbers),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Obligatorio';
                        }
                        if (int.tryParse(value) == null ||
                            int.parse(value) < 1) {
                          return 'Mínimo 1';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Precio',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Código de barras
              TextFormField(
                controller: _barcodeController,
                decoration: InputDecoration(
                  labelText: 'Código de barras',
                  prefixIcon: const Icon(Icons.qr_code),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Notas
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Notas adicionales',
                  prefixIcon: const Icon(Icons.note_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Botón guardar
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEditing ? 'Actualizar Objeto' : 'Guardar Objeto',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
