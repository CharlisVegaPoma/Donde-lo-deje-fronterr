// lib/services/locations_service.dart
import 'package:flutter/material.dart';
import 'api_service.dart';

class LocationModel {
  final int? id;
  final String name;
  final String? description;

  LocationModel({this.id, required this.name, this.description});

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    if (description != null) 'description': description,
  };
}

class LocationsService extends ChangeNotifier {
  final ApiService _apiService;

  List<LocationModel> _locations = [];
  bool _isLoading = false;

  List<LocationModel> get locations => _locations;
  bool get isLoading => _isLoading;

  LocationsService(this._apiService);

  Future<void> fetchLocations() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('storage-locations');
      _locations = (response as List)
          .map((l) => LocationModel.fromJson(l))
          .toList();
    } catch (e) {
      // silenciar
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createLocation(String name, {String? description}) async {
    try {
      await _apiService.post('storage-locations', {
        'name': name,
        if (description != null) 'description': description,
        // ?'description': description,
      });
      await fetchLocations();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteLocation(int id) async {
    try {
      await _apiService.delete('storage-locations/$id');
      _locations.removeWhere((l) => l.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
