// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';



import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';


class CustmeAppBar extends StatelessWidget {
  final String title;
  final Widget? icon;
  const CustmeAppBar({super.key, required this.title, this.icon});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: screenHeight * 0.09,
      automaticallyImplyLeading: false,
      flexibleSpace: Column(
        children: [
          Container(
            height: screenHeight * 0.13,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(color: AppColor.primaryColor),
          ),
        ],
      ),
      title: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
               
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColor.backgroundcolor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Image.asset(
                    ImageAssest.logo,
                    width: screenHeight * 0.05,
                    height: screenHeight * 0.05,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: screenHeight * 0.025,
                  fontWeight: FontWeight.w800,
                  color: AppColor.backgroundcolor,
                  letterSpacing: 0.8,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
      // actions: [
      //   Container(
      //     margin: EdgeInsets.only(right: 10, left: 10),
      //     child: IconButton(
      //       icon: Icon(Iconsax.menu_1, size: screenHeight * 0.04),
      //       color: AppColor.backgroundcolor,
      //       style: IconButton.styleFrom(
      //         shape: RoundedRectangleBorder(
      //           borderRadius: BorderRadius.circular(15),
      //         ),
      //       ),
      //       onPressed: () => Scaffold.of(context).openEndDrawer(),
      //     ),
      //   ),
      // ],
    );
  }
}
