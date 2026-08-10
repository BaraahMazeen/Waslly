import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';

class DriverOrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const DriverOrderDetailsScreen({super.key, required this.orderId});

  @override
  State<DriverOrderDetailsScreen> createState() => _DriverOrderDetailsScreenState();
}

class _DriverOrderDetailsScreenState extends State<DriverOrderDetailsScreen> {
  final String? _driverId = FirebaseAuth.instance.currentUser?.uid;
  bool _isLoading = true;
  Map<String, dynamic>? _orderData;
  String? _error;

  @override
void initState() {
  super.initState();
  _loadOrderData();
}

Future<void> _loadOrderData() async {
  if (!mounted) return;
  setState(() {
    _isLoading = true;
    _error = null;
  });

  try {
    print('جاري تحميل الطلب: ${widget.orderId}');
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .get();

    if (!mounted) return;

    if (doc.exists) {
      print('تم العثور على الطلب');
      setState(() {
        _orderData = doc.data() as Map<String, dynamic>;
        _isLoading = false;
      });
    } else {
      print('الطلب غير موجود');
      setState(() {
        _error = 'الطلب غير موجود';
        _isLoading = false;
      });
    }
  } catch (e) {
    print('خطأ في تحميل الطلب: $e');
    if (mounted) {
      setState(() {
        _error = 'حدث خطأ: $e';
        _isLoading = false;
      });
    }
  }
}

  Future<void> _updateStatus(String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
        'status': newStatus,
        if (newStatus == 'completed') 'completedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        // إعادة تحميل البيانات بعد التحديث
        _loadOrderData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث حالة الطلب'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _acceptOrder() async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
        'driverId': _driverId,
        'status': 'assigned',
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _loadOrderData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم قبول الطلب'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _rejectOrder() async {
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم رفض الطلب'), backgroundColor: Colors.orange),
      );
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'new': return 'متاح';
      case 'assigned': return 'في الطريق للصيدلية';
      case 'delivering': return 'في الطريق للصيدلية';
      case 'onwaytocustomer': return 'في الطريق للعميل';
      case 'completed': return 'مكتمل';
      case 'cancelled': return 'ملغي';
      default: return status ?? 'غير معروف';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'new': return Colors.blue;
      case 'assigned': return Colors.orange;
      case 'delivering': return Colors.amber;
      case 'onwaytocustomer': return Colors.purple;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الطلب'),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadOrderData,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    if (_orderData == null) {
      return const Center(child: Text('لا توجد بيانات'));
    }

    String status = _orderData!['status'] ?? 'new';
    bool isMyOrder = _orderData!['driverId'] == _driverId;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رقم الطلب والحالة
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'طلب #${widget.orderId.substring(0, 8)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusText(status),
                    style: TextStyle(
                      color: _getStatusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // السعر
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('السعر', style: TextStyle(color: Colors.grey)),
                Text(
                  '${_orderData!['deliveryFee'] ?? 0} ج',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // بيانات العميل
          const Text(
            'بيانات العميل',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('الاسم', style: TextStyle(color: Colors.grey)),
                          Text(_orderData!['recipientName']?.toString() ?? 'غير متوفر',
                               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('رقم الهاتف', style: TextStyle(color: Colors.grey)),
                          Text(_orderData!['recipientPhone']?.toString() ?? 'غير متوفر',
                               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('المبلغ', style: TextStyle(color: Colors.grey)),
                          Text('${_orderData!['cashFromCustomer'] ?? 0} جنيه',
                               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // تفاصيل التوصيل
          const Text(
            'تفاصيل التوصيل',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('موقع التحرك', style: TextStyle(color: Colors.grey)),
                          Text(_orderData!['address']?.toString() ?? 'غير متوفر',
                               style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('موقع التسليم', style: TextStyle(color: Colors.grey)),
                          Text(_orderData!['detailedAddress']?.toString() ?? 'غير متوفر',
                               style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // صورة الطلب
          if (_orderData!['orderImage'] != null && _orderData!['orderImage'].toString().isNotEmpty)
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                image: DecorationImage(
                  image: MemoryImage(base64Decode(_orderData!['orderImage'])),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          if (_orderData!['orderImage'] != null && _orderData!['orderImage'].toString().isNotEmpty)
            const SizedBox(height: 20),

          // أزرار القبول/الرفض للطلبات المتاحة
          if (status == 'new')
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _rejectOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('رفض'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _acceptOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('قبول'),
                  ),
                ),
              ],
            ),

          // رسالة إذا كان الطلب مقبول من قبل مندوب آخر
          if (status != 'new' && !isMyOrder && status != 'completed')
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange),
              ),
              child: const Center(
                child: Text(
                  'هذا الطلب مقبول من قبل مندوب آخر',
                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                ),
              ),
            ),

          // أزرار المراحل للطلبات النشطة (خاصة بالمندوب)
          if (isMyOrder && status == 'assigned')
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ElevatedButton(
                onPressed: () => _updateStatus('delivering'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('بدأ الرحلة (التحرك إلى الصيدلية)'),
              ),
            ),

          if (isMyOrder && status == 'delivering')
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ElevatedButton(
                onPressed: () => _updateStatus('onwaytocustomer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('وصلت للصيدلية (التحرك إلى العميل)'),
              ),
            ),

          if (isMyOrder && status == 'onwaytocustomer')
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ElevatedButton(
                onPressed: () => _updateStatus('completed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('تم التسليم'),
              ),
            ),

          // زر التقييم للطلبات المكتملة
          if (status == 'completed' && isMyOrder && _orderData!['pharmacyId'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Center(
                child: ElevatedButton(
                  onPressed: () => _showRatingDialog(_orderData!['pharmacyId']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(200, 50),
                  ),
                  child: const Text('تقييم الصيدلية'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showRatingDialog(String pharmacyId) {
    double rating = 3;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تقييم الصيدلية'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('اختر تقييمك للصيدلية'),
              Slider(
                value: rating,
                min: 1,
                max: 5,
                divisions: 4,
                onChanged: (v) => setState(() => rating = v),
              ),
              Text('${rating.toStringAsFixed(1)} نجوم'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await FirebaseFirestore.instance.collection('ratings').add({
                  'orderId': widget.orderId,
                  'pharmacyId': pharmacyId,
                  'driverId': _driverId,
                  'rating': rating,
                  'createdAt': FieldValue.serverTimestamp(),
                });
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم إرسال التقييم'), backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('إرسال التقييم'),
          ),
        ],
      ),
    );
  }
}