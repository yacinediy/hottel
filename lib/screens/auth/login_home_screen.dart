import 'package:flutter/material.dart';
import 'package:hotel_management/components/reusable_textformfield.dart';
import 'package:hotel_management/screens/auth/admin_page.dart';
import 'package:hotel_management/screens/auth/guest/guest_register.dart';
import 'package:hotel_management/screens/guest/guest_home_screen.dart';
import 'package:hotel_management/utils/common_functions.dart';
import 'package:hotel_management/utils/kroute.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool pressedLogin = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  static const Color brandColor = Color(0xFF03B9AA);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 👋 Greeting
              const SizedBox(height: 20),
              Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: brandColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Log in to continue booking your perfect stay',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),

              const SizedBox(height: 40),

              // 🧾 Login Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  onChanged: () {
                    if (pressedLogin) _formKey.currentState!.validate();
                  },
                  child: Column(
                    children: [
                      ReusableTextFormField(
                        label: 'Email Address',
                        controller: emailController,
                        addEmailValidation: true,
                      ),
                      Commonfunctions.gapMultiplier(),
                      ReusableTextFormField(
                        label: 'Password',
                        controller: passwordController,
                        obscureText: true,
                      ),
                      const SizedBox(height: 28),

                      // 🔐 Login Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _handleLogin,
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // 🧍 Signup
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('New here? '),
                    GestureDetector(
                      onTap: () {
                        KRoute.push(
                          context: context,
                          page: const GuestRegister(),
                        );
                      },
                      child: Text(
                        'Sign up now',
                        style: TextStyle(
                          color: brandColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // 👤 Continue as Guest
              Center(
                child: Column(
                  children: [
                    Text(
                      'Just browsing?',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        KRoute.pushRemove(
                          context: context,
                          page: const GuestHomeScreen(),
                        );
                      },
                      icon: const Icon(Icons.person_outline, color: brandColor),
                      label: const Text(
                        'Continue as Guest',
                        style: TextStyle(
                          color: brandColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: brandColor, width: 1.5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    setState(() => pressedLogin = true);

    if (_formKey.currentState!.validate()) {
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      // Admin login check
      if (email == "admin@gmail.com" && password == "test1234") {
        KRoute.pushRemove(context: context, page: const AdminPage());
        return;
      }

      // Guest / Staff login
      final authProvider = Provider.of<UserProvider>(context, listen: false);
      authProvider.loginGuestStaff(email: email, password: password);
    }
  }
}
