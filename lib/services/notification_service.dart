import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initForUser(String userEmail) async {
    // Request permission
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    // Get FCM token
    final token = await _messaging.getToken();
    if (token == null) return;

    // Save token in Firestore
    await FirebaseFirestore.instance.collection('users').doc(userEmail).set({
      'fcmToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
