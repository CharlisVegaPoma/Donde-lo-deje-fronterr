// lib/models/item_model.dart
class ItemModel {
  final int? id;
  final String name;
  final String? description;
  final int quantity;
  final int? categoryId;
  final int? locationId;
  final String? barcode;
  final String? purchaseDate;
  final double? purchasePrice;
  final String? notes;
  final String? categoryName;
  final String? locationName;
  final List<Map<String, dynamic>> photos;

  ItemModel({
    this.id,
    required this.name,
    this.description,
    this.quantity = 1,
    this.categoryId,
    this.locationId,
    this.barcode,
    this.purchaseDate,
    this.purchasePrice,
    this.notes,
    this.categoryName,
    this.locationName,
    this.photos = const [],
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      quantity: json['quantity'] ?? 1,
      categoryId: json['categoryId'],
      locationId: json['locationId'],
      barcode: json['barcode'],
      purchaseDate: json['purchaseDate'],
      purchasePrice: json['purchasePrice'] != null
          ? double.tryParse(json['purchasePrice'].toString())
          : null,
      notes: json['notes'],
      categoryName: json['category']?['name'],
      locationName: json['location']?['name'],
      photos: json['photos'] != null
          ? List<Map<String, dynamic>>.from(json['photos'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'quantity': quantity,
      if (categoryId != null) 'categoryId': categoryId,
      if (locationId != null) 'locationId': locationId,
      if (barcode != null) 'barcode': barcode,
      if (purchaseDate != null) 'purchaseDate': purchaseDate,
      if (purchasePrice != null) 'purchasePrice': purchasePrice,
      if (notes != null) 'notes': notes,
    };
  }

  String? get primaryPhotoUrl {
    final primary = photos.where((p) => p['isPrimary'] == true).toList();
    if (primary.isNotEmpty) return primary.first['photoUrl'];
    if (photos.isNotEmpty) return photos.first['photoUrl'];
    return null;
  }
}
