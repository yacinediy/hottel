import 'package:flutter/material.dart';
import 'package:hotel_management_web/core/config/theme_config.dart';
import 'package:hotel_management_web/core/utils/responsive.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Left Side: Branding & Info (Hidden on Mobile)
          if (!context.isMobile)
            Expanded(
              flex: 1,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.primaryGradient,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(60),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.hotel, color: Colors.white, size: 64),
                      const SizedBox(height: 32),
                      const Text(
                        'Manage Your Hotel\nWith Excellence.',
                        style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold, height: 1.2),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'The world\'s most advanced hotel management platform for independent hotels and global chains.',
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Right Side: Login Form
          Expanded(
            flex: 1,
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 450),
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (context.isMobile)
                        const Center(child: Icon(Icons.hotel, color: AppColors.primary, size: 48)),
                      const SizedBox(height: 32),
                      Text('Welcome Back', style: Theme.of(context).textTheme.displaySmall),
                      const SizedBox(height: 8),
                      Text('Enter your credentials to access your account', style: TextStyle(color: AppColors.gray600)),
                      const SizedBox(height: 48),
                      
                      // Email Field
                      const Text('Email Address', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(
                          hintText: 'name@company.com',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Password Field
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
                          TextButton(onPressed: () {}, child: const Text('Forgot password?')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {},
                          child: const Text('Login to Account'),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Social Logins
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('OR')),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.g_mobiledata, size: 32),
                            const SizedBox(width: 8),
                            const Text('Continue with Google'),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      Center(
                        child: Wrap(
                          children: [
                            const Text('Don\'t have an account? '),
                            GestureDetector(
                              onTap: () {},
                              child: const Text('Sign up for free', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
