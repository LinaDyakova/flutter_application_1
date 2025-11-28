import 'dart:convert';

class Buyer {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? address;
  final DateTime? registrationDate;
  final bool isActive;

  Buyer({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.address,
    this.registrationDate,
    this.isActive = true,
  });

  // ИСПРАВЛЕННЫЙ метод для отправки на сервер
  Map<String, dynamic> toJsonForApi() {
    return {
      'Id': id,
      'FullName': fullName,
      'Email': email,
      'Phone': phone,
      'Address': address,
      'RegistrationDate': registrationDate?.toIso8601String(),
      'IsActive': isActive,
    };
  }

  // Для обновления - только необходимые поля
  Map<String, dynamic> toJsonForUpdate() {
    return {
      'Id': id,
      'FullName': fullName,
      'Email': email,
      'Phone': phone,
      'Address': address,
      'RegistrationDate': registrationDate?.toIso8601String(),
      'IsActive': isActive,
    };
  }

  // Для локального хранения используем camelCase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'registrationDate': registrationDate?.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory Buyer.fromJson(Map<String, dynamic> json) {
    print('🔄 Parsing buyer from JSON: $json');
    
    // Обрабатываем PascalCase и camelCase
    final dynamic idValue = json['Id'] ?? json['id'];
    final dynamic fullNameValue = json['FullName'] ?? json['fullName'];
    final dynamic emailValue = json['Email'] ?? json['email'];
    final dynamic phoneValue = json['Phone'] ?? json['phone'];
    final dynamic addressValue = json['Address'] ?? json['address'];
    final dynamic registrationDateValue = json['RegistrationDate'] ?? json['registrationDate'];
    final dynamic isActiveValue = json['IsActive'] ?? json['isActive'];

    // Преобразуем ID
    int id;
    if (idValue is int) {
      id = idValue;
    } else if (idValue is String) {
      id = int.tryParse(idValue) ?? 0;
    } else {
      id = 0;
    }

    // Преобразуем дату
    DateTime? registrationDate;
    if (registrationDateValue != null) {
      registrationDate = DateTime.tryParse(registrationDateValue);
    }

    return Buyer(
      id: id,
      fullName: fullNameValue?.toString() ?? 'Unknown',
      email: emailValue?.toString() ?? '',
      phone: phoneValue?.toString(),
      address: addressValue?.toString(),
      registrationDate: registrationDate,
      isActive: isActiveValue ?? true,
    );
  }

  @override
  String toString() {
    return 'Buyer{id: $id, fullName: $fullName, email: $email, phone: $phone, isActive: $isActive}';
  }
}