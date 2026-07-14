import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stms_school/core/constant/app.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/fcmconfig.dart';
import 'package:stms_school/core/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends GetxController {
  var activeLang = 'en'.obs;
  Locale? language;
  MyServices myServices = Get.find();
  ThemeData appTheme = themeEnglish;
  String languageCode = 'en';
  void changeLang(String langCode) {
    activeLang.value = langCode;
    Locale locale = Locale(langCode);
    myServices.sharedPreferences.setString("lang", langCode);
    appTheme = langCode == "ar" ? themeArabic : themeEnglish;
    Get.updateLocale(locale);
    Get.changeTheme(appTheme);
    update();
  }

  Future<void> requestLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          "Alert".tr,
          "Please turn on location service.".tr,
          backgroundColor: AppColor.backgroundcolor,
        );
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            "Alert".tr,
            "Please give location permission to the application.".tr,
            backgroundColor: AppColor.backgroundcolor,
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.defaultDialog(
          title: "Alert".tr,
          middleText:
              "Site permissions have been permanently denied. Please enable permissions in Settings."
                  .tr,
          backgroundColor: AppColor.backgroundcolor,
          textCancel: "Close".tr,
          textConfirm: "Open Settings".tr,
          onConfirm: () async {
            await openAppSettings();
            Get.back();
          },
        );
        return;
      }
    } catch (e) {
      Get.snackbar(
        "Alert".tr,
        "An error occurred while requesting site permission:".tr,
        backgroundColor: AppColor.backgroundcolor,
      );
    }
  }

  void _loadLanguagePreference() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    languageCode = prefs.getString('lang') ?? 'en';
    update();
  }

  void changeLanguage(String langCode) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', langCode);

    languageCode = langCode;
    update();

    Locale locale = Locale(langCode);
    Get.updateLocale(locale);
  }

  @override
  void onInit() {
    requestLocationPermission();

    NotificationService.instance.init();
    String? sharedPrefLang = myServices.sharedPreferences.getString("lang");
    if (sharedPrefLang != null) {
      language = Locale(sharedPrefLang);
      appTheme = sharedPrefLang == "ar" ? themeArabic : themeEnglish;
    } else {
      Locale deviceLocale = Get.deviceLocale ?? const Locale('en');
      language = Locale(deviceLocale.languageCode);
      appTheme = themeEnglish;
      _loadLanguagePreference();
    }

    Get.changeTheme(appTheme);
    Get.updateLocale(language!);
    update();
    super.onInit();
  }
}
