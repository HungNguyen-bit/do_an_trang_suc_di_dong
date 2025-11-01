import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart'; 
import 'package:provider/provider.dart';
import '../../models/discount.dart'; 
import '../../services/discount_service.dart';
// ...existing code...

class DiscountManagementScreen extends StatefulWidget {
  const DiscountManagementScreen({super.key});

  @override
  State<DiscountManagementScreen> createState() => _DiscountManagementScreenState();
}

class _DiscountManagementScreenState extends State<DiscountManagementScreen> {
  // Đảm bảo DiscountService đã được cung cấp qua MultiProvider
  late final DiscountService _discountService; 
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _valueController = TextEditingController();
  final _maxUsesController = TextEditingController();
  final _minOrderController = TextEditingController();
  final _maxDiscountController = TextEditingController();
  
  DiscountType _type = DiscountType.percentage;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  
  @override
  void initState() {
    super.initState();
    _discountService = Provider.of<DiscountService>(context, listen: false);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _valueController.dispose();
    _maxUsesController.dispose();
    _minOrderController.dispose();
    _maxDiscountController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _codeController.clear();
    _valueController.clear();
    _maxUsesController.clear();
    _minOrderController.clear();
    _maxDiscountController.clear();
    setState(() {
      _type = DiscountType.percentage;
      _startDate = DateTime.now();
      _endDate = DateTime.now().add(const Duration(days: 30));
    });
  }

  Future<void> _createDiscount() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final discount = Discount(
        code: _codeController.text.toUpperCase(),
        type: _type,
        value: double.parse(_valueController.text),
        startDate: _startDate,
        endDate: _endDate,
        maxUses: int.parse(_maxUsesController.text),
        minimumOrderAmount: _minOrderController.text.isNotEmpty 
            ? double.parse(_minOrderController.text) 
            : 0, // Đặt 0 nếu không có giá trị
        maximumDiscountAmount: _maxDiscountController.text.isNotEmpty 
            ? double.parse(_maxDiscountController.text) 
            : null,
        usedCount: 0,
      );

      await _discountService.createDiscount(discount);
      _clearForm();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tạo mã giảm giá thành công')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: Mã giảm giá đã tồn tại hoặc lỗi dữ liệu: $e')),
      );
    }
  }

  Future<void> _selectDate(bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Quản lý mã giảm giá',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list), text: 'Danh sách'),
              Tab(icon: Icon(Icons.add_circle), text: 'Thêm mới'),
            ],
          ),
          elevation: 2,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: TabBarView(
          children: [
            _buildDiscountList(),
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tạo mã giảm giá mới',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _codeController,
                          decoration: InputDecoration(
                            labelText: 'Mã giảm giá',
                            hintText: 'Nhập mã giảm giá',
                            prefixIcon: const Icon(Icons.local_offer),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Vui lòng nhập mã giảm giá';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<DiscountType>(
                          value: _type,
                          decoration: InputDecoration(
                            labelText: 'Loại giảm giá',
                            prefixIcon: const Icon(Icons.category),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: DiscountType.values.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(type == DiscountType.percentage 
                                  ? 'Theo phần trăm' 
                                  : 'Theo số tiền'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _type = value!;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Vui lòng chọn loại giảm giá';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _valueController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Giá trị giảm',
                            hintText: _type == DiscountType.percentage 
                                ? 'Nhập phần trăm giảm' 
                                : 'Nhập số tiền giảm',
                            prefixIcon: const Icon(Icons.percent),
                            suffixText: _type == DiscountType.percentage ? '%' : 'đ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Vui lòng nhập giá trị giảm';
                            }
                            final number = double.tryParse(value);
                            if (number == null) {
                              return 'Giá trị không hợp lệ';
                            }
                            if (_type == DiscountType.percentage && number > 100) {
                              return 'Phần trăm giảm không thể vượt quá 100%';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Card(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                                child: ListTile(
                                  leading: const Icon(Icons.calendar_today),
                                  title: const Text('Ngày bắt đầu'),
                                  subtitle: Text(
                                    DateFormat('dd/MM/yyyy').format(_startDate),
                                  ),
                                  onTap: () => _selectDate(true),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Card(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                                child: ListTile(
                                  leading: const Icon(Icons.event),
                                  title: const Text('Ngày kết thúc'),
                                  subtitle: Text(
                                    DateFormat('dd/MM/yyyy').format(_endDate),
                                  ),
                                  onTap: () => _selectDate(false),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _maxUsesController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Số lần sử dụng tối đa',
                            hintText: 'Nhập 0 nếu không giới hạn',
                            prefixIcon: const Icon(Icons.repeat),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Vui lòng nhập số lần sử dụng tối đa';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _minOrderController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Giá trị đơn hàng tối thiểu (không bắt buộc)',
                            hintText: 'Nhập giá trị đơn hàng tối thiểu',
                            prefixIcon: const Icon(Icons.shopping_cart),
                            suffixText: 'đ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_type == DiscountType.percentage)
                          TextFormField(
                            controller: _maxDiscountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Số tiền giảm tối đa (không bắt buộc)',
                              hintText: 'Nhập số tiền giảm tối đa',
                              prefixIcon: const Icon(Icons.money_off),
                              suffixText: 'đ',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _createDiscount,
                            child: const Text(
                              'Tạo mã giảm giá',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildDiscountList(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDiscountList() {
    return StreamBuilder<List<Discount>>(
      stream: _discountService.getAllDiscounts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Lỗi: ${snapshot.error}'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        List<Discount> discounts = snapshot.data ?? [];
        
        if (discounts.isEmpty) {
          return const Center(
            child: Text('Chưa có mã giảm giá nào'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: discounts.length,
          itemBuilder: (context, index) {
            final discount = discounts[index];
            return Slidable(
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                children: [
                  SlidableAction(
                    onPressed: (_) {
                      // TODO: Chức năng sửa
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chức năng sửa chưa triển khai.')));
                    },
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    icon: Icons.edit,
                    label: 'Sửa',
                  ),
                  SlidableAction(
                    onPressed: (_) async {
                      try {
                        await _discountService.deleteDiscount(discount.code);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã xóa mã giảm giá'),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Lỗi khi xóa: $e'),
                          ),
                        );
                      }
                    },
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    icon: Icons.delete,
                    label: 'Xóa',
                  ),
                ],
              ),
              child: Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Icon(
                      discount.type == DiscountType.percentage
                          ? Icons.percent
                          : Icons.money,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    discount.code,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Giảm: ${discount.type == DiscountType.percentage ? '${discount.value}%' : '${NumberFormat('#,###').format(discount.value)}đ'}',
                      ),
                      Text(
                        'Hiệu lực: ${DateFormat('dd/MM/yyyy').format(discount.startDate)} - ${DateFormat('dd/MM/yyyy').format(discount.endDate)}',
                      ),
                      if (discount.minimumOrderAmount != null && discount.minimumOrderAmount! > 0)
                        Text(
                          'Đơn hàng tối thiểu: ${NumberFormat('#,###').format(discount.minimumOrderAmount)}đ',
                        ),
                      Text(
                        'Còn lại: ${discount.maxUses} lần sử dụng',
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}