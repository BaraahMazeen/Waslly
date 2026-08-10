import 'package:flutter/material.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/verification_code_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/auth/driver_register_step1.dart';
import '../screens/auth/driver_register_step2.dart';
import '../screens/auth/pending_screen.dart';
import '../screens/home/driver_home_screen.dart';
import '../screens/orders/driver_orders_screen.dart';
import '../screens/orders/driver_order_details_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/about_screen.dart';
import '../screens/profile/change_password_screen.dart';
import '../screens/profile/contact_us_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/faq_screen.dart';
import '../screens/profile/language_screen.dart';
import '../screens/notifcations/notifcations_screen.dart';


class AppRoutes {
  // Auth
  static const String onboarding = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String verification = '/verification';
  static const String resetPassword = '/reset-password';
  static const String registerStep1 = '/register-step1';
  static const String registerStep2 = '/register-step2';
  static const String pending = '/pending';

  // Main
  static const String home = '/home';

  // Orders
  static const String driverOrders = '/driver-orders';
  static const String driverOrderDetails = '/driver-order-details';

  // Profile
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String language = '/language';
  static const String faq = '/faq';
  static const String contactUs = '/contact-us';
  static const String about = '/about';
  static const String notifications = '/notifications';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case registerStep1:
        return MaterialPageRoute(builder: (_) => const DriverRegisterStep1());
      case pending:
        return MaterialPageRoute(builder: (_) => const PendingScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const DriverHomeScreen());
      case driverOrders:
        return MaterialPageRoute(builder: (_) => const DriverOrdersScreen());
      case '/notifications':
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      //case profile:
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case '/edit-profile':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
       builder: (_) => EditProfileScreen(
          currentName: args['currentName'],
         currentImage: args['currentImage'],
         ),
       );
      case '/change-password':
         return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
      case '/language':
  return MaterialPageRoute(builder: (_) => const LanguageScreen());
      case '/faq':
         return MaterialPageRoute(builder: (_) => const FaqScreen());
      case '/contact-us':
          return MaterialPageRoute(
       builder: (_) => const ContactUsScreen(userRole: 'driver'),
         );
        case '/about':
          return MaterialPageRoute(builder: (_) => const AboutScreen());
        case registerStep2:
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
          builder: (_) => DriverRegisterStep2(
            email: args['email'],
            password: args['password'],
            name: args['name'],
            phone: args['phone'],
            nationalId: args['nationalId'],
          ),
        );

      case verification:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => VerificationCodeScreen(
            email: args['email'],
            purpose: args['purpose'],
          ),
        );

      case resetPassword:
        final email = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(email: email),
        );

      case driverOrderDetails:
        final orderId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => DriverOrderDetailsScreen(orderId: orderId),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('لا توجد صفحة: ${settings.name}')),
          ),
        );
    }
  }
}