import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme.dart';
import '../../widgets/custom_button.dart';
import '../../services/auth_service.dart';

class DriverRegisterStep2 extends StatefulWidget {
  final String email;
  final String password;
  final String name;
  final String phone;
  final String nationalId;

  const DriverRegisterStep2({
    Key? key,
    required this.email,
    required this.password,
    required this.name,
    required this.phone,
    required this.nationalId,
  }) : super(key: key);

  @override
  State<DriverRegisterStep2> createState() => _DriverRegisterStep2State();
}

class _DriverRegisterStep2State extends State<DriverRegisterStep2> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleTypeController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _licenseExpiryController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  String? _vehicleImageBase64;
  bool _isLoading = false;

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _vehicleTypeController.dispose();
    _licenseNumberController.dispose();
    _licenseExpiryController.dispose();
    _vehiclePlateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      setState(() {
        _vehicleImageBase64 = base64Image;
      });
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _licenseExpiryController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_vehicleImageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إرفاق صورة المركبة'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.registerDriver(
        email: widget.email,
        password: widget.password,
        name: widget.name,
        phone: widget.phone,
        nationalId: widget.nationalId,
        vehicleType: _vehicleTypeController.text.trim(),
        vehiclePlate: _vehiclePlateController.text.trim(),
        licenseNumberDriver: _licenseNumberController.text.trim(),
        licenseExpiryDriver: _licenseExpiryController.text.trim(),
        vehicleImageBase64: _vehicleImageBase64,
      );

      // الانتقال إلى شاشة الانتظار
      Navigator.pushReplacementNamed(context, '/pending');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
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
                    child: const Text('2', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'بيانات المركبة',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'برجاء إدخال بيانات المركبة',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // رفع صورة المركبة
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                    image: _vehicleImageBase64 != null
                        ? DecorationImage(
                            image: MemoryImage(base64Decode(_vehicleImageBase64!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: secondaryYellow.withOpacity(0.3),
                  ),
                  child: _vehicleImageBase64 == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                            Text('اضغط لارفاق صورة المركبة'),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),

              // نوع المركبة
              TextFormField(
                controller: _vehicleTypeController,
                decoration: const InputDecoration(
                  labelText: 'نوع المركبة',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 12),

              // رقم رخصة القيادة
              TextFormField(
                controller: _licenseNumberController,
                decoration: const InputDecoration(
                  labelText: 'رقم رخصة القيادة',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 12),

              // تاريخ انتهاء الرخصة
              GestureDetector(
                onTap: _selectDate,
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: _licenseExpiryController,
                    decoration: const InputDecoration(
                      labelText: 'تاريخ انتهاء الرخصة',
                      border: OutlineInputBorder(),
                      hintText: 'YYYY-MM-DD',
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // رقم لوحة المركبة
              TextFormField(
                controller: _vehiclePlateController,
                decoration: const InputDecoration(
                  labelText: 'رقم لوحة المركبة',
                  border: OutlineInputBorder(),
                  hintText: 'النص المدخل',
                ),
                validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),
              const SizedBox(height: 24),

              // أزرار التنقل
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side:  BorderSide(color: primaryGreen),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text('السابق'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : CustomButton(
                            text: 'تسجيل',
                            onPressed: _submit,
                          ),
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