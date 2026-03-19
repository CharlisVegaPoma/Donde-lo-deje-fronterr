// lib/screens/medicines/medicine_form_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/medicines_service.dart';

import '../../services/locations_service.dart';
import '../../services/notification_service.dart';
import '../../models/medicine_model.dart';
import '../../main.dart';

import '../../services/api_service.dart';
import '../../widgets/multi_photo_picker.dart';

class MedicineFormScreen extends StatefulWidget {
  final MedicineModel? medicine;
  const MedicineFormScreen({super.key, this.medicine});

  @override
  State<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends State<MedicineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dosageController = TextEditingController();
  final _quantityController = TextEditingController();
  final _quantityUnitController = TextEditingController();
  final _notesController = TextEditingController();
  String _dosageForm = 'tableta';
  DateTime? _expirationDate;
  bool _prescriptionRequired = false;
  bool _isLoading = false;
  int? _selectedCategoryId;
  int? _selectedLocationId;

  List<String> _newPhotos = [];
  List<Map<String, dynamic>> _existingPhotos = [];

  bool get isEditing => widget.medicine != null;

  final List<String> _dosageForms = [
    'tableta',
    'cápsula',
    'jarabe',
    'crema',
    'inyección',
    'gotas',
    'sobre',
    'otro',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<MedicineCategoriesProvider>(
          context,
          listen: false,
        ).fetchCategories();
        Provider.of<LocationsService>(context, listen: false).fetchLocations();
      }
    });

    if (isEditing) {
      final med = widget.medicine!;
      _nameController.text = med.name;
      _descriptionController.text = med.description ?? '';
      _dosageController.text = med.dosage ?? '';
      _quantityController.text = med.quantity.toString();
      _quantityUnitController.text = med.quantityUnit ?? '';
      _dosageForm = med.dosageForm;
      _prescriptionRequired = med.prescriptionRequired;
      _notesController.text = med.notes ?? '';
      _selectedCategoryId = med.medicineCategoryId;
      _selectedLocationId = med.locationId;
      if (med.expirationDate.isNotEmpty) {
        _expirationDate = DateTime.tryParse(med.expirationDate);
      }
      _existingPhotos = med.photos;
    } else {
      _quantityController.text = '1';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _dosageController.dispose();
    _quantityController.dispose();
    _quantityUnitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectExpirationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _expirationDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      helpText: 'Fecha de vencimiento',
      locale: const Locale('es', 'PE'),
    );
    if (picked != null) {
      setState(() {
        _expirationDate = picked;
      });
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Categoría de Medicina'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nombre',
            hintText: 'Ej: Analgésicos, Vitaminas...',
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
      await Provider.of<MedicineCategoriesProvider>(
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
            hintText: 'Ej: Botiquín, Cajón baño...',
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

    if (_expirationDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona la fecha de vencimiento'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final medicine = MedicineModel(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      dosage: _dosageController.text.trim().isEmpty
          ? null
          : _dosageController.text.trim(),
      dosageForm: _dosageForm,
      quantity: int.tryParse(_quantityController.text) ?? 1,
      quantityUnit: _quantityUnitController.text.trim().isEmpty
          ? null
          : _quantityUnitController.text.trim(),
      expirationDate:
          '${_expirationDate!.year}-${_expirationDate!.month.toString().padLeft(2, '0')}-${_expirationDate!.day.toString().padLeft(2, '0')}',
      prescriptionRequired: _prescriptionRequired,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      medicineCategoryId: _selectedCategoryId,
      locationId: _selectedLocationId,
    );

    final medService = Provider.of<MedicinesService>(context, listen: false);
    bool success;
    int? savedId;

    if (isEditing) {
      success = await medService.updateMedicine(widget.medicine!.id!, medicine);
      savedId = widget.medicine!.id;
    } else {
      savedId = await medService.createMedicine(medicine);
      success = savedId != null;
    }

    // Programar notificaciones si se guardó exitosamente
    if (success && savedId != null) {
      await NotificationService().scheduleMedicineNotifications(
        medicineId: savedId,
        medicineName: _nameController.text.trim(),
        expirationDate: _expirationDate!,
      );
    }

    setState(() => _isLoading = false);
    // Subir fotos nuevas
    if (success && savedId != null && _newPhotos.isNotEmpty) {
      if (!mounted) return;
      final apiService = Provider.of<ApiService>(context, listen: false);
      for (int i = 0; i < _newPhotos.length; i++) {
        await apiService.post('medicines/$savedId/photos', {
          'photoBase64': _newPhotos[i],
          'isPrimary': i == 0 && _existingPhotos.isEmpty,
        });
      }
      await medService.fetchMedicines();
    }

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Medicina actualizada'
                : 'Medicina registrada (notificaciones programadas)',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Medicina' : 'Nueva Medicina'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Nombre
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
                        await apiService.delete('photos/medicines/$photoId');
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
                        await apiService.put(
                          'photos/medicines/$photoId/primary',
                          {'medicineId': widget.medicine!.id},
                        );
                        setState(() {
                          for (var p in _existingPhotos) {
                            p['isPrimary'] = p['id'] == photoId;
                          }
                        });
                      }
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre de la medicina *',
                  prefixIcon: const Icon(Icons.medication_outlined),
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
              Consumer<MedicineCategoriesProvider>(
                builder: (context, catService, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _selectedCategoryId,
                          isExpanded:
                              true, // para que no la letra se muestre en el combo box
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

              // Forma farmacéutica
              DropdownButtonFormField<String>(
                initialValue: _dosageForm,
                decoration: InputDecoration(
                  labelText: 'Forma farmacéutica',
                  prefixIcon: const Icon(Icons.medical_services_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _dosageForms.map((form) {
                  return DropdownMenuItem(
                    value: form,
                    child: Text(form[0].toUpperCase() + form.substring(1)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _dosageForm = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Dosis y Cantidad
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dosageController,
                      decoration: InputDecoration(
                        labelText: 'Dosis (ej: 500mg)',
                        prefixIcon: const Icon(Icons.science_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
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
                        if (int.tryParse(value) == null) {
                          return 'Número inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Unidad
              TextFormField(
                controller: _quantityUnitController,
                decoration: InputDecoration(
                  labelText: 'Unidad (ej: pastillas, ml, frascos)',
                  prefixIcon: const Icon(Icons.straighten),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Fecha de vencimiento
              InkWell(
                onTap: _selectExpirationDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Fecha de vencimiento *',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _expirationDate != null
                        ? '${_expirationDate!.day.toString().padLeft(2, '0')}/${_expirationDate!.month.toString().padLeft(2, '0')}/${_expirationDate!.year}'
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      color: _expirationDate != null
                          ? Colors.black
                          : Colors.grey[600],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Info de notificaciones
              if (_expirationDate != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active,
                        color: Colors.blue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Se programarán notificaciones 7 días antes, 3 días antes y el día del vencimiento',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Requiere receta
              SwitchListTile(
                title: const Text('Requiere receta médica'),
                value: _prescriptionRequired,
                onChanged: (value) {
                  setState(() {
                    _prescriptionRequired = value;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),

              // Descripción
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Descripción',
                  prefixIcon: const Icon(Icons.description_outlined),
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
                        isEditing ? 'Actualizar Medicina' : 'Guardar Medicina',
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
