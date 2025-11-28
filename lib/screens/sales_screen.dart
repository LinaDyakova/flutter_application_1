import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/sale.dart';
import '../models/car.dart';
import '../models/buyer.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final DataService _dataService = DataService();
  List<Sale> _sales = [];
  List<Car> _cars = [];
  List<Buyer> _buyers = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    
    try {
      final sales = await _dataService.getSales();
      final cars = await _dataService.getCars();
      final buyers = await _dataService.getBuyers();
      
      setState(() {
        _sales = sales;
        _cars = cars;
        _buyers = buyers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Ошибка загрузки: $e';
      });
    }
  }

  void _showAddSaleDialog() {
    _showSaleDialog();
  }

  void _showEditSaleDialog(Sale sale) {
    _showSaleDialog(sale: sale);
  }

  void _showSaleDialog({Sale? sale}) {
    Car? selectedCar;
    Buyer? selectedBuyer;
    final purchasePriceController = TextEditingController(text: sale?.purchasePrice.toString() ?? '');
    final purchaseDateController = TextEditingController(
      text: sale?.purchaseDate.toString().split(' ')[0] ?? DateTime.now().toString().split(' ')[0]
    );

    // Если редактируем существующую продажу, находим автомобиль и покупателя
    if (sale != null) {
      selectedCar = _cars.firstWhere(
        (car) => car.id == sale.carId,
        orElse: () => Car(id: 0, brand: 'Unknown', model: 'Unknown', year: 0, price: 0, dateAdded: DateTime.now()),
      );
      selectedBuyer = _buyers.firstWhere(
        (buyer) => buyer.id == sale.buyerId,
        orElse: () => Buyer(id: 0, fullName: 'Unknown', email: ''),
      );
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(sale == null ? 'Добавить продажу' : 'Редактировать продажу'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Выбор автомобиля
                  DropdownButtonFormField<Car>(
                    value: selectedCar,
                    decoration: const InputDecoration(
                      labelText: 'Автомобиль *',
                      border: OutlineInputBorder(),
                    ),
                    items: _cars.where((car) => car.isAvailable || car.id == sale?.carId).map((car) {
                      return DropdownMenuItem(
                        value: car,
                        child: Text('${car.brand} ${car.model} (${car.year}) - ${car.price.toStringAsFixed(0)}₽'),
                      );
                    }).toList(),
                    onChanged: (car) {
                      setState(() {
                        selectedCar = car;
                        if (car != null && sale == null) {
                          purchasePriceController.text = car.price.toStringAsFixed(0);
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // Выбор покупателя
                  DropdownButtonFormField<Buyer>(
                    value: selectedBuyer,
                    decoration: const InputDecoration(
                      labelText: 'Покупатель *',
                      border: OutlineInputBorder(),
                    ),
                    items: _buyers.map((buyer) {
                      return DropdownMenuItem(
                        value: buyer,
                        child: Text('${buyer.fullName} (${buyer.email})'),
                      );
                    }).toList(),
                    onChanged: (buyer) {
                      setState(() {
                        selectedBuyer = buyer;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // Цена продажи
                  TextField(
                    controller: purchasePriceController,
                    decoration: const InputDecoration(
                      labelText: 'Цена продажи *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  
                  // Дата продажи
                  TextField(
                    controller: purchaseDateController,
                    decoration: const InputDecoration(
                      labelText: 'Дата продажи *',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: true,
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: sale?.purchaseDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        purchaseDateController.text = picked.toString().split(' ')[0];
                      }
                    },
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
                  if (selectedCar == null || selectedBuyer == null || 
                      purchasePriceController.text.isEmpty || purchaseDateController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Заполните все обязательные поля (*)')),
                    );
                    return;
                  }

                  final car = selectedCar!;
                  final buyer = selectedBuyer!;

                  final newSale = Sale(
                    id: sale?.id ?? 0, // При создании ID=0, сервер сгенерирует новый
                    carId: car.id,
                    buyerId: buyer.id,
                    purchaseDate: DateTime.tryParse(purchaseDateController.text) ?? DateTime.now(),
                    purchasePrice: double.tryParse(purchasePriceController.text) ?? car.price,
                    car: car,
                    buyer: buyer,
                  );

                  print('🔄 ${sale == null ? 'Creating' : 'Updating'} sale with car: ${car.brand} ${car.model}, buyer: ${buyer.fullName}');

                  try {
                    if (sale == null) {
                      await _dataService.saveSale(newSale);
                    } else {
                      await _dataService.updateSale(newSale);
                    }
                    if (mounted) {
                      Navigator.pop(context);
                      _loadData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(sale == null ? 'Продажа добавлена!' : 'Продажа обновлена!')),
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
                child: Text(sale == null ? 'Добавить' : 'Обновить'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _deleteSale(int saleId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить продажу'),
        content: const Text('Вы уверены, что хотите удалить эту продажу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _dataService.deleteSale(saleId);
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Продажа удалена!')),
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

  void _showSaleDetails(Sale sale) {
    // Находим автомобиль и покупателя
    final car = _cars.firstWhere(
      (c) => c.id == sale.carId,
      orElse: () => Car(id: 0, brand: 'Unknown', model: 'Unknown', year: 0, price: 0, dateAdded: DateTime.now()),
    );
    
    final buyer = _buyers.firstWhere(
      (b) => b.id == sale.buyerId,
      orElse: () => Buyer(id: 0, fullName: 'Unknown', email: ''),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Детали продажи'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Автомобиль:', '${car.brand} ${car.model} (${car.year})'),
              _buildDetailRow('Покупатель:', buyer.fullName),
              _buildDetailRow('Email:', buyer.email),
              if (buyer.phone != null) _buildDetailRow('Телефон:', buyer.phone!),
              _buildDetailRow('Цена продажи:', '${sale.purchasePrice.toStringAsFixed(0)}₽'),
              _buildDetailRow('Дата продажи:', _formatDate(sale.purchaseDate)),
              if (car.price > 0) _buildDetailRow('Исходная цена:', '${car.price.toStringAsFixed(0)}₽'),
              if (car.price > 0) _buildDetailRow(
                'Разница:', 
                '${(sale.purchasePrice - car.price).toStringAsFixed(0)}₽',
                color: (sale.purchasePrice - car.price) >= 0 ? Colors.green : Colors.red,
              ),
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
              _showEditSaleDialog(sale);
            },
            child: const Text('Редактировать'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaleItem(Sale sale) {
    // Находим автомобиль и покупателя
    final car = _cars.firstWhere(
      (c) => c.id == sale.carId,
      orElse: () => Car(id: 0, brand: 'Unknown', model: 'Unknown', year: 0, price: 0, dateAdded: DateTime.now()),
    );
    
    final buyer = _buyers.firstWhere(
      (b) => b.id == sale.buyerId,
      orElse: () => Buyer(id: 0, fullName: 'Unknown', email: ''),
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.purple[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.receipt, color: Colors.purple[700], size: 20),
        ),
        title: Text(
          '${car.brand} ${car.model}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Покупатель: ${buyer.fullName}'),
            Text('Цена: ${sale.purchasePrice.toStringAsFixed(0)}₽'),
            Text('Дата: ${_formatDate(sale.purchaseDate)}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
              onPressed: () => _showEditSaleDialog(sale),
            ),
            IconButton(
              icon: const Icon(Icons.info, color: Colors.blue, size: 20),
              onPressed: () => _showSaleDetails(sale),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () => _deleteSale(sale.id),
            ),
          ],
        ),
        onTap: () => _showSaleDetails(sale),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Продажи'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Ошибка загрузки',
                        style: Theme.of(context).textTheme.headlineSmall,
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
                        onPressed: _loadData,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : _sales.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.receipt,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Продаж пока нет',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Добавьте первую продажу',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _showAddSaleDialog,
                            child: const Text('Добавить продажу'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      child: Column(
                        children: [
                          // Статистика
                          Card(
                            margin: const EdgeInsets.all(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStatItem('Всего продаж', _sales.length.toString()),
                                  _buildStatItem(
                                    'Общая выручка', 
                                    '${_sales.fold(0.0, (sum, sale) => sum + sale.purchasePrice).toStringAsFixed(0)}₽'
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Список продаж
                          Expanded(
                            child: ListView.builder(
                              itemCount: _sales.length,
                              itemBuilder: (context, index) {
                                final sale = _sales[index];
                                return _buildSaleItem(sale);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSaleDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}