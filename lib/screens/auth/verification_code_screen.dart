import 'package:flutter/material.dart';
import '../../widgets/custom_button.dart';

class VerificationCodeScreen extends StatefulWidget {
  final String email;
  final String purpose; // 'login' or 'reset'

  const VerificationCodeScreen({
    Key? key,
    required this.email,
    required this.purpose,
  }) : super(key: key);

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen> {
  final _codeController = TextEditingController();
  bool _isLoading = false;

  void _verifyCode() {
    if (_codeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال رمز التحقق'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    // رمز التحقق الثابت 1111
    if (_codeController.text.trim() == '1111') {
      if (widget.purpose == 'login') {
        // بعد التحقق، ننتقل للصفحة الرئيسية
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        // إذا كان الغرض إعادة تعيين كلمة السر، ننتقل لشاشة إعادة التعيين
        Navigator.pushReplacementNamed(context, '/reset-password', arguments: widget.email);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رمز التحقق غير صحيح'), backgroundColor: Colors.red),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('التحقق'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sms, size: 80, color: Color(0xFF2FAA93)),
            const SizedBox(height: 20),
            const Text(
              'أدخل رمز التحقق',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'تم إرسال الرمز إلى ${widget.email}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: const InputDecoration(
                labelText: 'رمز التحقق',
                border: OutlineInputBorder(),
                hintText: '1111',
              ),
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomButton(
                    text: 'تحقق',
                    onPressed: _verifyCode,
                  ),
            const SizedBox(height: 16),
            Text(
              'لم تستلم البريد الإلكتروني؟ يرجى التحقق من مجلد الرسائل غير المرغوب فيها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إعادة إرسال الرمز 1111')),
                );
              },
              child: const Text('إعادة إرسال الرمز'),
            ),
          ],
        ),
      ),
    );
  }
}