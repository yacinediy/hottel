import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hotel_management/constant/kenums.dart';
import 'package:hotel_management/constant/kstrings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hotel_management/screens/auth/login_home_screen.dart';
import 'package:hotel_management/screens/guest/guest_home_screen.dart';
import 'package:hotel_management/screens/staff/staff_dashboard_screen.dart';
import 'package:hotel_management/utils/kloading.dart';
import 'package:hotel_management/utils/kroute.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthService {
  static Future<void> _addMustFieldIfDocContainsOnlySubCollection({
    required String docPath,
  }) async {
    await FirebaseFirestore.instance.doc(docPath).set({
      'readme': '_',
      'forMoreInfo':
          'https://firebase.google.com/docs/firestore/using-console?hl=en&authuser=0&_gl=1*1alzu52*_ga*ODYwNzgwODAyLjE2ODg2NTU4NDc.*_ga_CW55HF8NVT*MTcwMDM3MjM1Ny4xMzYuMS4xNzAwMzg3MTM3LjYwLjAuMA..#non-existent_ancestor_documents',
    });
  }

  static Future<UserModel?>? registerGuest({
    required String name,
    required String emailAddress,
    required String password,
    required String phone,
  }) async {
    try {
      KLoadingToast.startLoading();
      final UserCredential credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailAddress,
            password: password,
          );

      if (credential.user != null) {
        const String userRole = 'guest';

        // Create a batch for Firestore writes
        final WriteBatch batch = FirebaseFirestore.instance.batch();

        // PREVENT ITALIC DOC (EMPTY DOC), SO JUST ADD RANDOM FIELD
        _addMustFieldIfDocContainsOnlySubCollection(docPath: 'users/guests');

        // Create a new user document in Firestore
        final DocumentReference userDocRef = FirebaseFirestore.instance.doc(
          'users/guests/guests/$emailAddress',
        );

        final UserModel userDataModel = UserModel(
          id: emailAddress,
          name: name,
          email: emailAddress,
          phone: phone,
          role: userRole,
          createdAt: DateTime.now().toLocal(),
          updatedAt: DateTime.now().toLocal(),
        );
        batch.set(userDocRef, userDataModel.toMap());

        // Commit the batch
        await batch.commit();

        final Map<String, dynamic> userJsonData = userDataModel.toMap();
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString(KPrefsKeys.userData, jsonEncode(userJsonData));

        KRoute.pushRemove(
          context: navigatorKey.currentContext!,
          page: const GuestHomeScreen(),
        );

        return userDataModel;
      }
      KLoadingToast.showToast(msg: ErrorsHandlerValues.registrationFailed);
      throw ErrorsHandlerValues.registrationFailed;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        KLoadingToast.showToast(msg: ErrorsHandlerValues.emailInUse);
        throw ErrorsHandlerValues.emailInUse;
      } else {
        KLoadingToast.showToast(msg: ErrorsHandlerValues.registrationFailed);
        throw ErrorsHandlerValues.registrationFailed;
      }
    } finally {
      KLoadingToast.stopLoading();
    }
  }

  static Future<UserModel?> loginGuestStaff({
    required String email,
    required String password,
  }) async {
    try {
      KLoadingToast.startLoading();

      // 🔑 Sign in with Firebase Auth
      final UserCredential credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      if (credential.user == null) throw 'No Firebase user found';

      final firestore = FirebaseFirestore.instance;

      // 🔹 Always fetch from guests collection
      final DocumentSnapshot<Map<String, dynamic>> endUsersData =
          await firestore
              .doc('users/guests')
              .collection('guests')
              .doc(email)
              .get();

      if (!endUsersData.exists) {
        KLoadingToast.showToast(msg: ErrorsHandlerValues.notARegisterUser);
        return KDummyModelData.notARegisteredUser;
      }

      final data = endUsersData.data()!;
      final String roleFromDb = data['role'] ?? KEnumUserRole.guest.name;

      final UserModel userDataModel = UserModel(
        id: data['id'],
        name: data['name'],
        email: data['email'],
        role: roleFromDb, // ✅ read role from Firestore
        phone: data['phone'],
        isVerified: data['isVerified'] ?? false,
        createdAt: DateTime.parse(data['createdAt']),
        updatedAt: DateTime.parse(data['updatedAt']),
        staffApprovedDate: data['staffApprovedDate'] != null
            ? DateTime.parse(data['staffApprovedDate'])
            : null,
      );

      // 🔹 Save locally
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        KPrefsKeys.userData,
        jsonEncode(userDataModel.toMap()),
      );

      // 🔹 PUSH NOTIFICATION SETUP START
      // Request permission and get token
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await firestore.collection('users').doc(email).set({
          'fcmToken': fcmToken,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      // 🔹 PUSH NOTIFICATION SETUP END

      KRoute.pushRemove(
        context: navigatorKey.currentContext!,
        page: const GuestHomeScreen(),
      );

      return userDataModel;
    } on FirebaseAuthException catch (e) {
      KLoadingToast.showToast(msg: ErrorsHandlerValues.passOrEmailInvalid);
      throw e;
    } finally {
      KLoadingToast.stopLoading();
    }
  }

  static Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
    KRoute.pushRemove(
      context: navigatorKey.currentContext!,
      page: const LoginScreen(),
    );
  }
}
