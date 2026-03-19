// lib/screens/items/items_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/items_service.dart';
import '../../services/api_service.dart';
import '../../services/categories_service.dart';
import '../../services/locations_service.dart';
import '../../models/item_model.dart';
import 'item_form_screen.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int? _filterCategoryId;
  int? _filterLocationId;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<ItemsService>(context, listen: false).fetchItems();
        Provider.of<CategoriesService>(
          context,
          listen: false,
        ).fetchCategories();
        Provider.of<LocationsService>(context, listen: false).fetchLocations();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ItemModel> _filterItems(List<ItemModel> items) {
    return items.where((item) {
      // Filtro por búsqueda de texto
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchName = item.name.toLowerCase().contains(query);
        final matchDesc =
            item.description?.toLowerCase().contains(query) ?? false;
        final matchBarcode =
            item.barcode?.toLowerCase().contains(query) ?? false;
        if (!matchName && !matchDesc && !matchBarcode) return false;
      }
      // Filtro por categoría
      if (_filterCategoryId != null && item.categoryId != _filterCategoryId) {
        return false;
      }
      // Filtro por ubicación
      if (_filterLocationId != null && item.locationId != _filterLocationId) {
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
      _filterLocationId = null;
    });
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _filterCategoryId != null ||
      _filterLocationId != null;

  String _getPhotoUrl(String photoUrl) {
    final serverUrl = ApiService.baseUrl.replaceAll('/api', '');
    return '$serverUrl$photoUrl';
  }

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
                      hintText: 'Buscar objetos...',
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
                // Botón de filtros
                Badge(
                  isLabelVisible:
                      _filterCategoryId != null || _filterLocationId != null,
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
                  // Filtro por categoría
                  Consumer<CategoriesService>(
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
                  // Filtro por ubicación
                  Consumer<LocationsService>(
                    builder: (context, locService, _) {
                      return DropdownButtonFormField<int>(
                        initialValue: _filterLocationId,
                        decoration: InputDecoration(
                          labelText: 'Filtrar por ubicación',
                          prefixIcon: const Icon(
                            Icons.location_on_outlined,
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
                            child: Text('Todas las ubicaciones'),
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
                            _filterLocationId = value;
                          });
                        },
                      );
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

          // ── Lista de items ──
          Expanded(
            child: Consumer<ItemsService>(
              builder: (context, itemsService, _) {
                if (itemsService.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (itemsService.errorMessage != null) {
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
                        Text(itemsService.errorMessage!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => itemsService.fetchItems(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (itemsService.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tienes objetos registrados',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Toca el botón + para agregar uno',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                final filtered = _filterItems(itemsService.items);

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
                  onRefresh: () => itemsService.fetchItems(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      return _ItemCard(
                        item: filtered[index],
                        getPhotoUrl: _getPhotoUrl,
                      );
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
            MaterialPageRoute(builder: (_) => const ItemFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final ItemModel item;
  final String Function(String) getPhotoUrl;

  const _ItemCard({required this.item, required this.getPhotoUrl});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 56,
            height: 56,
            child: item.primaryPhotoUrl != null
                ? Image.network(
                    getPhotoUrl(item.primaryPhotoUrl!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.blue[50],
                      child: const Icon(Icons.broken_image, color: Colors.blue),
                    ),
                  )
                : Container(
                    color: Colors.blue[50],
                    child: const Icon(Icons.inventory_2, color: Colors.blue),
                  ),
          ),
        ),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.description != null && item.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  item.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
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
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Cant: ${item.quantity}',
                    style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                  ),
                ),
                if (item.locationName != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '📍 ${item.locationName}',
                      style: TextStyle(fontSize: 12, color: Colors.green[700]),
                    ),
                  ),
                if (item.categoryName != null)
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
                      item.categoryName!,
                      style: TextStyle(fontSize: 12, color: Colors.purple[700]),
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ItemFormScreen(item: item)),
              );
            } else if (value == 'delete') {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Eliminar objeto'),
                  content: Text('¿Eliminar "${item.name}"?'),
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
                Provider.of<ItemsService>(
                  context,
                  listen: false,
                ).deleteItem(item.id!);
              }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('✏️ Editar')),
            const PopupMenuItem(value: 'delete', child: Text('🗑️ Eliminar')),
          ],
        ),
      ),
    );
  }
}
