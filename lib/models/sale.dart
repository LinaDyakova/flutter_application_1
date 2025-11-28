import 'car.dart';
import 'buyer.dart';

class Sale {
  final int id;
  final int carId;
  final int buyerId;
  final DateTime purchaseDate;
  final double purchasePrice;
  final Car? car;
  final Buyer? buyer;

  Sale({
    required this.id,
    required this.carId,
    required this.buyerId,
    required this.purchaseDate,
    required this.purchasePrice,
    this.car,
    this.buyer,
  });

  // УПРОЩЕННЫЙ метод для отправки на сервер
  Map<String, dynamic> toJsonForApi() {
    return {
      'Id': id,
      'CarId': carId,
      'BuyerId': buyerId,
      'PurchaseDate': purchaseDate.toIso8601String(),
      'PurchasePrice': purchasePrice,
    };
  }

  // Для локального хранения используем camelCase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'carId': carId,
      'buyerId': buyerId,
      'purchaseDate': purchaseDate.toIso8601String(),
      'purchasePrice': purchasePrice,
    };
  }

  factory Sale.fromJson(Map<String, dynamic> json) {
    print('🔄 Parsing sale from JSON: $json');
    
    // Обрабатываем PascalCase и camelCase
    final dynamic idValue = json['Id'] ?? json['id'];
    final dynamic carIdValue = json['CarId'] ?? json['carId'];
    final dynamic buyerIdValue = json['BuyerId'] ?? json['buyerId'];
    final dynamic purchaseDateValue = json['PurchaseDate'] ?? json['purchaseDate'];
    final dynamic purchasePriceValue = json['PurchasePrice'] ?? json['purchasePrice'];

    // Преобразуем ID
    int id;
    if (idValue is int) {
      id = idValue;
    } else if (idValue is String) {
      id = int.tryParse(idValue) ?? 0;
    } else {
      id = 0;
    }

    // Преобразуем carId
    int carId;
    if (carIdValue is int) {
      carId = carIdValue;
    } else if (carIdValue is String) {
      carId = int.tryParse(carIdValue) ?? 0;
    } else {
      carId = 0;
    }

    // Преобразуем buyerId
    int buyerId;
    if (buyerIdValue is int) {
      buyerId = buyerIdValue;
    } else if (buyerIdValue is String) {
      buyerId = int.tryParse(buyerIdValue) ?? 0;
    } else {
      buyerId = 0;
    }

    // Преобразуем дату
    DateTime purchaseDate;
    if (purchaseDateValue != null) {
      purchaseDate = DateTime.tryParse(purchaseDateValue) ?? DateTime.now();
    } else {
      purchaseDate = DateTime.now();
    }

    // Преобразуем цену
    double purchasePrice;
    if (purchasePriceValue is int) {
      purchasePrice = purchasePriceValue.toDouble();
    } else if (purchasePriceValue is double) {
      purchasePrice = purchasePriceValue;
    } else if (purchasePriceValue is String) {
      purchasePrice = double.tryParse(purchasePriceValue) ?? 0.0;
    } else {
      purchasePrice = 0.0;
    }

    // Если есть вложенные объекты, парсим их
    Car? car;
    if (json['Car'] != null) {
      try {
        car = Car.fromJson(json['Car']);
      } catch (e) {
        print('❌ Error parsing car in sale: $e');
      }
    }

    Buyer? buyer;
    if (json['Buyer'] != null) {
      try {
        buyer = Buyer.fromJson(json['Buyer']);
      } catch (e) {
        print('❌ Error parsing buyer in sale: $e');
      }
    }

    print('✅ Successfully parsed sale: $id - Car: $carId, Buyer: $buyerId');

    return Sale(
      id: id,
      carId: carId,
      buyerId: buyerId,
      purchaseDate: purchaseDate,
      purchasePrice: purchasePrice,
      car: car,
      buyer: buyer,
    );
  }

  @override
  String toString() {
    return 'Sale{id: $id, carId: $carId, buyerId: $buyerId, purchaseDate: $purchaseDate, purchasePrice: $purchasePrice}';
  }
}