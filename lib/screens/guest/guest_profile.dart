import 'package:flutter/material.dart';
import 'package:hotel_management/providers/theme_provider.dart';
import 'package:hotel_management/providers/user_provider.dart';
import 'package:hotel_management/screens/auth/login_home_screen.dart';
import 'package:hotel_management/screens/guest/request_staff_page.dart';
import 'package:hotel_management/screens/house/create_house_page.dart';
import 'package:hotel_management/screens/house/my_houses_page.dart';
import 'package:hotel_management/screens/messages_page.dart';
import 'package:hotel_management/utils/kroute.dart';
import 'package:provider/provider.dart';

class GuestProfile extends StatelessWidget {
  const GuestProfile({super.key});

  static const Color primaryColor = Color(0xFF03B9AA);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<KThemeProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// 👤 Profile Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: primaryColor,
                  child: Icon(Icons.person, size: 36, color: Colors.white),
                ),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Guest User',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? 'Not logged in',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// 🌗 Preferences
          _sectionTitle("Preferences"),
          _card(
            child: SwitchListTile(
              value: themeProvider.themeMode == ThemeMode.dark,
              onChanged: (_) => themeProvider.toggleTheme(),
              activeColor: primaryColor,
              title: Text(
                themeProvider.themeMode == ThemeMode.dark
                    ? 'Dark Mode'
                    : 'Light Mode',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              secondary: Icon(
                themeProvider.themeMode == ThemeMode.dark
                    ? Icons.dark_mode
                    : Icons.light_mode,
                color: primaryColor,
              ),
            ),
          ),

          /// 👮 Guest actions
          if (user != null && user.role == "guest") ...[
            const SizedBox(height: 24),
            _sectionTitle("Guest"),
            _tile(
              icon: Icons.badge,
              iconColor: primaryColor,
              title: "Request to be Staff",
              onTap: () {
                KRoute.push(context: context, page: const RequestStaffPage());
              },
            ),
          ],

          /// 🏠 Staff actions
          if (user != null && user.role == "staff") ...[
            const SizedBox(height: 24),
            _sectionTitle("Hosting"),
            _tile(
              icon: Icons.add_home,
              iconColor: Colors.green,
              title: "Create House",
              onTap: () {
                KRoute.push(context: context, page: CreateHousePage());
              },
            ),
            _tile(
              icon: Icons.home_work,
              iconColor: Colors.orange,
              title: "My Houses",
              onTap: () {
                KRoute.push(context: context, page: MyHousesPage());
              },
            ),
          ],

          /// 💬 Messages
          if (user != null) ...[
            const SizedBox(height: 24),
            _sectionTitle("Communication"),
            _tile(
              icon: Icons.message,
              iconColor: Colors.purple,
              title: "My Messages",
              onTap: () {
                KRoute.push(context: context, page: const UserMessagesPage());
              },
            ),
          ],

          const SizedBox(height: 24),

          /// 🚪 Logout / Login
          _sectionTitle("Account"),
          _tile(
            icon: Icons.logout,
            iconColor: Colors.red,
            title: user != null ? "Logout" : "Create account / Login",
            onTap: () async {
              await Provider.of<UserProvider>(context, listen: false).logout();
              KRoute.pushRemove(
                context: navigatorKey.currentContext!,
                page: const LoginScreen(),
              );
            },
          ),
        ],
      ),
    );
  }

  /// ---------- UI Helpers ----------

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _tile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return _card(
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
