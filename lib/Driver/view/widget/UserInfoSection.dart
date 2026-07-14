import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/controllers/Home/home_controller.dart';
import 'package:stms_school/School/view/widget/profile/InfoTile.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';

class UserInfoSection extends StatelessWidget {
  final HomeControllerImp controller;

  const UserInfoSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          InfoTile(
            icon: Icons.person_outline,
            title: 'Username'.tr,
            value: controller.username ?? "N/A",
            color: AppColor.primaryColor,
          ),
          const SizedBox(height: 12),
          InfoTile(
            icon: Icons.perm_identity_outlined,
            title: 'Name'.tr,
            value: translateDatabase(
                    controller.arabicname, controller.englishname) ??
                "No Name Added",
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          InfoTile(
            icon: Icons.phone_android_outlined,
            title: 'Phone'.tr,
            value: controller.phone ?? "No Phone Added".tr,
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
