import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    // Для production
    if (const bool.fromEnvironment('dart.vm.product')) {
      return 'http://localhost:52172';
    }
    // Для локальной разработки (включая web в Edge)
    else {
      return 'http://localhost:5186';
    }
  }
  
  static String get apiBaseUrl => '$baseUrl/api';
  
  // Endpoints для автомобилей
  static String get carsEndpoint => '$apiBaseUrl/cars';
  static String get carsByIdEndpoint => '$apiBaseUrl/cars';
  static String get carsCreateEndpoint => '$apiBaseUrl/cars';
  static String get carsUpdateEndpoint => '$apiBaseUrl/cars';
  static String get carsDeleteEndpoint => '$apiBaseUrl/cars';
  
  // Endpoints для покупателей
  static String get buyersEndpoint => '$apiBaseUrl/buyers';
  static String get buyersByIdEndpoint => '$apiBaseUrl/buyers';
  static String get buyersCreateEndpoint => '$apiBaseUrl/buyers';
  static String get buyersUpdateEndpoint => '$apiBaseUrl/buyers';
  static String get buyersDeleteEndpoint => '$apiBaseUrl/buyers';
  
  // Endpoints для продаж
  static String get salesEndpoint => '$apiBaseUrl/carbuyers';
  static String get salesByIdEndpoint => '$apiBaseUrl/carbuyers';
  static String get salesCreateEndpoint => '$apiBaseUrl/carbuyers';
  static String get salesUpdateEndpoint => '$apiBaseUrl/carbuyers';
  static String get salesDeleteEndpoint => '$apiBaseUrl/carbuyers';
  
  // Health check
  static String get healthCheckEndpoint => '$baseUrl/health';
  
  // Swagger документация
  static String get swaggerEndpoint => '$baseUrl/swagger';
  
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}