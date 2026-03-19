// lib/services/categories_service.dart
import 'package:flutter/material.dart';
import 'api_service.dart';

class CategoryModel {
  final int? id;
  final String name;
  final String? description;
  final String? icon;
  final String? color;

  CategoryModel({
    this.id,
    required this.name,
    this.description,
    this.icon,
    this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      color: json['color'],
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    if (description != null) 'description': description,
    if (icon != null) 'icon': icon,
    if (color != null) 'color': color,
  };
}

class CategoriesService extends ChangeNotifier {
  final ApiService _apiService;
  final String _endpoint;

  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  // endpoint: 'categories' para objetos, 'medicine-categories' para medicinas
  CategoriesService(this._apiService, this._endpoint);

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get(_endpoint);
      _categories = (response as List)
          .map((c) => CategoryModel.fromJson(c))
          .toList();
    } catch (e) {
      // silenciar error si no hay categorías
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createCategory(String name, {String? description}) async {
    try {
      await _apiService.post(_endpoint, {
        'name': name,
        if (description != null) 'description': description,
        // ?'description': description,
      });
      await fetchCategories();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      await _apiService.delete('$_endpoint/$id');
      _categories.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
