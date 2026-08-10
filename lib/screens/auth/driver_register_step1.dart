import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/custom_button.dart';

class DriverRegisterStep1 extends StatefulWidget {
  const DriverRegisterStep1({Key? key}) : super(key: key);

  @override
  State<DriverRegisterStep1> createState() => _DriverRegisterStep1State();
}

class _DriverRegisterStep1State extends State<DriverRegisterStep1> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nationalIdController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushNamed(
        context,
        '/register-step2',
        arguments: {
          'email': _emailController.text.trim(),
          'password': _passwordController.text.trim(),
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'nationalId': _nationalIdController.text.trim(),
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('إنشاء حساب'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 20),
              // الشعار
              Center(
                child: Image.asset('assets/images/logo.png', height: 80),
              ),
              const SizedBox(height: 20),

              // عنوان الخطوة
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: primaryGreen,
                    child: const Text('1', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'البيانات الأساسية',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'برجاء إدخال البيانات المطلوبة',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // اسم المندوب
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم المندوب',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 12),

              // البريد الإلكتروني
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 12),

              // الرقم القومي
              TextFormField(
                controller: _nationalIdController,
                decoration: const InputDecoration(
                  labelText: 'الرقم القومي',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 12),

              // رقم الهاتف
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(),
                  hintText: 'أدخل رقم الجوال',
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 12),

              // كلمة المرور
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 12),

              // تأكيد كلمة المرور
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirm,
                decoration: InputDecoration(
                  labelText: 'تأكيد كلمة المرور',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'هذا الحقل مطلوب';
                  if (v != _passwordController.text) return 'كلمة المرور غير متطابقة';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // زر التالي
              CustomButton(
                text: 'التالي',
                onPressed: _nextStep,
              ),
              const SizedBox(height: 12),

              // رابط تسجيل الدخول
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('لديك حساب بالفعل؟'),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('تسجيل دخول'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}