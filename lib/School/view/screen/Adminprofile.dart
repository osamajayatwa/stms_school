import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/view/widget/profileappbar.dart';
import 'package:stms_school/School/controllers/Home/home_controller.dart';
import 'package:stms_school/School/view/widget/profile/UserInfoSection.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';

class AdminProfile extends StatelessWidget {
  const AdminProfile({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminHomeControllerImp());

    return GetBuilder<AdminHomeControllerImp>(
      builder: (controller) => Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: ProfileAppBar(),
        ),
        body: CustomScrollView(
          slivers: [
            _buildProfileHeader(controller),
            SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 24),
                AdminUserInfoSection(controller: controller),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildProfileHeader(AdminHomeControllerImp controller) {
  return SliverToBoxAdapter(
    child: Container(
      color: AppColor.primaryColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 60, color: AppColor.primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            translateDatabase(
                  controller.schoolnamear,
                  controller.schoolname,
                ) ??
                "User Name",
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
