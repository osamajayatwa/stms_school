import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/core/constant/color.dart';

class RideCard extends StatelessWidget {
  final String title;
  final String date;
  final String countstudents;
  final String isactive;
  final VoidCallback onTap;
  final String iconPath;
  final bool isInProgress;

  const RideCard({
    super.key,
    required this.title,
    required this.date,
    required this.onTap,
    required this.iconPath,
    this.isInProgress = false,
    required this.isactive,
    required this.countstudents,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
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
            color: AppColor.primaryColor),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                iconPath,
                width: 75,
                height: 75,
                color: AppColor.backgroundcolor,
                fit: BoxFit.fill,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColor.backgroundcolor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.people, size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        "${'number of students'.tr} : $countstudents",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.backgroundcolor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 16, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            date,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.backgroundcolor,
                            ),
                          ),
                        ],
                      ),
                      isInProgress
                          ? Row(
                              children: [
                                Icon(Icons.circle,
                                    color: AppColor.green, size: 12),
                                const SizedBox(width: 6),
                                Text(
                                  isactive.tr,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.green,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              "not active".tr,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColor.backgroundcolor,
                              ),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
