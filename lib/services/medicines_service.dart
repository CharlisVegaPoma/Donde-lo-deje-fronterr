// lib/services/medicines_service.dart
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/medicine_model.dart';

class MedicinesService extends ChangeNotifier {
  final ApiService _apiService;

  List<MedicineModel> _medicines = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MedicineModel> get medicines => _medicines;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Medicinas filtradas por estado
  List<MedicineModel> get expiredMedicines =>
      _medicines.where((m) => m.expirationStatus == 'Vencida').toList();

  List<MedicineModel> get expiringMedicines =>
      _medicines.where((m) => m.expirationStatus == 'Por vencer').toList();

  List<MedicineModel> get validMedicines => _medicines
      .where(
        (m) =>
            m.expirationStatus == 'Vigente' || m.expirationStatus == 'Próxima',
      )
      .toList();

  MedicinesService(this._apiService);

  // ── Obtener todas las medicinas ──
  Future<void> fetchMedicines() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('medicines');
      _medicines = (response as List)
          .map((med) => MedicineModel.fromJson(med))
          .toList();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Crear una medicina ──

  Future<int?> createMedicine(MedicineModel medicine) async {
    try {
      final response = await _apiService.post('medicines', medicine.toJson());
      await fetchMedicines();
      return response['id'];
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  // ── Actualizar una medicina ──
  Future<bool> updateMedicine(int id, MedicineModel medicine) async {
    try {
      await _apiService.put('medicines/$id', medicine.toJson());
      await fetchMedicines();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ── Eliminar una medicina ──
  Future<bool> deleteMedicine(int id) async {
    try {
      await _apiService.delete('medicines/$id');
      _medicines.removeWhere((med) => med.id == id);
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
