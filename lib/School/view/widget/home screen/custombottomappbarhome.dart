import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:stms_school/School/controllers/Home/home_screen_controller.dart';
import 'package:stms_school/core/constant/color.dart';

class AdminCustomBottomAppBarHome extends StatelessWidget {
  const AdminCustomBottomAppBarHome({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminHomeScreenControllerImp>(
      builder: (controller) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
        ),
        child: ClipRRect(
          child: SalomonBottomBar(
            currentIndex: controller.currentpage,
            onTap: (index) => controller.changePage(index),
            items: controller.bottomappbar.map((item) {
              return SalomonBottomBarItem(
                icon: ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: [
                        AppColor.primaryColor.withOpacity(0.6),
                        AppColor.primaryColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds);
                  },
                  child: Icon(item['icon'], size: 24),
                ),
                title: Text(
                  item['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                selectedColor: AppColor.primaryColor,
                unselectedColor: Colors.black,
              );
            }).toList(),
            curve: Curves.decelerate,
            backgroundColor: AppColor.backgroundcolor,
          ),
        ),
      ),
    );
  }
}
