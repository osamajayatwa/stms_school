import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/view/screen/home/home.dart';
import 'package:stms_school/School/view/screen/notification.dart';
import 'package:stms_school/School/view/screen/setting.dart';
import 'package:stms_school/School/view/screen/chart/cost_chart.dart';

abstract class AdminHomeScreenController extends GetxController {
  changePage(int currentpage);
}

class AdminHomeScreenControllerImp extends AdminHomeScreenController {
  int currentpage = 0;
  List<Widget> listPage = [
    const AdminHomePage(),
    const AdminNotificationView(),
     ChartView(),
    const AdminSettingsPage()
  ];

  List<Map<String, dynamic>> get bottomappbar => [
        {"title": "Home".tr, "icon": Icons.home},
        {"title": "Notifications".tr, "icon": Icons.notifications},
        {"title": "Cost Chart".tr, "icon": Icons.bar_chart},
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
