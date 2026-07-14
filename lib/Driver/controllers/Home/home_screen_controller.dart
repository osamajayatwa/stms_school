import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/view/screen/home/home.dart';
import 'package:stms_school/Driver/view/screen/notification.dart';
import 'package:stms_school/Driver/view/screen/setting.dart';

abstract class HomeScreenController extends GetxController {
  changePage(int currentpage);
}

class HomeScreenControllerImp extends HomeScreenController {
  int currentpage = 0;
  List<Widget> listPage = [
    const HomePage(),
    const NotificationView(),
    const SettingsPage()
  ];

  List<Map<String, dynamic>> get bottomappbar => [
        {"title": "Home".tr, "icon": Icons.home},
        {"title": "Notifications".tr, "icon": Icons.notifications},
        {"title": "Settings".tr, "icon": Icons.settings},
      ];
  @override
  changePage(int i) {
    currentpage = i;
    update();
  }

  @override
  void onInit() {
    super.onInit();
  }
}
