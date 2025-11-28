import 'dart:developer' as developer;

class Car {
  final int id;
  final String brand;
  final String model;
  final int year;
  final double price;
  final String? vin;
  final DateTime dateAdded;
  final bool isAvailable;

  Car({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    this.vin,
    required this.dateAdded,
    this.isAvailable = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'year': year,
      'price': price,
      'vin': vin,
      'dateAdded': dateAdded.toIso8601String(),
      'isAvailable': isAvailable,
    };
  }

  factory Car.fromJson(Map<String, dynamic> json) {
    developer.log('🔄 Parsing car from JSON: $json');
    
    // Обрабатываем PascalCase и camelCase
    final dynamic idValue = json['Id'] ?? json['id'];
    final dynamic brandValue = json['Brand'] ?? json['brand'];
    final dynamic modelValue = json['Model'] ?? json['model'];
    final dynamic yearValue = json['Year'] ?? json['year'];
    final dynamic priceValue = json['Price'] ?? json['price'];
    final dynamic vinValue = json['Vin'] ?? json['vin'];
    final dynamic dateAddedValue = json['DateAdded'] ?? json['dateAdded'];
    final dynamic isAvailableValue = json['IsAvailable'] ?? json['isAvailable'];

    // Преобразуем ID
    int id;
    if (idValue is int) {
      id = idValue;
    } else if (idValue is String) {
      id = int.tryParse(idValue) ?? 0;
    } else {
      id = 0;
    }

    // Преобразуем цену
    double price;
    if (priceValue is int) {
      price = priceValue.toDouble();
    } else if (priceValue is double) {
      price = priceValue;
    } else if (priceValue is String) {
      price = double.tryParse(priceValue) ?? 0.0;
    } else {
      price = 0.0;
    }

    // Преобразуем год
    int year;
    if (yearValue is int) {
      year = yearValue;
    } else if (yearValue is String) {
      year = int.tryParse(yearValue) ?? DateTime.now().year;
    } else {
      year = DateTime.now().year;
    }

    // Преобразуем дату
    DateTime dateAdded;
    if (dateAddedValue != null) {
      dateAdded = DateTime.tryParse(dateAddedValue) ?? DateTime.now();
    } else {
      dateAdded = DateTime.now();
    }

    // Преобразуем бренд и модель
    String brand = brandValue?.toString() ?? 'Unknown';
    String model = modelValue?.toString() ?? 'Unknown';
    String? vin = vinValue?.toString();
    bool isAvailable = isAvailableValue ?? true;

    developer.log('✅ Parsed car: $brand $model, Year: $year, Price: $price');

    return Car(
      id: id,
      brand: brand,
      model: model,
      year: year,
      price: price,
      vin: vin,
      dateAdded: dateAdded,
      isAvailable: isAvailable,
    );
  }

  @override
  String toString() {
    return 'Car{id: $id, brand: $brand, model: $model, year: $year, price: $price, isAvailable: $isAvailable}';
  }
}