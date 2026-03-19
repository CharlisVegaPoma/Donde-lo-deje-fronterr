import 'package:flutter/material.dart';
import 'api_service.dart';

class PhotoModel {
  final int id;
  final String photoUrl;
  final bool isPrimary;

  PhotoModel({
    required this.id,
    required this.photoUrl,
    this.isPrimary = false,
  });

  factory PhotoModel.fromJson(Map<String, dynamic> json) {
    return PhotoModel(
      id: json['id'],
      photoUrl: json['photoUrl'],
      isPrimary: json['isPrimary'] ?? false,
    );
  }
}

class PhotosService extends ChangeNotifier {
  final ApiService _apiService;

  PhotosService(this._apiService);

  List<PhotoModel> _photos = [];
  bool _isLoading = false;

  List<PhotoModel> get photos => _photos;
  bool get isLoading => _isLoading;
  PhotoModel? get primaryPhoto => _photos.where((p) => p.isPrimary).firstOrNull;

  // Obtener fotos de un item
  Future<void> fetchItemPhotos(int itemId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiService.get('items/$itemId/photos');
      _photos = (data as List)
          .map((json) => PhotoModel.fromJson(json))
          .toList();
    } catch (e) {
      _photos = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  // Obtener fotos de una medicina
  Future<void> fetchMedicinePhotos(int medicineId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiService.get('medicines/$medicineId/photos');
      _photos = (data as List)
          .map((json) => PhotoModel.fromJson(json))
          .toList();
    } catch (e) {
      _photos = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  // Obtener fotos de una ubicación
  Future<void> fetchLocationPhotos(int locationId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiService.get(
        'storage-locations/$locationId/photos',
      );
      _photos = (data as List)
          .map((json) => PhotoModel.fromJson(json))
          .toList();
    } catch (e) {
      _photos = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  // Agregar foto
  Future<bool> addPhoto(
    String endpoint,
    String base64, {
    bool isPrimary = false,
  }) async {
    try {
      await _apiService.post(endpoint, {
        'photoBase64': base64,
        'isPrimary': isPrimary,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // Eliminar foto
  Future<bool> deletePhoto(String endpoint) async {
    try {
      await _apiService.delete(endpoint);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Marcar como principal
  Future<bool> setPrimary(
    String endpoint,
    int parentId,
    String parentField,
  ) async {
    try {
      await _apiService.put(endpoint, {parentField: parentId});
      return true;
    } catch (e) {
      return false;
    }
  }

  void clearPhotos() {
    _photos = [];
    notifyListeners();
  }
}
