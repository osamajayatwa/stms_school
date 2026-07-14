import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/controllers/Home/home_controller.dart';
import 'package:stms_school/Driver/view/widget/UserInfoSection.dart';
import 'package:stms_school/Driver/view/widget/profileappbar.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeControllerImp());

    return GetBuilder<HomeControllerImp>(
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
                UserInfoSection(controller: controller),
                const SizedBox(height: 16),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(HomeControllerImp controller) {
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
              textAlign: TextAlign.center,
              translateDatabase(
                    controller.arabicname,
                    controller.englishname,
                  ) ??
                  "User Name".tr,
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
}
