// ignore_for_file: empty_catches

import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/data/data%20source/remote/auth/logindata.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/functions/handilingdata.dart';
import 'package:stms_school/core/services/services.dart';

abstract class LoginController extends GetxController {
  Future<void> login();
  void goToSignUp();
  void goToForgetPassword();
}

class LoginControllerImp extends LoginController {
  // 🔹 Dependencies
  final LoginData loginData = LoginData(Get.find());
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  final MyServices myServices = Get.find();

  // 🔹 Form + Inputs
  final GlobalKey<FormState> formstate = GlobalKey<FormState>();
  late TextEditingController username;
  late TextEditingController password;

  // 🔹 Variables
  StreamSubscription? tokenRefreshSub;
  String? fcmToken;
  bool isshowpassword = true;
  StatusRequest statusRequest = StatusRequest.none;

  // 🔹 Toggle Password Visibility
  void showPassword() {
    isshowpassword = !isshowpassword;
    update();
  }

  // 🔹 LOGIN FUNCTION
  @override
  Future<void> login() async {
    if (!formstate.currentState!.validate()) return;

    statusRequest = StatusRequest.loading;
    update();

    try {
      // Get FCM token
      fcmToken = await FirebaseMessaging.instance.getToken();

      // Send login request
      final response = await loginData.loginpostdata(
        username.text.trim(),
        password.text.trim(),
        fcmToken ?? "",
      );

      // Handle response
      statusRequest = handilingData(response);

      if (statusRequest == StatusRequest.success &&
          response['status'].toString().toLowerCase().contains('success')) {
        // Extract access token safely
        final accessToken = response['access_token']?.toString() ?? "";

        // Save user data and tokens securely
        await _saveUserData(response);
        await Future.wait([
          secureStorage.write(key: "fcmToken", value: fcmToken ?? ""),
          secureStorage.write(key: "access_token", value: accessToken),
          _subscribeToFirebaseTopics(response['manager_id'].toString()),
        ]);

        // Navigate to home
        Get.offAllNamed(AppRoute.homepage);
      } else {
        _showErrorDialog();
      }
    } catch (e) {
      debugPrint("❌ Login error: $e");
      _showErrorDialog();
    } finally {
      statusRequest = StatusRequest.none;
      update();
    }
  }

  // 🔹 Save user info in SharedPreferences
  Future<void> _saveUserData(Map response) async {
    final prefs = myServices.sharedPreferences;

    prefs.setString("step", "2");
    prefs.setString("username", username.text);
    prefs.setString("manager_id", response['manager_id']?.toString() ?? "");
    prefs.setString("id_school", response['school_id']?.toString() ?? "");
    prefs.setString("english_name", response['english_name']?.toString() ?? "");
    prefs.setString("arabic_name", response['arabic_name']?.toString() ?? "");
    prefs.setString(
      "phone",
      response['phone']?.toString() ?? "No Phone Added".tr,
    );
    prefs.setString("branch_id", response['branch_id']?.toString() ?? "");
  }

  // 🔹 Subscribe to Firebase topics
  Future<void> _subscribeToFirebaseTopics(String userId) async {
    await FirebaseMessaging.instance.subscribeToTopic("users");
    await FirebaseMessaging.instance.subscribeToTopic("users$userId");
  }

  // 🔹 Show login error
  void _showErrorDialog() {
    Get.defaultDialog(
      title: "Warning".tr,
      middleText: "Email or Password not correct".tr,
      confirm: ElevatedButton(
        onPressed: () => Get.back(),
        child: Text("OK".tr),
      ),
    );
    statusRequest = StatusRequest.failure;
  }

  // 🔹 Update FCM token if refreshed
  Future<void> updateFcmToken(String newToken) async {
    try {
      final managerId = myServices.sharedPreferences.getString("manager_id");
      if (managerId == null) return;

      const table = "2";
      statusRequest = StatusRequest.loading;
      update();

      final response =
          await loginData.updateFcmToken(table, managerId, newToken);
      statusRequest = handilingData(response);

      if (statusRequest == StatusRequest.success &&
          response['status'].toString().toLowerCase().contains('success')) {
        debugPrint("✅ FCM token updated successfully.");
      } else {
        debugPrint("⚠️ Failed to update FCM token.");
      }
    } catch (e) {
      debugPrint("❌ Error updating FCM token: $e");
    } finally {
      statusRequest = StatusRequest.none;
      update();
    }
  }

  // 🔹 Navigation
  @override
  void goToSignUp() => Get.offNamed(AppRoute.signUp);

  @override
  void goToForgetPassword() => Get.toNamed(AppRoute.forgetPassword);

  void goToPageHome() => Get.offAllNamed(AppRoute.homepage);

  // 🔹 Lifecycle
  @override
  void onInit() {
    super.onInit();
    username = TextEditingController();
    password = TextEditingController();

    FirebaseMessaging.instance.getToken().then((token) {
      fcmToken = token;
      debugPrint("🔑 Current FCM token: $fcmToken");
    });

    tokenRefreshSub =
        FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      await secureStorage.write(key: "fcmToken", value: newToken);
      debugPrint("🔄 FCM token refreshed: $newToken");
      if (myServices.sharedPreferences.containsKey("manager_id")) {
        await updateFcmToken(newToken);
      }
    });
  }

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    tokenRefreshSub?.cancel();
    super.dispose();
  }
}
