import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/data/data%20source/remote/auth/home_data.dart';
import 'package:stms_school/School/data/model/rounds.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/functions/fcmconfig.dart';
import 'package:stms_school/core/localization/changelocal.dart';
import 'package:stms_school/core/services/services.dart';

abstract class AdminHomeController extends GetxController {
  initialData();
  getdata();
  goToRidesMorning();
  goToRidesEvining();
}

class AdminHomeControllerImp extends AdminHomeController {
  MyServices myServices = Get.find();
  List<Roundsforschool> items = [];
  final LocaleController localeController = Get.find<LocaleController>();
  AdminHomeData adminhomedata = AdminHomeData(Get.find());
  Roundsforschool rounds = Roundsforschool();
  late StatusRequest statusRequest;
  Roundsforschool roundsschool = Roundsforschool();
  List<double> speedData = [0, 35, 45, 30, 50, 40];
  String? roundType;
  String? username;
  String? id;
  String? iduser;
  List data = [];
  String? lang;
  String? lan;
  String? schoolname;
  String? schoolnamear;
  String? branchNameEn;
  String? branchNameAr;
  String? nameEn;
  String? nameAr;

  String? idschool;

  String? school;
  @override
  initialData() {
    nameEn = myServices.sharedPreferences.getString("nameschool");
    nameAr = myServices.sharedPreferences.getString("nameschoolar");

    branchNameAr = myServices.sharedPreferences.getString("BRANCH_NAME_AR");
    branchNameEn = myServices.sharedPreferences.getString("BRANCH_NAME_EN");

    schoolnamear = myServices.sharedPreferences.getString("SCHOOL_NAME_AR");
    schoolname = myServices.sharedPreferences.getString("SCHOOL_NAME_EN");

    lang = myServices.sharedPreferences.getString("lang");
    username = myServices.sharedPreferences.getString("admin_name");
    id = myServices.sharedPreferences.getString("id_school");
    iduser = myServices.sharedPreferences.getString("id_user");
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
    getdata();
    initialData();
    super.onInit();
  }

  @override
  getdata() async {
    statusRequest = StatusRequest.loading;
    myServices.sharedPreferences.getString(
      id.toString(),
    );
  }

  logout() {
    Get.defaultDialog(
      title: "Are you sure?".tr,
      middleText: "Do you want to logout?".tr,
      onCancel: () {
        Get.back();
      },
      onConfirm: () {
        String userid = myServices.sharedPreferences.getString("id").toString();
        FirebaseMessaging.instance.unsubscribeFromTopic("users");
        FirebaseMessaging.instance.unsubscribeFromTopic("users$userid");
        myServices.sharedPreferences.remove("id_school");
        myServices.sharedPreferences.remove("nameschool");
        myServices.sharedPreferences.remove("nameschoolar");
        myServices.sharedPreferences.remove("password");
        myServices.sharedPreferences.remove("id_user");
        myServices.sharedPreferences.remove("admin_password");
        myServices.sharedPreferences.remove("step");

        Get.offAllNamed(AppRoute.adminlogin);
      },
      textConfirm: "Yes".tr,
      textCancel: "No".tr,
      confirmTextColor: Colors.white,
      cancelTextColor: AppColor.primaryColor,
      buttonColor: AppColor.primaryColor,
    );
  }

  @override
  goToRidesMorning() async {
    Get.toNamed(AppRoute.adminrides,
        arguments: {"roundsName": "Morning Rounds".tr, "status": "1"});
  }

  @override
  goToRidesEvining() async {
    Get.toNamed(AppRoute.adminrides,
        arguments: {"roundsName": "Evening Rounds".tr, "status": "2"});
  }

  changelangapp() {
    String userid = myServices.sharedPreferences.getString("id").toString();
    FirebaseMessaging.instance.unsubscribeFromTopic("users");
    FirebaseMessaging.instance.unsubscribeFromTopic("users$userid");
    myServices.sharedPreferences.clear();
    Get.offAllNamed(AppRoute.localization);
  }
}
