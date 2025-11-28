import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/buyer.dart';

class BuyersScreen extends StatefulWidget {
  const BuyersScreen({super.key});

  @override
  State<BuyersScreen> createState() => _BuyersScreenState();
}

class _BuyersScreenState extends State<BuyersScreen> {
  final DataService _dataService = DataService();
  List<Buyer> _buyers = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBuyers();
  }

  Future<void> _loadBuyers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    
    try {
      final buyers = await _dataService.getBuyers();
      setState(() {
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

  void _showAddBuyerDialog() {
    _showBuyerDialog();
  }

  void _showEditBuyerDialog(Buyer buyer) {
    _showBuyerDialog(buyer: buyer);
  }

  void _showBuyerDialog({Buyer? buyer}) {
    final fullNameController = TextEditingController(text: buyer?.fullName ?? '');
    final emailController = TextEditingController(text: buyer?.email ?? '');
    final phoneController = TextEditingController(text: buyer?.phone ?? '');
    final addressController = TextEditingController(text: buyer?.address ?? '');
    bool isActive = buyer?.isActive ?? true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(buyer == null ? 'Добавить покупателя' : 'Редактировать покупателя'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: fullNameController,
                    decoration: const InputDecoration(
                      labelText: 'ФИО *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Телефон',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'Адрес',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: isActive,
                        onChanged: (value) {
                          setState(() {
                            isActive = value ?? true;
                          });
                        },
                      ),
                      const Text('Активен'),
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
                  if (fullNameController.text.isEmpty || 
                      emailController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Заполните обязательные поля (*)')),
                    );
                    return;
                  }

                  final newBuyer = Buyer(
                    id: buyer?.id ?? DateTime.now().millisecondsSinceEpoch,
                    fullName: fullNameController.text,
                    email: emailController.text,
                    phone: phoneController.text.isNotEmpty ? phoneController.text : null,
                    address: addressController.text.isNotEmpty ? addressController.text : null,
                    registrationDate: buyer?.registrationDate ?? DateTime.now(),
                    isActive: isActive,
                  );

                  try {
                    if (buyer == null) {
                      await _dataService.saveBuyer(newBuyer);
                    } else {
                      await _dataService.updateBuyer(newBuyer);
                    }
                    if (mounted) {
                      Navigator.pop(context);
                      _loadBuyers();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(buyer == null ? 'Покупатель добавлен!' : 'Покупатель обновлен!')),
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
                child: Text(buyer == null ? 'Добавить' : 'Обновить'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _deleteBuyer(int buyerId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить покупателя'),
        content: const Text('Вы уверены, что хотите удалить этого покупателя?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _dataService.deleteBuyer(buyerId);
                if (mounted) {
                  Navigator.pop(context);
                  _loadBuyers();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Покупатель удален!')),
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

  void _showBuyerDetails(Buyer buyer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(buyer.fullName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('ФИО:', buyer.fullName),
              _buildDetailRow('Email:', buyer.email),
              if (buyer.phone != null && buyer.phone!.isNotEmpty)
                _buildDetailRow('Телефон:', buyer.phone!),
              if (buyer.address != null && buyer.address!.isNotEmpty)
                _buildDetailRow('Адрес:', buyer.address!),
              if (buyer.registrationDate != null)
                _buildDetailRow('Зарегистрирован:', _formatDate(buyer.registrationDate!)),
              _buildDetailRow('Статус:', buyer.isActive == true ? 'Активен' : 'Неактивен'),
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
              _showEditBuyerDialog(buyer);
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
            width: 120,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Покупатели'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBuyers,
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
                        onPressed: _loadBuyers,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : _buyers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.people,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Покупателей пока нет',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Добавьте первого покупателя',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _showAddBuyerDialog,
                            child: const Text('Добавить покупателя'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadBuyers,
                      child: ListView.builder(
                        itemCount: _buyers.length,
                        itemBuilder: (context, index) {
                          final buyer = _buyers[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: buyer.isActive ? Colors.green[50] : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.person, 
                                    color: buyer.isActive ? Colors.green[700] : Colors.grey[600], size: 20),
                              ),
                              title: Text(
                                buyer.fullName,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: buyer.isActive ? Colors.black : Colors.grey[600],
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Email: ${buyer.email}'),
                                  if (buyer.phone != null && buyer.phone!.isNotEmpty)
                                    Text('Телефон: ${buyer.phone}'),
                                  if (buyer.registrationDate != null)
                                    Text('Зарегистрирован: ${_formatDate(buyer.registrationDate!)}'),
                                  if (!buyer.isActive)
                                    const Text(
                                      'НЕАКТИВЕН',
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
                                    onPressed: () => _showEditBuyerDialog(buyer),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.info, color: Colors.blue, size: 20),
                                    onPressed: () => _showBuyerDetails(buyer),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    onPressed: () => _deleteBuyer(buyer.id),
                                  ),
                                ],
                              ),
                              onTap: () => _showBuyerDetails(buyer),
                            ),
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBuyerDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}