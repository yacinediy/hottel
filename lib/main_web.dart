import 'package:flutter/material.dart';
import 'package:hotel_management_web/core/config/theme_config.dart';
import 'package:hotel_management_web/presentation/web/landing/landing_page.dart';
import 'package:hotel_management_web/presentation/web/auth/login_page.dart';
import 'package:hotel_management_web/presentation/web/admin/admin_dashboard.dart';
import 'package:hotel_management_web/presentation/web/guest/guest_dashboard.dart';
import 'package:url_strategy/url_strategy.dart';

void main() {
  // Remove the # from the URL
  setPathUrlStrategy();
  runApp(const RayhineWebPlatform());
}

class RayhineWebPlatform extends StatelessWidget {
  const RayhineWebPlatform({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rayhine - Hotel Management Platform',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (context) => const LandingPage(),
        '/login': (context) => const LoginPage(),
        '/admin': (context) => const AdminDashboardPage(),
        '/dashboard': (context) => const GuestDashboardPage(),
      },
      // Error handling for unknown routes
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (context) => const LandingPage(),
      ),
    );
  }
}
