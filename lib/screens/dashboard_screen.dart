import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/car.dart';
import '../models/buyer.dart';
import '../models/sale.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DataService _dataService = DataService();
  List<Car> _cars = [];
  List<Buyer> _buyers = [];
  List<Sale> _sales = [];
  bool _isApiConnected = false;
  bool _isLoading = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });
    
    await _checkApiConnection();
    await _loadData();
    
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _loadData() async {
    try {
      final cars = await _dataService.getCars();
      final buyers = await _dataService.getBuyers();
      final sales = await _dataService.getSales();
      setState(() {
        _cars = cars;
        _buyers = buyers;
        _sales = sales;
      });
    } catch (e) {
      // Данные уже загружены из локального хранилища
    }
  }

  Future<void> _checkApiConnection() async {
    final isConnected = await _dataService.isApiConnected();
    setState(() {
      _isApiConnected = isConnected;
    });
  }

  Future<void> _syncData() async {
    setState(() {
      _isSyncing = true;
    });
    
    try {
      await _dataService.syncLocalDataWithApi();
      await _loadData();
      await _checkApiConnection();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Данные синхронизированы с API')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка синхронизации: $e')),
      );
    } finally {
      setState(() {
        _isSyncing = false;
      });
    }
  }

  // Статистика
  double get _totalRevenue {
    return _sales.fold(0.0, (sum, sale) => sum + sale.purchasePrice);
  }

  double get _averagePrice {
    return _cars.isNotEmpty ? _cars.fold(0.0, (sum, car) => sum + car.price) / _cars.length : 0;
  }

  double get _averageSalePrice {
    return _sales.isNotEmpty ? _totalRevenue / _sales.length : 0;
  }

  int get _availableCars {
    return _cars.where((car) => car.isAvailable).length;
  }

  int get _soldCars {
    return _cars.where((car) => !car.isAvailable).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная панель'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeData,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загрузка данных...'),
                ],
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Статус API
                    _buildApiStatusCard(),
                    const SizedBox(height: 16),

                    // Статистика
                    _buildStatsGrid(),
                    const SizedBox(height: 24),

                    // Быстрые действия
                    _buildQuickActions(),
                    const SizedBox(height: 24),

                    // Последние действия
                    _buildRecentActivity(),
                    const SizedBox(height: 24),

                    // Информация о системе
                    _buildSystemInfo(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildApiStatusCard() {
    return Card(
      color: _isApiConnected ? Colors.green[50] : Colors.orange[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _isApiConnected ? Icons.cloud_done : Icons.cloud_off,
                  color: _isApiConnected ? Colors.green : Colors.orange,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _isApiConnected 
                        ? '✅ Подключено к бэкенд API' 
                        : '❌ Бэкенд API недоступен',
                    style: TextStyle(
                      color: _isApiConnected ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _isApiConnected 
                  ? 'Сервер: http://localhost:5186'
                  : 'Используются локальные данные',
              style: TextStyle(
                color: _isApiConnected ? Colors.green[700] : Colors.orange[700],
                fontSize: 14,
              ),
            ),
            if (!_isApiConnected) ...[
              const SizedBox(height: 8),
              const Text(
                'Для подключения к API убедитесь, что:',
                style: TextStyle(fontSize: 12),
              ),
              const Text(
                '• Бэкенд запущен на localhost:5186\n'
                '• CORS настроен правильно',
                style: TextStyle(fontSize: 12),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _checkApiConnection,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Проверить подключение'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isApiConnected ? Colors.green : Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                if (_isApiConnected)
                  ElevatedButton.icon(
                    onPressed: _isSyncing ? null : _syncData,
                    icon: _isSyncing 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync, size: 16),
                    label: Text(_isSyncing ? 'Синхронизация...' : 'Синхронизировать'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.4,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(
          'Всего автомобилей',
          _cars.length.toString(),
          Colors.blue,
          Icons.directions_car,
          'Доступно: $_availableCars',
        ),
        _buildStatCard(
          'Активные покупатели',
          _buyers.length.toString(),
          Colors.green,
          Icons.people,
          'Зарегистрировано',
        ),
        _buildStatCard(
          'Всего продаж',
          _sales.length.toString(),
          Colors.purple,
          Icons.receipt,
          'Выполненные сделки',
        ),
        _buildStatCard(
          'Общая выручка',
          '${_totalRevenue.toStringAsFixed(0)}₽',
          Colors.orange,
          Icons.attach_money,
          'Сумма всех продаж',
        ),
        _buildStatCard(
          'Средняя цена авто',
          '${_averagePrice.toStringAsFixed(0)}₽',
          Colors.teal,
          Icons.trending_up,
          'Средняя стоимость',
        ),
        _buildStatCard(
          'Средняя продажа',
          '${_averageSalePrice.toStringAsFixed(0)}₽',
          Colors.red,
          Icons.shopping_cart,
          'Средний чек',
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    IconData icon,
    String subtitle,
  ) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Быстрые действия',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildActionButton(
                  'Добавить автомобиль',
                  Icons.add,
                  Colors.blue,
                  () {
                    Navigator.pushNamed(context, '/cars');
                  },
                ),
                _buildActionButton(
                  'Добавить покупателя',
                  Icons.person_add,
                  Colors.green,
                  () {
                    Navigator.pushNamed(context, '/buyers');
                  },
                ),
                _buildActionButton(
                  'Оформить продажу',
                  Icons.receipt,
                  Colors.purple,
                  () {
                    Navigator.pushNamed(context, '/sales');
                  },
                ),
                _buildActionButton(
                  'Просмотреть аналитику',
                  Icons.analytics,
                  Colors.orange,
                  () {
                    Navigator.pushNamed(context, '/analytics');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 160,
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          text,
          style: const TextStyle(fontSize: 12),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    final recentActivities = <Widget>[];

    // Добавляем последние автомобили
    for (final car in _cars.take(2)) {
      recentActivities.add(
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.directions_car, 
                color: Colors.blue[700], size: 20),
          ),
          title: Text(
            'Добавлен автомобиль: ${car.brand} ${car.model}',
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${car.year} год • ${car.price.toStringAsFixed(0)}₽',
            style: const TextStyle(fontSize: 11),
          ),
          trailing: Text(
            _formatTime(car.dateAdded),
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      );
    }

    // Добавляем последних покупателей
    for (final buyer in _buyers.take(2)) {
      recentActivities.add(
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.person, 
                color: Colors.green[700], size: 20),
          ),
          title: Text(
            'Новый покупатель: ${buyer.fullName}',
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${buyer.email}',
            style: const TextStyle(fontSize: 11),
          ),
          trailing: buyer.registrationDate != null
              ? Text(
                  _formatTime(buyer.registrationDate!),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                )
              : null,
        ),
      );
    }

    // Добавляем последние продажи
    for (final sale in _sales.take(2)) {
      final car = _cars.firstWhere(
        (c) => c.id == sale.carId,
        orElse: () => Car(id: 0, brand: 'Unknown', model: 'Unknown', year: 0, price: 0, dateAdded: DateTime.now()),
      );
      
      final buyer = _buyers.firstWhere(
        (b) => b.id == sale.buyerId,
        orElse: () => Buyer(id: 0, fullName: 'Unknown', email: ''),
      );

      recentActivities.add(
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.receipt, 
                color: Colors.purple[700], size: 20),
          ),
          title: Text(
            'Новая продажа: ${car.brand} ${car.model}',
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            'Покупатель: ${buyer.fullName}',
            style: const TextStyle(fontSize: 11),
          ),
          trailing: Text(
            _formatTime(sale.purchaseDate),
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Последние действия',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadData,
                  tooltip: 'Обновить',
                ),
              ],
            ),
            const SizedBox(height: 16),
            recentActivities.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(20),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.inbox,
                          size: 48,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Действий пока нет',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: recentActivities,
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemInfo() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Управление данными',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    _showClearDataDialog();
                  },
                  icon: const Icon(Icons.cleaning_services),
                  label: const Text('Очистить все данные'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    _showSnackBar('Резервное копирование в разработке');
                  },
                  icon: const Icon(Icons.backup),
                  label: const Text('Создать бэкап'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildInfoRow('Версия приложения:', '1.0.0'),
            _buildInfoRow('Локальных автомобилей:', '${_cars.length} шт'),
            _buildInfoRow('Локальных покупателей:', '${_buyers.length} шт'),
            _buildInfoRow('Локальных продаж:', '${_sales.length} шт'),
            _buildInfoRow('Статус API:', _isApiConnected ? 'Подключен' : 'Не подключен'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистить все данные'),
        content: const Text(
          'Вы уверены, что хотите удалить все локальные данные? '
          'Это действие нельзя отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _dataService.clearAllData();
                await _loadData();
                _showSnackBar('Все локальные данные очищены');
              } catch (e) {
                _showSnackBar('Ошибка очистки данных: $e');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}