// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/controllers/Home/home_controller.dart';
import 'package:stms_school/Driver/view/widget/customappbar.dart';

import 'package:stms_school/Driver/view/widget/home/customtitlehome.dart';
import 'package:stms_school/Driver/view/widget/home/listdriverrideshome.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/alertexitapp.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';
import 'package:stms_school/School/view/widget/home%20screen/customcardhome.dart';



class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeControllerImp());
    final heightSize = MediaQuery.of(context).size.height;
  
    return Scaffold(
      backgroundColor: AppColor.backgroundcolor,

      // ✅ إذا عندك Drawer خلّيه موجود (اختياري)
      // endDrawer: YourDrawerWidget(),

      body: PopScope(
        canPop: false,
        onPopInvoked: (bool didPop) async {
          alertExitApp();
        },
        child: RefreshIndicator(
          onRefresh: () async {
            // ✅ إذا عندك fetch method استعمله بدل controller.data
            await controller.getdata()?.call();
          },
          child: ListView(
            padding: EdgeInsets.zero, // ✅ مهم عشان الهيدر يطلع فوق
            children: [
              // ✅ الهيدر الجديد
           STMSDriverHomeHeaderBar(
  title: "Home Page".tr,
  showDrawer: false,
              showButton: false,// ✅ هنا Back

  titleIcon: Icons.home_rounded, height: heightSize * 0.21,
),

              SizedBox(height: heightSize * 0.02),

              AdminCustomCardHome(
                title: "Welcome".tr,
                body: translateDatabase(
                  controller.arabicname ?? '',
                  controller.englishname ?? '',
                ),
              ),

              CustomTitleHome(title: "Rounds".tr),
              const ListDriverRidesHome(),

              SizedBox(height: heightSize * 0.05),
            ],
          ),
        ),
      ),
    );
  }
}
