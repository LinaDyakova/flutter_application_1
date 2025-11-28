import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/car.dart';
import '../models/buyer.dart';
import '../models/sale.dart';

class ApiService {
  final String baseUrl;

  ApiService({required this.baseUrl});

  // Специальный клиент для обхода CORS в веб-версии
  static http.Client get httpClient {
    return http.Client();
  }

  // Проверка подключения к API с обработкой CORS
  Future<bool> checkConnection() async {
    try {
      final response = await httpClient.get(
        Uri.parse(ApiConfig.healthCheckEndpoint),
        headers: ApiConfig.headers,
      ).timeout(const Duration(seconds: 3));

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        developer.log('❌ Ошибка проверки подключения: $e');
      }
      return false;
    }
  }

  // Универсальный метод для GET запросов
  Future<http.Response> _get(String endpoint) async {
    try {
      final response = await httpClient.get(
        Uri.parse(endpoint),
        headers: ApiConfig.headers,
      ).timeout(const Duration(seconds: 5));

      return response;
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // Универсальный метод для POST запросов
  Future<http.Response> _post(String endpoint, dynamic data) async {
    try {
      developer.log('📤 Sending POST to $endpoint with data: $data');
      
      final response = await httpClient.post(
        Uri.parse(endpoint),
        headers: ApiConfig.headers,
        body: json.encode(data),
      ).timeout(const Duration(seconds: 5));

      developer.log('📥 Response status: ${response.statusCode}');
      developer.log('📥 Response body: ${response.body}');

      return response;
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // Универсальный метод для PUT запросов (обновление)
  Future<http.Response> _put(String endpoint, dynamic data) async {
    try {
      developer.log('📤 Sending PUT to $endpoint with data: $data');
      
      final response = await httpClient.put(
        Uri.parse(endpoint),
        headers: ApiConfig.headers,
        body: json.encode(data),
      ).timeout(const Duration(seconds: 5));

      developer.log('📥 Response status: ${response.statusCode}');
      developer.log('📥 Response body: ${response.body}');

      return response;
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // Универсальный метод для DELETE запросов
  Future<http.Response> _delete(String endpoint) async {
    try {
      final response = await httpClient.delete(
        Uri.parse(endpoint),
        headers: ApiConfig.headers,
      ).timeout(const Duration(seconds: 5));

      return response;
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // Работа с автомобилями через API
  Future<List<Car>> getCars() async {
    try {
      final response = await _get(ApiConfig.carsEndpoint);
      
      developer.log('🚗 API Response status: ${response.statusCode}');
      developer.log('🚗 API Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        developer.log('🚗 Parsing ${data.length} cars from API');
        
        final cars = data.map((json) {
          try {
            final car = Car.fromJson(json);
            developer.log('✅ Successfully parsed car: ${car.brand} ${car.model} - ${car.price}');
            return car;
          } catch (e) {
            developer.log('❌ Error parsing car: $e');
            developer.log('❌ Problematic JSON: $json');
            return Car(
              id: json['Id'] ?? json['id'] ?? 0,
              brand: json['Brand'] ?? json['brand'] ?? 'Unknown',
              model: json['Model'] ?? json['model'] ?? 'Unknown', 
              year: json['Year'] ?? json['year'] ?? DateTime.now().year,
              price: (json['Price'] ?? json['price'] ?? 0).toDouble(),
              vin: json['Vin'] ?? json['vin'],
              dateAdded: json['DateAdded'] ?? json['dateAdded'] != null 
                  ? DateTime.tryParse(json['DateAdded'] ?? json['dateAdded']) ?? DateTime.now()
                  : DateTime.now(),
            );
          }
        }).toList();
        
        developer.log('🚗 Successfully parsed ${cars.length} cars');
        return cars;
      } else {
        throw Exception('Не удалось загрузить автомобили: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error loading cars: $e');
      throw Exception('Ошибка при загрузке автомобилей: $e');
    }
  }

  Future<Car> addCar(Car car) async {
    try {
      // Используем PascalCase для бэкенда
      final carData = {
        'Brand': car.brand,
        'Model': car.model,
        'Year': car.year,
        'Price': car.price,
        'Vin': car.vin,
      };

      final response = await _post(ApiConfig.carsEndpoint, carData);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Car.fromJson(json.decode(response.body));
      } else {
        throw Exception('Не удалось добавить автомобиль: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Ошибка при добавлении автомобиля: $e');
    }
  }

  // ДОБАВЛЕНО: Метод для обновления автомобиля
  Future<Car> updateCar(Car car) async {
    try {
      final carData = {
        'Id': car.id,
        'Brand': car.brand,
        'Model': car.model,
        'Year': car.year,
        'Price': car.price,
        'Vin': car.vin,
        'DateAdded': car.dateAdded.toIso8601String(),
        'IsAvailable': car.isAvailable,
      };

      final response = await _put('${ApiConfig.carsEndpoint}/${car.id}', carData);

      if (response.statusCode == 200) {
        return Car.fromJson(json.decode(response.body));
      } else {
        throw Exception('Не удалось обновить автомобиль: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Ошибка при обновлении автомобиля: $e');
    }
  }

  Future<void> deleteCar(int carId) async {
    try {
      final response = await _delete('${ApiConfig.carsEndpoint}/$carId');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Не удалось удалить автомобиль: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка при удалении автомобиля: $e');
    }
  }

  // Работа с покупателями через API
  Future<List<Buyer>> getBuyers() async {
    try {
      final response = await _get(ApiConfig.buyersEndpoint);

      developer.log('👥 API Response status: ${response.statusCode}');
      developer.log('👥 API Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        developer.log('👥 Parsing ${data.length} buyers from API');
        
        final buyers = data.map((json) {
          try {
            final buyer = Buyer.fromJson(json);
            developer.log('✅ Successfully parsed buyer: ${buyer.fullName} - ${buyer.email}');
            return buyer;
          } catch (e) {
            developer.log('❌ Error parsing buyer: $e');
            developer.log('❌ Problematic JSON: $json');
            return Buyer(
              id: json['Id'] ?? json['id'] ?? 0,
              fullName: json['FullName'] ?? json['fullName'] ?? 'Unknown',
              email: json['Email'] ?? json['email'] ?? '',
              phone: json['Phone'] ?? json['phone'],
              address: json['Address'] ?? json['address'],
              registrationDate: json['RegistrationDate'] ?? json['registrationDate'] != null
                  ? DateTime.tryParse(json['RegistrationDate'] ?? json['registrationDate'])
                  : null,
            );
          }
        }).toList();

        developer.log('👥 Successfully parsed ${buyers.length} buyers');
        return buyers;
      } else {
        throw Exception('Не удалось загрузить покупателей: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error loading buyers: $e');
      throw Exception('Ошибка при загрузке покупателей: $e');
    }
  }

  Future<Buyer> addBuyer(Buyer buyer) async {
    try {
      // Используем PascalCase для бэкенда
      final response = await _post(ApiConfig.buyersEndpoint, buyer.toJsonForApi());

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Buyer.fromJson(json.decode(response.body));
      } else {
        throw Exception('Не удалось добавить покупателя: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Ошибка при добавлении покупателя: $e');
    }
  }

  // ДОБАВЛЕНО: Метод для обновления покупателя
Future<Buyer> updateBuyer(Buyer buyer) async {
  try {
    // Используем упрощенный формат для обновления
    final buyerData = buyer.toJsonForUpdate();
    
    print('📤 Sending PUT to ${ApiConfig.buyersEndpoint}/${buyer.id} with data: $buyerData');

    final response = await _put('${ApiConfig.buyersEndpoint}/${buyer.id}', buyerData);

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      print('✅ Buyer updated successfully via API');
      return Buyer.fromJson(responseData);
    } else {
      final errorBody = response.body;
      print('❌ Failed to update buyer: ${response.statusCode} - $errorBody');
      throw Exception('Не удалось обновить покупателя: ${response.statusCode} - $errorBody');
    }
  } catch (e) {
    print('❌ Error updating buyer via API: $e');
    throw Exception('Ошибка при обновлении покупателя: $e');
  }
}

  Future<void> deleteBuyer(int buyerId) async {
    try {
      final response = await _delete('${ApiConfig.buyersEndpoint}/$buyerId');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Не удалось удалить покупателя: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка при удалении покупателя: $e');
    }
  }

  // Продажи - работа со связью многие-ко-многим
  Future<List<Sale>> getSales() async {
    try {
      final response = await _get(ApiConfig.salesEndpoint);
      
      developer.log('🛒 API Response status: ${response.statusCode}');
      developer.log('🛒 API Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        developer.log('🛒 Parsing ${data.length} sales from API');
        
        final sales = data.map((json) {
          try {
            final sale = Sale.fromJson(json);
            developer.log('✅ Successfully parsed sale: ${sale.id} - Car: ${sale.carId}, Buyer: ${sale.buyerId}');
            return sale;
          } catch (e) {
            developer.log('❌ Error parsing sale: $e');
            developer.log('❌ Problematic JSON: $json');
            return Sale(
              id: json['Id'] ?? json['id'] ?? 0,
              carId: json['CarId'] ?? json['carId'] ?? 0,
              buyerId: json['BuyerId'] ?? json['buyerId'] ?? 0,
              purchaseDate: DateTime.now(),
              purchasePrice: (json['PurchasePrice'] ?? json['purchasePrice'] ?? 0).toDouble(),
            );
          }
        }).toList();
        
        developer.log('🛒 Successfully parsed ${sales.length} sales');
        return sales;
      } else {
        throw Exception('Не удалось загрузить продажи: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error loading sales: $e');
      throw Exception('Ошибка при загрузке продаж: $e');
    }
  }

  // ИСПРАВЛЕННЫЙ метод добавления продажи
  Future<Sale> addSale(Sale sale) async {
    try {
      // Создаем упрощенный объект для API без вложенных объектов
      final saleData = {
        'Id': 0, // Сервер сам генерирует ID
        'CarId': sale.carId,
        'BuyerId': sale.buyerId,
        'PurchaseDate': sale.purchaseDate.toIso8601String(),
        'PurchasePrice': sale.purchasePrice,
      };

      print('📤 Sending sale to API: CarId=${sale.carId}, BuyerId=${sale.buyerId}');

      final response = await _post(ApiConfig.salesCreateEndpoint, saleData);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('✅ Sale added successfully via API');
        return Sale.fromJson(responseData);
      } else {
        final errorBody = response.body;
        print('❌ Failed to add sale: ${response.statusCode} - $errorBody');
        throw Exception('Не удалось добавить продажу: ${response.statusCode} - $errorBody');
      }
    } catch (e) {
      print('❌ Error adding sale via API: $e');
      throw Exception('Ошибка при добавлении продажи: $e');
    }
  }

  // ДОБАВЛЕНО: Метод для обновления продажи
Future<Sale> updateSale(Sale sale) async {
  try {
    final saleData = {
      'Id': sale.id,
      'CarId': sale.carId,
      'BuyerId': sale.buyerId,
      'PurchaseDate': sale.purchaseDate.toIso8601String(),
      'PurchasePrice': sale.purchasePrice,
    };

    print('📤 Sending PUT to ${ApiConfig.salesEndpoint}/${sale.id} with data: $saleData');

    final response = await _put('${ApiConfig.salesEndpoint}/${sale.id}', saleData);

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      print('✅ Sale updated successfully via API');
      return Sale.fromJson(responseData);
    } else {
      final errorBody = response.body;
      print('❌ Failed to update sale: ${response.statusCode} - $errorBody');
      throw Exception('Не удалось обновить продажу: ${response.statusCode} - $errorBody');
    }
  } catch (e) {
    print('❌ Error updating sale via API: $e');
    throw Exception('Ошибка при обновлении продажи: $e');
  }
}

  Future<void> deleteSale(int saleId) async {
    try {
      final response = await _delete('${ApiConfig.salesDeleteEndpoint}/$saleId');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Не удалось удалить продажу: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка при удалении продажи: $e');
    }
  }

  // Дополнительные методы для работы со связями
  Future<List<Sale>> getSalesByCar(int carId) async {
    try {
      final response = await _get('${ApiConfig.salesEndpoint}/car/$carId');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Sale.fromJson(json)).toList();
      } else {
        throw Exception('Не удалось загрузить продажи для автомобиля: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка при загрузке продаж автомобиля: $e');
    }
  }

  Future<List<Sale>> getSalesByBuyer(int buyerId) async {
    try {
      final response = await _get('${ApiConfig.salesEndpoint}/buyer/$buyerId');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Sale.fromJson(json)).toList();
      } else {
        throw Exception('Не удалось загрузить продажи для покупателя: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка при загрузке продаж покупателя: $e');
    }
  }
}