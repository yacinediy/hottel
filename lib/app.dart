import 'package:flutter/material.dart';
import 'package:hotel_management/constant/kstrings.dart';
import 'package:hotel_management/providers/house_provider.dart';
import 'package:hotel_management/providers/room_provider.dart';
import 'package:hotel_management/providers/theme_provider.dart';
import 'package:hotel_management/screens/auth/login_home_screen.dart';
import 'package:hotel_management/screens/guest/guest_home_screen.dart';
import 'package:hotel_management/utils/kroute.dart';
import 'package:provider/provider.dart';
import 'package:bot_toast/bot_toast.dart';
import 'providers/user_provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
        ChangeNotifierProvider(create: (_) => KThemeProvider()),
        ChangeNotifierProvider(create: (_) => HouseProvider()),
      ],
      builder: (context, child) {
        final themeProvider = Provider.of<KThemeProvider>(context);
        return MaterialApp(
          title: 'Rayhine',
          builder: BotToastInit(),
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          navigatorObservers: [BotToastNavigatorObserver()],
          themeMode: themeProvider.themeMode,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: Consumer<UserProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.user == null) {
                authProvider.fetchSavedUserData();
                return const Center(child: CircularProgressIndicator());
              } else if (authProvider.user?.email ==
                  KDummyModelData.notARegisteredUser.email) {
                // return const LoginScreen();
                return const GuestHomeScreen();
                // return AuthPage();
              } else {
                return const GuestHomeScreen();
                // return AuthPage();
              }
            },
          ),
        );
      },
    );
  }
}

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                // TODO: navigate to Login page
              },
              child: const Text(
                'Login',
                style: TextStyle(color: Colors.black, fontSize: 14),
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: () {
                // TODO: navigate to Register page
              },
              child: const Text(
                'Register',
                style: TextStyle(color: Colors.black, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
