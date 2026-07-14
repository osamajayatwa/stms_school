// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/view/widget/home%20screen/customcardhome.dart';
import 'package:stms_school/Driver/view/widget/home/customtitlehome.dart';

import 'package:stms_school/School/controllers/Home/home_controller.dart';
import 'package:stms_school/School/view/screen/customappbar.dart';
import 'package:stms_school/School/view/widget/home/listridesadminhome.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/alertexitapp.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';



class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put<AdminHomeControllerImp>(AdminHomeControllerImp());
    final heightSize = MediaQuery.of(context).size.height;
    final widthSize = MediaQuery.of(context).size.width;

    return GetBuilder<AdminHomeControllerImp>(builder: (controller) {
      return Scaffold(
backgroundColor: AppColor.backgroundcolor, 

        appBar: PreferredSize(
          preferredSize: Size.fromHeight(heightSize * 0.22), // جرّب 0.15 - 0.18
          child: STMSHomeHeaderBar(
            title: "Home Page".tr,
            height: heightSize * 0.22,
            showDrawer: false, // ✅ Home => Drawer
            showButton: false,
            actions: [
              // مثال: زر/أيقونة قبل زر المنيو
              // IconButton(
              //   onPressed: () {},
              //   icon: const Icon(Iconsax.notification, color: Colors.white),
              // ),
            ],
          ),
        ),

        body: PopScope(
          canPop: false,
          onPopInvoked: (bool didPop) async => alertExitApp(),
          child: RefreshIndicator(
            onRefresh: () async {},
            child: Container(
              color: AppColor.backgroundcolor,
              child: ListView(
                children: [
                  SizedBox(height: heightSize * 0.03),
                  CustomCardHome(
                    title: 'Welcome'.tr,
                    body: translateDatabase(
                      controller.nameAr,
                      controller.nameEn,
                    )!,
                  ),
                  CustomTitleHome(title: "Rounds".tr),
                  ListAdminRidesHome(),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
