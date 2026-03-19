// lib/screens/medicines/medicines_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/medicines_service.dart';
// import '../../services/categories_service.dart';
// import '../../services/locations_service.dart';
import '../../models/medicine_model.dart';
import '../../main.dart';
import 'medicine_form_screen.dart';

import '../../services/api_service.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int? _filterCategoryId;
  String? _filterStatus; // 'Vigente', 'Por vencer', 'Vencida'
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<MedicinesService>(context, listen: false).fetchMedicines();
        Provider.of<MedicineCategoriesProvider>(
          context,
          listen: false,
        ).fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MedicineModel> _filterMedicines(List<MedicineModel> medicines) {
    return medicines.where((med) {
      // Filtro por búsqueda
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchName = med.name.toLowerCase().contains(query);
        final matchDosage = med.dosage?.toLowerCase().contains(query) ?? false;
        if (!matchName && !matchDosage) return false;
      }
      // Filtro por categoría
      if (_filterCategoryId != null &&
          med.medicineCategoryId != _filterCategoryId) {
        return false;
      }
      // Filtro por estado
      if (_filterStatus != null && med.expirationStatus != _filterStatus) {
        return false;
      }
      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _filterCategoryId = null;
      _filterStatus = null;
    });
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _filterCategoryId != null ||
      _filterStatus != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // ── Barra de búsqueda ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar medicinas...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 16,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible:
                      _filterCategoryId != null || _filterStatus != null,
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        _showFilters = !_showFilters;
                      });
                    },
                    icon: Icon(
                      _showFilters ? Icons.filter_list_off : Icons.filter_list,
                      color: _hasActiveFilters ? Colors.blue : null,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: _showFilters
                          ? Colors.blue.withValues(alpha: 0.1)
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Filtros desplegables ──
          if (_showFilters)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  // Filtro por categoría de medicina
                  Consumer<MedicineCategoriesProvider>(
                    builder: (context, catService, _) {
                      return DropdownButtonFormField<int>(
                        initialValue: _filterCategoryId,
                        decoration: InputDecoration(
                          labelText: 'Filtrar por categoría',
                          prefixIcon: const Icon(
                            Icons.category_outlined,
                            size: 20,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 12,
                          ),
                        ),
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem<int>(
                            value: null,
                            child: Text('Todas las categorías'),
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
                            _filterCategoryId = value;
                          });
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  // Filtro por estado de vencimiento
                  DropdownButtonFormField<String>(
                    initialValue: _filterStatus,
                    decoration: InputDecoration(
                      labelText: 'Filtrar por estado',
                      prefixIcon: const Icon(Icons.timer_outlined, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 12,
                      ),
                    ),
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text('Todos los estados'),
                      ),
                      DropdownMenuItem(
                        value: 'Vigente',
                        child: Text('🟢 Vigente'),
                      ),
                      DropdownMenuItem(
                        value: 'Próxima',
                        child: Text('🟡 Próxima a vencer'),
                      ),
                      DropdownMenuItem(
                        value: 'Por vencer',
                        child: Text('🟠 Por vencer (7 días)'),
                      ),
                      DropdownMenuItem(
                        value: 'Vencida',
                        child: Text('🔴 Vencida'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterStatus = value;
                      });
                    },
                  ),
                  if (_hasActiveFilters)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: const Text('Limpiar filtros'),
                      ),
                    ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // ── Lista de medicinas ──
          Expanded(
            child: Consumer<MedicinesService>(
              builder: (context, medService, _) {
                if (medService.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (medService.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(medService.errorMessage!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => medService.fetchMedicines(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (medService.medicines.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.medication_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tienes medicinas registradas',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Toca el botón + para agregar una',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                final filtered = _filterMedicines(medService.medicines);

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 60,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No se encontraron resultados',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Limpiar filtros'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => medService.fetchMedicines(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      return _MedicineCard(medicine: filtered[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MedicineFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  final MedicineModel medicine;
  const _MedicineCard({required this.medicine});

  Color _getStatusColor() {
    switch (medicine.expirationStatus) {
      case 'Vencida':
        return Colors.red;
      case 'Por vencer':
        return Colors.orange;
      case 'Próxima':
        return Colors.amber;
      case 'Vigente':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getFormIcon() {
    switch (medicine.dosageForm) {
      case 'tableta':
        return Icons.circle;
      case 'cápsula':
        return Icons.medication;
      case 'jarabe':
        return Icons.local_drink;
      case 'crema':
        return Icons.clean_hands;
      case 'inyección':
        return Icons.vaccines;
      case 'gotas':
        return Icons.water_drop;
      default:
        return Icons.medication;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.15),
          radius: 28,
          child: Icon(_getFormIcon(), color: statusColor),
        ),
        title: Text(
          medicine.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (medicine.dosage != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${medicine.dosageForm} - ${medicine.dosage}'),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    medicine.expirationStatus,
                    style: TextStyle(
                      fontSize: 12,
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Cant: ${medicine.quantity}',
                    style: TextStyle(fontSize: 12, color: Colors.purple[700]),
                  ),
                ),
              ],
            ),
            if (medicine.daysUntilExpiration != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  medicine.daysUntilExpiration! < 0
                      ? 'Venció hace ${medicine.daysUntilExpiration!.abs()} días'
                      : 'Vence en ${medicine.daysUntilExpiration} días',
                  style: TextStyle(fontSize: 12, color: statusColor),
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (medicine.primaryPhotoUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  '${ApiService.baseUrl.replaceAll('/api', '')}${medicine.primaryPhotoUrl}',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MedicineFormScreen(medicine: medicine),
                    ),
                  );
                } else if (value == 'delete') {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar medicina'),
                      content: Text('¿Eliminar "${medicine.name}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Eliminar',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    Provider.of<MedicinesService>(
                      context,
                      listen: false,
                    ).deleteMedicine(medicine.id!);
                  }
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('✏️ Editar')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('🗑️ Eliminar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
