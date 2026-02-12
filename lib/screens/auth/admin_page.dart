import 'package:flutter/material.dart';
import 'package:hotel_management/screens/auth/approval_resrvation_admin.dart';
import 'package:hotel_management/screens/auth/approved_staff_list_page.dart';
import 'package:hotel_management/screens/auth/login_home_screen.dart';
import 'package:hotel_management/screens/auth/approve_staff_page.dart';
import 'package:hotel_management/utils/kroute.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Panel"),
        backgroundColor: Color(0xFF03B9AA),

        // ✅ LOGOUT BUTTON ADDED HERE
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Return to Login Screen & clear navigation stack
              KRoute.pushRemove(context: context, page: const LoginScreen());
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 🟦 1. Approve Staff Button
          ElevatedButton(
            onPressed: () {
              KRoute.push(context: context, page: const ApproveStaffPage());
            },
            child: const Text("Approve Staff"),
          ),

          const SizedBox(height: 15),

          ElevatedButton(
            onPressed: () {
              KRoute.push(
                context: context,
                page: const ApprovedReservationsAdminPage(),
              );
            },
            child: const Text("Approve reservation"),
          ),

          const SizedBox(height: 15),

          ElevatedButton(
            onPressed: () {
              KRoute.push(
                context: context,
                page: const ApprovedStaffListPage(),
              );
            },
            child: const Text("Staff list"),
          ),
        ],
      ),
    );
  }
}
