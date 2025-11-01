import 'package:flutter/material.dart';
import 'package:di_dong_trang_suc/services/firestore_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _firestoreService = FirestoreService();
  int _currentYear = DateTime.now().year;
  int _currentMonth = DateTime.now().month;
  int _currentDay = DateTime.now().day;
  String _revenueFilter = 'month'; // 'day', 'month', 'year'

  late Future<double> _revenueFuture;
  late Future<int> _pendingOrdersFuture;
  late Future<int> _deliveredOrdersFuture;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  // Hàm tải dữ liệu thống kê
  void _loadAnalytics() {
    setState(() {
      if (_revenueFilter == 'day') {
        _revenueFuture = _firestoreService.calculateDailyRevenue(_currentYear, _currentMonth, _currentDay);
      } else if (_revenueFilter == 'month') {
        _revenueFuture = _firestoreService.calculateMonthlyRevenue(_currentYear, _currentMonth);
      } else {
        _revenueFuture = _firestoreService.calculateYearlyRevenue(_currentYear);
      }
      _pendingOrdersFuture = _firestoreService.getOrderStatusCount('Pending');
      _deliveredOrdersFuture = _firestoreService.getOrderStatusCount('Delivered');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng Thống kê & Báo cáo'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics, // Nút làm mới dữ liệu
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: _revenueFilter,
                    items: const [
                      DropdownMenuItem(value: 'day', child: Text('Theo ngày')),
                      DropdownMenuItem(value: 'month', child: Text('Theo tháng')),
                      DropdownMenuItem(value: 'year', child: Text('Theo năm')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() { _revenueFilter = v; });
                        _loadAnalytics();
                      }
                    },
                  ),
                ),
                if (_revenueFilter == 'day')
                  Expanded(
                    child: InputDatePickerFormField(
                      initialDate: DateTime(_currentYear, _currentMonth, _currentDay),
                      firstDate: DateTime(_currentYear - 5),
                      lastDate: DateTime(_currentYear + 1, 12, 31),
                      onDateSubmitted: (date) {
                        setState(() {
                          _currentYear = date.year;
                          _currentMonth = date.month;
                          _currentDay = date.day;
                        });
                        _loadAnalytics();
                      },
                    ),
                  ),
                if (_revenueFilter == 'month')
                  Expanded(
                    child: Row(
                      children: [
                        DropdownButton<int>(
                          value: _currentMonth,
                          items: List.generate(12, (i) => i + 1)
                              .map((m) => DropdownMenuItem(value: m, child: Text('Tháng $m')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() { _currentMonth = v; });
                              _loadAnalytics();
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: _currentYear,
                          items: List.generate(6, (i) => DateTime.now().year - 3 + i)
                              .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() { _currentYear = v; });
                              _loadAnalytics();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                if (_revenueFilter == 'year')
                  Expanded(
                    child: DropdownButton<int>(
                      value: _currentYear,
                      items: List.generate(6, (i) => DateTime.now().year - 3 + i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() { _currentYear = v; });
                          _loadAnalytics();
                        }
                      },
                    ),
                  ),
              ],
            ),
            const Divider(),
            // --- Báo cáo Doanh thu ---
            _buildStatCard(
              title: _revenueFilter == 'day'
                  ? 'Doanh thu trong ngày'
                  : _revenueFilter == 'month'
                      ? 'Doanh thu trong tháng'
                      : 'Doanh thu trong năm',
              future: _revenueFuture,
              icon: Icons.monetization_on,
              color: Colors.green,
              formatter: (value) => '${(value as double).toStringAsFixed(0)} VNĐ',
            ),
            const SizedBox(height: 15),
            // --- Báo cáo Đơn hàng ---
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Đơn chờ xử lý',
                    future: _pendingOrdersFuture,
                    icon: Icons.access_time,
                    color: Colors.orange,
                    formatter: (value) => value.toString(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    title: 'Đơn đã giao',
                    future: _deliveredOrdersFuture,
                    icon: Icons.check_circle,
                    color: Colors.blue,
                    formatter: (value) => value.toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // TODO: Thêm biểu đồ thống kê sản phẩm bán chạy nhất
          ],
        ),
      ),
    );
  }
  
  // Widget chung để xây dựng thẻ thống kê
  Widget _buildStatCard({
    required String title,
    required Future<dynamic> future,
    required IconData icon,
    required Color color,
    required String Function(dynamic) formatter,
  }) {
    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        String data = '...';
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          data = formatter(snapshot.data);
        } else if (snapshot.hasError) {
          data = 'Lỗi tải dữ liệu';
        }
        
        return Card(
          color: color.withOpacity(0.1),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 30, color: color),
                const SizedBox(height: 8),
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
                const SizedBox(height: 5),
                Text(data, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      },
    );
  }
}