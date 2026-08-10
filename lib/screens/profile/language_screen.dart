import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../../core/theme.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selectedLanguage = 'ar'; // العربية

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اللغة'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          _buildLanguageTile(
            title: 'العربية',
            subtitle: 'Arabic',
            value: 'ar',
            flag: '🇸🇦',
          ),
          _buildLanguageTile(
            title: 'الإنجليزية',
            subtitle: 'English',
            value: 'en',
            flag: '🇬🇧',
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'سيتم إعادة تشغيل التطبيق بعد تغيير اللغة',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile({
    required String title,
    required String subtitle,
    required String value,
    required String flag,
  }) {
    return RadioListTile<String>(
      title: Row(
        children: [
          Text(flag, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ],
      ),
      value: value,
      groupValue: _selectedLanguage,
      onChanged: (newValue) {
        setState(() => _selectedLanguage = newValue!);
        // هنا يمكن تطبيق تغيير اللغة فعلياً
        // يتطلب إعادة تهيئة MaterialApp
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم اختيار $title'),
            backgroundColor: primaryGreen,
          ),
        );
      },
      activeColor: primaryGreen,
    );
  }
}