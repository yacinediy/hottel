import 'package:flutter/material.dart';
import 'package:hotel_management/components/reusable_textformfield.dart';
import 'package:hotel_management/constant/kenums.dart';
import 'package:hotel_management/providers/user_provider.dart';
import 'package:hotel_management/utils/common_functions.dart';
import 'package:provider/provider.dart';

class StaffLogin extends StatefulWidget {
  const StaffLogin({super.key});

  @override
  State<StaffLogin> createState() => _StaffLoginState();
}

class _StaffLoginState extends State<StaffLogin> {
  bool pressedLogin = false;
  bool isSecure = true;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Color(0xFF03B9AA);

    return Scaffold(
      backgroundColor: Color(0xFF03B9AA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: themeColor,
        title: const Text(
          'Staff Login',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            const SizedBox(height: 30),
            Icon(
              Icons.badge_outlined,
              size: 90,
              color: themeColor.withOpacity(0.9),
            ),
            const SizedBox(height: 20),
            Text(
              "Welcome Back, Staff Member",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: themeColor,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Please login to manage hotel operations",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 40),

            // Card container
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF03B9AA),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                onChanged: () {
                  if (pressedLogin) {
                    _formKey.currentState!.validate();
                  }
                },
                child: Column(
                  children: [
                    ReusableTextFormField(
                      label: 'Email',
                      addEmailValidation: true,
                      controller: emailController,
                    ),
                    Commonfunctions.gapMultiplier(),
                    ReusableTextFormField(
                      obscureText: isSecure,
                      label: 'Password',
                      controller: passwordController,
                      suffixIcon: IconButton(
                        icon: Icon(
                          isSecure ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () {
                          setState(() {
                            isSecure = !isSecure;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                        ),
                        onPressed: () async {
                          await _handleLogin();
                        },
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                "← Back to Guest Login",
                style: TextStyle(
                  color: themeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    setState(() {
      pressedLogin = true;
    });
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<UserProvider>(context, listen: false);
      await authProvider.loginGuestStaff(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    }
  }
}
