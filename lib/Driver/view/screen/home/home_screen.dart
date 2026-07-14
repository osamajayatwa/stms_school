import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/controllers/Home/home_screen_controller.dart';
import 'package:stms_school/Driver/view/widget/home%20screen/custombottomappbarhome.dart';
import 'package:stms_school/core/functions/alertexitapp.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeScreenControllerImp());

    return GetBuilder<HomeScreenControllerImp>(
      builder: (controller) => Scaffold(
        bottomNavigationBar: const CustomBottomAppBarHome(),
        body: WillPopScope(
          onWillPop: () => alertExitApp(),
          child: controller.listPage.elementAt(controller.currentpage),
        ),
      ),
    );
  }
}
