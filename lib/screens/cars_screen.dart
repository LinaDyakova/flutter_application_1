import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/car.dart';

class CarsScreen extends StatefulWidget {
  const CarsScreen({super.key});

  @override
  State<CarsScreen> createState() => _CarsScreenState();
}

class _CarsScreenState extends State<CarsScreen> {
  final DataService _dataService = DataService();
  List<Car> _cars = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadCars();
  }

  Future<void> _loadCars() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    
    try {
      final cars = await _dataService.getCars();
      setState(() {
        _cars = cars;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Ошибка загрузки: $e';
      });
    }
  }

  void _showAddCarDialog() {
    _showCarDialog();
  }

  void _showEditCarDialog(Car car) {
    _showCarDialog(car: car);
  }

  void _showCarDialog({Car? car}) {
    final brandController = TextEditingController(text: car?.brand ?? '');
    final modelController = TextEditingController(text: car?.model ?? '');
    final yearController = TextEditingController(text: car?.year.toString() ?? '');
    final priceController = TextEditingController(text: car?.price.toString() ?? '');
    final vinController = TextEditingController(text: car?.vin ?? '');
    bool isAvailable = car?.isAvailable ?? true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(car == null ? 'Добавить автомобиль' : 'Редактировать автомобиль'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: brandController,
                    decoration: const InputDecoration(
                      labelText: 'Марка *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: modelController,
                    decoration: const InputDecoration(
                      labelText: 'Модель *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: yearController,
                    decoration: const InputDecoration(
                      labelText: 'Год выпуска *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    decoration: const InputDecoration(
                      labelText: 'Цена (₽) *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: vinController,
                    decoration: const InputDecoration(
                      labelText: 'VIN номер',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (car != null) // Только для редактирования показываем статус
                    Row(
                      children: [
                        Checkbox(
                          value: isAvailable,
                          onChanged: (value) {
                            setState(() {
                              isAvailable = value ?? true;
                            });
                          },
                        ),
                        const Text('Доступен для продажи'),
                      ],
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (brandController.text.isEmpty || 
                      modelController.text.isEmpty ||
                      yearController.text.isEmpty ||
                      priceController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Заполните обязательные поля (*)')),
                    );
                    return;
                  }

                  final newCar = Car(
                    id: car?.id ?? DateTime.now().millisecondsSinceEpoch,
                    brand: brandController.text,
                    model: modelController.text,
                    year: int.tryParse(yearController.text) ?? DateTime.now().year,
                    price: double.tryParse(priceController.text) ?? 0,
                    vin: vinController.text.isNotEmpty ? vinController.text : null,
                    dateAdded: car?.dateAdded ?? DateTime.now(),
                    isAvailable: isAvailable,
                  );

                  try {
                    if (car == null) {
                      await _dataService.saveCar(newCar);
                    } else {
                      await _dataService.updateCar(newCar);
                    }
                    if (mounted) {
                      Navigator.pop(context);
                      _loadCars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(car == null ? 'Автомобиль добавлен!' : 'Автомобиль обновлен!')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Ошибка: $e')),
                      );
                    }
                  }
                },
                child: Text(car == null ? 'Добавить' : 'Обновить'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _deleteCar(int carId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить автомобиль'),
        content: const Text('Вы уверены, что хотите удалить этот автомобиль?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _dataService.deleteCar(carId);
                if (mounted) {
                  Navigator.pop(context);
                  _loadCars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Автомобиль удален!')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Ошибка удаления: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _showCarDetails(Car car) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${car.brand} ${car.model}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Марка:', car.brand),
              _buildDetailRow('Модель:', car.model),
              _buildDetailRow('Год:', car.year.toString()),
              _buildDetailRow('Цена:', '${_formatPrice(car.price)}₽'),
              _buildDetailRow('VIN:', car.vin ?? 'Не указан'),
              _buildDetailRow('Добавлен:', _formatDate(car.dateAdded)),
              _buildDetailRow('Статус:', car.isAvailable ? 'Доступен' : 'Продан'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showEditCarDialog(car);
            },
            child: const Text('Редактировать'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Widget _buildCarItem(Car car) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: car.isAvailable ? Colors.blue[50] : Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.directions_car,
            color: car.isAvailable ? Colors.blue[700] : Colors.grey[600],
            size: 20,
          ),
        ),
        title: Text(
          '${car.brand} ${car.model}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: car.isAvailable ? Colors.black : Colors.grey[600],
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Год: ${car.year}'),
            Text('Цена: ${_formatPrice(car.price)}₽'),
            if (car.vin != null && car.vin!.isNotEmpty) 
              Text('VIN: ${car.vin}'),
            Text('Добавлен: ${_formatDate(car.dateAdded)}'),
            if (!car.isAvailable)
              const Text(
                'ПРОДАН',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
              onPressed: () => _showEditCarDialog(car),
            ),
            IconButton(
              icon: const Icon(Icons.info_outline, color: Colors.blue, size: 20),
              onPressed: () => _showCarDetails(car),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () => _deleteCar(car.id),
            ),
          ],
        ),
        onTap: () => _showCarDetails(car),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.directions_car,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Автомобилей пока нет',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Добавьте первый автомобиль в ваш автосалон',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showAddCarDialog,
              child: const Text('Добавить автомобиль'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          const Text(
            'Ошибка загрузки',
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadCars,
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  Widget _buildCarsList() {
    return RefreshIndicator(
      onRefresh: _loadCars,
      child: ListView.builder(
        itemCount: _cars.length,
        itemBuilder: (context, index) {
          final car = _cars[index];
          return _buildCarItem(car);
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_errorMessage.isNotEmpty) {
      return _buildErrorState();
    }
    
    if (_cars.isEmpty) {
      return _buildEmptyState();
    }
    
    return _buildCarsList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Автомобили'),
        backgroundColor: const Color(0xFF2c3e50),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCars,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCarDialog,
        backgroundColor: const Color(0xFF2c3e50),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}