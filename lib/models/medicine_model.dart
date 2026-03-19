// lib/models/medicine_model.dart
class MedicineModel {
  final int? id;
  final String name;
  final String? description;
  final String? dosage;
  final String dosageForm;
  final int quantity;
  final String? quantityUnit;
  final String expirationDate;
  final String? purchaseDate;
  final double? purchasePrice;
  final String? barcode;
  final bool prescriptionRequired;
  final String? notes;
  final List<Map<String, dynamic>> photos;
  final int? medicineCategoryId;
  final int? locationId;
  final String? categoryName;
  final String? locationName;
  final int? daysUntilExpiration;

  MedicineModel({
    this.id,
    required this.name,
    this.description,
    this.dosage,
    this.dosageForm = 'tableta',
    this.quantity = 1,
    this.quantityUnit,
    required this.expirationDate,
    this.purchaseDate,
    this.purchasePrice,
    this.barcode,
    this.prescriptionRequired = false,
    this.notes,
    this.photos = const [],
    this.medicineCategoryId,
    this.locationId,
    this.categoryName,
    this.locationName,
    this.daysUntilExpiration,
  });

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    // Calcular días hasta el vencimiento
    int? daysUntil;
    if (json['expirationDate'] != null) {
      final expDate = DateTime.tryParse(json['expirationDate']);
      if (expDate != null) {
        daysUntil = expDate.difference(DateTime.now()).inDays;
      }
    }

    return MedicineModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      dosage: json['dosage'],
      dosageForm: json['dosageForm'] ?? 'tableta',
      quantity: json['quantity'] ?? 1,
      quantityUnit: json['quantityUnit'],
      expirationDate: json['expirationDate'] ?? '',
      purchaseDate: json['purchaseDate'],
      purchasePrice: json['purchasePrice'] != null
          ? double.tryParse(json['purchasePrice'].toString())
          : null,
      barcode: json['barcode'],
      prescriptionRequired: json['prescriptionRequired'] ?? false,
      notes: json['notes'],
      photos: json['photos'] != null
          ? List<Map<String, dynamic>>.from(json['photos'])
          : [],
      medicineCategoryId: json['medicineCategoryId'],
      locationId: json['locationId'],
      categoryName: json['medicineCategory']?['name'],
      locationName: json['location']?['name'],
      daysUntilExpiration: daysUntil,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'dosage': dosage,
      'dosageForm': dosageForm,
      'quantity': quantity,
      'quantityUnit': quantityUnit,
      'expirationDate': expirationDate,
      if (purchaseDate != null) 'purchaseDate': purchaseDate,
      if (purchasePrice != null) 'purchasePrice': purchasePrice,
      if (barcode != null) 'barcode': barcode,
      'prescriptionRequired': prescriptionRequired,
      if (notes != null) 'notes': notes,
      if (medicineCategoryId != null) 'medicineCategoryId': medicineCategoryId,
      if (locationId != null) 'locationId': locationId,
    };
  }

  // Helper: estado del vencimiento
  String get expirationStatus {
    if (daysUntilExpiration == null) return 'Sin fecha';
    if (daysUntilExpiration! < 0) return 'Vencida';
    if (daysUntilExpiration! <= 7) return 'Por vencer';
    if (daysUntilExpiration! <= 30) return 'Próxima';
    return 'Vigente';
  }

  // Helper: color según estado
  String get expirationColor {
    if (daysUntilExpiration == null) return 'grey';
    if (daysUntilExpiration! < 0) return 'red';
    if (daysUntilExpiration! <= 7) return 'orange';
    if (daysUntilExpiration! <= 30) return 'yellow';
    return 'green';
  }

  String? get primaryPhotoUrl {
    final primary = photos.where((p) => p['isPrimary'] == true).toList();
    if (primary.isNotEmpty) return primary.first['photoUrl'];
    if (photos.isNotEmpty) return photos.first['photoUrl'];
    return null;
  }
}
