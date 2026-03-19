// lib/services/items_service.dart
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/item_model.dart';

class ItemsService extends ChangeNotifier {
  final ApiService _apiService;

  List<ItemModel> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ItemsService(this._apiService);

  // ── Obtener todos los objetos ──
  Future<void> fetchItems() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('items');
      _items = (response as List)
          .map((item) => ItemModel.fromJson(item))
          .toList();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Crear un objeto ──
  Future<int?> createItem(ItemModel item) async {
    try {
      final response = await _apiService.post('items', item.toJson());
      await fetchItems();
      return response['id'];
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  // ── Actualizar un objeto ──
  Future<bool> updateItem(int id, ItemModel item) async {
    try {
      await _apiService.put('items/$id', item.toJson());
      await fetchItems();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ── Eliminar un objeto ──
  Future<bool> deleteItem(int id) async {
    try {
      await _apiService.delete('items/$id');
      _items.removeWhere((item) => item.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
