import 'package:flutter/material.dart';
import '../../widgets/custom_button.dart';
import '../../core/theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // الشعار
              Image.asset('assets/images/logo.png', height: 100),
              const SizedBox(height: 20),
              // صورة التوصيل
              Image.asset('assets/images/delivery.png', height: 200),
              const SizedBox(height: 40),
               Text(
                'وصللي',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'انطلق في رحلتك لتوصيل الدواء الآن!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                'منصة تجمعك بالصيدليات وتوفر لك طلبات جاهزة للتوصيل بسهولة وسرعة',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              // زر تسجيل الدخول
              CustomButton(
                text: 'تسجيل دخول',
                onPressed: () => Navigator.pushNamed(context, '/login'),
              ),
              const SizedBox(height: 12),
              // زر إنشاء حساب
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/register-step1'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side:  BorderSide(color: primaryGreen),
                  foregroundColor: primaryGreen,
                ),
                child: const Text('إنشاء حساب', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}