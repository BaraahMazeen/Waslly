import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عن التطبيق'),
        centerTitle: true,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('app_content').doc('about').get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          String content = '';
          if (snapshot.hasData && snapshot.data!.exists) {
            Map<String, dynamic> data = snapshot.data!.data() as Map<String, dynamic>;
            // استخدام اللغة العربية افتراضياً، يمكن إضافة خيار لاحقاً
            content = data['content_ar'] ?? data['content_en'] ?? '';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Image.asset('assets/images/logo.png', height: 100),
                      const SizedBox(height: 20),
                       Text(
                        'تطبيق وصلي',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryGreen),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'الإصدار 1.0.0',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                      if (content.isEmpty)
                        const Text(
                          'لا توجد معلومات حالياً',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        )
                      else
                        Text(
                          content,
                          style: const TextStyle(fontSize: 16, height: 1.6),
                          textAlign: TextAlign.right,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}