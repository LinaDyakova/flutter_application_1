import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/car.dart';
import '../models/buyer.dart';
import '../models/sale.dart';
import 'api_service.dart';
import '../config/api_config.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  final ApiService _apiService = ApiService(baseUrl: ApiConfig.apiBaseUrl);

  static const String _carsKey = 'cars';
  static const String _buyersKey = 'buyers';
  static const String _salesKey = 'sales';

  bool _lastApiStatus = false;
  bool _isCheckingApi = false;

  // Проверка подключения к API с кэшированием и защитой от повторных вызовов
  Future<bool> isApiConnected() async {
    if (_isCheckingApi) {
      return _lastApiStatus;
    }
    
    _isCheckingApi = true;
    try {
      _lastApiStatus = await _apiService.checkConnection();
      if (kDebugMode) {
        print('✅ API статус: $_lastApiStatus');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка проверки API: $e');
      }
      _lastApiStatus = false;
    } finally {
      _isCheckingApi = false;
    }
    return _lastApiStatus;
  }

  // Получить последний статус API (без проверки)
  bool get lastApiStatus => _lastApiStatus;

  // Автомобили - сначала пробуем API, потом локальное хранилище
  Future<List<Car>> getCars() async {
    try {
      if (await isApiConnected()) {
        final cars = await _apiService.getCars();
        await _saveCarsToLocal(cars);
        return cars;
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, используем локальные данные: $e');
      }
    }
    
    final localCars = await _getCarsFromLocal();
    return localCars;
  }

  Future<void> saveCar(Car car) async {
    try {
      if (await isApiConnected()) {
        await _apiService.addCar(car);
        if (kDebugMode) {
          print('✅ Автомобиль сохранен через API');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, сохраняем локально: $e');
      }
    }
    
    await _addCarToLocal(car);
    if (kDebugMode) {
      print('📁 Автомобиль сохранен локально');
    }
  }

  // ДОБАВЛЕНО: Метод для обновления автомобиля
  Future<void> updateCar(Car car) async {
    try {
      if (await isApiConnected()) {
        await _apiService.updateCar(car);
        if (kDebugMode) {
          print('✅ Автомобиль обновлен через API');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, обновляем локально: $e');
      }
    }
    
    await _updateCarInLocal(car);
    if (kDebugMode) {
      print('📁 Автомобиль обновлен локально');
    }
  }

  Future<void> deleteCar(int carId) async {
    try {
      if (await isApiConnected()) {
        await _apiService.deleteCar(carId);
        if (kDebugMode) {
          print('✅ Автомобиль удален через API');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, удаляем локально: $e');
      }
    }
    
    await _deleteCarFromLocal(carId);
    if (kDebugMode) {
      print('📁 Автомобиль удален локально');
    }
  }

  // Покупатели - аналогичная логика
  Future<List<Buyer>> getBuyers() async {
    try {
      if (await isApiConnected()) {
        final buyers = await _apiService.getBuyers();
        await _saveBuyersToLocal(buyers);
        if (kDebugMode) {
          print('✅ Получено ${buyers.length} покупателей с API');
        }
        return buyers;
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, используем локальные данные: $e');
      }
    }
    
    final localBuyers = await _getBuyersFromLocal();
    if (kDebugMode) {
      print('📁 Используем ${localBuyers.length} локальных покупателей');
    }
    return localBuyers;
  }

  Future<void> saveBuyer(Buyer buyer) async {
    try {
      if (await isApiConnected()) {
        final savedBuyer = await _apiService.addBuyer(buyer);
        // Используем сохраненного покупателя с сервера (с ID)
        await _addBuyerToLocal(savedBuyer);
        if (kDebugMode) {
          print('✅ Покупатель сохранен через API');
        }
        return;
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Ошибка при сохранении через API, сохраняем локально: $e');
      }
    }
    
    // Если API недоступно или произошла ошибка, сохраняем локально исходного покупателя
    await _addBuyerToLocal(buyer);
    if (kDebugMode) {
      print('📁 Покупатель сохранен локально');
    }
  }

// ДОБАВЛЕНО: Метод для обновления покупателя
Future<void> updateBuyer(Buyer buyer) async {
  try {
    if (await isApiConnected()) {
      final updatedBuyer = await _apiService.updateBuyer(buyer);
      await _updateBuyerInLocal(updatedBuyer);
      if (kDebugMode) {
        print('✅ Покупатель обновлен через API');
      }
      return;
    }
  } catch (e) {
    if (kDebugMode) {
      print('⚠️ Ошибка при обновлении через API, обновляем локально: $e');
    }
  }
  
  // Если API недоступно или произошла ошибка, обновляем локально
  await _updateBuyerInLocal(buyer);
  if (kDebugMode) {
    print('📁 Покупатель обновлен локально');
  }
}

  Future<void> deleteBuyer(int buyerId) async {
    try {
      if (await isApiConnected()) {
        await _apiService.deleteBuyer(buyerId);
        if (kDebugMode) {
          print('✅ Покупатель удален через API');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, удаляем локально: $e');
      }
    }
    
    await _deleteBuyerFromLocal(buyerId);
    if (kDebugMode) {
      print('📁 Покупатель удален локально');
    }
  }

  // Продажи - работа со связью многие-ко-многим
  Future<List<Sale>> getSales() async {
    try {
      if (await isApiConnected()) {
        final sales = await _apiService.getSales();
        await _saveSalesToLocal(sales);
        if (kDebugMode) {
          print('✅ Получено ${sales.length} продаж с API');
        }
        return sales;
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, используем локальные данные продаж: $e');
      }
    }
    
    final localSales = await _getSalesFromLocal();
    if (kDebugMode) {
      print('📁 Используем ${localSales.length} локальных продаж');
    }
    return localSales;
  }

  Future<void> saveSale(Sale sale) async {
    try {
      if (await isApiConnected()) {
        try {
          final savedSale = await _apiService.addSale(sale);
          // Используем сохраненную продажу с сервера
          await _addSaleToLocal(savedSale);
          if (kDebugMode) {
            print('✅ Продажа сохранена через API');
          }
          return;
        } catch (apiError) {
          print('⚠️ API error, saving locally: $apiError');
          // При ошибке API сохраняем локально
          await _addSaleToLocal(sale);
          rethrow; // Пробрасываем ошибку дальше
        }
      } else {
        // Если API недоступно, сохраняем локально
        await _addSaleToLocal(sale);
        if (kDebugMode) {
          print('📁 Продажа сохранена локально (API недоступно)');
        }
      }
    } catch (e) {
      print('❌ Error saving sale: $e');
      // В любом случае сохраняем локально как fallback
      await _addSaleToLocal(sale);
      print('📁 Продажа сохранена локально как fallback');
      throw Exception('Ошибка при сохранении продажи: $e');
    }
  }

  Future<void> updateSale(Sale sale) async {
  try {
    if (await isApiConnected()) {
      final updatedSale = await _apiService.updateSale(sale);
      await _updateSaleInLocal(updatedSale);
      if (kDebugMode) {
        print('✅ Продажа обновлена через API');
      }
      return;
    }
  } catch (e) {
    if (kDebugMode) {
      print('⚠️ Ошибка при обновлении через API, обновляем локально: $e');
    }
  }
  
  await _updateSaleInLocal(sale);
  if (kDebugMode) {
    print('📁 Продажа обновлена локально');
  }
}

  Future<void> deleteSale(int saleId) async {
    try {
      if (await isApiConnected()) {
        await _apiService.deleteSale(saleId);
        if (kDebugMode) {
          print('✅ Продажа удалена через API');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно, удаляем продажу локально: $e');
      }
    }
    
    await _deleteSaleFromLocal(saleId);
    if (kDebugMode) {
      print('📁 Продажа удалена локально');
    }
  }

  // Дополнительные методы для связей
  Future<List<Sale>> getSalesByCar(int carId) async {
    try {
      if (await isApiConnected()) {
        return await _apiService.getSalesByCar(carId);
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно для загрузки продаж автомобиля: $e');
      }
    }
    
    final allSales = await _getSalesFromLocal();
    return allSales.where((sale) => sale.carId == carId).toList();
  }

  Future<List<Sale>> getSalesByBuyer(int buyerId) async {
    try {
      if (await isApiConnected()) {
        return await _apiService.getSalesByBuyer(buyerId);
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ API недоступно для загрузки продаж покупателя: $e');
      }
    }
    
    final allSales = await _getSalesFromLocal();
    return allSales.where((sale) => sale.buyerId == buyerId).toList();
  }

  // Локальные методы для работы с SharedPreferences
  Future<List<Car>> _getCarsFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final carsJson = prefs.getStringList(_carsKey) ?? [];
      final cars = carsJson.map((json) => Car.fromJson(jsonDecode(json))).toList();
      return cars;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка чтения локальных автомобилей: $e');
      }
      return [];
    }
  }

  Future<void> _saveCarsToLocal(List<Car> cars) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _carsKey,
        cars.map((car) => jsonEncode(car.toJson())).toList(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка сохранения автомобилей: $e');
      }
    }
  }

  Future<void> _addCarToLocal(Car car) async {
    try {
      final cars = await _getCarsFromLocal();
      cars.removeWhere((c) => c.id == car.id);
      cars.add(car);
      await _saveCarsToLocal(cars);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка добавления автомобиля: $e');
      }
    }
  }

  // ДОБАВЛЕНО: Метод для обновления автомобиля в локальном хранилище
  Future<void> _updateCarInLocal(Car car) async {
    try {
      final cars = await _getCarsFromLocal();
      final index = cars.indexWhere((c) => c.id == car.id);
      if (index != -1) {
        cars[index] = car;
        await _saveCarsToLocal(cars);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка обновления автомобиля в локальном хранилище: $e');
      }
    }
  }

  Future<void> _deleteCarFromLocal(int carId) async {
    try {
      final cars = await _getCarsFromLocal();
      cars.removeWhere((car) => car.id == carId);
      await _saveCarsToLocal(cars);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка удаления автомобиля: $e');
      }
    }
  }

  Future<List<Buyer>> _getBuyersFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final buyersJson = prefs.getStringList(_buyersKey) ?? [];
      final buyers = buyersJson.map((json) => Buyer.fromJson(jsonDecode(json))).toList();
      return buyers;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка чтения локальных покупателей: $e');
      }
      return [];
    }
  }

  Future<void> _saveBuyersToLocal(List<Buyer> buyers) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _buyersKey,
        buyers.map((buyer) => jsonEncode(buyer.toJson())).toList(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка сохранения покупателей: $e');
      }
    }
  }

  Future<void> _addBuyerToLocal(Buyer buyer) async {
    try {
      final buyers = await _getBuyersFromLocal();
      buyers.removeWhere((b) => b.id == buyer.id);
      buyers.add(buyer);
      await _saveBuyersToLocal(buyers);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка добавления покупателя: $e');
      }
    }
  }

  // ДОБАВЛЕНО: Метод для обновления покупателя в локальном хранилище
  Future<void> _updateBuyerInLocal(Buyer buyer) async {
    try {
      final buyers = await _getBuyersFromLocal();
      final index = buyers.indexWhere((b) => b.id == buyer.id);
      if (index != -1) {
        buyers[index] = buyer;
        await _saveBuyersToLocal(buyers);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка обновления покупателя в локальном хранилище: $e');
      }
    }
  }

  Future<void> _deleteBuyerFromLocal(int buyerId) async {
    try {
      final buyers = await _getBuyersFromLocal();
      buyers.removeWhere((buyer) => buyer.id == buyerId);
      await _saveBuyersToLocal(buyers);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка удаления покупателя: $e');
      }
    }
  }

  // Локальные методы для продаж
  Future<List<Sale>> _getSalesFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final salesJson = prefs.getStringList(_salesKey) ?? [];
      final sales = salesJson.map((json) => Sale.fromJson(jsonDecode(json))).toList();
      return sales;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка чтения локальных продаж: $e');
      }
      return [];
    }
  }

  Future<void> _saveSalesToLocal(List<Sale> sales) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _salesKey,
        sales.map((sale) => jsonEncode(sale.toJson())).toList(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка сохранения продаж: $e');
      }
    }
  }

  Future<void> _addSaleToLocal(Sale sale) async {
    try {
      final sales = await _getSalesFromLocal();
      sales.removeWhere((s) => s.id == sale.id);
      sales.add(sale);
      await _saveSalesToLocal(sales);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка добавления продажи: $e');
      }
    }
  }

  // ДОБАВЛЕНО: Метод для обновления продажи в локальном хранилище
  Future<void> _updateSaleInLocal(Sale sale) async {
    try {
      final sales = await _getSalesFromLocal();
      final index = sales.indexWhere((s) => s.id == sale.id);
      if (index != -1) {
        sales[index] = sale;
        await _saveSalesToLocal(sales);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка обновления продажи в локальном хранилище: $e');
      }
    }
  }

  Future<void> _deleteSaleFromLocal(int saleId) async {
    try {
      final sales = await _getSalesFromLocal();
      sales.removeWhere((sale) => sale.id == saleId);
      await _saveSalesToLocal(sales);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка удаления продажи: $e');
      }
    }
  }

  // Очистка всех локальных данных
  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_carsKey);
      await prefs.remove(_buyersKey);
      await prefs.remove(_salesKey);
      if (kDebugMode) {
        print('🗑️ Все локальные данные очищены');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка очистки данных: $e');
      }
    }
  }

  // Синхронизация локальных данных с API при восстановлении соединения
  Future<void> syncLocalDataWithApi() async {
    if (!await isApiConnected()) {
      if (kDebugMode) {
        print('⚠️ API недоступно для синхронизации');
      }
      return;
    }

    try {
      if (kDebugMode) {
        print('🔄 Начало синхронизации данных с API...');
      }

      final apiCars = await _apiService.getCars();
      final apiBuyers = await _apiService.getBuyers();
      final apiSales = await _apiService.getSales();

      final localCars = await _getCarsFromLocal();
      final localBuyers = await _getBuyersFromLocal();
      final localSales = await _getSalesFromLocal();

      final mergedCars = _mergeData(localCars, apiCars);
      final mergedBuyers = _mergeData(localBuyers, apiBuyers);
      final mergedSales = _mergeData(localSales, apiSales);

      await _saveCarsToLocal(mergedCars);
      await _saveBuyersToLocal(mergedBuyers);
      await _saveSalesToLocal(mergedSales);

      if (kDebugMode) {
        print('✅ Синхронизация завершена:');
        print('   Автомобили: ${mergedCars.length}');
        print('   Покупатели: ${mergedBuyers.length}');
        print('   Продажи: ${mergedSales.length}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Ошибка синхронизации с API: $e');
      }
    }
  }

  // Вспомогательный метод для объединения данных
  List<T> _mergeData<T>(List<T> localData, List<T> apiData) {
    return apiData.isNotEmpty ? apiData : localData;
  }

  // Получить статистику по данным
  Future<Map<String, dynamic>> getDataStats() async {
    final cars = await _getCarsFromLocal();
    final buyers = await _getBuyersFromLocal();
    final sales = await _getSalesFromLocal();
    
    final totalRevenue = sales.fold(0.0, (sum, sale) => sum + sale.purchasePrice);
    final averageSalePrice = sales.isNotEmpty ? totalRevenue / sales.length : 0;
    
    return {
      'cars': cars.length,
      'buyers': buyers.length,
      'sales': sales.length,
      'totalRevenue': totalRevenue,
      'averageSalePrice': averageSalePrice,
      'availableCars': cars.where((car) => car.isAvailable).length,
      'soldCars': cars.where((car) => !car.isAvailable).length,
    };
  }

  // Проверка наличия локальных данных
  Future<bool> hasLocalData() async {
    final cars = await _getCarsFromLocal();
    final buyers = await _getBuyersFromLocal();
    final sales = await _getSalesFromLocal();
    return cars.isNotEmpty || buyers.isNotEmpty || sales.isNotEmpty;
  }
}