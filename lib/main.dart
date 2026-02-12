import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:hotel_management/app.dart';
import 'package:hotel_management/constant/kstrings.dart';

import 'package:hotel_management/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(KPrefsKeys.userData);
    if (userData != null) {
      final email = jsonDecode(userData)['email'];
      await FirebaseFirestore.instance.collection('users').doc(email).update({
        'fcmToken': newToken,
      });
    }
  });
  runApp(const MyApp());
}
