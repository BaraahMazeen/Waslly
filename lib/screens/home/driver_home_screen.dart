import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:convert';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  String _driverName = '';
  String? _profileImageUrl;
  int _completedToday = 0;
  double _totalEarnings = 0.0;
  double _averageRating = 0.0;
  int _totalRatings = 0;
  int _selectedIndex = 0;
  int _unreadNotifications = 0;

  @override
  void initState() {
    super.initState();
    _loadDriverData();
    _loadUnreadNotifications();
  }

  Future<void> _loadDriverData() async {
    if (_user == null) return;
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .get();
      setState(() {
        _driverName = userDoc.get('name') ?? 'مندوب';
      });

      DateTime now = DateTime.now();
      DateTime startOfDay = DateTime(now.year, now.month, now.day);
      DateTime endOfDay = startOfDay.add(const Duration(days: 1));

      // حساب الطلبات المكتملة اليوم وإجمالي الأرباح
      QuerySnapshot completedOrders = await FirebaseFirestore.instance
          .collection('orders')
          .where('driverId', isEqualTo: _user!.uid)
          .where('status', isEqualTo: 'completed')
          .get();

      print('عدد الطلبات المكتملة إجمالاً: ${completedOrders.docs.length}');

      int todayCount = 0;
      double totalEarnings = 0.0;

      for (var doc in completedOrders.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        // حساب الأرباح (سعر التوصيل)
        double deliveryFee = (data['deliveryFee'] ?? 0).toDouble();
        totalEarnings += deliveryFee;

        // حساب الطلبات المكتملة اليوم - استخدام completedAt إذا كان موجوداً
        if (data['completedAt'] != null) {
          Timestamp ts = data['completedAt'];
          DateTime completedDate = ts.toDate();
          if (completedDate.isAfter(startOfDay) && completedDate.isBefore(endOfDay)) {
            todayCount++;
          }
        } else {
          // إذا لم يكن completedAt موجوداً، استخدم createdAt كحل بديل
          if (data['createdAt'] != null) {
            Timestamp ts = data['createdAt'];
            DateTime createdDate = ts.toDate();
            if (createdDate.isAfter(startOfDay) && createdDate.isBefore(endOfDay)) {
              todayCount++;
            }
          }
        }
      }

      setState(() {
        _completedToday = todayCount;
        _totalEarnings = totalEarnings;
      });

      print('الطلبات المكتملة اليوم: $_completedToday');
      print('إجمالي الأرباح: $_totalEarnings');

      // حساب متوسط التقييمات
      QuerySnapshot ratingsSnapshot = await FirebaseFirestore.instance
          .collection('ratings')
          .where('driverId', isEqualTo: _user!.uid)
          .get();

      print('عدد التقييمات: ${ratingsSnapshot.docs.length}');

      if (ratingsSnapshot.docs.isNotEmpty) {
        double sum = 0;
        for (var doc in ratingsSnapshot.docs) {
          sum += (doc['rating'] ?? 0).toDouble();
        }
        setState(() {
          _averageRating = sum / ratingsSnapshot.docs.length;
          _totalRatings = ratingsSnapshot.docs.length;
        });
        print('متوسط التقييم: $_averageRating');
      }
    } catch (e) {
      print('خطأ في تحميل بيانات المندوب: $e');
    }
  }

  Future<void> _loadUnreadNotifications() async {
    if (_user == null) return;
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: _user!.uid)
          .where('isRead', isEqualTo: false)
          .get();
      setState(() {
        _unreadNotifications = snapshot.docs.length;
      });
    } catch (e) {
      print('خطأ في تحميل الإشعارات: $e');
    }
  }

  Future<void> _acceptOrder(String orderId) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
        'driverId': _user!.uid,
        'status': 'assigned',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم قبول الطلب'), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundImage: _profileImageUrl != null ? NetworkImage(_profileImageUrl!) : null,
            child: _profileImageUrl == null ? const Icon(Icons.person, color: Color(0xFF2FAA93)) : null,
            backgroundColor: Colors.grey[200],
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('مرحباً', style: TextStyle(fontSize: 14, color: Colors.grey)),
            Text(_driverName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2FAA93))),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.black),
                onPressed: () => Navigator.pushNamed(context, '/notifications'),
              ),
              if (_unreadNotifications > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      _unreadNotifications.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildHomeBody() : _buildPlaceholder(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 0) {
            setState(() => _selectedIndex = index);
          } else if (index == 1) {
            Navigator.pushNamed(context, '/driver-orders');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/profile');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'الطلبات'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الملف الشخصي'),
        ],
        selectedItemColor: const Color(0xFF2FAA93),
        unselectedItemColor: Colors.grey,
      ),
    );
  }

  Widget _buildHomeBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. المساحة الإعلانية (في الأعلى)
          _buildAdsCarousel(),
          const SizedBox(height: 24),

          // 2. بطاقة الترحيب
         // _buildWelcomeCard(),
         // const SizedBox(height: 24),

          // 3. الإحصائيات (الأرباح، الطلبات المكتملة، التقييمات)
          _buildStatsRow(),
          const SizedBox(height: 24),

          // 4. الطلبات النشطة
          _buildActiveOrdersHorizontal(),
          const SizedBox(height: 24),

          // 5. الطلبات المتاحة
          _buildAvailableOrdersHorizontal(),
          const SizedBox(height: 24),

          // 6. نصائح التوصيل (في الأسفل)
          _buildTipsCarousel(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // المساحة الإعلانية (في الأعلى)
  Widget _buildAdsCarousel() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ads')
          .where('status', isEqualTo: 'visible')
          .where('app', whereIn: ['driver', 'both'])
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          print('خطأ في الإعلانات: ${snapshot.error}');
          return Container(
            height: 150,
            color: Colors.grey[200],
            child: const Center(child: Text('خطأ في تحميل الإعلانات')),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 150,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            height: 150,
            color: Colors.grey[200],
            child: const Center(child: Text('لا توجد إعلانات')),
          );
        }

        List<Widget> adWidgets = [];
        for (var doc in snapshot.data!.docs) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          String? base64Image = data['image'];
          if (base64Image != null && base64Image.isNotEmpty) {
            try {
              base64Decode(base64Image);
              adWidgets.add(
                Container(
                  width: 350,
                  height: 150,
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: MemoryImage(base64Decode(base64Image)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            } catch (e) {
              print('صورة إعلان تالفة: $e');
            }
          }
        }

        if (adWidgets.isEmpty) {
          return Container(
            height: 150,
            color: Colors.grey[200],
            child: const Center(child: Text('لا توجد صور صالحة')),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إعلانات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: adWidgets,
              ),
            ),
          ],
        );
      },
    );
  }

  //Widget _buildWelcomeCard() {
    //return Container(
      //padding: const EdgeInsets.all(20),
      //decoration: BoxDecoration(
        //gradient: LinearGradient(
          //colors: [const Color(0xFF2FAA93), const Color(0xFF1E7A6A)],
          //begin: Alignment.topLeft,
          //end: Alignment.bottomRight,
        //),
        //borderRadius: BorderRadius.circular(16),
      //),
      //child: Column(
        //crossAxisAlignment: CrossAxisAlignment.start,
        //children: [
          //const Text(
           // 'رحلتك تبدأ من هنا!',
           // style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          //),
         // const SizedBox(height: 8),
          //const Text(
            //.'جاهز لتقديم خدمة متميزة اليوم',
            //style: TextStyle(fontSize: 14, color: Colors.white70),
          //),
          //const SizedBox(height: 16),
          //ElevatedButton(
          //  onPressed: () => Navigator.pushNamed(context, '/driver-orders'),
           // style: ElevatedButton.styleFrom(
              //backgroundColor: Colors.white,
           //   foregroundColor: const Color(0xFF2FAA93),
             // shape: RoundedRectangleBorder(
             //   borderRadius: BorderRadius.circular(8),
             // ),
            //),
           // child: const Text('اكشف الطلبات الآن'),
         // ),
        //],
      //),
    //);
  //}

  Widget _buildStatsRow() {
    return Container(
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
        children: [
          // إجمالي الأرباح
          Expanded(
            child: Column(
              children: [
                const Text(
                  'إجمالي الأرباح',
                  style: TextStyle(fontSize: 12, color: Color(0xFF2FAA93)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_totalEarnings.toStringAsFixed(0)} ج',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.shade300,
          ),
          // الطلبات المكتملة اليوم
          Expanded(
            child: Column(
              children: [
                const Text(
                  'مكتمل اليوم',
                  style: TextStyle(fontSize: 12, color: Color(0xFF2FAA93)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  '$_completedToday',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.shade300,
          ),
          // التقييم
          Expanded(
            child: Column(
              children: [
                const Text(
                  'التقييم',
                  style: TextStyle(fontSize: 12, color: Color(0xFF2FAA93)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _averageRating > 0 ? _averageRating.toStringAsFixed(1) : '0.0',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                  ],
                ),
                if (_totalRatings > 0)
                  Text(
                    '($_totalRatings)',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveOrdersHorizontal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الطلبات النشطة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/driver-orders'),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('orders')
              .where('driverId', isEqualTo: _user?.uid)
              .where('status', whereIn: ['assigned', 'delivering'])
              .orderBy('createdAt', descending: true)
              .limit(5)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.center,
                child: Text('خطأ: ${snapshot.error}'),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.center,
                child: const Text('لا توجد طلبات نشطة'),
              );
            }
            return SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var doc = snapshot.data!.docs[index];
                  Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.all(12),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'طلب #${doc.id.substring(0, 6)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data['recipientName'] ?? '',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${data['deliveryFee'] ?? 0} ج',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'قيد التنفيذ',
                            style: TextStyle(color: Colors.orange, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAvailableOrdersHorizontal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الطلبات المتاحة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/driver-orders'),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('orders')
              .where('status', isEqualTo: 'new')
              .orderBy('createdAt', descending: true)
              .limit(5)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.center,
                child: Text('خطأ: ${snapshot.error}'),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.center,
                child: const Text('لا توجد طلبات متاحة'),
              );
            }
            return SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var doc = snapshot.data!.docs[index];
                  Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.all(12),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'طلب #${doc.id.substring(0, 6)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data['recipientName'] ?? '',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${data['deliveryFee'] ?? 0} ج',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'متاح',
                                style: TextStyle(color: Colors.green, fontSize: 10),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => _acceptOrder(doc.id),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(50, 25),
                                backgroundColor: Colors.green,
                              ),
                              child: const Text('قبول', style: TextStyle(fontSize: 10)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  // نصائح التوصيل (في الأسفل)
  Widget _buildTipsCarousel() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('tips')
          .where('status', isEqualTo: 'visible')
          .where('app', whereIn: ['driver', 'both'])
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          print('خطأ في النصائح: ${snapshot.error}');
          return Container(
            height: 100,
            color: Colors.grey[200],
            child: const Center(child: Text('خطأ في تحميل النصائح')),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            height: 100,
            color: Colors.grey[200],
            child: const Center(child: Text('لا توجد نصائح')),
          );
        }

        List<Widget> tipWidgets = [];
        for (var doc in snapshot.data!.docs) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          tipWidgets.add(
            Container(
              width: 200,
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF6C1).withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2FAA93).withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['title'] ?? 'نصيحة',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['content'] ?? 'تأكد دائماً من عنوان التسليم قبل البدء',
                    style: const TextStyle(fontSize: 10),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'نصائح التوصيل',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: tipWidgets,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return const Center(child: Text('قيد التطوير'));
  }
}