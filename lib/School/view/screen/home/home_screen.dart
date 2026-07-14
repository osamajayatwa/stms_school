import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/controllers/Home/home_screen_controller.dart';
import 'package:stms_school/School/view/widget/home%20screen/custombottomappbarhome.dart';
import 'package:stms_school/core/functions/alertexitapp.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminHomeScreenControllerImp());

    return GetBuilder<AdminHomeScreenControllerImp>(
      builder: (controller) => Scaffold(
        bottomNavigationBar: const AdminCustomBottomAppBarHome(),
        body: WillPopScope(
          onWillPop: () => alertExitApp(),
          child: controller.listPage.elementAt(controller.currentpage),
        ),
      ),
    );
  }
}
