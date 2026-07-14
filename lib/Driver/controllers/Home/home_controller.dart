import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/data/data%20source/remote/auth/logindata.dart';
import 'package:stms_school/Driver/data/data%20source/remote/home_data.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/functions/fcmconfig.dart';
import 'package:stms_school/core/localization/changelocal.dart';
import 'package:stms_school/core/services/services.dart';

abstract class HomeController extends GetxController {
  initialData();
  getdata();
}

class HomeControllerImp extends HomeController {
  final FirebaseService firebaseService = Get.find<FirebaseService>();
  MyServices myServices = Get.find();
  late StatusRequest statusRequest;
  HomeData homeData = HomeData(Get.find());
  final LocaleController localeController = Get.find<LocaleController>();
  String? arabicname;
  String? username;
  String? englishname;
  String? phone;

  String? id;
  String? lang;
  List data = [];

  Future<void> checkAndUpdateFcmToken() async {
    final currentToken = await FirebaseMessaging.instance.getToken();
    final storedToken =
        await firebaseService.secureStorage.read(key: "fcmToken");

    if (currentToken != storedToken) {
      _updateFcmTokenOnServer(currentToken!);
    }
  }

  Future<void> _updateFcmTokenOnServer(String newToken) async {
    {
      final myServices = Get.find<MyServices>();
      final managerId = myServices.sharedPreferences.getString("manager_id");
      if (managerId == null) return;
      var response = await LoginData(Get.find()).updateFcmToken(
        "2",
        managerId,
        newToken,
      );
      if (response['status'] == 'Successfull') {
      } else {}
    }
  }

  @override
  initialData() async {
    checkAndUpdateFcmToken();

    phone = myServices.sharedPreferences.getString("phone") ??
        "No Phone Added".tr;

    lang = myServices.sharedPreferences.getString("lang");
    id = myServices.sharedPreferences.getString("manager_id");
    username = myServices.sharedPreferences.getString("username");
    arabicname = myServices.sharedPreferences.getString("arabic_name");
    englishname = myServices.sharedPreferences.getString("english_name");
    Locale locale = Locale(lang!);
    if (Get.locale != locale) {
      Get.updateLocale(locale);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      localeController.requestLocationPermission();
      NotificationService.instance.init();
    });
  }

  @override
  void onInit() {
    super.onInit();
    initialData();
  }

  @override
  getdata() async {
    await Future.delayed(Duration(seconds: 1));
  }

  logout() {
    Get.defaultDialog(
      title: "Are you sure?".tr,
      middleText: "Do you want to logout?".tr,
      onCancel: () {
        Get.back();
      },
      onConfirm: () {
        String? managerId =
            myServices.sharedPreferences.getString("manager_id");
        homeData.deleteFcmToken(managerId!);

        String userid =
            myServices.sharedPreferences.getString("manager_id").toString();
        FirebaseMessaging.instance.unsubscribeFromTopic("users");
        FirebaseMessaging.instance.unsubscribeFromTopic("users$userid");
        FirebaseMessaging.instance.deleteToken();
        myServices.sharedPreferences.remove("manager_id");
        myServices.sharedPreferences.remove("branch_id");
        myServices.sharedPreferences.remove("english_name");
        myServices.sharedPreferences.remove("username");
        myServices.sharedPreferences.remove("phone");
        myServices.sharedPreferences.remove("arabic_name");
        myServices.sharedPreferences.remove("id_school");
        myServices.sharedPreferences.remove("step");

        Get.offNamed(AppRoute.login);
      },
      textConfirm: "Yes".tr,
      textCancel: "No".tr,
      confirmTextColor: Colors.white,
      cancelTextColor: AppColor.primaryColor,
      buttonColor: AppColor.primaryColor,
    );
  }
}
