import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:stms_school/School/controllers/Home/home_controller.dart';
import 'package:stms_school/School/view/widget/profile/InfoTile.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';

class AdminUserInfoSection extends StatelessWidget {
  final AdminHomeControllerImp controller;

  const AdminUserInfoSection({required this.controller});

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
            icon: Icons.person_outline,
            title: 'Name'.tr,
            value: translateDatabase(controller.nameAr, controller.nameEn) ??
                "N/A",
            color: AppColor.primaryColor,
          ),
          const SizedBox(height: 12),
          InfoTile(
            icon: Icons.business_outlined,
            title: 'School Name'.tr,
            value: translateDatabase(
                    controller.schoolnamear, controller.schoolname) ??
                "N/A",
            color: AppColor.primaryColor,
          ),
          const SizedBox(height: 12),
          InfoTile(
            icon: Iconsax.buildings_2_copy,
            title: 'Branch Name'.tr,
            value: translateDatabase(
                    controller.branchNameAr, controller.branchNameEn) ??
                "No Phone Added",
            color: AppColor.primaryColor,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
