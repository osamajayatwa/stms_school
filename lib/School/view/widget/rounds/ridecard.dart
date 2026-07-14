// ignore_for_file: unused_local_variable, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/controllers/Home/home_controller.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';

class RideCard extends StatelessWidget {
  final String titleKey;
  final String timeKey;
  final String timeRange;
  final bool isClickable;
  final VoidCallback onTap;

  const RideCard({
    Key? key,
    required this.titleKey,
    required this.timeKey,
    required this.timeRange,
    required this.isClickable,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isEnglish = Get.locale?.languageCode == 'en';
    final AdminHomeControllerImp controller = Get.find();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 125,
          decoration: BoxDecoration(
            color: AppColor.primaryColor,
            border: Border(
              left: Get.locale?.languageCode == 'en'
                  ? BorderSide(
                      color: AppColor.borderColor,
                      width: 8,
                    )
                  : BorderSide.none,
              right: Get.locale?.languageCode == 'ar'
                  ? BorderSide(
                      color: AppColor.borderColor,
                      width: 8,
                    )
                  : BorderSide.none,
            ),
            borderRadius: BorderRadius.only(
              topRight: Get.locale?.languageCode == 'en'
                  ? Radius.circular(16)
                  : Radius.zero,
              bottomRight: Get.locale?.languageCode == 'en'
                  ? Radius.circular(16)
                  : Radius.zero,
              topLeft: Get.locale?.languageCode == 'ar'
                  ? Radius.circular(16)
                  : Radius.zero,
              bottomLeft: Get.locale?.languageCode == 'ar'
                  ? Radius.circular(16)
                  : Radius.zero,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          ImageAssest.logo,
                          height: 40,
                          width: 40,
                          color: isClickable ? Colors.white : AppColor.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            titleKey.tr,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isClickable ? Colors.white : AppColor.grey,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            timeKey.tr,
                            style: TextStyle(
                              fontSize: 12,
                              color: isClickable
                                  ? Colors.white.withOpacity(0.9)
                                  : AppColor.grey,
                            ),
                          ),
                          Text(
                            timeRange,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isClickable ? Colors.white : AppColor.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Status Indicator
              if (!isClickable)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
